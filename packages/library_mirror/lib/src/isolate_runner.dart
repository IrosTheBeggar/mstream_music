import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'index_db.dart';
import 'models.dart';
import 'runner.dart';
import 'transport.dart';

/// One sync run for one server — [MirrorRunner.run] — on a worker isolate.
///
/// A run reads and writes the index in bulk (a manifest page is two
/// thousand upserts, planning loads every track and every local copy),
/// hashes what it downloads and stats what it holds. Done on the isolate
/// that draws the UI, that is seconds of dropped frames on a large library.
/// Here all of it happens on a worker, which opens its OWN connection to
/// the index at [indexPath] (the file is in WAL mode, so the caller's
/// connection keeps reading meanwhile); the caller's isolate does none of
/// the run's index work.
///
/// What cannot leave the caller stays with it and is asked for over a port,
/// one message per request:
///
///  - [manifest], [lists], [art] and [downloader] — the network, with the
///    caller's sessions, tunnels, certificates and download queue. A
///    [manifest] that is a [ManifestBodyClient] hands its pages over as
///    the bytes of the response and the worker parses them; any other is
///    asked for parsed pages, which are copied across;
///  - [freeSpace] and [nameProblem] — platform probes;
///  - [onProgress], called on the caller for every progress event;
///  - [isCancelled], read on the caller with every request it takes and
///    every answer it sends, after every progress event and on a short
///    timer, and passed on once it turns true. A stop therefore reaches the
///    run a moment later than it would in the same isolate: a step that
///    needs nothing from the caller (a file moved to the trash) may still
///    begin in between. A transfer cannot: it has to be asked for here, and
///    one asked for after the stop is refused instead of started — with
///    the stop in the answer, so the run takes it for a transfer cut short,
///    not for a failed file.
///
/// A callback of the caller's that throws ([onProgress], [onReport],
/// [isCancelled]) stops the run, and what it threw is what the returned
/// future ends with, once the worker has wound down.
///
/// What the caller wants to know of the index along the way — the counts a
/// status line shows, anything that is a query over many rows — is asked
/// for with [report]: a top-level or static function, run on the worker
/// against ITS connection, whose (sendable) result is passed to [onReport]
/// here. Once when the run has ended, before the returned future completes,
/// so the caller has the numbers the moment it has the run; and while files
/// are being transferred, at most every [reportEvery].
///
/// An error thrown by one of the caller's clients reaches the run as an
/// exception with the same text, so what the run records for a failed file
/// reads as it always did. The result is the run's own [SyncRun]. Throws
/// when the worker could not run at all (the index would not open) or died
/// before it had a result.
Future<SyncRun> runMirrorInIsolate<R>({
  required String indexPath,
  required MirrorConfig config,
  required ManifestClient manifest,
  required Downloader downloader,
  LibraryListsClient? lists,
  ArtClient? art,
  Future<int?> Function(String dir)? freeSpace,
  Future<String?> Function(String root, String relativeName)? nameProblem,
  int fullHashMaxBytes = kFullHashMaxBytes,
  String trigger = 'manual',
  void Function(MirrorProgress)? onProgress,
  bool Function()? isCancelled,
  R Function(LibraryIndex index, String server)? report,
  void Function(R report)? onReport,
  Duration reportEvery = const Duration(seconds: 1),
}) async {
  final port = ReceivePort();
  final done = Completer<SyncRun>();
  SendPort? worker;
  var told = false;
  // What a callback of the caller's threw, if one did: the run is stopped,
  // and this is the call's error.
  (Object, StackTrace)? broken;

  void guarded(void Function() callback) {
    try {
      callback();
    } catch (e, st) {
      broken ??= (e, st);
    }
  }

  bool stopped() {
    if (broken != null) return true;
    try {
      return isCancelled?.call() ?? false;
    } catch (e, st) {
      broken ??= (e, st);
      return true;
    }
  }

  void tellIfStopped() {
    final to = worker;
    if (told || to == null || !stopped()) return;
    told = true;
    to.send(const _Stop());
  }

  Future<void> serve(_Call c) async {
    final to = worker;
    if (to == null) return; // cannot be: a request follows the handshake
    Object? value;
    String? error;
    var busy = false;
    // Asked for after the stop — the worker had not heard of it yet: nothing
    // more is fetched. (A request for the manifest or a list is still
    // answered: the run reads the stop off the answer and ends without an
    // error, where a refusal would be one.)
    final refused = (c.op == _Op.download || c.op == _Op.art) && stopped();
    if (refused) error = 'stopped';
    try {
      final a = c.args;
      if (!refused) {
        switch (c.op) {
          case _Op.manifestBody:
            value = await (manifest as ManifestBodyClient).fetchPageBody(
              cursor: a[0] as int?,
              limit: a[1] as int,
              ifNoneMatch: a[2] as String?,
            );
          case _Op.manifestPage:
            value = await manifest.fetchPage(
              cursor: a[0] as int?,
              limit: a[1] as int,
              ifNoneMatch: a[2] as String?,
            );
          case _Op.albums:
            value = await lists!.albums();
          case _Op.artists:
            value = await lists!.artists();
          case _Op.genres:
            value = await lists!.genres();
          case _Op.playlists:
            value = await lists!.playlists();
          case _Op.rated:
            value = await lists!.rated();
          case _Op.art:
            await art!.fetchArt(a[0] as String, a[1] as String);
          case _Op.download:
            await downloader.download(
              a[0] as String,
              a[1] as String,
              requiresWiFi: a[2] as bool,
              tier: a[3] as Tier?,
              modified: a[4] as int?,
            );
          case _Op.freeSpace:
            value = await freeSpace!(a[0] as String);
          case _Op.nameProblem:
            value = await nameProblem!(a[0] as String, a[1] as String);
        }
      }
    } on ServerBusy catch (e) {
      // The one error whose KIND the run acts on: it crosses as itself.
      error = '$e';
      busy = true;
    } catch (e) {
      error = '$e';
    }
    final stop = stopped();
    try {
      to.send(_Reply(c.id, value, error, stop, busy: busy));
    } catch (e) {
      // The answer itself cannot cross (it holds something that is tied to
      // this isolate): the run hears that, instead of waiting for ever.
      to.send(
        _Reply(
          c.id,
          null,
          'the answer to ${c.op.name} cannot be handed to the sync worker: $e',
          stop,
        ),
      );
    }
    if (stop) told = true;
  }

  port.listen((Object? m) {
    switch (m) {
      case SendPort():
        worker = m;
        tellIfStopped();
      case _Call():
        tellIfStopped();
        unawaited(serve(m));
      case _Progress():
        guarded(
          () => onProgress?.call(
            MirrorProgress(m.phase, m.done, m.total, m.failed),
          ),
        );
        tellIfStopped();
      case _Report():
        guarded(() => onReport?.call(m.value as R));
        tellIfStopped();
      case _Done():
        if (done.isCompleted) return;
        final run = m.run;
        if (broken case (final e, final st)) {
          done.completeError(e, st);
        } else if (run != null) {
          done.complete(run);
        } else {
          done.completeError(StateError('sync worker failed: ${m.error}'));
        }
      case List():
        // An uncaught error in the worker: [error, stack trace].
        if (!done.isCompleted) {
          done.completeError(StateError('sync worker crashed: ${m.first}'));
        }
      case null:
        // The worker is gone. After a result this is just its exit.
        if (!done.isCompleted) {
          done.completeError(StateError('sync worker exited without a result'));
        }
    }
  });

  final watch = Timer.periodic(
    const Duration(milliseconds: 50),
    (_) => tellIfStopped(),
  );
  try {
    await Isolate.spawn(
      _work,
      _Boot(
        caller: port.sendPort,
        indexPath: indexPath,
        config: config,
        trigger: trigger,
        fullHashMaxBytes: fullHashMaxBytes,
        rawManifest: manifest is ManifestBodyClient,
        lists: lists != null,
        art: art != null,
        freeSpace: freeSpace != null,
        nameProblem: nameProblem != null,
        report: report,
        reportEvery: reportEvery,
      ),
      onError: port.sendPort,
      onExit: port.sendPort,
      debugName: 'library-mirror:${config.server}',
    );
    return await done.future;
  } finally {
    watch.cancel();
    port.close();
  }
}

