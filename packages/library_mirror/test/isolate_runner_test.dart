import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'runner_test.dart' show FakeDownloader, FakeManifest, FakeServer;

/// A manifest client that only hands its pages over unparsed.
class BodyManifest implements ManifestBodyClient {
  final List<Map<String, dynamic>> entries;
  String revision = 'r1';
  int bodies = 0;
  BodyManifest(this.entries);

  @override
  Future<ManifestPage?> fetchPage(
          {int? cursor, int limit = 2000, String? ifNoneMatch}) =>
      throw StateError('a worker must ask for the bytes');

  @override
  Future<Uint8List?> fetchPageBody(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    bodies++;
    if (ifNoneMatch == revision) return null;
    return utf8.encode(jsonEncode({
      'revision': revision,
      'scanning': false,
      'next': null,
      'entries': entries,
    }));
  }
}

class FakeLists implements LibraryListsClient {
  @override
  Future<List<AlbumRow>> albums() async =>
      const [AlbumRow(name: 'Alpha', albumArtist: 'Ann', year: 2020, art: 'a.jpg')];
  @override
  Future<List<String>> artists() async => ['Ann', 'Bo'];
  @override
  Future<Map<String, int>> genres() async => {'Rock': 3};
  @override
  Future<List<PlaylistRow>> playlists() async => const [
        PlaylistRow(id: 'Mix', name: 'Mix', paths: ['/music/A/1.mp3'])
      ];
  @override
  Future<Map<String, int>> rated() async => {'/music/A/1.mp3': 8};
}

class FakeArt implements ArtClient {
  final List<String> asked = [];
  @override
  Future<void> fetchArt(String artFile, String destination) async {
    asked.add(artFile);
    await File(destination).writeAsString('art:$artFile');
  }
}

/// A page that cannot cross to another isolate: it holds a port.
class PortPage extends ManifestPage {
  final ReceivePort port;
  PortPage(this.port)
      : super(revision: 'r1', scanning: false, next: null, entries: const []);
}

class PortManifest implements ManifestClient {
  final ReceivePort port = ReceivePort();
  @override
  Future<ManifestPage?> fetchPage(
          {int? cursor, int limit = 2000, String? ifNoneMatch}) async =>
      PortPage(port);
}

// For [IsolateIndexWork]: work is a top-level function.
int _remoteCount(LibraryIndex index, String server) => index.remoteCount(server);

// A report, as the app asks for one: counts over the local-copy rows.
({int kept, int failed, int? lastStarted}) _counts(
        LibraryIndex index, String server) =>
    (
      kept: index.localCount(server, state: LocalState.ok),
      failed: index.localCount(server, state: LocalState.failed),
      lastStarted: index.lastRun(server)?.started,
    );

Never _broken(LibraryIndex index, String server) => throw StateError('no');

// A report that only says where it was made.
String? _whereAmI(LibraryIndex index, String server) =>
    Isolate.current.debugName;

/// [batches] batches of small writes ([LibraryIndex.inBatches]) through a
/// connection of its own on a worker isolate; how long the whole took, in
/// milliseconds. Small rows on purpose: a batch of wide ones fills the
/// write-ahead log, and the checkpoint that follows it is a pause of its
/// own.
Future<int> _bulkWriteOnWorker(String path, int batches) =>
    Isolate.run(() => _bulkWrite(path, batches));

int _bulkWrite(String path, int batches) {
  final index = LibraryIndex.open(path);
  try {
    final took = Stopwatch()..start();
    index.inBatches(
        Iterable<int>.generate(batches * LibraryIndex.kBatch),
        (i) => index.setMeta('bulk', 'k${i % 2000}', '$i'));
    return took.elapsedMilliseconds;
  } finally {
    index.close();
  }
}

/// Renames playlist `Mix` of server `s` to `Mix2` and back, over and over,
/// through a connection of its own on a worker isolate — until [stopFile]
/// exists. Leaves it named `Mix`; returns the number of renames.
Future<int> _renameOnWorker(String path, String stopFile) =>
    Isolate.run(() => _renameOverAndOver(path, stopFile));

