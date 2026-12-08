import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'audio_fixtures.dart';

/// A server library: data path → (bytes, mtime ms). The revision is whatever
/// the test says it is, like the real one it only has to change when the
/// library does.
class FakeServer {
  final Map<String, (List<int>, int)> files = {};
  final Map<String, ({String? album, String? artist})> tags = {};

  /// The length the manifest gives a track, in seconds; none by default,
  /// as for a file the scanner read no length from.
  final Map<String, double> durations = {};
  String revision = 'r1';
  bool scanning = false;
  int nextId = 1;
  final Map<String, int> ids = {};

  void put(String path, String body,
      {int mtime = 1700000000000, String? album, String? artist, double? duration}) {
    files[path] = (utf8.encode(body), mtime);
    ids.putIfAbsent(path, () => nextId++);
    if (album != null || artist != null) tags[path] = (album: album, artist: artist);
    if (duration != null) durations[path] = duration;
  }

  RemoteTrack entry(String path) {
    final (bytes, mtime) = files[path]!;
    final t = tags[path];
    return RemoteTrack(
        id: ids[path]!, path: path, size: bytes.length, modified: mtime,
        hash: md5.convert(bytes).toString(), hashV: 2, title: p.basename(path),
        album: t?.album, artist: t?.artist, duration: durations[path]);
  }
}

class FakeManifest implements ManifestClient {
  final FakeServer server;
  int calls = 0;
  FakeManifest(this.server);

  @override
  Future<ManifestPage?> fetchPage({int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    calls++;
    if (cursor == null && ifNoneMatch == server.revision) return null;
    final all = (server.files.keys.map(server.entry).toList()..sort((a, b) => a.id.compareTo(b.id)));
    final rows = all.where((t) => t.id > (cursor ?? 0)).take(limit).toList();
    final more = all.any((t) => rows.isNotEmpty && t.id > rows.last.id);
    return ManifestPage(revision: server.revision, scanning: server.scanning,
        next: more ? rows.last.id : null, entries: rows);
  }
}

/// Whether [f] is the fake's transcode of a file whose bytes are [body],
/// at [tier]: a real stream of the tier's codec that carries both.
bool isTranscode(File f, String tier, String body) =>
    carries(f.readAsBytesSync(), '$tier:$body');

class FakeDownloader implements Downloader {
  final FakeServer server;
  final List<String> calls = [];
  final Map<String, Tier> tiers = {};
  final Set<String> failFor = {};
  final Set<String> corruptFor = {};
  final Set<String> emptyFor = {};
  /// Paths whose transcode stops short: the encoder died halfway, and the
  /// response ended as if nothing had happened.
  final Set<String> truncatedFor = {};
  /// Runs first in every call; may throw.
  void Function(String path)? before;
  /// Paths whose transfer dies halfway: half the bytes land, then an error.
  final Set<String> partialFor = {};
  /// Paths a call found a partial for, with its length — a resume.
  final Map<String, int> resumedFrom = {};
  FakeDownloader(this.server);