/// One piece of index-heavy work — [work], a top-level or static function
/// of the index and one plain argument — on a worker isolate with a
/// connection of its own to the index at [path]: an aggregate over every
/// row, a bulk delete. For the single calls that are too heavy for the
/// isolate that draws the UI but are not a run.
class IsolateIndexWork {
  final String path;
  const IsolateIndexWork(this.path);

  Future<R> call<A, R>(R Function(LibraryIndex index, A arg) work, A arg) {
    // A local, so that the closure sent to the worker holds a string, a
    // function and the argument — not this object.
    final path = this.path;
    return Isolate.run(() => _withIndex(path, work, arg));
  }
}

R _withIndex<A, R>(
  String path,
  R Function(LibraryIndex index, A arg) work,
  A arg,
) {
  final index = LibraryIndex.open(path);
  try {
    return work(index, arg);
  } finally {
    index.close();
  }
}

// ── the worker ────────────────────────────────────────────────────────────

Future<void> _work(_Boot boot) async {
  final inbox = ReceivePort();
  final waiting = <int, Completer<Object?>>{};
  var stop = false;
  var nextId = 0;
  inbox.listen((Object? m) {
    if (m is _Stop) {
      stop = true;
    } else if (m is _Reply) {
      if (m.stop) stop = true;
      final c = waiting.remove(m.id);
      if (c == null) return;
      final error = m.error;
      if (error != null) {
        c.completeError(m.busy ? ServerBusy(error) : _CallerError(error));
      } else {
        c.complete(m.value);
      }
    }
  });
  boot.caller.send(inbox.sendPort);

  Future<Object?> ask(_Op op, List<Object?> args) {
    final id = nextId++;
    final c = Completer<Object?>();
    waiting[id] = c;
    boot.caller.send(_Call(id, op, args));
    return c.future;
  }

  SyncRun? run;
  String? error;
  LibraryIndex? index;
  try {
    final ix = index = LibraryIndex.open(boot.indexPath);
    final wanted = boot.report;
    // Best-effort: a report that cannot be made or sent is one the caller
    // goes without, never the end of the run.
    void report() {
      if (wanted == null) return;
      try {
        boot.caller.send(_Report(wanted(ix, boot.config.server)));
      } catch (_) {}
    }

    final sinceReport = Stopwatch()..start();
    final runner = MirrorRunner(
      index: index,
      manifest: _CallerManifest(ask, raw: boot.rawManifest),
      downloader: _CallerDownloader(ask),
      lists: boot.lists ? _CallerLists(ask) : null,
      art: boot.art ? _CallerArt(ask) : null,
      freeSpace: boot.freeSpace
          ? (dir) async => await ask(_Op.freeSpace, [dir]) as int?
          : null,
      nameProblem: boot.nameProblem
          ? (root, name) async =>
              await ask(_Op.nameProblem, [root, name]) as String?
          : null,
      fullHashMaxBytes: boot.fullHashMaxBytes,
    );
    run = await runner.run(
      boot.config,
      trigger: boot.trigger,
      onProgress: (p) {
        // Ahead of the event, so the caller shows it with fresh numbers.
        if (p.phase == 'transfer' && sinceReport.elapsed >= boot.reportEvery) {
          sinceReport.reset();
          report();
        }
        boot.caller.send(_Progress(p.phase, p.done, p.total, p.failed));
      },
      isCancelled: () => stop,
    );
    report();
  } catch (e) {
    error = '$e';
  } finally {
    index?.close();
  }
  inbox.close();
  Isolate.exit(boot.caller, _Done(run, error));
}

