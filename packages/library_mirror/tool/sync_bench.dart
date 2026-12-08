// How long a sync run keeps the calling isolate busy.
//
//   dart run tool/sync_bench.dart [tracks ...]        (default: 20000 50000)
//   dart run tool/sync_bench.dart --inline 50000      (the run on the caller)
//   dart run tool/sync_bench.dart --taps 50000        (and the caller writing)
//
// In the app the caller is the UI isolate, so every stretch of synchronous
// work here is a stretch of dropped frames there. Two kinds of numbers:
//
//  - "ops": single calls into the index, timed on their own — what each one
//    costs wherever it runs;
//  - "runs": whole `MirrorRunner.run`s, with a 1 ms timer ticking on the
//    same isolate. A gap between two ticks is a block; the longest gap and
//    the time spent in gaps longer than a frame are what the UI would feel.
//    With `--taps` the caller also writes a small row every 4 ms through
//    its own connection while a run is on a worker — a tap every frame,
//    the worst there is: waiting for the worker's write lock is a block
//    too, and the slowest of those writes is what one tap can cost.
//
// The library is synthetic but shaped like a real one (path, tag and hash
// lengths, a dozen tracks per album). Files for the "everything is kept"
// run are empty: the run only asks whether they exist.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;

const int kPage = 2000;

Map<String, dynamic> entry(int i) {
  final artist = 'Artist Name ${i ~/ 120}';
  final album = 'Album Title ${i ~/ 12} (20${10 + (i ~/ 12) % 15})';
  final hex = i.toRadixString(16).padLeft(32, '0');
  return {
    'filepath': 'music/$artist/$album/${(i % 12 + 1).toString().padLeft(2, '0')}'
        ' - Track Title Number $i.flac',
    'id': i + 1,
    'file-size': 28000000 + i,
    'modified': 1700000000000 + i * 1000,
    'hash': hex,
    'audio-hash': hex.split('').reversed.join(),
    'hash-v': 2,
    'album-id': i ~/ 12,
    'artist-id': i ~/ 120,
    'format': 'flac',
    'created-at': '2026-01-${(i % 28 + 1).toString().padLeft(2, '0')} 10:00:00',
    'metadata': {
      'title': 'Track Title Number $i',
      'artist': artist,
      'album': album,
      'album-art': '${hex.substring(8)}.jpeg',
      'year': 2010 + (i ~/ 12) % 15,
      'track': i % 12 + 1,
      'disk': 1,
      'duration': 180.5 + i % 240,
      'rating': null,
      'genres': ['Rock', 'Indie'],
      'has-lyrics': i % 7 == 0,
    },
  };
}

/// The manifest as the app's client serves it. On the caller the pages
/// arrive decoded (the app decodes large JSON off the UI isolate) and are
/// turned into rows there; a worker is handed the response's bytes instead.
class BenchManifest implements ManifestBodyClient {
  final List<Map<String, dynamic>> pages;
  String revision;
  BenchManifest(this.pages, this.revision);

  int? _page(int? cursor, String? ifNoneMatch) {
    if (cursor == null && ifNoneMatch == revision) return null;
    return cursor == null ? 0 : cursor ~/ kPage;
  }

  @override
  Future<ManifestPage?> fetchPage(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    await Future<void>.delayed(Duration.zero);
    final at = _page(cursor, ifNoneMatch);
    return at == null
        ? null
        : ManifestPage.fromJson({...pages[at], 'revision': revision});
  }

  /// The bodies are prepared ahead: the network would have delivered them.
  final Map<String, Uint8List> _bodies = {};
  void prepareBodies() {
    for (var i = 0; i < pages.length; i++) {
      for (final rev in ['r1', 'r2']) {
        _bodies['$rev/$i'] =
            utf8.encode(jsonEncode({...pages[i], 'revision': rev}));
      }
    }
  }

  @override
  Future<Uint8List?> fetchPageBody(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    await Future<void>.delayed(Duration.zero);
    final at = _page(cursor, ifNoneMatch);
    return at == null ? null : _bodies['$revision/$at'];
  }
}

class BenchLists implements LibraryListsClient {
  final int tracks;
  BenchLists(this.tracks);

  Future<T> _net<T>(T v) async {
    await Future<void>.delayed(Duration.zero);
    return v;
  }