  @override
  Future<void> download(String path, String destination,
      {bool requiresWiFi = false, Tier? tier, int? modified}) async {
    calls.add(path);
    before?.call(path);
    if (tier != null) tiers[path] = tier;
    if (failFor.contains(path)) throw const SocketException('boom');
    final (bytes, _) = server.files[path]!;
    // A transcode is other bytes of another length: a real stream of the
    // tier's codec, as long as the manifest says the track is (3 s when it
    // does not say), carrying the tier's name and the source's bytes.
    final List<int> out;
    if (tier == null) {
      out = bytes;
    } else if (emptyFor.contains(path)) {
      out = <int>[];
    } else {
      final ms = ((server.durations[path] ?? 3) * 1000).round();
      final mark = '${tier.id}:${utf8.decode(bytes)}';
      final whole = transcodeOf(tier.codec, ms: ms, mark: mark);
      out = !truncatedFor.contains(path)
          ? whole
          : tier.codec == 'opus'
              // Cut at a page's edge: every page whole, the end mark gone.
              ? oggOpus(ms: ms, payload: utf8.encode(mark), eos: false)
              : whole.sublist(0, whole.length ~/ 2);
    }
    final body = corruptFor.contains(path) ? [...out, 0] : out;
    final dest = File(destination);
    final have = await dest.exists() ? await dest.length() : 0;
    if (have > 0) resumedFrom[path] = have;
    if (partialFor.contains(path)) {
      await dest.writeAsBytes(body.sublist(0, body.length ~/ 2));
      throw const SocketException('cut off');
    }
    // Like the HTTP downloader: an original picks up where its partial stopped.
    final resume = have > 0 && tier == null;
    await dest.writeAsBytes(resume ? body.sublist(have) : body,
        mode: resume ? FileMode.append : FileMode.write);
  }
}

void main() {
  late Directory tmp;
  late LibraryIndex ix;
  late FakeServer srv;
  late FakeManifest manifest;
  late FakeDownloader dl;
  late MirrorConfig cfg;
  DateTime clock = DateTime(2026, 9, 12, 12);

  MirrorRunner runner(
          {Future<int?> Function(String)? freeSpace,
          Future<String?> Function(String, String)? nameProblem,
          LibraryListsClient? lists}) =>
      MirrorRunner(
          index: ix,
          manifest: manifest,
          downloader: dl,
          freeSpace: freeSpace,
          nameProblem: nameProblem,
          lists: lists,
          now: () => clock);

  String local(String path) => cfg.localPathFor(path);
  String read(String path) => File(local(path)).readAsStringSync();

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('mirror_runner_');
    ix = LibraryIndex.inMemory();
    srv = FakeServer()
      ..put('/music/A/1.mp3', 'one')
      ..put('/music/A/2.mp3', 'two')
      ..put('/music/B/3.mp3', 'three');
    manifest = FakeManifest(srv);
    dl = FakeDownloader(srv);
    cfg = MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2);
    ix.addSubscription(const Subscription(server: 's', kind: 'library', key: 'music'));
  });
  tearDown(() {
    ix.close();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('a first run mirrors the library: verified, stamped, indexed, recorded', () async {
    final run = await runner().run(cfg, trigger: 'test');
    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(run.failed, 0);
    expect(run.bytes, 3 + 3 + 5);
    expect(read('/music/A/1.mp3'), 'one');
    expect(read('/music/B/3.mp3'), 'three');
    final row = ix.localFile('s', '/music/A/1.mp3')!;
    expect(row.origin, LocalOrigin.mirror);
    expect(row.state, LocalState.ok);
    expect(row.hash, md5.convert(utf8.encode('one')).toString());
    expect(row.size, 3);
    expect(p.equals(row.localPath, local('/music/A/1.mp3')), isTrue);
    final stamped = File(local('/music/A/1.mp3')).lastModifiedSync().millisecondsSinceEpoch;
    expect((stamped - 1700000000000).abs(), lessThan(2000), reason: 'server mtime stamped');
    expect(ix.meta('s', 'revision'), 'r1');
    expect(ix.remoteCount('s'), 3);
    expect(manifest.calls, 2, reason: 'two pages of two');
    expect(ix.lastRun('s')!.trigger, 'test');
    expect(ix.requiredBy('s', '/music/A/1.mp3'), 1);
    expect(Directory(cfg.tmpRoot).existsSync(), isFalse, reason: 'temp tree purged');
  });

  test('an unchanged server is one 304 and no transfers; a new rule still acts on it', () async {
    await runner().run(cfg);
    dl.calls.clear();
    final again = await runner().run(cfg);
    expect(again.downloaded, 0);
    expect(again.unchanged, 3);
    expect(dl.calls, isEmpty);

    // A folder rule for a path the library rule already covers changes nothing;
    // drop the library rule and add a folder rule for /music/A only.
    for (final s in ix.subscriptionsFor('s')) {
      ix.removeSubscription(s.id!);
    }
    ix.addSubscription(const Subscription(server: 's', kind: 'folder', key: '/music/A'));
    final narrowed = await runner().run(cfg);
    expect(narrowed.trashed, 1, reason: '/music/B/3.mp3 is no longer wanted');
    expect(File(local('/music/B/3.mp3')).existsSync(), isFalse);
    expect(Directory(p.dirname(local('/music/B/3.mp3'))).existsSync(), isFalse,
        reason: 'the emptied folder went with the file');
    expect(Directory(cfg.mediaRoot).existsSync(), isTrue, reason: 'the root stays');
    expect(ix.localFile('s', '/music/B/3.mp3'), isNull);
    expect(ix.localCount('s'), 2);
  });

  test('a server-side deletion lands in a dated trash bucket; a scan in progress defers it', () async {
    await runner().run(cfg);
    srv.files.remove('/music/A/2.mp3');
    srv.revision = 'r2';
    srv.scanning = true;
    final deferred = await runner().run(cfg);
    expect(deferred.trashed, 0);
    expect(File(local('/music/A/2.mp3')).existsSync(), isTrue);

    srv.scanning = false;
    srv.revision = 'r3';
    final run = await runner().run(cfg);
    expect(run.trashed, 1);
    expect(File(local('/music/A/2.mp3')).existsSync(), isFalse);
    final trashed = File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'A', '2.mp3'));
    expect(trashed.existsSync(), isTrue);
    expect(trashed.readAsStringSync(), 'two');
    expect(ix.localFile('s', '/music/A/2.mp3'), isNull);
    expect(ix.remoteCount('s'), 2);
  });

  test('a changed file is replaced; the old copy goes to the trash first', () async {
    await runner().run(cfg);
    srv.put('/music/A/1.mp3', 'one-v2', mtime: 1700000009000);
    srv.revision = 'r2';
    final run = await runner().run(cfg);
    expect(run.replaced, 1);
    expect(run.downloaded, 0);
    expect(read('/music/A/1.mp3'), 'one-v2');
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'A', '1.mp3')).readAsStringSync(), 'one');
    expect(ix.localFile('s', '/music/A/1.mp3')!.size, 6);
  });

  test('a rename on the server is a local move, not a transfer', () async {
    await runner().run(cfg);
    final moved = srv.files.remove('/music/A/2.mp3')!;
    srv.files['/music/C/2.mp3'] = moved;
    srv.ids['/music/C/2.mp3'] = srv.nextId++;
    srv.revision = 'r2';
    dl.calls.clear();
    final run = await runner().run(cfg);
    expect(run.renamed, 1);
    expect(dl.calls, isEmpty);
    expect(read('/music/C/2.mp3'), 'two');
    expect(File(local('/music/A/2.mp3')).existsSync(), isFalse);
    expect(ix.localFile('s', '/music/A/2.mp3'), isNull);
    expect(ix.localFile('s', '/music/C/2.mp3')!.origin, LocalOrigin.mirror);
  });

  test('a manual download is never trashed, and a matching one is not re-fetched', () async {
    final manualPath = local('/music/A/1.mp3');
    File(manualPath).createSync(recursive: true);
    File(manualPath).writeAsStringSync('one');
    ix.upsertLocal(LocalFile(server: 's', path: '/music/A/1.mp3', localPath: manualPath,
        state: LocalState.ok, origin: LocalOrigin.manual, size: 3, mtime: 1700000000000));
    // A download of a file the server does not list (any more).
    File(local('/music/A/user.mp3')).writeAsStringSync('mine');
    ix.upsertLocal(LocalFile(server: 's', path: '/music/A/user.mp3',
        localPath: local('/music/A/user.mp3'), state: LocalState.ok, origin: LocalOrigin.manual));
    final run = await runner().run(cfg);
    expect(run.downloaded, 2, reason: 'only the two the user did not already have');
    expect(dl.calls, isNot(contains('/music/A/1.mp3')));
    expect(run.trashed, 0);
    expect(ix.localFile('s', '/music/A/user.mp3')!.origin, LocalOrigin.manual);
    expect(read('/music/A/user.mp3'), 'mine');
  });

  test('pre-existing copies are adopted after verification, or replaced when the bytes differ', () async {
    // Two imported rows (no hash, landing-time mtime): one genuine, one a
    // same-size file with other bytes.
    final good = local('/music/A/1.mp3');
    File(good).createSync(recursive: true);
    File(good).writeAsStringSync('one');
    final bad = local('/music/A/2.mp3');
    File(bad).writeAsStringSync('tw0');
    for (final (path, lp) in [('/music/A/1.mp3', good), ('/music/A/2.mp3', bad)]) {
      ix.upsertLocal(LocalFile(server: 's', path: path, localPath: lp, state: LocalState.ok,
          origin: LocalOrigin.manual, size: 3, mtime: 1234567890000));
    }
    final run = await runner().run(cfg);
    expect(run.downloaded, 1, reason: '/music/B/3.mp3 only');
    expect(run.replaced, 1, reason: 'the corrupted one');
    expect(run.unchanged, 1, reason: 'the adopted one');
    expect(dl.calls, isNot(contains('/music/A/1.mp3')));
    final adopted = ix.localFile('s', '/music/A/1.mp3')!;
    expect(adopted.origin, LocalOrigin.manual, reason: 'ownership is kept');
    expect(adopted.hash, md5.convert(utf8.encode('one')).toString());
    expect(adopted.mtime, 1700000000000);
    expect((File(good).lastModifiedSync().millisecondsSinceEpoch - 1700000000000).abs(), lessThan(2000));
    expect(read('/music/A/2.mp3'), 'two');
    expect(ix.localFile('s', '/music/A/2.mp3')!.origin, LocalOrigin.manual,
        reason: 'a replace keeps the row\'s origin too');

    // The next run compares like any other row: nothing to do.
    dl.calls.clear();
    final again = await runner().run(cfg);
    expect(dl.calls, isEmpty);
    expect(again.unchanged, 3);
  });

  test('per-file failures are counted and recorded, never fatal; temp files are cleaned up', () async {
    dl.failFor.add('/music/A/1.mp3');
    dl.corruptFor.add('/music/A/2.mp3');
    final run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.failed, 2);
    expect(run.downloaded, 1);
    final f1 = ix.localFile('s', '/music/A/1.mp3')!;
    expect(f1.state, LocalState.failed);
    expect(f1.error, contains('boom'));
    final f2 = ix.localFile('s', '/music/A/2.mp3')!;
    expect(f2.state, LocalState.failed);
    expect(f2.error, contains('size mismatch'));
    expect(File(local('/music/A/2.mp3')).existsSync(), isFalse);
    expect(Directory(cfg.tmpRoot).existsSync(), isFalse);

    // The next run retries them.
    dl.failFor.clear();
    dl.corruptFor.clear();
    final retry = await runner().run(cfg);
    expect(retry.downloaded, 2);
    expect(ix.localFile('s', '/music/A/1.mp3')!.state, LocalState.ok);
  });

  test('an original that broke off mid-transfer keeps its partial and resumes next run', () async {
    srv.put('/music/A/1.mp3', 'one-two-three-four');
    dl.partialFor.add('/music/A/1.mp3');
    var run = await runner().run(cfg);
    expect(run.failed, 1);
    expect(run.downloaded, 2);
    final partials = Directory(cfg.tmpRoot).listSync();
    expect(partials, hasLength(1), reason: 'only the broken transfer keeps a partial');
    expect(File(partials.single.path).lengthSync(), 9);
    expect(ix.localFile('s', '/music/A/1.mp3')!.state, LocalState.failed);

    dl.partialFor.clear();
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(dl.resumedFrom, {'/music/A/1.mp3': 9});
    expect(read('/music/A/1.mp3'), 'one-two-three-four');
    expect(ix.localFile('s', '/music/A/1.mp3')!.state, LocalState.ok);
    expect(Directory(cfg.tmpRoot).existsSync(), isFalse, reason: 'nothing left to resume');

    // A copy that landed but failed its checks starts over: no partial kept.
    srv.put('/music/A/1.mp3', 'uno', mtime: 1700000005000);
    srv.revision = 'r2';
    dl.corruptFor.add('/music/A/1.mp3');
    run = await runner().run(cfg);
    expect(run.failed, 1);
    expect(Directory(cfg.tmpRoot).existsSync(), isFalse);
  });

  test('a checksum mismatch with the right size is caught', () async {
    // Same length, different bytes: only the MD5 can tell.
    srv.put('/music/A/1.mp3', 'one');
    await runner().run(cfg);
    srv.files['/music/A/1.mp3'] = (utf8.encode('uno'), 1700000000000);
    // The manifest still advertises the OLD hash for this path (the server
    // is lying / a mid-write race); the downloaded bytes will not match.
    final lying = _LyingManifest(srv, '/music/A/1.mp3', md5.convert(utf8.encode('one')).toString());
    srv.revision = 'r2';
    final run = await MirrorRunner(index: ix, manifest: lying, downloader: dl, now: () => clock).run(cfg);
    expect(run.failed, 0, reason: 'size and mtime agree with the row, so nothing is planned');
    // Force a re-fetch: the copy is gone from the disk.
    File(local('/music/A/1.mp3')).deleteSync();
    final refetch = await MirrorRunner(index: ix, manifest: lying, downloader: dl, now: () => clock).run(cfg);
    expect(refetch.failed, 1);
    expect(ix.localFile('s', '/music/A/1.mp3')!.error, contains('checksum'));
  });

  test('trash buckets older than the retention are swept; 0 keeps forever', () async {
    final old = Directory(p.join(cfg.trashRoot, '2026-08-01'))..createSync(recursive: true);
    final recent = Directory(p.join(cfg.trashRoot, '2026-09-01'))..createSync(recursive: true);
    final junk = Directory(p.join(cfg.trashRoot, 'not-a-date'))..createSync(recursive: true);
    await runner().run(cfg);
    expect(old.existsSync(), isFalse);
    expect(recent.existsSync(), isTrue);
    expect(junk.existsSync(), isTrue);

    final forever = MirrorConfig.under(tmp.path, 's', retentionDays: 0);
    Directory(p.join(forever.trashRoot, '2020-01-01')).createSync(recursive: true);
    await runner().run(forever);
    expect(Directory(p.join(forever.trashRoot, '2020-01-01')).existsSync(), isTrue);
  });

  test('cancellation stops between files', () async {
    var stop = false;
    final run = await runner().run(cfg, isCancelled: () => stop, onProgress: (pr) {
      if (pr.phase == 'transfer' && pr.done > 0) stop = true;
    });
    expect(run.error, isNull);
    expect(run.downloaded, lessThan(3));
    expect(run.downloaded, greaterThan(0));
  });

  test('the transfers are announced before the first file is asked for', () async {
    // What a screen has to go on while the first file is on its way — a
    // large one, or a transcode waiting on a busy server.
    final seen = <String>[];
    String? atFirstCall;
    dl.before = (_) => atFirstCall ??= seen.join(', ');
    final run = await runner().run(cfg,
        onProgress: (pr) => seen.add('${pr.phase} ${pr.done}/${pr.total}'));
    expect(run.downloaded, 3);
    expect(atFirstCall, 'manifest 0/0, transfer 0/3');
    expect(seen.last, 'done 3/3');

    // A run with nothing to fetch says nothing of transfers.
    seen.clear();
    await runner().run(cfg,
        onProgress: (pr) => seen.add('${pr.phase} ${pr.done}/${pr.total}'));
    expect(seen, ['manifest 0/0', 'done 0/0']);
  });

  test('preflight refuses a run that will not fit', () async {
    final run = await runner(freeSpace: (_) async => 10).run(cfg);
    expect(run.error, contains('free space'));
    expect(run.downloaded, 0);
    expect(dl.calls, isEmpty);
    final ok = await runner(freeSpace: (_) async => 1 << 30).run(cfg);
    expect(ok.downloaded, 3);
  });

  test('album and artist rules pin by tag; an artist also claims the albums credited to it', () async {
    // Start from no rule at all, then pin one album.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv
      ..put('/music/A/1.mp3', 'one', album: 'Alpha', artist: 'Ann')
      ..put('/music/A/2.mp3', 'two', album: 'Alpha', artist: 'Guest')
      ..put('/music/B/3.mp3', 'three', album: 'Beta', artist: 'Ann')
      ..put('/music/C/4.mp3', 'four', album: 'Gamma', artist: 'Cy');
    ix.replaceAlbums('s', const [
      AlbumRow(name: 'Alpha', albumArtist: 'Ann'),
      AlbumRow(name: 'Beta', albumArtist: 'Various'),
      AlbumRow(name: 'Gamma', albumArtist: 'Cy'),
    ]);
    final album = ix.addSubscription(const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha'));
    var run = await runner().run(cfg);
    expect(run.downloaded, 2);
    expect(dl.calls, unorderedEquals(['/music/A/1.mp3', '/music/A/2.mp3']));
    expect(ix.wantedPaths('s'), {'/music/A/1.mp3', '/music/A/2.mp3'});

    // The artist rule adds Beta's track by Ann; Alpha is already pinned.
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.artist, key: 'Ann'));
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(dl.calls, ['/music/B/3.mp3']);

    // Dropping the album rule keeps Alpha's Ann track (artist rule, and the
    // album is credited to Ann) but lets the guest track go.
    ix.removeSubscription(album);
    run = await runner().run(cfg);
    expect(run.trashed, 0, reason: 'Alpha is credited to Ann, so the artist rule still pins both');
    ix.replaceAlbums('s', const [AlbumRow(name: 'Alpha', albumArtist: 'Various')]);
    run = await runner().run(cfg);
    expect(run.trashed, 1);
    expect(ix.wantedPaths('s'), {'/music/A/1.mp3', '/music/B/3.mp3'});
  });

  test('expandRule: kinds, prefixes and an unknown kind', () {
    final remote = [
      const RemoteTrack(id: 1, path: '/music/A/1.mp3', album: 'Alpha', artist: 'Ann'),
      const RemoteTrack(id: 2, path: '/music/A/2.mp3', album: 'Alpha', artist: 'Guest'),
      const RemoteTrack(id: 3, path: '/musicals/x.mp3', album: 'Other', artist: 'Ann'),
      const RemoteTrack(id: 4, path: '/music/B/3.mp3'),
    ];
    List<String> ex(String kind, String key,
            {Set<String> credited = const {}, Set<String> members = const {}}) =>
        expandRule(Subscription(server: 's', kind: kind, key: key), remote,
            creditedAlbums: credited, memberPaths: members);
    expect(ex(RuleKind.library, 'music'), ['/music/A/1.mp3', '/music/A/2.mp3', '/music/B/3.mp3']);
    expect(ex(RuleKind.library, '/music/'), ['/music/A/1.mp3', '/music/A/2.mp3', '/music/B/3.mp3']);
    expect(ex(RuleKind.folder, '/music/A'), ['/music/A/1.mp3', '/music/A/2.mp3']);
    expect(ex(RuleKind.album, 'Alpha'), ['/music/A/1.mp3', '/music/A/2.mp3']);
    expect(ex(RuleKind.artist, 'Ann'), ['/music/A/1.mp3', '/musicals/x.mp3']);
    expect(ex(RuleKind.artist, 'Ann', credited: {'Alpha'}), ['/music/A/1.mp3', '/music/A/2.mp3', '/musicals/x.mp3']);
    expect(ex(RuleKind.playlist, 'Mix', members: {'/music/A/2.mp3', '/gone.mp3'}), ['/music/A/2.mp3'],
        reason: 'only what the manifest still lists');
    expect(ex(RuleKind.rated, '8', members: {'/music/B/3.mp3'}), ['/music/B/3.mp3']);
    expect(ex('genre', 'Rock'), isEmpty);
  });

  test('playlist and rated rules pin what the index resolves for them', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.replacePlaylists('s', const [PlaylistRow(id: 'Mix', name: 'Mix', paths: ['/music/A/2.mp3', '/music/gone.mp3'])]);
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.playlist, key: 'Mix'));
    var run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(dl.calls, ['/music/A/2.mp3']);

    // Rated needs the manifest rows (the first run pulled them) and the
    // rated list; 8 and up leaves the 4 out.
    ix.replaceRated('s', {'/music/B/3.mp3': 8, '/music/A/1.mp3': 4});
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.rated, key: '8'));
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(dl.calls, ['/music/B/3.mp3']);
    expect(ix.wantedPaths('s'), {'/music/A/2.mp3', '/music/B/3.mp3'});
  });

  test('a transcoded rule keeps the tier in its own tree, follows the source, and lets go on its own', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv
      ..put('/music/A/1.mp3', 'one', album: 'Alpha')
      ..put('/music/A/2.mp3', 'two', album: 'Alpha');
    const tier = 'opus-96';
    final rule = ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha', quality: tier));
    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.downloaded, 2);
    expect(dl.tiers, {'/music/A/1.mp3': const Tier('opus', 96), '/music/A/2.mp3': const Tier('opus', 96)});
    final ogg = p.join(tmp.path, 'media-transcoded', tier, 's', 'music', 'A', '1.ogg');
    expect(isTranscode(File(ogg), tier, 'one'), isTrue);
    expect(File(local('/music/A/1.mp3')).existsSync(), isFalse, reason: 'no original was asked for');
    expect(run.bytes, 2 * File(ogg).lengthSync());
    final row = ix.localFile('s', '/music/A/1.mp3', quality: tier)!;
    expect(row.state, LocalState.ok);
    expect(row.size, File(ogg).lengthSync());
    expect(row.hash, md5.convert(utf8.encode('one')).toString(), reason: 'the source it was made from');
    expect(p.equals(row.localPath, ogg), isTrue);
    expect(ix.localFile('s', '/music/A/1.mp3'), isNull);
    expect(ix.qualities('s'), [tier]);

    // Nothing moved: one 304, nothing transferred, both counted unchanged.
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(dl.calls, isEmpty);
    expect(run.unchanged, 2);

    // The rows are lost but the transcodes are still in place (a fresh
    // index over a download folder that outlived it): made from the files
    // the server has now, so they are taken back, not fetched again.
    ix.removeLocal('s', '/music/A/1.mp3', quality: tier);
    ix.removeLocal('s', '/music/A/2.mp3', quality: tier);
    run = await runner().run(cfg);
    expect(dl.calls, isEmpty);
    expect(run.bytes, 0);
    expect(ix.localFile('s', '/music/A/1.mp3', quality: tier)!.state, LocalState.ok);
    expect(ix.localFile('s', '/music/A/1.mp3', quality: tier)!.origin, LocalOrigin.mirror);
    expect(ix.localFile('s', '/music/A/1.mp3', quality: tier)!.hash,
        md5.convert(utf8.encode('one')).toString());

    // The source changed: re-transcoded, the old transcode trashed under its tier.
    srv.put('/music/A/1.mp3', 'uno', mtime: 1700000005000, album: 'Alpha');
    srv.revision = 'r2';
    run = await runner().run(cfg);
    expect(run.replaced, 1);
    expect(isTranscode(File(ogg), tier, 'uno'), isTrue);
    expect(isTranscode(File(p.join(cfg.trashRoot, '2026-09-12', tier, 'music', 'A', '1.ogg')), tier, 'one'),
        isTrue);

    // An original rule for the same album fetches the originals beside the transcodes.
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha'));
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(run.downloaded, 2);
    expect(read('/music/A/1.mp3'), 'uno');
    expect(File(ogg).existsSync(), isTrue);

    // An empty transcode is a failure — counted, not fatal, retried next run.
    // The transcode it was to replace is still in place, so it stays listed.
    srv.put('/music/A/2.mp3', 'dos', mtime: 1700000009000, album: 'Alpha');
    srv.revision = 'r3';
    dl.emptyFor.add('/music/A/2.mp3');
    final ogg2 = p.join(tmp.path, 'media-transcoded', tier, 's', 'music', 'A', '2.ogg');
    run = await runner().run(cfg);
    expect(run.failed, 1);
    expect(run.replaced, 1, reason: 'the original copy of the same file');
    expect(ix.localFile('s', '/music/A/2.mp3', quality: tier)!.state, LocalState.ok);
    expect(isTranscode(File(ogg2), tier, 'two'), isTrue);
    dl.emptyFor.clear();
    run = await runner().run(cfg);
    expect(run.failed, 0);
    expect(run.replaced, 1);
    expect(ix.localFile('s', '/music/A/2.mp3', quality: tier)!.state, LocalState.ok);
    expect(isTranscode(File(ogg2), tier, 'dos'), isTrue);

    // A transcode that never reached the end of its stream (the server's
    // encoder died; the response still ended cleanly) is not taken for one.
    srv.put('/music/A/2.mp3', 'tres', mtime: 1700000012000, album: 'Alpha');
    srv.revision = 'r4';
    dl.truncatedFor.add('/music/A/2.mp3');
    run = await runner().run(cfg);
    expect(run.failed, 1);
    expect(isTranscode(File(ogg2), tier, 'dos'), isTrue);
    dl.truncatedFor.clear();
    run = await runner().run(cfg);
    expect(run.failed, 0);
    expect(isTranscode(File(ogg2), tier, 'tres'), isTrue);

    // Dropping the tier rule trashes the transcodes and nothing else.
    ix.removeSubscription(rule);
    run = await runner().run(cfg);
    expect(run.trashed, 2);
    expect(File(ogg).existsSync(), isFalse);
    expect(Directory(p.dirname(ogg)).existsSync(), isFalse, reason: 'emptied tier folder pruned');
    expect(Directory(p.join(tmp.path, 'media-transcoded', tier, 's')).existsSync(), isTrue,
        reason: 'the tier root stays');
    expect(read('/music/A/1.mp3'), 'uno');
    expect(ix.qualities('s'), isEmpty);
  });

  test('a disabled rule pins nothing and its edges are cleared', () async {
    await runner().run(cfg);
    final s = ix.subscriptionsFor('s').single;
    ix.removeSubscription(s.id!);
    final run = await runner().run(cfg);
    expect(run.trashed, 3);
    expect(ix.wantedPaths('s'), isEmpty);
  });

  test('lists are refreshed when the manifest moved and art is cached for mirrored tracks', () async {
    final lists = _FakeLists();
    final art = _FakeArt();
    srv.files['/music/A/1.mp3'] = srv.files['/music/A/1.mp3']!; // unchanged
    final withArt = MirrorConfig.under(tmp.path, 's', artRoot: p.join(tmp.path, 'art'), pageSize: 2);
    // Give two tracks art names through a manifest that carries them.
    final artful = _ArtfulManifest(srv, {'/music/A/1.mp3': 'aa.jpeg', '/music/A/2.mp3': 'aa.jpeg', '/music/B/3.mp3': 'bb.jpeg'});
    MirrorRunner r() => MirrorRunner(index: ix, manifest: artful, downloader: dl, lists: lists, art: art, now: () => clock);

    await r().run(withArt);
    expect(lists.calls, 1);
    expect(ix.albums('s').map((a) => a.name), ['Alpha']);
    expect(ix.artists('s'), ['Zed']);
    expect(art.calls, unorderedEquals(['aa.jpeg', 'bb.jpeg']), reason: 'one fetch per distinct file');
    expect(File(p.join(tmp.path, 'art', 'aa.jpeg')).readAsStringSync(), 'art:aa.jpeg');
    expect(Directory(p.join(tmp.path, 'art')).listSync().where((e) => p.basename(e.path).startsWith('.')), isEmpty,
        reason: 'no temp files left');

    // 304: lists untouched, cached art not re-fetched.
    art.calls.clear();
    lists.failPlaylists = true;
    await r().run(withArt);
    expect(lists.calls, 1);
    expect(art.calls, isEmpty);
    // The caller's lists are refreshed on every run, each on its own: the
    // failed playlist fetch left the previous playlists in place.
    expect(lists.userListCalls, 2);
    expect(ix.genres('s').single.name, 'Rock');
    expect(ix.playlists('s').single.name, 'Mix');
    expect(ix.rated('s').single.path, '/music/A/2.mp3');
    lists.failPlaylists = false;

    // A failing art fetch is not a run error and leaves nothing behind.
    art.failFor.add('cc.jpeg');
    artful.artByPath['/music/A/2.mp3'] = 'cc.jpeg';
    srv.revision = 'r2';
    final run = await r().run(withArt);
    expect(run.error, isNull);
    expect(File(p.join(tmp.path, 'art', 'cc.jpeg')).existsSync(), isFalse);
    expect(lists.calls, 2, reason: 'the manifest moved, so the lists were refreshed');
  });

  // ── what the server may name ───────────────────────────────────────────

  test('a path that would leave the music folder is never indexed, fetched or written', () async {
    final page = ManifestPage.fromJson({
      'revision': 'r',
      'entries': [
        {'filepath': 'music/../../servers.json', 'id': 1, 'file-size': 3},
        {'filepath': 'music/a/./b.mp3', 'id': 2},
        {'filepath': r'music\..\..\x.mp3', 'id': 3},
        {'filepath': 'music/ok.mp3', 'id': 4, 'metadata': {'album-art': '../../x.jpeg'}},
        {'filepath': 'music/a..b/c...mp3', 'id': 5, 'metadata': {'album-art': 'aa.jpeg'}},
      ],
    });
    expect(page.entries.map((t) => t.path), ['/music/ok.mp3', '/music/a..b/c...mp3'],
        reason: 'dots inside a name are a name; a dot-dot segment is not');
    expect(page.entries.first.art, isNull, reason: 'art is a bare file name or nothing');
    expect(page.entries.last.art, 'aa.jpeg');

    expect(() => cfg.localPathFor('/music/../../servers.json'), throwsFormatException);
    expect(() => cfg.localPathFor('/music/../x.mp3', quality: 'opus-96'), throwsFormatException);
    expect(() => cfg.localPathFor('/'), throwsFormatException);
    expect(() => cfg.trashPathFor('2026-09-12', '/../x', Quality.original), throwsFormatException);
    expect(p.isWithin(cfg.mediaRoot, cfg.localPathFor('/music/A/1.mp3')), isTrue);

    // A row that reached the index some other way is still never acted on.
    srv.put('/music/../../escape.mp3', 'out');
    final art = _FakeArt();
    final artful = _ArtfulManifest(srv, {'/music/A/1.mp3': '../evil.jpeg'});
    final withArt = MirrorConfig.under(tmp.path, 's', artRoot: p.join(tmp.path, 'art'), pageSize: 2);
    final run = await MirrorRunner(index: ix, manifest: artful, downloader: dl, art: art, now: () => clock)
        .run(withArt);
    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(run.failed, 1);
    expect(dl.calls, isNot(contains('/music/../../escape.mp3')));
    expect(File(p.join(tmp.path, 'media', 'escape.mp3')).existsSync(), isFalse);
    expect(File(p.join(tmp.path, 'escape.mp3')).existsSync(), isFalse);
    expect(art.calls, isEmpty);
    expect(File(p.join(tmp.path, 'evil.jpeg')).existsSync(), isFalse);
    // ...and the stray row does not come back as a local copy to trash.
    expect(ix.localFile('s', '/music/../../escape.mp3'), isNull);
  });

  // ── rules that follow their playlist ───────────────────────────────────

  test('renaming a kept playlist keeps its files; deleting it lets them go', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.replacePlaylists('s', const [
      PlaylistRow(id: 'Road trip', name: 'Road trip', paths: ['/music/A/1.mp3', '/music/A/2.mp3']),
    ]);
    final rule = ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.playlist, key: 'Road trip'));
    var run = await runner().run(cfg);
    expect(run.downloaded, 2);

    ix.renamePlaylist('s', 'Road trip', 'Road trip 2026');
    final renamed = ix.subscriptionsFor('s').single;
    expect(renamed.key, 'Road trip 2026');
    expect(renamed.id, rule, reason: 'the same rule, so its edges survive');
    run = await runner().run(cfg);
    expect(run.trashed, 0);
    expect(run.unchanged, 2);
    expect(read('/music/A/1.mp3'), 'one');

    ix.deletePlaylist('s', 'Road trip 2026');
    expect(ix.subscriptionsFor('s'), isEmpty, reason: 'no rule outlives its playlist');
    run = await runner().run(cfg);
    expect(run.trashed, 2);
  });

  // ── the quality of kept items ──────────────────────────────────────────

  test('changing the quality keeps each old copy until its new one has landed, and takes it back from the trash', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv
      ..put('/music/A/1.mp3', 'one', album: 'Alpha')
      ..put('/music/A/2.mp3', 'two', album: 'Alpha');
    const tier = 'mp3-192';
    String copy(String name) => p.join(tmp.path, 'media-transcoded', tier, 's', 'music', 'A', name);
    final original = ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha'));
    await runner().run(cfg);

    // The user picks MP3 192: the rule is re-keyed — and the transcodes do
    // not arrive (no Wi-Fi yet, the server cannot transcode right now).
    ix.removeSubscription(original);
    final kept = ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha', quality: tier));
    dl.failFor.addAll(['/music/A/1.mp3', '/music/A/2.mp3']);
    var run = await runner().run(cfg);
    expect(run.failed, 2);
    expect(run.trashed, 0, reason: 'nothing is let go before its replacement is here');
    expect(read('/music/A/1.mp3'), 'one');
    expect(read('/music/A/2.mp3'), 'two');
    expect(ix.localFile('s', '/music/A/1.mp3')!.state, LocalState.ok);

    // One transcode lands: only that track's original goes.
    dl.failFor.remove('/music/A/1.mp3');
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(run.trashed, 1);
    expect(isTranscode(File(copy('1.mp3')), tier, 'one'), isTrue);
    expect(File(local('/music/A/1.mp3')).existsSync(), isFalse);
    expect(ix.localFile('s', '/music/A/1.mp3'), isNull);
    expect(read('/music/A/2.mp3'), 'two');

    // Back to the originals: the one in the trash is moved back, not fetched
    // again; the one that never left is untouched; the transcode goes.
    ix.removeSubscription(kept);
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha'));
    dl.failFor.clear();
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(dl.calls, isEmpty);
    expect(run.error, isNull);
    expect(run.bytes, 0);
    expect(read('/music/A/1.mp3'), 'one');
    expect(ix.localFile('s', '/music/A/1.mp3')!.origin, LocalOrigin.mirror);
    expect(ix.localFile('s', '/music/A/1.mp3')!.state, LocalState.ok);
    expect(run.trashed, 1);
    expect(File(copy('1.mp3')).existsSync(), isFalse);
    expect(ix.qualities('s'), isEmpty);
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'A', '1.mp3')).existsSync(), isFalse,
        reason: 'it was moved back, not copied');

    // A trashed copy that is no longer the server's file is not taken back.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    await runner().run(cfg); // both originals to the trash
    srv.put('/music/A/1.mp3', 'uno', mtime: 1700000007000, album: 'Alpha');
    srv.revision = 'r2';
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha'));
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(dl.calls, ['/music/A/1.mp3'], reason: 'the changed one is fetched, the other moved back');
    expect(read('/music/A/1.mp3'), 'uno');
    expect(read('/music/A/2.mp3'), 'two');
  });

  // ── a run that may not transfer ────────────────────────────────────────

  test('with transfers off the index is refreshed, local work is done and the rest reported as pending', () async {
    final held = MirrorConfig.under(tmp.path, 's', transfers: false, concurrency: 2, pageSize: 2);
    var run = await runner(freeSpace: (_) async => 1).run(held);
    expect(run.error, isNull, reason: 'no transfer, so no room is needed either');
    expect(dl.calls, isEmpty);
    expect(run.pending, 3);
    expect(run.failed, 0);
    expect(run.downloaded, 0);
    expect(ix.remoteCount('s'), 3, reason: 'the manifest was still pulled');
    expect(ix.localFilesAll('s'), isEmpty, reason: 'held back is not failed');
    expect(ix.lastRun('s')!.pending, 0, reason: 'the count is not stored');

    run = await runner().run(cfg);
    expect(run.downloaded, 3);
    expect(run.pending, 0);

    // What needs no network still happens: a file the server dropped goes
    // to the trash, and a copy in the trash is taken back.
    final dropped = srv.files.remove('/music/B/3.mp3')!;
    srv.revision = 'r2';
    run = await runner().run(held);
    expect(run.trashed, 1);
    srv.files['/music/B/3.mp3'] = dropped;
    srv.revision = 'r3';
    run = await runner().run(held);
    expect(dl.calls, hasLength(3), reason: 'still only the first three');
    expect(run.pending, 0);
    expect(read('/music/B/3.mp3'), 'three');
  });

  // ── the rows and the disk ──────────────────────────────────────────────

  test('a kept file that vanished is fetched again; a download deleted outside the app is forgotten', () async {
    await runner().run(cfg);
    File(local('/music/A/user.mp3')).writeAsStringSync('mine');
    ix.upsertLocal(LocalFile(server: 's', path: '/music/A/user.mp3',
        localPath: local('/music/A/user.mp3'), state: LocalState.ok, origin: LocalOrigin.manual));
    File(local('/music/A/1.mp3')).deleteSync();
    File(local('/music/A/user.mp3')).deleteSync();
    dl.calls.clear();
    final run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(dl.calls, ['/music/A/1.mp3']);
    expect(run.downloaded, 1);
    expect(run.unchanged, 2);
    expect(read('/music/A/1.mp3'), 'one');
    final row = ix.localFile('s', '/music/A/1.mp3')!;
    expect(row.origin, LocalOrigin.mirror, reason: 'it is still the mirror\'s copy');
    expect(row.state, LocalState.ok);
    expect(ix.localFile('s', '/music/A/user.mp3'), isNull);

    // Missing and no longer wanted: the row goes, nothing counts as trashed.
    File(local('/music/B/3.mp3')).deleteSync();
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.addSubscription(const Subscription(server: 's', kind: 'folder', key: '/music/A'));
    final after = await runner().run(cfg);
    expect(after.trashed, 0);
    expect(ix.localFile('s', '/music/B/3.mp3'), isNull);
    expect(ix.localCount('s'), 2);
  });

  test('rows follow a download location that moved; an empty one is filled again', () async {
    await runner().run(cfg);
    final moved = Directory.systemTemp.createTempSync('mirror_moved_');
    final empty = Directory.systemTemp.createTempSync('mirror_empty_');
    addTearDown(() {
      for (final d in [moved, empty]) {
        try {
          d.deleteSync(recursive: true);
        } catch (_) {}
      }
    });
    // The whole tree at another place: an iOS container after an update, a
    // storage location moved by hand.
    Directory(p.join(tmp.path, 'media')).renameSync(p.join(moved.path, 'media'));
    final there = MirrorConfig.under(moved.path, 's', concurrency: 2, pageSize: 2);
    dl.calls.clear();
    var run = await runner().run(there);
    expect(dl.calls, isEmpty);
    expect(run.unchanged, 3);
    expect(p.equals(ix.localFile('s', '/music/A/1.mp3')!.localPath, there.localPathFor('/music/A/1.mp3')), isTrue);

    // The index without the music: a restore from a backup that left it out.
    final fresh = MirrorConfig.under(empty.path, 's', concurrency: 2, pageSize: 2);
    run = await runner().run(fresh);
    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(File(fresh.localPathFor('/music/B/3.mp3')).readAsStringSync(), 'three');
    expect(ix.localCount('s', state: LocalState.ok), 3);
  });

  test('a file at the destination that no row accounts for is the user\'s: taken as the copy, never deleted', () async {
    // A download that finished while the app was closed: on disk, no row.
    File(local('/music/A/1.mp3'))
      ..createSync(recursive: true)
      ..writeAsStringSync('one');
    // And one that is not the server's file (an older version of it).
    File(local('/music/A/2.mp3')).writeAsStringSync('old-two');
    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(dl.calls, unorderedEquals(['/music/A/2.mp3', '/music/B/3.mp3']));
    final taken = ix.localFile('s', '/music/A/1.mp3')!;
    expect(taken.origin, LocalOrigin.manual);
    expect(taken.state, LocalState.ok);
    expect(taken.hash, md5.convert(utf8.encode('one')).toString());
    expect(read('/music/A/2.mp3'), 'two');
    expect(ix.localFile('s', '/music/A/2.mp3')!.origin, LocalOrigin.manual);
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'A', '2.mp3')).readAsStringSync(), 'old-two',
        reason: 'moved aside, recoverable');

    // No rule any more: only what the mirror itself fetched is let go.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    run = await runner().run(cfg);
    expect(run.trashed, 1);
    expect(read('/music/A/1.mp3'), 'one');
    expect(read('/music/A/2.mp3'), 'two');
    expect(File(local('/music/B/3.mp3')).existsSync(), isFalse);
  });

  // ── one bad file never ends the run ────────────────────────────────────

  test('a rename whose copy is gone fetches the track instead of failing every run', () async {
    await runner().run(cfg);
    File(local('/music/A/2.mp3')).deleteSync();
    final moved = srv.files.remove('/music/A/2.mp3')!;
    srv.files['/music/C/2.mp3'] = moved;
    srv.ids['/music/C/2.mp3'] = srv.nextId++;
    srv.revision = 'r2';
    dl.calls.clear();
    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(dl.calls, ['/music/C/2.mp3']);
    expect(read('/music/C/2.mp3'), 'two');
    expect(ix.localFile('s', '/music/A/2.mp3'), isNull);
    run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.unchanged, 3);
  });

  test('a name the volume cannot hold is recorded once per run without a transfer, renames included', () async {
    Future<String?> fat(String root, String name) async =>
        name.contains('?') ? 'this storage cannot hold "$name"' : null;
    srv.put('/music/A/Who Made Who?.mp3', 'who');
    var run = await runner(nameProblem: fat).run(cfg);
    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(run.failed, 1);
    expect(dl.calls, isNot(contains('/music/A/Who Made Who?.mp3')),
        reason: 'not fetched just to be thrown away');
    final row = ix.localFile('s', '/music/A/Who Made Who?.mp3')!;
    expect(row.state, LocalState.failed);
    expect(row.error, contains('cannot hold'));
    dl.calls.clear();
    run = await runner(nameProblem: fat).run(cfg);
    expect(dl.calls, isEmpty);
    expect(run.failed, 1);

    // The server renames a kept file onto such a name: its copy goes to the
    // trash like any file the server dropped, the new name is recorded, and
    // the same rename is not planned again.
    final moved = srv.files.remove('/music/A/2.mp3')!;
    srv.files['/music/A/2?.mp3'] = moved;
    srv.ids['/music/A/2?.mp3'] = srv.nextId++;
    srv.revision = 'r2';
    run = await runner(nameProblem: fat).run(cfg);
    expect(run.error, isNull);
    expect(run.renamed, 0);
    expect(run.failed, 2);
    expect(dl.calls, isEmpty);
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'A', '2.mp3')).readAsStringSync(), 'two');
    expect(ix.localFile('s', '/music/A/2.mp3'), isNull);
    expect(ix.localFile('s', '/music/A/2?.mp3')!.state, LocalState.failed);
    // The first of the two has now been refused three runs in a row: it is
    // not asked about again — and still listed, with its reason.
    final asked = <String>[];
    run = await runner(nameProblem: (root, name) {
      asked.add(name);
      return fat(root, name);
    }).run(cfg);
    expect(run.error, isNull);
    expect(run.failed, 1);
    expect(asked, ['music/A/2?.mp3']);
    expect(dl.calls, isEmpty);
    expect(ix.localFailed('s').map((f) => f.path),
        ['/music/A/2?.mp3', '/music/A/Who Made Who?.mp3']);
  });

  test('replacing a file that is alone in its folder works the first time', () async {
    await runner().run(cfg);
    srv.put('/music/B/3.mp3', 'three-v2', mtime: 1700000009000);
    srv.revision = 'r2';
    final run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(run.replaced, 1);
    expect(read('/music/B/3.mp3'), 'three-v2');
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'B', '3.mp3')).readAsStringSync(), 'three');
  });

  test('a replace that fails leaves the copy it was to replace listed and playable', () async {
    await runner().run(cfg);
    srv.put('/music/A/1.mp3', 'one-v2', mtime: 1700000009000);
    srv.revision = 'r2';
    dl.failFor.add('/music/A/1.mp3');
    var run = await runner().run(cfg);
    expect(run.failed, 1);
    expect(read('/music/A/1.mp3'), 'one');
    final row = ix.localFile('s', '/music/A/1.mp3')!;
    expect(row.state, LocalState.ok);
    expect(row.size, 3);
    expect(ix.localFailed('s'), isEmpty);
    dl.failFor.clear();
    run = await runner().run(cfg);
    expect(run.replaced, 1);
    expect(read('/music/A/1.mp3'), 'one-v2');
  });

  test('a transfer cut short by a cancel is not a failed file', () async {
    var stop = false;
    dl.before = (_) {
      stop = true;
      throw const SocketException('cancelled');
    };
    final run = await runner().run(cfg, isCancelled: () => stop);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(ix.localFailed('s'), isEmpty);
    dl.before = null;
    stop = false;
    expect((await runner().run(cfg)).downloaded, 3);
  });

  test('a partial is never resumed into a file that changed since', () async {
    srv.put('/music/A/1.mp3', 'one-two-three-four');
    dl.partialFor.add('/music/A/1.mp3');
    await runner().run(cfg);
    expect(Directory(cfg.tmpRoot).listSync(), hasLength(1));
    srv.put('/music/A/1.mp3', 'uno-dos-tres-cuatro!', mtime: 1700000005000);
    srv.revision = 'r2';
    dl.partialFor.clear();
    final run = await runner().run(cfg);
    expect(dl.resumedFrom, isEmpty);
    expect(run.failed, 0);
    expect(read('/music/A/1.mp3'), 'uno-dos-tres-cuatro!');
    expect(Directory(cfg.tmpRoot).existsSync(), isFalse, reason: 'the old version\'s partial went');
  });

  // ── lists and space ────────────────────────────────────────────────────

  test('album and artist lists that failed once are fetched again without waiting for the library to change', () async {
    final lists = _FakeLists()..failAlbums = true;
    await runner(lists: lists).run(cfg);
    expect(ix.albums('s'), isEmpty);
    expect(ix.artists('s'), ['Zed'], reason: 'each list lands on its own');
    lists.failAlbums = false;
    await runner(lists: lists).run(cfg); // a 304: the manifest did not move
    expect(lists.calls, 2);
    expect(ix.albums('s').map((a) => a.name), ['Alpha']);
    await runner(lists: lists).run(cfg);
    expect(lists.calls, 2, reason: 'both landed for this revision: nothing to repeat');
  });

  test('expired trash is swept before the space check', () async {
    await runner().run(cfg);
    final old = Directory(p.join(cfg.trashRoot, '2026-08-01'))..createSync(recursive: true);
    srv.put('/music/A/4.mp3', 'four');
    srv.revision = 'r2';
    // The probe sees room only once the old bucket is gone.
    final run = await runner(freeSpace: (_) async => old.existsSync() ? 0 : 1 << 30).run(cfg);
    expect(run.error, isNull);
    expect(run.downloaded, 1);
  });

  // ── what the device can play, and whether a transcode is whole ─────────

  test('a file the player cannot decode is kept as its stand-in, and only as that', () async {
    srv
      ..put('/music/A/4.opus', 'four')
      ..put('/music/B/5.ogg', 'five');
    const standIn = 'mp3-192';
    String copy(String rel) => p.join(tmp.path, 'media-transcoded', standIn, 's', 'music', rel);
    final phone = MirrorConfig.under(tmp.path, 's',
        device: const DeviceProfile(unplayable: {'ogg', 'opus'}, standIn: standIn));

    var run = await runner().run(phone);
    expect(run.error, isNull);
    expect(run.downloaded, 5);
    expect(read('/music/A/1.mp3'), 'one');
    expect(dl.tiers, {'/music/A/4.opus': const Tier('mp3', 192), '/music/B/5.ogg': const Tier('mp3', 192)},
        reason: 'only what cannot be played is converted');
    expect(isTranscode(File(copy('A/4.mp3')), standIn, 'four'), isTrue);
    expect(isTranscode(File(copy('B/5.mp3')), standIn, 'five'), isTrue);
    expect(File(local('/music/A/4.opus')).existsSync(), isFalse, reason: 'no copy that cannot play');
    expect(ix.localFile('s', '/music/A/4.opus'), isNull);
    expect(ix.localFile('s', '/music/A/4.opus', quality: standIn)!.state, LocalState.ok);
    expect(ix.qualities('s'), [standIn]);

    // Nothing to do the next time.
    dl.calls.clear();
    run = await runner().run(phone);
    expect(run.unchanged, 5);
    expect(dl.calls, isEmpty);

    // A device that plays everything: the originals come, and each stand-in
    // is only let go once its original is here.
    dl.failFor.add('/music/B/5.ogg');
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(run.failed, 1);
    expect(read('/music/A/4.opus'), 'four');
    expect(File(copy('A/4.mp3')).existsSync(), isFalse);
    expect(File(copy('B/5.mp3')).existsSync(), isTrue, reason: 'still the only copy of it');
    dl.failFor.clear();
    run = await runner().run(cfg);
    expect(read('/music/B/5.ogg'), 'five');
    expect(File(copy('B/5.mp3')).existsSync(), isFalse);
    expect(ix.qualities('s'), isEmpty);

    // And back on the phone: the originals it cannot play give way the
    // same way — after their stand-ins, which come back out of the trash.
    dl.calls.clear();
    run = await runner().run(phone);
    expect(run.error, isNull);
    expect(dl.calls, isEmpty, reason: 'taken back from the trash, not fetched');
    expect(File(local('/music/A/4.opus')).existsSync(), isFalse);
    expect(isTranscode(File(copy('A/4.mp3')), standIn, 'four'), isTrue);
    expect(read('/music/A/1.mp3'), 'one');
  });

  test('under a tier, a file already in its codec at no more than its bitrate is kept as it is', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv.files.clear();
    // 16 bytes over a hundredth of a second is 12.8 kbit/s; over a
    // ten-thousandth, 1,280.
    srv
      ..put('/music/A/small.mp3', 'a small mp3 file', album: 'Alpha', duration: 0.01)
      ..put('/music/A/large.mp3', 'a large mp3 file', album: 'Alpha', duration: 0.0001)
      ..put('/music/A/other.flac', 'another codec  .', album: 'Alpha', duration: 0.01)
      ..put('/music/A/unknown.mp3', 'no length known.', album: 'Alpha');
    const tier = 'mp3-128';
    ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha', quality: tier));
    String copy(String name) => p.join(tmp.path, 'media-transcoded', tier, 's', 'music', 'A', name);

    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.downloaded, 4);
    expect(dl.tiers.keys, unorderedEquals(['/music/A/large.mp3', '/music/A/other.flac', '/music/A/unknown.mp3']));
    expect(read('/music/A/small.mp3'), 'a small mp3 file', reason: 'the server\'s own bytes');
    expect(File(copy('small.mp3')).existsSync(), isFalse);
    expect(isTranscode(File(copy('large.mp3')), tier, 'a large mp3 file'), isTrue);
    expect(isTranscode(File(copy('other.mp3')), tier, 'another codec  .'), isTrue);
    expect(File(local('/music/A/large.mp3')).existsSync(), isFalse);

    dl.calls.clear();
    run = await runner().run(cfg);
    expect(run.unchanged, 4);
    expect(dl.calls, isEmpty);
  });

  test('a transcode that stops short is not kept: an MP3 and an AAC stream by their length', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv.files.clear();
    srv
      ..put('/music/A/1.flac', 'one', album: 'Alpha', duration: 200)
      ..put('/music/A/2.flac', 'two', album: 'Alpha', duration: 200);
    for (final tier in ['mp3-128', 'aac-128']) {
      final rule = ix.addSubscription(
          Subscription(server: 's', kind: RuleKind.album, key: 'Alpha', quality: tier));
      final ext = Tier.parse(tier)!.extension;
      String copy(String name) => p.join(tmp.path, 'media-transcoded', tier, 's', 'music', 'A', '$name.$ext');
      // The server's encoder dies halfway through the second; its response
      // ends as if it had finished.
      dl.truncatedFor.add('/music/A/2.flac');
      var run = await runner().run(cfg);
      expect(run.error, isNull);
      expect(run.downloaded, 1);
      expect(run.failed, 1, reason: tier);
      expect(File(copy('2')).existsSync(), isFalse);
      final failed = ix.localFailed('s').single;
      expect(failed.path, '/music/A/2.flac');
      expect(failed.error, contains('incomplete transcode: 1:39.9 long, where the track is 3:20.0'));
      expect(isTranscode(File(copy('1')), tier, 'one'), isTrue);

      // Whole the next time: kept.
      dl.truncatedFor.clear();
      run = await runner().run(cfg);
      expect(run.failed, 0);
      expect(run.downloaded, 1);
      expect(isTranscode(File(copy('2')), tier, 'two'), isTrue);
      expect(ix.localFailed('s'), isEmpty);
      ix.removeSubscription(rule);
      await runner().run(cfg);
    }
  });

  test('a transcode is held to the manifest only where that can catch a cut', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv.files.clear();
    // The fake's transcodes are as long as its server says the track is —
    // ten seconds here — while the manifest the run reads says one: nine
    // seconds longer than said, far past what a tolerance either way
    // would let through.
    srv
      ..put('/music/A/longer.flac', 'longer than said', album: 'Alpha', duration: 10)
      ..put('/music/A/unknown.flac', 'no length at all', album: 'Alpha');
    ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.album, key: 'Alpha', quality: 'mp3-128'));
    final manifest2 = _LengthManifest(srv, {'/music/A/longer.flac': 1.0});
    final run = await MirrorRunner(index: ix, manifest: manifest2, downloader: dl, now: () => clock).run(cfg);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(run.downloaded, 2, reason: 'longer than the manifest says is no cut; no length is nothing to hold it to');

    // What is no MP3 at all is refused whatever the manifest knows.
    srv.put('/music/A/unknown.flac', 'changed', mtime: 1700000002000, album: 'Alpha');
    srv.revision = 'r2';
    final junk = _JunkTranscodes(srv);
    final bad = await MirrorRunner(index: ix, manifest: manifest2, downloader: junk, now: () => clock).run(cfg);
    expect(bad.failed, 1);
    expect(ix.localFile('s', '/music/A/unknown.flac', quality: 'mp3-128')!.state, LocalState.ok,
        reason: 'the transcode it was to replace is still the copy');
  });

  // ── files that keep failing, files the server will not serve, a busy server ──

  test('a file that fails three runs in a row is passed over until it changes, or is asked for by hand', () async {
    const bad = '/music/A/2.mp3';
    dl.corruptFor.add(bad);
    for (var i = 1; i <= 3; i++) {
      dl.calls.clear();
      final run = await runner().run(cfg);
      expect(run.failed, 1, reason: 'run $i');
      expect(dl.calls, contains(bad), reason: 'run $i still asks for it');
      expect(ix.localFile('s', bad)!.tries, i);
    }
    // The fourth run does not spend the transfer again. The file is still
    // listed as failed, with why.
    dl.calls.clear();
    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(dl.calls, isEmpty);
    expect(ix.localFile('s', bad)!.state, LocalState.failed);
    expect(ix.localFailed('s').single.error, contains('size mismatch'));

    // A run the user asks for tries it once more; failing again, its count
    // starts over.
    final byHand = MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2, retryGivenUp: true);
    run = await runner().run(byHand);
    expect(dl.calls, [bad]);
    expect(run.failed, 1);
    expect(ix.localFile('s', bad)!.tries, 1);
    for (var i = 2; i <= 3; i++) {
      await runner().run(cfg);
    }
    dl.calls.clear();
    await runner().run(cfg);
    expect(dl.calls, isEmpty, reason: 'given up on again');

    // The server's file changes: it is another file, and gets its tries.
    srv.put(bad, 'two, mended', mtime: 1700000007000);
    srv.revision = 'r2';
    run = await runner().run(cfg);
    expect(dl.calls, [bad]);
    expect(run.failed, 1, reason: 'the fake still corrupts it');
    expect(ix.localFile('s', bad)!.tries, 1);
    dl.corruptFor.clear();
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect(read(bad), 'two, mended');
    expect(ix.localFile('s', bad)!.tries, 0);
    expect(ix.localFile('s', bad)!.failedAs, isNull);
  });

  test('a run asked to try again lets a given-up file start over even when it cannot fetch it', () async {
    const bad = '/music/A/2.mp3';
    dl.corruptFor.add(bad);
    for (var i = 0; i < 3; i++) {
      await runner().run(cfg);
    }
    dl.calls.clear();
    await runner().run(cfg);
    expect(dl.calls, isEmpty, reason: 'given up on');

    // Asked for by hand while the transfers are held back (Wi-Fi only, off
    // Wi-Fi): nothing is fetched — but the file is no longer given up on,
    // whatever run comes next.
    var run = await runner().run(
        MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2, transfers: false, retryGivenUp: true));
    expect(run.pending, 1);
    expect(dl.calls, isEmpty);
    expect(ix.localFile('s', bad)!.tries, 0);
    expect(ix.localFile('s', bad)!.state, LocalState.failed, reason: 'still listed, with why');

    // The next run is nobody's own, and asks for it. It fails as before:
    // one run against it, of three.
    run = await runner().run(cfg);
    expect(dl.calls, [bad]);
    expect(run.failed, 1);
    expect(ix.localFile('s', bad)!.tries, 1);
    await runner().run(cfg);
    await runner().run(cfg);
    dl.calls.clear();
    await runner().run(cfg);
    expect(dl.calls, isEmpty, reason: 'given up on again after three');

    // The same where the hold is the server's: a transcode it cannot make
    // now is left for later, and asked for by the next run.
    const flac = '/music/F/9.flac';
    srv.put(flac, 'nine', duration: 200);
    srv.revision = 'r2';
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/F', quality: 'mp3-128'));
    dl.truncatedFor.add(flac);
    for (var i = 0; i < 3; i++) {
      expect((await runner().run(cfg)).failed, 1, reason: 'its transcode stops short');
    }
    dl.calls.clear();
    await runner().run(cfg);
    expect(dl.calls, isEmpty, reason: 'the transcode is given up on');
    run = await runner().run(
        MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2, transcodes: false, retryGivenUp: true));
    expect(run.deferred, 1);
    expect(dl.calls, isEmpty);
    expect(ix.localFile('s', flac, quality: 'mp3-128')!.tries, 0);
    dl.truncatedFor.clear();
    run = await runner().run(cfg);
    expect(dl.calls, [flac]);
    expect(run.downloaded, 1);
  });

  test('a replace that never works is given up on too, and the copy that is there stays', () async {
    await runner().run(cfg);
    const path = '/music/B/3.mp3';
    srv.put(path, 'three, again', mtime: 1700000009000);
    srv.revision = 'r2';
    dl.corruptFor.add(path);
    for (var i = 1; i <= 3; i++) {
      dl.calls.clear();
      final run = await runner().run(cfg);
      expect(run.failed, 1);
      expect(dl.calls, [path]);
    }
    dl.calls.clear();
    final run = await runner().run(cfg);
    expect(dl.calls, isEmpty);
    expect(run.failed, 0);
    expect(read(path), 'three', reason: 'still the copy, still playable');
    expect(ix.localFile('s', path)!.state, LocalState.ok);
    expect(ix.localFailed('s'), isEmpty);
  });

  test('a run in which nothing came counts against no file, once', () async {
    // Every fetch fails: the server's doing, not three bad files.
    dl.failFor.addAll(srv.files.keys);
    var run = await runner().run(cfg);
    expect(run.failed, 3);
    expect(ix.localFilesAll('s').map((f) => f.tries), [0, 0, 0]);
    // The same again: files that always fail look like this at every run,
    // so the second such run counts.
    run = await runner().run(cfg);
    expect(ix.localFilesAll('s').map((f) => f.tries), [1, 1, 1]);
    // One comes: the others' failures are theirs.
    dl.failFor.remove('/music/A/1.mp3');
    run = await runner().run(cfg);
    expect(run.downloaded, 1);
    expect({for (final f in ix.localFilesAll('s')) f.path: f.tries},
        {'/music/A/1.mp3': 0, '/music/A/2.mp3': 2, '/music/B/3.mp3': 2});
    // A lone failure cannot tell a bad file from a bad server: it counts.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/B'));
    run = await runner().run(cfg);
    expect(ix.localFile('s', '/music/B/3.mp3')!.tries, 3);
  });

  test('a run that was stopped counts against no file and says nothing of the server', () async {
    // Stopped with its fetches under way and none landed: that is the
    // stop, not a server from which nothing comes.
    var stop = false;
    dl.before = (_) {
      stop = true;
      throw const SocketException('cancelled');
    };
    var run = await runner().run(cfg, isCancelled: () => stop);
    expect(run.failed, 0);
    expect(ix.meta('s', 'fault_run'), isNull);
    // So the next run, in which nothing comes for real, is the first such
    // run: let off.
    stop = false;
    dl.before = null;
    dl.failFor.addAll(srv.files.keys);
    run = await runner().run(cfg);
    expect(run.failed, 3);
    expect(ix.localFilesAll('s').map((f) => f.tries), [0, 0, 0]);
    expect(ix.meta('s', 'fault_run'), isNotNull);

    // Nor does a stopped run count the failures it did see: the one after
    // it counts them, as the second all-failed run in a row.
    var seen = 0;
    dl.before = (_) {
      if (++seen == 2) stop = true;
    };
    run = await runner().run(cfg, isCancelled: () => stop);
    expect(ix.localFilesAll('s').map((f) => f.tries), [0, 0, 0]);
    stop = false;
    dl.before = null;
    run = await runner().run(cfg);
    expect(ix.localFilesAll('s').map((f) => f.tries), [1, 1, 1]);
  });

  test('a run that asked the server for no file leaves the mark of an all-failed run as it was', () async {
    dl.failFor.addAll(srv.files.keys);
    var run = await runner().run(cfg);
    expect(run.failed, 3);
    expect(ix.localFilesAll('s').map((f) => f.tries), [0, 0, 0], reason: 'let off, once');

    // The server cannot be listed: a run with nothing to say of the files.
    final dead = MirrorRunner(
        index: ix, manifest: _DeadManifest(), downloader: dl, now: () => clock);
    run = await dead.run(cfg);
    expect(run.error, isNotNull);
    // Nor has one whose transfers are held back (Wi-Fi only, off Wi-Fi).
    run = await runner().run(MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2, transfers: false));
    expect(run.pending, 3);
    expect(ix.localFilesAll('s').map((f) => f.tries), [0, 0, 0]);

    // Nothing comes again: the second such run in a row, and it counts.
    // (Let off again, these files would never be given up on.)
    run = await runner().run(cfg);
    expect(ix.localFilesAll('s').map((f) => f.tries), [1, 1, 1]);
  });

  test('a run whose every transfer was left for a busy server leaves the mark too', () async {
    // Two transcodes that fail at every run the server can make them in.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    srv
      ..put('/music/F/1.flac', 'one flac', duration: 200)
      ..put('/music/F/2.flac', 'two flac', duration: 200);
    srv.revision = 'r2';
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/F', quality: 'mp3-128'));
    dl.truncatedFor.addAll(['/music/F/1.flac', '/music/F/2.flac']);
    Iterable<int> tries() => ix.localFilesAll('s').where((f) => f.quality == 'mp3-128').map((f) => f.tries);
    final unable = MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2, transcodes: false);

    var run = await runner().run(cfg);
    expect(run.failed, 2);
    expect(tries(), [0, 0], reason: 'let off, once');
    // Between the failing runs, ones in which the server cannot transcode
    // at all: nothing asked, everything left for later. They say nothing
    // of the server's files — the failing runs around them are in a row.
    for (var i = 1; i <= 3; i++) {
      run = await runner().run(unable);
      expect(run.deferred, 2);
      expect(ix.meta('s', 'fault_run'), isNotNull);
      run = await runner().run(cfg);
      expect(run.failed, 2);
      expect(tries(), [i, i], reason: 'failing run ${i + 1} counts');
    }
  });

  test('a quiet run off Wi-Fi, with nothing held back, clears the mark like any quiet run', () async {
    dl.failFor.addAll(srv.files.keys);
    for (var i = 0; i < 4; i++) {
      await runner().run(cfg);
    }
    expect(ix.localFilesAll('s').map((f) => f.tries), [3, 3, 3], reason: 'given up on');
    expect(ix.meta('s', 'fault_run'), isNotNull);
    // Transfers are not allowed (Wi-Fi only, off Wi-Fi) — and there are
    // none to hold back: a whole run in which nothing failed.
    final run = await runner().run(
        MirrorConfig.under(tmp.path, 's', concurrency: 2, pageSize: 2, transfers: false));
    expect(run.error, isNull);
    expect(run.pending, 0);
    expect(ix.meta('s', 'fault_run'), isNull);
  });

  test('a run that went its course with nothing to fetch clears the mark of an all-failed run', () async {
    // Three files fail at every run: let off once, then counted until they
    // are given up on.
    dl.failFor.addAll(srv.files.keys);
    for (var i = 0; i < 4; i++) {
      await runner().run(cfg);
    }
    expect(ix.localFilesAll('s').map((f) => f.tries), [3, 3, 3]);
    expect(ix.meta('s', 'fault_run'), isNotNull);

    // The runs after that have nothing to ask for. They are whole runs in
    // which nothing failed: the outage, if it was one, is over.
    dl.calls.clear();
    final quiet = await runner().run(cfg);
    expect(quiet.error, isNull);
    expect(dl.calls, isEmpty);
    expect(ix.meta('s', 'fault_run'), isNull);

    // So the next run in which nothing comes — new files, much later — is
    // the first of its kind again: the server's fault, counted against none.
    srv
      ..put('/music/C/7.mp3', 'seven')
      ..put('/music/C/8.mp3', 'eight');
    srv.revision = 'r2';
    dl.failFor.addAll(srv.files.keys);
    final outage = await runner().run(cfg);
    expect(outage.failed, 2);
    expect({for (final f in ix.localFilesAll('s')) f.path: f.tries},
        containsPair('/music/C/7.mp3', 0));
    expect(ix.localFile('s', '/music/C/8.mp3')!.tries, 0);
  });

  test('an original under a dot-folder is not asked for: the server lists it and serves a 404', () async {
    srv
      ..put('/music/.38 Special/Hold On.mp3', 'hold on')
      ..put('/music/A/._1.mp3', 'a Mac\'s twin');
    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.downloaded, 3);
    expect(run.failed, 2);
    expect(dl.calls, unorderedEquals(['/music/A/1.mp3', '/music/A/2.mp3', '/music/B/3.mp3']));
    final failed = ix.localFailed('s');
    expect(failed.map((f) => f.path), ['/music/.38 Special/Hold On.mp3', '/music/A/._1.mp3']);
    expect(failed.first.error, contains('starts with a dot'));

    // Kept at a tier it is the server's conversion, which reads the file
    // itself — and comes. So does one the tier would otherwise keep as it
    // is (an MP3 at a lower rate than the tier's: 7 bytes over a hundredth
    // of a second is 5.6 kbit/s): its original cannot come.
    srv.put('/music/.38 Special/Caught Up.mp3', 'caught!', duration: 0.01);
    srv.revision = 'r2';
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.addSubscription(
        const Subscription(server: 's', kind: RuleKind.folder, key: '/music/.38 Special', quality: 'mp3-128'));
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(run.failed, 0);
    expect(run.downloaded, 2);
    expect(dl.tiers.keys, unorderedEquals(['/music/.38 Special/Hold On.mp3', '/music/.38 Special/Caught Up.mp3']));
    String converted(String name) =>
        p.join(tmp.path, 'media-transcoded', 'mp3-128', 's', 'music', '.38 Special', name);
    expect(isTranscode(File(converted('Hold On.mp3')), 'mp3-128', 'hold on'), isTrue);
    expect(isTranscode(File(converted('Caught Up.mp3')), 'mp3-128', 'caught!'), isTrue);
    expect(ix.localFailed('s'), isEmpty);
    // Nothing left to do, and nothing given up on, in the runs after it.
    dl.calls.clear();
    for (var i = 0; i < 4; i++) {
      run = await runner().run(cfg);
      expect(run.failed, 0);
      expect(run.unchanged, 2);
    }
    expect(dl.calls, isEmpty);

    expect(isHiddenPath('/music/A/1.mp3'), isFalse);
    expect(isHiddenPath('/.library/A/1.mp3'), isFalse, reason: 'the library\'s own name is the route');
    expect(isHiddenPath('/music/...And Justice for All/1.mp3'), isTrue);
    expect(isHiddenPath('/music/A/.hidden'), isTrue);
  });

  test('a server with no room for a transcode: the rest of them wait, nothing failed, the originals go on', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/A', quality: 'mp3-128'));
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/B'));
    final one = MirrorConfig.under(tmp.path, 's', concurrency: 1);
    // The first transcode asked for is told the queue is full.
    var busy = true;
    dl.before = (path) {
      if (busy && path.startsWith('/music/A')) throw const ServerBusy();
    };
    var run = await runner().run(one);
    expect(run.error, isNull);
    expect(run.failed, 0);
    expect(run.deferred, 2, reason: 'the one that was refused and the one behind it');
    expect(dl.calls.where((c) => c.startsWith('/music/A')), hasLength(1),
        reason: 'a server that said it had no room is not asked again in that run');
    expect(run.downloaded, 1, reason: 'the original');
    expect(read('/music/B/3.mp3'), 'three');
    expect(ix.localFailed('s'), isEmpty);
    expect(ix.localFilesAll('s').map((f) => f.tries), everyElement(0));

    // The next run asks for what was left.
    busy = false;
    run = await runner().run(one);
    expect(run.deferred, 0);
    expect(run.downloaded, 2);
    expect(ix.localCount('s', state: LocalState.ok), 3);

    // A server that cannot transcode at all right now is not even asked.
    srv.put('/music/A/9.flac', 'nine');
    srv.revision = 'r2';
    dl.calls.clear();
    run = await runner().run(MirrorConfig.under(tmp.path, 's', concurrency: 1, transcodes: false));
    expect(dl.calls, isEmpty);
    expect(run.deferred, 1);
    expect(run.failed, 0);
    expect(ix.localCount('s', state: LocalState.ok), 3, reason: 'what is here stays');
  });

  test('transcodes are asked for a few at a time, whatever the pool\'s size', () async {
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    for (var i = 0; i < 12; i++) {
      srv.put('/music/T/$i.flac', 'track $i');
    }
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/T', quality: 'mp3-128'));
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.folder, key: '/music/A'));
    final slow = _SlowDownloader(srv);
    final wide = MirrorConfig.under(tmp.path, 's', concurrency: 6, transcodeConcurrency: 2);
    final run = await MirrorRunner(index: ix, manifest: manifest, downloader: slow, now: () => clock).run(wide);
    expect(run.error, isNull);
    expect(run.downloaded, 14);
    expect(slow.mostTranscodes, 2);
    expect(slow.mostAtOnce, greaterThan(2), reason: 'the originals are not held to it');
  });

  // ── found reviewing the fixes above ────────────────────────────────────

  test('copies are taken back from the trash even when there is no room to download them', () async {
    await runner().run(cfg);
    final rule = ix.subscriptionsFor('s').single.id!;
    ix.removeSubscription(rule);
    await runner().run(cfg); // all three to the trash
    ix.addSubscription(const Subscription(server: 's', kind: 'library', key: 'music'));
    dl.calls.clear();
    // The volume is full — of the very files that are about to move back.
    var run = await runner(freeSpace: (_) async => 0).run(cfg);
    expect(run.error, isNull, reason: 'moving a file back needs no room');
    expect(dl.calls, isEmpty);
    expect(run.downloaded, 3);
    expect(read('/music/B/3.mp3'), 'three');

    // One more track really has to be fetched: that one is refused, and the
    // local work of the same run still stands.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    await runner().run(cfg);
    srv.put('/music/A/4.mp3', 'four');
    srv.revision = 'r2';
    ix.addSubscription(const Subscription(server: 's', kind: 'library', key: 'music'));
    run = await runner(freeSpace: (_) async => 0).run(cfg);
    expect(run.error, contains('free space'));
    expect(dl.calls, isEmpty);
    expect(run.downloaded, 3, reason: 'the three in the trash came back all the same');
    expect(read('/music/A/1.mp3'), 'one');
    expect(File(local('/music/A/4.mp3')).existsSync(), isFalse);
  });

  test('a trash bucket that cannot be swept does not cost the run its transfers', () async {
    final stuck = Directory(p.join(cfg.trashRoot, '2026-08-01', 'music'))..createSync(recursive: true);
    File(p.join(stuck.path, 'x.mp3')).writeAsStringSync('x');
    // No write permission on the folder: its entries cannot be removed.
    Process.runSync('chmod', ['555', stuck.path]);
    addTearDown(() => Process.runSync('chmod', ['755', stuck.path]));
    final run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.downloaded, 3);
  }, skip: Platform.isWindows);

  test('writes waiting in the outbox are newer than the server\'s lists: they are not replaced, and a renamed playlist keeps its files', () async {
    final lists = _FakeLists(); // the server still has the playlist as "Mix"
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    await runner(lists: lists).run(cfg);
    expect(ix.playlists('s').single.name, 'Mix');
    ix.addSubscription(const Subscription(server: 's', kind: RuleKind.playlist, key: 'Mix'));
    var run = await runner(lists: lists).run(cfg);
    expect(run.downloaded, 1);

    // Offline: the playlist is renamed and a song is rated; both are queued.
    ix.renamePlaylist('s', 'Mix', 'Mix 2026');
    final queued = ix.enqueue('s', 'playlist-rename', {'oldName': 'Mix', 'newName': 'Mix 2026'}, created: 1);
    ix.setRating('s', '/music/B/3.mp3', 10);
    // A run reaches the server before the queued writes do.
    run = await runner(lists: lists).run(cfg);
    expect(run.trashed, 0, reason: 'the rule follows the name this device has');
    expect(ix.playlists('s').single.name, 'Mix 2026');
    expect(ix.rated('s').map((t) => t.path), contains('/music/B/3.mp3'));
    expect(read('/music/A/1.mp3'), 'one');

    // The outbox has emptied (the app replayed it): the lists are the
    // server's again from the next run on.
    ix.outboxDone(queued);
    await runner(lists: lists).run(cfg);
    expect(ix.playlists('s').single.name, 'Mix');
    expect(ix.rated('s').single.path, '/music/A/2.mp3');
  });

  test('a rename never writes over a file sitting at the new path', () async {
    await runner().run(cfg);
    final moved = srv.files.remove('/music/A/2.mp3')!;
    srv.files['/music/C/2.mp3'] = moved;
    srv.ids['/music/C/2.mp3'] = srv.nextId++;
    srv.revision = 'r2';
    // Something the app never recorded is already there — the user's.
    File(local('/music/C/2.mp3'))
      ..createSync(recursive: true)
      ..writeAsStringSync('mine');
    var run = await runner().run(cfg);
    expect(run.error, isNull);
    expect(run.renamed, 0);
    expect(read('/music/C/2.mp3'), 'two');
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'C', '2.mp3')).readAsStringSync(), 'mine',
        reason: 'moved aside, not destroyed');
    expect(ix.localFile('s', '/music/C/2.mp3')!.origin, LocalOrigin.manual,
        reason: 'what replaced the user\'s file stays the user\'s');
    // The copy under the old path is let go like any file the server dropped.
    run = await runner().run(cfg);
    expect(ix.localFile('s', '/music/A/2.mp3'), isNull);
    expect(File(local('/music/A/2.mp3')).existsSync(), isFalse);

    // A file there that IS the server's is simply taken as the copy.
    final again = srv.files.remove('/music/B/3.mp3')!;
    srv.files['/music/D/3.mp3'] = again;
    srv.ids['/music/D/3.mp3'] = srv.nextId++;
    srv.revision = 'r3';
    File(local('/music/D/3.mp3'))
      ..createSync(recursive: true)
      ..writeAsStringSync('three');
    dl.calls.clear();
    run = await runner().run(cfg);
    expect(dl.calls, isEmpty);
    expect(run.renamed, 0);
    expect(ix.localFile('s', '/music/D/3.mp3')!.state, LocalState.ok);
  });

  test('an older version of the same size in the trash is not taken back for the current file', () async {
    // Files too large for the server's hash to be a whole-file one (here:
    // any file): the size alone cannot tell two versions apart.
    MirrorRunner r() => MirrorRunner(
        index: ix, manifest: manifest, downloader: dl, now: () => clock, fullHashMaxBytes: 1);
    await r().run(cfg);
    srv.put('/music/A/1.mp3', 'uno', mtime: 1700000090000); // same size, new bytes
    srv.revision = 'r2';
    var run = await r().run(cfg);
    expect(run.replaced, 1);
    expect(File(p.join(cfg.trashRoot, '2026-09-12', 'music', 'A', '1.mp3')).readAsStringSync(), 'one');

    // The current copy disappears; the trash still holds the old version.
    File(local('/music/A/1.mp3')).deleteSync();
    dl.calls.clear();
    run = await r().run(cfg);
    expect(dl.calls, ['/music/A/1.mp3'], reason: 'fetched, not resurrected from an old version');
    expect(read('/music/A/1.mp3'), 'uno');

    // A trashed copy that carries the server's current stamp is taken back.
    ix.removeSubscription(ix.subscriptionsFor('s').single.id!);
    await r().run(cfg);
    ix.addSubscription(const Subscription(server: 's', kind: 'library', key: 'music'));
    dl.calls.clear();
    run = await r().run(cfg);
    expect(dl.calls, isEmpty);
    expect(read('/music/A/1.mp3'), 'uno');
  });

  test('a run asked to stop before its transfers ends without walking the rest of the manifest', () async {
    final run = await runner().run(cfg, isCancelled: () => true);
    expect(run.error, isNull);
    expect(manifest.calls, 1, reason: 'the second page was never asked for');
    expect(dl.calls, isEmpty);
    expect(ix.meta('s', 'revision'), isNull, reason: 'a half walk is not a revision');
    // The next run starts over and completes.
    expect((await runner().run(cfg)).downloaded, 3);
  });

  test('a copy in a folder that is not the mirror\'s is checked where it is and never written to', () async {
    final elsewhere = File(p.join(tmp.path, 'nas', 'music', 'A', '1.mp3'))
      ..createSync(recursive: true)
      ..writeAsStringSync('one');
    final stamp = DateTime(2020, 1, 2);
    elsewhere.setLastModifiedSync(stamp);
    ix.upsertLocal(LocalFile(server: 's', path: '/music/A/1.mp3', localPath: elsewhere.path,
        state: LocalState.ok, origin: LocalOrigin.external, size: 3));
    final run = await runner().run(cfg);
    expect(dl.calls, isNot(contains('/music/A/1.mp3')));
    expect(run.downloaded, 2);
    final row = ix.localFile('s', '/music/A/1.mp3')!;
    expect(row.origin, LocalOrigin.external);
    expect(p.equals(row.localPath, elsewhere.path), isTrue);
    expect(elsewhere.lastModifiedSync(), stamp, reason: 'not even its mtime is touched');
    expect(File(local('/music/A/1.mp3')).existsSync(), isFalse);
  });

  test('ManifestPage.fromJson reads the shipped shape', () {
    final page = ManifestPage.fromJson({
      'revision': '1:9:9:1:0',
      'scanning': false,
      'next': 5,
      'entries': [
        {'filepath': 'music/a.mp3', 'id': 5, 'file-size': 10, 'modified': 1, 'hash': 'h',
          'metadata': {'title': 'A', 'genres': []}},
      ],
    });
    expect(page.revision, '1:9:9:1:0');
    expect(page.next, 5);
    expect(page.entries.single.path, '/music/a.mp3');
    expect(page.entries.single.title, 'A');
    expect(ManifestPage.fromJson({'revision': 'x', 'next': null}).entries, isEmpty);
  });
}