/// An error one of the caller's clients threw, as the run sees it: the
/// same text, so a failed file's recorded reason reads as it did.
class _CallerError implements Exception {
  final String message;
  const _CallerError(this.message);
  @override
  String toString() => message;
}

typedef _Ask = Future<Object?> Function(_Op op, List<Object?> args);

class _CallerManifest implements ManifestClient {
  final _Ask ask;

  /// The caller's client hands pages over unparsed.
  final bool raw;
  _CallerManifest(this.ask, {required this.raw});

  @override
  Future<ManifestPage?> fetchPage({
    int? cursor,
    int limit = 2000,
    String? ifNoneMatch,
  }) async {
    final args = [cursor, limit, ifNoneMatch];
    if (!raw) return await ask(_Op.manifestPage, args) as ManifestPage?;
    final body = await ask(_Op.manifestBody, args) as Uint8List?;
    return body == null ? null : ManifestPage.fromBody(body);
  }
}

class _CallerDownloader implements Downloader {
  final _Ask ask;
  _CallerDownloader(this.ask);

  @override
  Future<void> download(
    String path,
    String destination, {
    bool requiresWiFi = false,
    Tier? tier,
    int? modified,
  }) =>
      ask(_Op.download, [path, destination, requiresWiFi, tier, modified]);
}