  @override
  Future<List<AlbumRow>> albums() => _net([
        for (var a = 0; a < tracks ~/ 12; a++)
          AlbumRow(
              name: 'Album Title $a (20${10 + a % 15})',
              albumArtist: 'Artist Name ${a ~/ 10}',
              year: 2010 + a % 15,
              art: '${a.toRadixString(16).padLeft(24, '0')}.jpeg')
      ]);

  @override
  Future<List<String>> artists() =>
      _net([for (var a = 0; a < tracks ~/ 120; a++) 'Artist Name $a']);

  @override
  Future<Map<String, int>> genres() => _net({'Rock': tracks, 'Indie': tracks});

  @override
  Future<List<PlaylistRow>> playlists() => _net(const []);

  @override
  Future<Map<String, int>> rated() => _net(const {});
}

class NoDownloader implements Downloader {
  @override
  Future<void> download(String path, String destination,
          {bool requiresWiFi = false, Tier? tier, int? modified}) =>
      throw StateError('the benchmark never transfers');
}

/// What the app's status line shows of a copy: counts over every local row.
(SyncRun?, int, int, int, List<String>) statusCounts(
        LibraryIndex index, String server) =>
    (
      index.lastRun(server),
      index.localCount(server, origin: LocalOrigin.mirror, state: LocalState.ok),
      index.localBytes(server, origin: LocalOrigin.mirror),
      index.localCount(server, state: LocalState.failed),
      index.qualities(server),
    );

/// Ticks every millisecond on this isolate; a late tick is a block.
class StallProbe {
  final Stopwatch _sw = Stopwatch()..start();
  final List<int> gapsUs = [];
  Timer? _timer;
  int _last = 0;

  void start() {
    _last = _sw.elapsedMicroseconds;
    _timer = Timer.periodic(const Duration(milliseconds: 1), (_) {
      final now = _sw.elapsedMicroseconds;
      gapsUs.add(now - _last);
      _last = now;
    });
  }

  String stop(int wallMs) {
    _timer?.cancel();
    final now = _sw.elapsedMicroseconds;
    gapsUs.add(now - _last);
    final ms = [for (final g in gapsUs) g / 1000]..sort();
    double over(double t) =>
        ms.where((g) => g > t).fold(0.0, (a, b) => a + b);
    int count(double t) => ms.where((g) => g > t).length;
    return 'wall ${wallMs.toString().padLeft(5)} ms | longest block '
        '${ms.last.toStringAsFixed(0).padLeft(4)} ms | blocks >16 ms: '
        '${count(16).toString().padLeft(3)} (${over(16).toStringAsFixed(0).padLeft(5)} ms)'
        ' | >50 ms: ${count(50).toString().padLeft(2)} | >100 ms: '
        '${count(100).toString().padLeft(2)}';
  }
}

String ms(Stopwatch sw) => '${(sw.elapsedMicroseconds / 1000).toStringAsFixed(1)} ms';

T timed<T>(String label, T Function() body) {
  final sw = Stopwatch()..start();
  final out = body();
  sw.stop();
  stdout.writeln('  ${label.padRight(46)} ${ms(sw).padLeft(10)}');
  return out;
}