class _FakeLists implements LibraryListsClient {
  int calls = 0;
  int userListCalls = 0;
  bool failPlaylists = false;
  bool failAlbums = false;
  @override
  Future<List<AlbumRow>> albums() async {
    calls++;
    if (failAlbums) throw const SocketException('no albums');
    return const [AlbumRow(name: 'Alpha', albumArtist: 'Zed', year: 2001)];
  }

  @override
  Future<List<String>> artists() async => const ['Zed'];

  @override
  Future<Map<String, int>> genres() async {
    userListCalls++;
    return const {'Rock': 2};
  }

  @override
  Future<List<PlaylistRow>> playlists() async {
    if (failPlaylists) throw const SocketException('no playlists');
    return const [PlaylistRow(id: 'Mix', name: 'Mix', paths: ['/music/A/1.mp3'])];
  }

  @override
  Future<Map<String, int>> rated() async => const {'/music/A/2.mp3': 8};
}

class _FakeArt implements ArtClient {
  final List<String> calls = [];
  final Set<String> failFor = {};
  @override
  Future<void> fetchArt(String artFile, String destination) async {
    calls.add(artFile);
    if (failFor.contains(artFile)) throw const SocketException('no art');
    await File(destination).writeAsString('art:$artFile');
  }
}

/// The fake manifest with album-art names attached to chosen paths.
class _ArtfulManifest extends FakeManifest {
  final Map<String, String> artByPath;
  _ArtfulManifest(super.server, this.artByPath);