class _CallerLists implements LibraryListsClient {
  final _Ask ask;
  _CallerLists(this.ask);

  @override
  Future<List<AlbumRow>> albums() async =>
      (await ask(_Op.albums, const []) as List).cast<AlbumRow>();

  @override
  Future<List<String>> artists() async =>
      (await ask(_Op.artists, const []) as List).cast<String>();

  @override
  Future<Map<String, int>> genres() async =>
      (await ask(_Op.genres, const []) as Map).cast<String, int>();

  @override
  Future<List<PlaylistRow>> playlists() async =>
      (await ask(_Op.playlists, const []) as List).cast<PlaylistRow>();

  @override
  Future<Map<String, int>> rated() async =>
      (await ask(_Op.rated, const []) as Map).cast<String, int>();
}

class _CallerArt implements ArtClient {
  final _Ask ask;
  _CallerArt(this.ask);

  @override
  Future<void> fetchArt(String artFile, String destination) =>
      ask(_Op.art, [artFile, destination]);
}

// ── the messages ──────────────────────────────────────────────────────────

enum _Op {
  manifestBody,
  manifestPage,
  albums,
  artists,
  genres,
  playlists,
  rated,
  art,
  download,
  freeSpace,
  nameProblem,
}

class _Boot {
  final SendPort caller;
  final String indexPath;
  final MirrorConfig config;
  final String trigger;
  final int fullHashMaxBytes;
  final bool rawManifest;
  final bool lists;
  final bool art;
  final bool freeSpace;
  final bool nameProblem;
  final Object? Function(LibraryIndex index, String server)? report;
  final Duration reportEvery;
  const _Boot({
    required this.caller,
    required this.indexPath,
    required this.config,
    required this.trigger,
    required this.fullHashMaxBytes,
    required this.rawManifest,
    required this.lists,
    required this.art,
    required this.freeSpace,
    required this.nameProblem,
    required this.report,
    required this.reportEvery,
  });
}

/// Worker → caller: do [op] with [args] and answer with a [_Reply].
class _Call {
  final int id;
  final _Op op;
  final List<Object?> args;
  const _Call(this.id, this.op, this.args);
}

/// Caller → worker: the outcome of call [id], and whether the run was told
/// to stop meanwhile.
class _Reply {
  final int id;
  final Object? value;
  final String? error;
  final bool stop;

  /// The error is a [ServerBusy].
  final bool busy;
  const _Reply(this.id, this.value, this.error, this.stop, {this.busy = false});
}

/// Caller → worker: stop.
class _Stop {
  const _Stop();
}

/// Worker → caller: a progress event.
class _Progress {
  final String phase;
  final int done;
  final int total;
  final int failed;
  const _Progress(this.phase, this.done, this.total, this.failed);
}

/// Worker → caller: what the caller's report function made of the index.
class _Report {
  final Object? value;
  const _Report(this.value);
}

/// Worker → caller, as it exits: the run, or why there is none.
class _Done {
  final SyncRun? run;
  final String? error;
  const _Done(this.run, this.error);
}
