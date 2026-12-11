import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../objects/server.dart';
import 'file_explorer.dart';
import 'log_manager.dart';
import 'server_list.dart';

/// The app's handle on the local library index (packages/library_mirror):
/// opens it at boot, keeps the local-copy rows in step with downloads and
/// deletions, and imports the downloads that predate it once per server.
///
/// Optional by design: if the bundled SQLite fails to load, or the file was
/// written by a newer app, the index stays null and every caller keeps the
/// existence checks it used before — nothing user-facing depends on it yet
/// (A2 of BACKUP_SYNC_IMPLEMENTATION.md; the mirror engine and offline
/// browsing build on it).
class LibraryIndexManager {
  LibraryIndexManager._();
  static final LibraryIndexManager _instance = LibraryIndexManager._();
  factory LibraryIndexManager() => _instance;

  static const String dbFileName = 'library_index.db';

  LibraryIndex? _index;
  String? _path;

  /// This isolate's connection: for the small reads and writes a tap makes.
  /// Work whose cost grows with the library — a sync run, a walk of the
  /// download tree, a count over every row — opens a connection of its own
  /// to [path] on a worker isolate instead.
  LibraryIndex? get index => _index;

  /// The index file, for a worker isolate to open; null while it is closed.
  String? get path => _path;
  bool get available => _index != null;

  /// Opens `<documents>/library_index.db` (next to servers.json), or [path].
  /// Never throws: a failure logs and leaves the manager unavailable.
  Future<void> open({String? path}) async {
    if (_index != null) return;
    try {
      final at = path ??
          '${(await getApplicationDocumentsDirectory()).path}/$dbFileName';
      _index = LibraryIndex.open(at);
      _path = at;
      appLog('[index] open: $at');
    } catch (e) {
      appLog('[index] unavailable: $e');
    }
  }

  void close() {
    _index?.close();
    _index = null;
    _path = null;
  }

  /// A bookkeeping write on behalf of something that must go on whatever
  /// happens to it — a download that just landed, a server being removed.
  /// The index is optional by design, so a write it cannot take (the disk is
  /// full, the file is locked) is logged and never thrown at the caller.
  void _write(String what, void Function(LibraryIndex ix) write) {
    final ix = _index;
    if (ix == null) return;
    try {
      write(ix);
    } catch (e) {
      appLog('[index] $what failed: $e');
    }
  }

  /// Brings the index in step with each server's download tree — run at
  /// every launch, off the critical path:
  ///
  ///  - a file under `<downloadDir>/media/<localname>` without a row gets
  ///    one, as `manual`: a download that predates the index, or one that
  ///    finished while the app was closed (nothing was listening, so nothing
  ///    recorded it — and the offline lists would not show it). Rows that
  ///    exist keep their label;
  ///  - a row whose file is at another absolute path now is pointed at it:
  ///    the whole tree moves whenever iOS gives the app a new container
  ///    (every update), and a recorded path that no longer exists could
  ///    never be deleted or evicted by it.
  ///
  /// A server whose location is unavailable right now (SD card out) is
  /// simply looked at on the next launch. The walk and the comparison run
  /// on a worker isolate with a connection of its own, so a library of tens
  /// of thousands of files costs the UI nothing.
  Future<void> importExistingDownloads(
      {List<Server>? servers,
      Future<Directory?> Function(Server)? dirFor}) async {
    final ix = _index;
    final dbPath = _path;
    if (ix == null || dbPath == null) return;
    if (servers == null) await ServerManager().ensureLoaded();
    // A copy: servers are added and removed while the walks run.
    final list = List<Server>.of(servers ?? ServerManager().serverList);
    final resolve = dirFor ?? _downloadDir;
    for (final s in list) {
      final name = s.localname;
      Directory? dir;
      try {
        dir = await resolve(s);
      } catch (e) {
        appLog('[index] import skipped for $name: $e');
      }
      if (dir == null) continue;
      final root = '${dir.path}/media/$name';
      try {
        final r = await _reconcileOffThread(dbPath, name, root);
        if (_index == null) return; // closed while the walk ran
        if (ix.meta(name, 'imported') == null) {
          ix.setMeta(name, 'imported', '${r.added}');
        }
        if (r.added > 0 || r.moved > 0) {
          appLog('[index] $name: ${r.added} downloads recorded, '
              '${r.moved} rows followed their files');
        }
      } catch (e) {
        appLog('[index] import failed for $name: $e');
      }
    }
  }

  /// In a function of its own so the closure sent to the worker isolate
  /// holds these three strings and nothing else from the caller's scope.
  static Future<({int added, int moved})> _reconcileOffThread(
          String dbPath, String server, String root) =>
      Isolate.run(() => reconcileDownloadTree(dbPath, server, root));

  static Future<Directory?> _downloadDir(Server s) =>
      FileExplorer().getDownloadDir(s.storageMode, s.storageBasePath);

  /// The pre-A8 keep-queue-offline ledger, oldest first, becomes `auto`
  /// rows: each entry whose file is on disk is recorded — or re-labelled,
  /// since the ledger knew what was auto and the import walk did not — with
  /// a verification stamp that keeps the ledger's order. Returns the entries
  /// whose file was not found (by index into [entries]), for the caller to
  /// decide: gone for good, or on a volume that is not there right now.
  /// Throws without the index — there is nowhere to put them, and the
  /// caller must not take that for done.
  List<int> adoptAutoLedger(
      Iterable<({String server, String path, String localPath})> entries) {
    final ix = _index;
    if (ix == null) throw StateError('library index unavailable');
    final list = entries.toList();
    final base = DateTime.now().millisecondsSinceEpoch - list.length;
    final rows = <LocalFile>[];
    final missing = <int>[];
    for (var i = 0; i < list.length; i++) {
      final e = list[i];
      final st = File(e.localPath).statSync();
      if (st.type != FileSystemEntityType.file) {
        missing.add(i);
        continue;
      }
      rows.add(LocalFile(
        server: e.server,
        path: e.path,
        localPath: e.localPath,
        size: st.size,
        mtime: st.modified.millisecondsSinceEpoch,
        state: LocalState.ok,
        origin: LocalOrigin.auto,
        verifiedAt: base + i,
      ));
    }
    ix.upsertLocals(rows);
    return missing;
  }