Future<void> bench(int tracks,
    {required bool inline, required bool taps}) async {
  final tmp = Directory.systemTemp.createTempSync('sync_bench_');
  try {
    stdout.writeln('\n══ $tracks tracks ═════════════════════════════════════');
    final pages = <Map<String, dynamic>>[];
    for (var at = 0; at < tracks; at += kPage) {
      final end = at + kPage < tracks ? at + kPage : tracks;
      pages.add({
        'scanning': false,
        'next': end < tracks ? end : null,
        'entries': [for (var i = at; i < end; i++) entry(i)],
      });
    }
    final dbPath = p.join(tmp.path, 'library_index.db');
    final index = LibraryIndex.open(dbPath);
    final cfg = MirrorConfig.under(tmp.path, 's', transfers: false);
    final manifest = BenchManifest(pages, 'r1');
    if (!inline) manifest.prepareBodies();
    // The app's way (a worker isolate with its own connection) or, with
    // --inline, the run on this isolate as the CLI does it.
    Future<SyncRun> sync() => inline
        ? MirrorRunner(
            index: index,
            manifest: manifest,
            downloader: NoDownloader(),
            lists: BenchLists(tracks),
          ).run(cfg)
        : runMirrorInIsolate(
            indexPath: dbPath,
            config: cfg,
            manifest: manifest,
            downloader: NoDownloader(),
            lists: BenchLists(tracks),
            // As the app does: the status line's numbers, counted there.
            report: statusCounts,
            onReport: (_) {},
          );

    Future<void> run(String label) async {
      final probe = StallProbe()..start();
      // While a run is on a worker, the caller keeps writing through its
      // own connection, as taps do: a small write every few milliseconds.
      // How long the slowest one had to wait for the worker's write lock is
      // time the UI would have stood still (and it shows in the blocks).
      var written = 0, slowestUs = 0;
      final tapping = !taps
          ? null
          : Timer.periodic(const Duration(milliseconds: 4), (_) {
              final t = Stopwatch()..start();
              index.setMeta('s', 'tap', '${written++}');
              if (t.elapsedMicroseconds > slowestUs) {
                slowestUs = t.elapsedMicroseconds;
              }
            });
      final sw = Stopwatch()..start();
      final r = await sync();
      sw.stop();
      tapping?.cancel();
      if (r.error != null) throw StateError('$label: ${r.error}');
      stdout.writeln('  ${label.padRight(34)} ${probe.stop(sw.elapsedMilliseconds)}'
          '${!taps ? '' : ' | slowest of $written writes here: '
              '${(slowestUs / 1000).toStringAsFixed(1)} ms'}');
    }

    stdout.writeln('runs (${inline ? 'on the calling isolate' : 'on a worker isolate'}):');
    await run('first index of the library');
    await run('nothing changed (304)');
    index.addSubscription(
        const Subscription(server: 's', kind: RuleKind.library, key: 'music'));
    await run('whole library pinned, no Wi-Fi');
    // Everything kept: a row and a file per track.
    final remote = index.remoteTracks('s');
    final made = <String>{};
    index.upsertLocals([
      for (final t in remote)
        LocalFile(
            server: 's',
            path: t.path,
            localPath: cfg.localPathFor(t.path),
            size: t.size,
            mtime: t.modified,
            hash: t.hash,
            state: LocalState.ok,
            origin: LocalOrigin.mirror,
            verifiedAt: 1)
    ]);
    for (final t in remote) {
      final f = cfg.localPathFor(t.path);
      if (made.add(p.dirname(f))) Directory(p.dirname(f)).createSync(recursive: true);
      File(f).createSync();
    }
    await run('whole library kept, nothing to do');
    index.addSubscription(const Subscription(
        server: 's', kind: RuleKind.album, key: 'Album Title 7 (2017)'));
    await run('one more album pinned (a tap)');
    manifest.revision = 'r2';
    await run('library changed (re-walk)');

    stdout.writeln('ops (one call each, on the caller):');
    final page = ManifestPage.fromJson({...pages.first, 'revision': 'r3'});
    timed('upsertTracks, one page of $kPage', () => index.upsertTracks('s', page.entries, 'r3'));
    timed('pruneUnseen', () => index.pruneUnseen('s', 'r2'));
    final all = timed('remoteTracks', () => index.remoteTracks('s'));
    final local = timed('localFilesAll', () => index.localFilesAll('s'));
    const lib = Subscription(server: 's', kind: RuleKind.library, key: 'music');
    final wanted = timed('expandRule (library)', () => expandRule(lib, all).toSet());
    final id = index.subscriptionsFor('s').first.id!;
    timed('setSubscriptionFiles', () => index.setSubscriptionFiles(id, 's', wanted));
    timed('plan (everything unchanged)',
        () => plan(remote: all, local: local, wanted: wanted));
    timed('plan (everything to download)',
        () => plan(remote: all, local: const [], wanted: wanted));
    timed('replaceAlbums (${tracks ~/ 12})', () {
      index.replaceAlbums('s', [
        for (var a = 0; a < tracks ~/ 12; a++)
          AlbumRow(name: 'Album Title $a (20${10 + a % 15})', albumArtist: 'Artist Name ${a ~/ 10}')
      ]);
    });
    timed('status counts (what a progress tick read)',
        () => statusCounts(index, 's'));
    timed('offline Albums list', () => index.albums('s', localOnly: true));
    timed('offline Artists list', () => index.artists('s', localOnly: true));
    timed('offline search "track 123"', () => index.search('s', 'track 123', localOnly: true));
    timed('removeServer', () => index.removeServer('s'));
    index.close();
  } finally {
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  }
}

Future<void> main(List<String> args) async {
  final inline = args.contains('--inline');
  final taps = args.contains('--taps') && !inline;
  final sizes = [for (final a in args) ?int.tryParse(a)];
  for (final n in sizes.isEmpty ? [20000, 50000] : sizes) {
    await bench(n, inline: inline, taps: taps);
  }
}