int _renameOverAndOver(String path, String stopFile) {
  final index = LibraryIndex.open(path);
  var n = 0;
  try {
    while (!File(stopFile).existsSync()) {
      index.renamePlaylist(
          's', n.isEven ? 'Mix' : 'Mix2', n.isEven ? 'Mix2' : 'Mix');
      n++;
      sleep(const Duration(microseconds: 300));
    }
    if (n.isOdd) index.renamePlaylist('s', 'Mix2', 'Mix');
    return n;
  } finally {
    index.close();
  }
}

void main() {
  late Directory tmp;
  late String dbPath;
  late LibraryIndex ix; // the caller's own connection, as the UI holds one
  late FakeServer srv;
  late FakeManifest manifest;
  late FakeDownloader dl;
  late MirrorConfig cfg;

  String local(String path) => cfg.localPathFor(path);

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('mirror_isolate_');
    dbPath = p.join(tmp.path, 'index.db');
    ix = LibraryIndex.open(dbPath);
    srv = FakeServer()
      ..put('/music/A/1.mp3', 'one', album: 'Alpha')
      ..put('/music/A/2.mp3', 'two', album: 'Alpha')
      ..put('/music/B/3.mp3', 'three', album: 'Beta');
    manifest = FakeManifest(srv);
    dl = FakeDownloader(srv);
    cfg = MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2);
    ix.addSubscription(
        const Subscription(server: 's', kind: 'library', key: 'music'));
  });
  tearDown(() {
    ix.close();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('a run on a worker does what a run on the caller does — on another isolate', () async {
    final progress = <MirrorProgress>[];
    String? where;
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: manifest,
        downloader: dl,
        trigger: 'test',
        onProgress: progress.add,
        // Made where the run's index is: that is not here.
        report: _whereAmI,
        onReport: (w) => where = w);
    expect(where, 'library-mirror:s');
    expect(where, isNot(Isolate.current.debugName));

    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(run.failed, 0);
    expect(run.bytes, 3 + 3 + 5);
    expect(run.trigger, 'test');
    expect(manifest.calls, 2, reason: 'two pages of two, asked for here');
    expect(dl.calls, unorderedEquals(srv.files.keys));
    expect(File(local('/music/A/1.mp3')).readAsStringSync(), 'one');
    expect(File(local('/music/B/3.mp3')).readAsStringSync(), 'three');
    // What the worker wrote through its connection is there for this one.
    expect(ix.remoteCount('s'), 3);
    expect(ix.meta('s', 'revision'), 'r1');
    final row = ix.localFile('s', '/music/A/1.mp3')!;
    expect(row.state, LocalState.ok);
    expect(row.origin, LocalOrigin.mirror);
    expect(ix.wantedPaths('s'), srv.files.keys.toSet());
    final last = ix.lastRun('s')!;
    expect(last.downloaded, 3);
    expect(last.started, run.started);
    // Progress comes back to the caller, in order, ending with the summary.
    expect(progress.first.phase, 'manifest');
    expect(progress.where((e) => e.phase == 'transfer').map((e) => e.done),
        [0, 1, 2, 3],
        reason: 'the transfers are announced before the first one lands');
    expect(progress.last.phase, 'done');
    expect(progress.last.done, 3);

    // A second run finds nothing to do: a conditional request, no transfer.
    final again = await runMirrorInIsolate(
        indexPath: dbPath, config: cfg, manifest: manifest, downloader: dl);
    expect(again.error, isNull);
    expect(again.unchanged, 3);
    expect(again.downloaded, 0);
    expect(dl.calls, hasLength(3));
  });

  test('pages handed over as bytes are parsed on the worker', () async {
    final body = BodyManifest([
      {
        'filepath': 'music/Ä/Sigur Rós – Hoppípolla.mp3',
        'id': 1,
        'file-size': 3,
        'modified': 1700000000000,
        'metadata': {'title': 'Hoppípolla', 'artist': 'Sigur Rós', 'album': 'Takk…'},
      },
      {'filepath': '../outside.mp3', 'id': 2},
    ]);
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: MirrorConfig.under(tmp.path, 's', transfers: false),
        manifest: body,
        downloader: dl);
    expect(run.error, isNull);
    expect(body.bodies, 1);
    expect(ix.remoteCount('s'), 1, reason: 'the unsafe path is not indexed');
    final t = ix.remoteTrack('s', '/music/Ä/Sigur Rós – Hoppípolla.mp3')!;
    expect(t.title, 'Hoppípolla');
    expect(t.artist, 'Sigur Rós');
    expect(t.album, 'Takk…');
    expect(run.pending, 1, reason: 'the transfer was held back, and says so');

    // Nothing changed: the 304 crosses as "no page".
    final again = await runMirrorInIsolate(
        indexPath: dbPath,
        config: MirrorConfig.under(tmp.path, 's', transfers: false),
        manifest: body,
        downloader: dl);
    expect(again.error, isNull);
    expect(body.bodies, 2);
    expect(ix.remoteCount('s'), 1);
  });

  test('what a client throws reaches the run with its text', () async {
    dl.failFor.add('/music/A/2.mp3');
    final run = await runMirrorInIsolate(
        indexPath: dbPath, config: cfg, manifest: manifest, downloader: dl);
    expect(run.error, isNull);
    expect(run.downloaded, 2);
    expect(run.failed, 1);
    final failed = ix.localFailed('s').single;
    expect(failed.path, '/music/A/2.mp3');
    expect(failed.error, '${const SocketException('boom')}',
        reason: 'the reason reads as it does for a run on the caller');

    // The server cannot be reached at all: that is the run's error.
    srv.revision = 'r2';
    final down = await runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: _Down(),
        downloader: dl);
    expect(down.error, '${const SocketException('unreachable')}');
    expect(ix.lastRun('s')!.error, down.error);
  });

  test('the lists and the covers are fetched here and stored there', () async {
    final art = FakeArt();
    final artRoot = p.join(tmp.path, 'art');
    final withArt = BodyManifest([
      {
        'filepath': 'music/A/1.mp3',
        'id': 1,
        'file-size': 3,
        'modified': 1700000000000,
        'metadata': {'title': 'One', 'album': 'Alpha', 'album-art': 'cover1.jpg'},
      },
    ]);
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: MirrorConfig.under(tmp.path, 's', artRoot: artRoot),
        manifest: withArt,
        downloader: dl,
        lists: FakeLists(),
        art: art);
    expect(run.error, isNull);
    expect(run.downloaded, 1);
    expect(ix.albums('s').single.albumArtist, 'Ann');
    expect(ix.artists('s'), ['Ann', 'Bo']);
    expect(ix.genres('s').single.trackCount, 3);
    expect(ix.playlistItems('s', 'Mix').single.path, '/music/A/1.mp3');
    expect(ix.rated('s').single.rating, 8);
    expect(art.asked, ['cover1.jpg']);
    expect(File(p.join(artRoot, 'cover1.jpg')).readAsStringSync(), 'art:cover1.jpg');
  });

  test('the free-space probe and the name check are asked here', () async {
    final asked = <String>[];
    final noRoom = await runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: manifest,
        downloader: dl,
        freeSpace: (dir) async {
          asked.add(dir);
          return 1024;
        });
    expect(asked, [cfg.mediaRoot]);
    expect(noRoom.error, contains('not enough free space'));
    expect(dl.calls, isEmpty);

    final names = <String>[];
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: manifest,
        downloader: dl,
        freeSpace: (_) async => null,
        nameProblem: (root, name) async {
          names.add(name);
          return name.endsWith('2.mp3') ? 'this card cannot hold that name' : null;
        });
    expect(run.error, isNull);
    expect(run.downloaded, 2);
    expect(run.failed, 1);
    expect(names.toSet(), {'music/A/1.mp3', 'music/A/2.mp3', 'music/B/3.mp3'});
    expect(ix.localFailed('s').single.error, contains('this card cannot hold that name'));
    expect(dl.calls, isNot(contains('/music/A/2.mp3')),
        reason: 'a name that cannot land is not fetched');
  });

  test('a report is made where the index is: along the transfers and once the run has ended', () async {
    dl.failFor.add('/music/B/3.mp3');
    final seen = <String>[];
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: MirrorConfig.under(tmp.path, 's', concurrency: 1),
        manifest: manifest,
        downloader: dl,
        report: _counts,
        reportEvery: Duration.zero,
        onProgress: (e) => seen.add('${e.phase} ${e.done}'),
        onReport: (r) => seen.add('report ${r.kept}+${r.failed}'
            '${r.lastStarted == null ? '' : ' ended'}'));
    expect(run.downloaded, 2);
    expect(run.failed, 1);
    // One file at a time, a report ahead of each event — and the last one,
    // which knows of the run itself, before the caller has the run.
    expect(seen, [
      'manifest 0',
      'report 0+0', 'transfer 0',
      'report 1+0', 'transfer 1',
      'report 2+0', 'transfer 2',
      'report 2+1', 'transfer 3',
      'done 2',
      'report 2+1 ended',
    ]);

    // Throttled by default: a run this short reports once, at its end.
    seen.clear();
    await runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: manifest,
        downloader: dl,
        report: _counts,
        onReport: (r) => seen.add('report ${r.kept}+${r.failed}'));
    expect(seen, ['report 2+1']);

    // A report that cannot be made is one the caller goes without.
    seen.clear();
    final still = await runMirrorInIsolate<Object?>(
        indexPath: dbPath,
        config: cfg,
        manifest: manifest,
        downloader: dl,
        report: _broken,
        onReport: (r) => seen.add('$r'));
    expect(still.error, isNull);
    expect(seen, isEmpty);
  });

  test('a stop asked for here ends the run there: in flight finishes, nothing new starts', () async {
    var stop = false;
    // The first transfer to be asked for is when the user stops the run.
    dl.before = (_) => stop = true;
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: manifest,
        downloader: dl,
        isCancelled: () => stop);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(dl.calls.length, lessThan(3),
        reason: 'the run went on handing out transfers after the stop');
    expect(ix.localFailed('s'), isEmpty);

    // The next run picks up what was left.
    stop = false;
    dl.before = null;
    final next = await runMirrorInIsolate(
        indexPath: dbPath, config: cfg, manifest: manifest, downloader: dl);
    expect(next.error, isNull);
    expect(ix.localCount('s', state: LocalState.ok), 3);
  });

  test('a transfer the worker asks for after the stop is not started', () async {
    // One file at a time. The stop is set between two transfers — when the
    // first one's progress arrives — with no answer on its way to carry it:
    // the worker has already gone on to ask for the second.
    var stop = false;
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: MirrorConfig.under(tmp.path, 's', concurrency: 1),
        manifest: manifest,
        downloader: dl,
        onProgress: (e) {
          if (e.phase == 'transfer' && e.done > 0) stop = true;
        },
        isCancelled: () => stop);
    expect(dl.calls, hasLength(1),
        reason: 'a transfer was started after the stop');
    expect(run.error, isNull);
    expect(run.downloaded, 1);
    expect(run.failed, 0, reason: 'a refused transfer is not a failed file');
    expect(ix.localFailed('s'), isEmpty);
  });

  test('a stop while the server is still answering writes nothing of the answer', () async {
    var stop = false;
    final gate = Completer<void>();
    final gated = _Gated(manifest, gate);
    final running = runMirrorInIsolate(
        indexPath: dbPath,
        config: cfg,
        manifest: gated,
        downloader: dl,
        isCancelled: () => stop);
    await gated.asked.future;
    stop = true;
    // The caller's own connection stays usable while the worker waits.
    ix.setMeta('s', 'note', 'written meanwhile');
    gate.complete();
    final run = await running;
    expect(run.error, isNull);
    expect(ix.remoteCount('s'), 0);
    expect(ix.meta('s', 'revision'), isNull);
    expect(ix.meta('s', 'note'), 'written meanwhile');
    expect(dl.calls, isEmpty);
  });

  test('a stop reaches a run that is asking nothing of the caller', () async {
    // A copy nobody wants any more: every file of it goes to the trash, one
    // by one, on the worker alone — no request and no answer passes, and no
    // progress is reported, for as long as that takes. Only the caller's
    // timer can tell it to stop.
    const n = 1500;
    final big = FakeServer();
    for (var i = 0; i < n; i++) {
      big.put('/music/T/${i ~/ 50}/$i.mp3', 'x');
    }
    final one = MirrorConfig.under(tmp.path, 's');
    for (final r in ix.subscriptionsFor('s')) {
      ix.removeSubscription(r.id!);
    }
    ix.upsertLocals([
      for (final path in big.files.keys)
        LocalFile(
            server: 's',
            path: path,
            localPath: one.localPathFor(path),
            size: 1,
            state: LocalState.ok,
            origin: LocalOrigin.mirror)
    ]);
    for (final path in big.files.keys) {
      File(one.localPathFor(path))
        ..createSync(recursive: true)
        ..writeAsStringSync('x');
    }

    var stop = false;
    final running = runMirrorInIsolate(
        indexPath: dbPath,
        config: one,
        manifest: FakeManifest(big),
        downloader: dl,
        isCancelled: () => stop);
    // The first file has reached the trash: the worker is in the middle.
    final trash = Directory(one.trashRoot);
    while (!trash.existsSync() ||
        trash.listSync(recursive: true).whereType<File>().isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    stop = true;
    final run = await running;
    expect(run.error, isNull);
    expect(run.trashed, greaterThan(0));
    expect(run.trashed, lessThan(n),
        reason: 'the stop never reached the worker: it trashed every file');
    expect(ix.localCount('s', state: LocalState.ok), n - run.trashed);
  });

  test('a callback of the caller\'s that throws ends the run and is the call\'s error', () async {
    await expectLater(
        runMirrorInIsolate(
            indexPath: dbPath,
            config: cfg,
            manifest: manifest,
            downloader: dl,
            isCancelled: () => throw StateError('the check is broken')),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', 'the check is broken')));
    expect(dl.calls, isEmpty, reason: 'a run nobody can stop fetched files');

    await expectLater(
        runMirrorInIsolate(
            indexPath: dbPath,
            config: cfg,
            manifest: manifest,
            downloader: dl,
            onProgress: (e) {
              if (e.phase == 'transfer' && e.done > 0) {
                throw StateError('no room to draw');
              }
            }),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', 'no room to draw')));
    expect(dl.calls.length, lessThan(3));

    // Neither left anything behind that stands in a later run's way.
    final next = await runMirrorInIsolate(
        indexPath: dbPath, config: cfg, manifest: manifest, downloader: dl);
    expect(next.error, isNull);
    expect(ix.localCount('s', state: LocalState.ok), 3);
  });

  test('the caller\'s connection stays writable while a run is under way', () async {
    // A rule is added and a download recorded through the caller's
    // connection while the worker is mid-run, between two of its transfers.
    var wrote = 0;
    dl.before = (path) {
      ix.addSubscription(Subscription(
          server: 's', kind: RuleKind.album, key: 'Album ${wrote++}'));
      ix.upsertLocal(LocalFile(
          server: 's',
          path: '/music/own/$wrote.mp3',
          localPath: p.join(tmp.path, 'own-$wrote.mp3'),
          state: LocalState.ok,
          origin: LocalOrigin.external));
    };
    final run = await runMirrorInIsolate(
        indexPath: dbPath, config: cfg, manifest: manifest, downloader: dl);
    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(wrote, 3);
    expect(ix.subscriptionsFor('s'), hasLength(4));
    expect(ix.localCount('s', origin: LocalOrigin.external), 3);
  });

  test('a bulk write on one connection lets another write between two of its batches', () async {
    // The write lock is not handed to whoever waited longest: a writer that
    // commits and begins again has it back at once, and another connection
    // waits for the whole write — the UI, for seconds, behind a sync of a
    // large library. So a bulk write pauses between its batches, and the
    // one waiting looks often enough to get in there.
    const batches = 120;
    final bulk = _bulkWriteOnWorker(dbPath, batches);
    var done = false;
    unawaited(bulk.whenComplete(() => done = true));
    final waits = <int>[];
    final clock = Stopwatch();
    while (!done) {
      clock
        ..reset()
        ..start();
      ix.setMeta('s', 'tick', '${waits.length}');
      waits.add(clock.elapsedMicroseconds);
      await Future<void>.delayed(const Duration(milliseconds: 3));
    }
    final took = await bulk;
    final longest = waits.reduce((a, b) => a > b ? a : b) / 1000;
    expect(ix.meta('bulk', 'k0'), isNotNull);
    expect(waits.length, greaterThan(batches ~/ 4),
        reason: 'only ${waits.length} small writes got through during '
            '$batches batches ($took ms)');
    expect(longest, lessThan(took / 10),
        reason: 'a small write waited $longest ms of a $took ms bulk write: '
            'for much of it, not for one batch');
  });

  test('a playlist renamed while a run expands its rules keeps its files', () async {
    // One file, kept by a playlist rule that is expanded last, behind thirty
    // other rules. A rename moves the playlist and its rule together; a run
    // that read the rule before it and the playlist after it would take the
    // playlist for empty and send the file to the trash.
    final lib = FakeServer();
    for (var i = 0; i < 600; i++) {
      lib.put('/music/A${i % 20}/$i.mp3', 'x', album: 'Album ${i % 20}');
    }
    lib.put('/music/keep.mp3', 'keep');
    final one = MirrorConfig.under(tmp.path, 's');
    for (final r in ix.subscriptionsFor('s')) {
      ix.removeSubscription(r.id!);
    }
    for (var i = 0; i < 30; i++) {
      ix.addSubscription(
          Subscription(server: 's', kind: RuleKind.album, key: 'Nobody $i'));
    }
    ix.savePlaylist('s', 'Mix', ['/music/keep.mp3']);
    ix.addSubscription(const Subscription(
        server: 's', kind: RuleKind.playlist, key: 'Mix'));
    MirrorRunner runner() => MirrorRunner(
        index: ix, manifest: FakeManifest(lib), downloader: FakeDownloader(lib));
    final first = await runner().run(one);
    expect(first.error, isNull);
    expect(first.downloaded, 1);
    final kept = File(one.localPathFor('/music/keep.mp3'));
    expect(kept.existsSync(), isTrue);

    final stopFile = p.join(tmp.path, 'stop-renaming');
    final renaming = _renameOnWorker(dbPath, stopFile);
    try {
      for (var i = 0; i < 20; i++) {
        final run = await runner().run(one);
        expect(run.error, isNull);
        expect(run.trashed, 0, reason: 'run $i took the playlist for empty');
        expect(kept.existsSync(), isTrue);
      }
    } finally {
      File(stopFile).createSync();
    }
    expect(await renaming, greaterThan(20),
        reason: 'the playlist was hardly renamed while the runs went on');
  });

  test('a busy server is told to the run as that, not as a failed file', () async {
    for (final r in ix.subscriptionsFor('s')) {
      ix.removeSubscription(r.id!);
    }
    ix.addSubscription(const Subscription(
        server: 's', kind: RuleKind.library, key: 'music', quality: 'mp3-128'));
    dl.before = (_) => throw const ServerBusy('queue full');
    final run = await runMirrorInIsolate(
        indexPath: dbPath,
        config: MirrorConfig.under(tmp.path, 's', concurrency: 1),
        manifest: manifest,
        downloader: dl);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(run.deferred, 3);
    expect(dl.calls, hasLength(1), reason: 'the others were not asked for');
    expect(ix.localFailed('s'), isEmpty);
  });

  test('an answer that cannot cross is the run\'s error, not a wait without end', () async {
    final bad = PortManifest();
    addTearDown(bad.port.close);
    final run = await runMirrorInIsolate(
        indexPath: dbPath, config: cfg, manifest: bad, downloader: dl);
    expect(run.error, contains('cannot be handed to the sync worker'));
    expect(ix.lastRun('s')!.error, run.error);
  });

  test('an index that will not open fails the call', () async {
    await expectLater(
        runMirrorInIsolate(
            indexPath: p.join(tmp.path, 'no', 'such', 'folder', 'index.db'),
            config: cfg,
            manifest: manifest,
            downloader: dl),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', contains('sync worker failed'))));
    expect(manifest.calls, 0);
  });

  test('IsolateIndexWork: one piece of work on a connection of its own', () async {
    ix.upsertTracks('s', [const RemoteTrack(id: 1, path: '/music/x.mp3')], 'r1');
    expect(await IsolateIndexWork(dbPath).call(_remoteCount, 's'), 1);
    expect(await IsolateIndexWork(dbPath).call(_remoteCount, 'other'), 0);
    await expectLater(
        IsolateIndexWork(p.join(tmp.path, 'no', 'index.db'))
            .call(_remoteCount, 's'),
        throwsA(anything));
  });
}

class _Down implements ManifestClient {
  @override
  Future<ManifestPage?> fetchPage(
          {int? cursor, int limit = 2000, String? ifNoneMatch}) async =>
      throw const SocketException('unreachable');
}

/// Holds every page back until [gate] opens.
class _Gated implements ManifestClient {
  final ManifestClient inner;
  final Completer<void> gate;
  final Completer<void> asked = Completer<void>();
  _Gated(this.inner, this.gate);

  @override
  Future<ManifestPage?> fetchPage(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    if (!asked.isCompleted) asked.complete();
    await gate.future;
    return inner.fetchPage(
        cursor: cursor, limit: limit, ifNoneMatch: ifNoneMatch);
  }
}