  /// Every server's auto-downloaded rows, oldest first — the cap's eviction
  /// order. Empty without the index.
  List<LocalFile> autoDownloads() =>
      _index?.localByOrigin(null, LocalOrigin.auto) ?? const [];

  /// A download just landed at [localPath].
  void recordDownloaded(String server, String path, String localPath,
      {required bool auto}) {
    int? size, mtime;
    try {
      final st = File(localPath).statSync();
      size = st.size;
      mtime = st.modified.millisecondsSinceEpoch;
    } catch (_) {}
    _write(
        'recording a download',
        (ix) => ix.upsertLocal(LocalFile(
              server: server,
              path: path,
              localPath: localPath,
              size: size,
              mtime: mtime,
              state: LocalState.ok,
              origin: auto ? LocalOrigin.auto : LocalOrigin.manual,
              verifiedAt: DateTime.now().millisecondsSinceEpoch,
            )));
  }

  /// A user explicitly downloaded a track the app already held on its own
  /// account — in the keep-queue-offline cache, or as part of the library
  /// copy: manual wins, so the file can never be evicted by the cap or
  /// taken away when a Keep offline rule is switched off.
  void promoteToManual(String server, String path) =>
      _write('promoting a download', (ix) {
        ix.setOrigin(server, path, LocalOrigin.manual,
            ifOrigin: LocalOrigin.auto);
        ix.setOrigin(server, path, LocalOrigin.manual,
            ifOrigin: LocalOrigin.mirror);
      });

  /// The file at [localPath] is gone (user delete, cap eviction).
  void forgetLocalPath(String? server, String localPath) => _write(
      'forgetting a file', (ix) => ix.removeLocalByLocalPath(server, localPath));

  /// The folder at [dirPath] is gone.
  void forgetLocalUnder(String? server, String dirPath) => _write(
      'forgetting a folder', (ix) => ix.removeLocalUnder(server, dirPath));

  void removeServer(String server) =>
      _write('removing $server', (ix) => ix.removeServer(server));
}

/// The body of [LibraryIndexManager.importExistingDownloads] for one server,
/// on a worker isolate: opens its own connection to the index at [dbPath]
/// (WAL, so the UI's reads go on meanwhile), walks [root] and writes only
/// the differences — rows for files that have none, and the recorded path
/// of rows whose file is somewhere else now. Top-level and pure dart:io +
/// SQLite so it can cross the isolate boundary.
({int added, int moved}) reconcileDownloadTree(
    String dbPath, String server, String root) {
  final dir = Directory(root);
  if (!dir.existsSync()) return (added: 0, moved: 0);
  final ix = LibraryIndex.open(dbPath);
  try {
    final known = ix.localPaths(server);
    final now = DateTime.now().millisecondsSinceEpoch;
    final add = <LocalFile>[];
    final move = <(String, String)>[];
    for (final e in dir.listSync(recursive: true, followLinks: false)) {
      if (e is! File) continue;
      final data = _dataPathIn(root, e.path);
      if (data == null) continue;
      final recorded = known[data];
      if (recorded == null) {
        final st = e.statSync();
        add.add(LocalFile(
          server: server,
          path: data,
          localPath: e.path,
          size: st.size,
          mtime: st.modified.millisecondsSinceEpoch,
          state: LocalState.ok,
          origin: LocalOrigin.manual,
          verifiedAt: now,
        ));
      } else if (recorded != p.normalize(e.path)) {
        move.add((data, e.path));
      }
    }
    // Both a batch at a time (the index's own): after an iOS update every
    // row has moved, and the UI must not wait for all of them to write a
    // row of its own.
    if (add.isNotEmpty) ix.insertLocalsIfAbsent(add);
    ix.inBatches(move, (m) => ix.relocateLocal(server, m.$1, m.$2));
    return (added: add.length, moved: move.length);
  } finally {
    ix.close();
  }
}

/// The data path (`/<vpath>/<rel>`) of the file at [path] under [root], or
/// null for the mirror engine's own temp / trash entries.
String? _dataPathIn(String root, String path) {
  final rel = path.substring(root.length).replaceAll('\\', '/');
  if (rel.contains('/.mstream-')) return null;
  return rel.startsWith('/') ? rel : '/$rel';
}

/// Every file under [root] (the `<downloadDir>/media/<localname>` tree) as
/// `(dataPath, absolutePath, size, mtimeMs)`, where dataPath is the server's
/// `/<vpath>/<rel>` form read straight off the tree layout. Skips the mirror
/// engine's own temp / trash entries. Top-level and pure dart:io so it can
/// run on a worker isolate.
List<(String, String, int, int)> walkDownloadTree(String root) {
  final dir = Directory(root);
  if (!dir.existsSync()) return const [];
  final out = <(String, String, int, int)>[];
  for (final e in dir.listSync(recursive: true, followLinks: false)) {
    if (e is! File) continue;
    final data = _dataPathIn(root, e.path);
    if (data == null) continue;
    final st = e.statSync();
    out.add((data, e.path, st.size, st.modified.millisecondsSinceEpoch));
  }
  return out;
}