  @override
  Future<ManifestPage?> fetchPage({int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    final page = await super.fetchPage(cursor: cursor, limit: limit, ifNoneMatch: ifNoneMatch);
    if (page == null) return null;
    return ManifestPage(revision: page.revision, scanning: page.scanning, next: page.next,
        entries: [
          for (final t in page.entries)
            RemoteTrack(id: t.id, path: t.path, size: t.size, modified: t.modified, hash: t.hash,
                hashV: t.hashV, title: t.title, art: artByPath[t.path]),
        ]);
  }
}

/// Serves the fake server's manifest but keeps advertising [hash] for
/// [path] — the client's checksum check must catch the mismatch.
class _LyingManifest extends FakeManifest {
  final String path;
  final String hash;
  _LyingManifest(super.server, this.path, this.hash);

  @override
  Future<ManifestPage?> fetchPage({int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    final page = await super.fetchPage(cursor: cursor, limit: limit, ifNoneMatch: ifNoneMatch);
    if (page == null) return null;
    return ManifestPage(revision: page.revision, scanning: page.scanning, next: page.next,
        entries: [
          for (final t in page.entries)
            t.path == path
                ? RemoteTrack(id: t.id, path: t.path, size: t.size, modified: t.modified, hash: hash, hashV: t.hashV)
                : t,
        ]);
  }
}

/// The fake manifest with other lengths than the server's own for some
/// paths: what a scanner that misjudged a file says.
/// A server that cannot be reached.
class _DeadManifest implements ManifestClient {
  @override
  Future<ManifestPage?> fetchPage({int? cursor, int limit = 2000, String? ifNoneMatch}) async =>
      throw const SocketException('unreachable');
}

class _LengthManifest extends FakeManifest {
  final Map<String, double> seconds;
  _LengthManifest(super.server, this.seconds);

  @override
  Future<ManifestPage?> fetchPage({int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    final page = await super.fetchPage(cursor: cursor, limit: limit, ifNoneMatch: ifNoneMatch);
    if (page == null) return null;
    return ManifestPage(revision: page.revision, scanning: page.scanning, next: page.next, entries: [
      for (final t in page.entries)
        RemoteTrack(
            id: t.id, path: t.path, size: t.size, modified: t.modified, hash: t.hash, hashV: t.hashV,
            title: t.title, album: t.album, artist: t.artist,
            duration: seconds[t.path] ?? t.duration),
    ]);
  }
}

/// A server whose transcodes are not audio at all (an error page, say).
class _JunkTranscodes extends FakeDownloader {
  _JunkTranscodes(super.server);

  @override
  Future<void> download(String path, String destination,
      {bool requiresWiFi = false, Tier? tier, int? modified}) async {
    if (tier == null) return super.download(path, destination, requiresWiFi: requiresWiFi, modified: modified);
    await File(destination).writeAsString('<html>502 Bad Gateway</html>');
  }
}

/// Takes its time, and counts how many transfers — and how many of them
/// transcodes — are under way at once.
class _SlowDownloader extends FakeDownloader {
  int _all = 0, _transcodes = 0;
  int mostAtOnce = 0, mostTranscodes = 0;
  _SlowDownloader(super.server);

  @override
  Future<void> download(String path, String destination,
      {bool requiresWiFi = false, Tier? tier, int? modified}) async {
    _all++;
    if (tier != null) _transcodes++;
    if (_all > mostAtOnce) mostAtOnce = _all;
    if (_transcodes > mostTranscodes) mostTranscodes = _transcodes;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await super.download(path, destination,
          requiresWiFi: requiresWiFi, tier: tier, modified: modified);
    } finally {
      _all--;
      if (tier != null) _transcodes--;
    }
  }
}
