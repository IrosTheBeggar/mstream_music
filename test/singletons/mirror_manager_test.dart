import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;

import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/library_index.dart';
import 'package:mstream_music/singletons/mirror_manager.dart';
import 'package:mstream_music/singletons/outbox.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/util/local_copy.dart';

import '../../packages/library_mirror/test/audio_fixtures.dart';

/// A server's library as the manifest lists it: data path → (body, album).
class _Library implements ManifestClient {
  final Map<String, (String, String)> files;
  String revision = 'r1';
  int calls = 0;

  /// While set, every request waits here: a run held in its first phase.
  Completer<void>? gate;

  /// The server cannot be reached.
  bool down = false;
  _Library(this.files);

  @override
  Future<ManifestPage?> fetchPage(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    calls++;
    await gate?.future;
    if (down) throw const SocketException('unreachable');
    if (ifNoneMatch == revision) return null;
    var id = 0;
    return ManifestPage(revision: revision, scanning: false, next: null, entries: [
      for (final e in files.entries)
        RemoteTrack(
            id: ++id,
            path: e.key,
            size: utf8.encode(e.value.$1).length,
            modified: 1700000000000,
            album: e.value.$2),
    ]);
  }
}

void main() {
  group('ServerManifestClient', () {
    final server = Server('http://h:1', null, null, 'jwt-1', 'home');

    ServerManifestClient client(http.Response Function(http.Request) handle) =>
        ServerManifestClient(server, client: () => MockClient((r) async => handle(r)));

    test('sends the token, the quoted If-None-Match and the paging body', () async {
      late http.Request seen;
      final c = client((r) {
        seen = r;
        return http.Response(jsonEncode({'revision': 'r2', 'scanning': false, 'next': null,
          'entries': [{'filepath': 'music/a.mp3', 'id': 1, 'metadata': {'title': 'A'}}]}), 200);
      });
      final page = await c.fetchPage(cursor: 7, limit: 50, ifNoneMatch: 'r1');
      expect(seen.url.path, '/api/v1/sync/manifest');
      expect(seen.headers['x-access-token'], 'jwt-1');
      expect(seen.headers['If-None-Match'], '"r1"');
      expect(jsonDecode(seen.body), {'cursor': 7, 'limit': 50});
      expect(page!.revision, 'r2');
      expect(page.entries.single.path, '/music/a.mp3');
      expect(page.entries.single.title, 'A');
    });

    test('a 304 is null and the first page omits the cursor', () async {
      late http.Request seen;
      final c = client((r) {
        seen = r;
        return http.Response('', 304);
      });
      expect(await c.fetchPage(ifNoneMatch: 'r1'), isNull);
      expect(jsonDecode(seen.body), {'limit': 2000});
    });

    test('any other status throws', () async {
      final c = client((_) => http.Response('nope', 500));
      expect(c.fetchPage(), throwsA(isA<HttpException>()));
    });

    test('a page handed over as it came: the same request, the bytes of the answer', () async {
      // What a run on its worker asks for: the parsing is done there.
      late http.Request seen;
      final c = client((r) {
        seen = r;
        return http.Response.bytes(
            utf8.encode(jsonEncode({'revision': 'r2', 'scanning': false, 'next': 9,
              'entries': [{'filepath': 'music/ä/Ünïcode – 1.mp3', 'id': 1, 'metadata': {'title': 'Ünïcode'}}]})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      });
      final body = await c.fetchPageBody(cursor: 7, limit: 50, ifNoneMatch: 'r1');
      expect(seen.url.path, '/api/v1/sync/manifest');
      expect(seen.headers['x-access-token'], 'jwt-1');
      expect(seen.headers['If-None-Match'], '"r1"');
      expect(jsonDecode(seen.body), {'cursor': 7, 'limit': 50});
      final page = ManifestPage.fromBody(body!);
      expect(page.revision, 'r2');
      expect(page.next, 9);
      expect(page.entries.single.path, '/music/ä/Ünïcode – 1.mp3');
      expect(page.entries.single.title, 'Ünïcode');

      expect(await client((_) => http.Response('', 304)).fetchPageBody(ifNoneMatch: 'r2'), isNull);
      expect(client((_) => http.Response('nope', 500)).fetchPageBody(),
          throwsA(isA<HttpException>()));
    });
  });

  group('MirrorManager rules', () {
    late Directory tmp;
    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('mirror_manager_');
      await LibraryIndexManager().open(path: p.join(tmp.path, 'index.db'));
    });
    tearDown(() {
      LibraryIndexManager().close();
      try {
        tmp.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('keep-full-copy toggles a library rule and publishes a status', () async {
      final s = Server('http://h:1', null, null, null, 'home');
      final m = MirrorManager();
      expect(m.keepsFullCopy(s, 'music'), isFalse);
      expect(m.hasRules(s), isFalse);

      // syncAvailable is unset, so the sync the toggle kicks off returns early.
      m.setKeepFullCopy(s, 'music', true);
      expect(m.keepsFullCopy(s, 'music'), isTrue);
      expect(m.hasRules(s), isTrue);
      final rule = LibraryIndexManager().index!.subscriptionsFor('home').single;
      expect(rule.kind, 'library');
      expect(rule.key, 'music');
      expect(m.statusFor(s)!.files, 0);
      expect(m.statusFor(s)!.running, isFalse);

      m.setKeepFullCopy(s, 'music', false);
      expect(m.keepsFullCopy(s, 'music'), isFalse);
      expect(LibraryIndexManager().index!.subscriptionsFor('home'), isEmpty);
      expect(await m.sync(s), isNull, reason: 'no sync flag → no run');
    });

    test('album / artist rules: keepsRule, setRule, canKeep', () {
      final s = Server('http://h:1', null, null, null, 'home');
      final m = MirrorManager();
      expect(m.canKeep(s), isFalse, reason: 'no sync flag');
      s.syncAvailable = true;
      expect(m.canKeep(s), isTrue);
      // Back to "unknown" so the sync a toggle kicks off returns early.
      s.syncAvailable = null;
      m.setRule(s, RuleKind.album, 'Be Somebody', true);
      m.setRule(s, RuleKind.artist, 'Icarus', true);
      expect(m.keepsRule(s, RuleKind.album, 'Be Somebody'), isTrue);
      expect(m.keepsRule(s, RuleKind.album, 'Other'), isFalse);
      expect(m.keepsFullCopy(s, 'music'), isFalse);
      final rules = LibraryIndexManager().index!.subscriptionsFor('home');
      expect(rules.map((r) => (r.kind, r.key)),
          [(RuleKind.album, 'Be Somebody'), (RuleKind.artist, 'Icarus')]);
      m.setRule(s, RuleKind.album, 'Be Somebody', false);
      expect(LibraryIndexManager().index!.subscriptionsFor('home').single.kind,
          RuleKind.artist);
    });

    test('playlist rule, rated threshold and the entity list', () {
      final s = Server('http://h:1', null, null, null, 'home');
      final m = MirrorManager();
      m.setRule(s, RuleKind.playlist, 'Mix', true);
      m.setRule(s, RuleKind.album, 'Alpha', true);
      expect(m.entityRules(s).map((r) => (r.kind, r.key)),
          [(RuleKind.playlist, 'Mix'), (RuleKind.album, 'Alpha')]);
      expect(m.ratedThreshold(s), isNull);
      m.setRatedThreshold(s, 8);
      expect(m.ratedThreshold(s), 8);
      m.setRatedThreshold(s, 10);
      expect(m.ratedThreshold(s), 10, reason: 'one rated rule, replaced');
      final ix = LibraryIndexManager().index!;
      expect(ix.subscriptionsFor('home').where((r) => r.kind == RuleKind.rated),
          hasLength(1));
      expect(m.entityRules(s), hasLength(2), reason: 'rated is not an entity');
      m.setRatedThreshold(s, null);
      expect(m.ratedThreshold(s), isNull);
      m.setRule(s, RuleKind.playlist, 'Mix', false);
      expect(m.entityRules(s).single.key, 'Alpha');
      m.setRule(s, RuleKind.folder, '/music/Live', true);
      expect(m.entityRules(s).map((r) => (r.kind, r.key)),
          [(RuleKind.album, 'Alpha'), (RuleKind.folder, '/music/Live')]);
    });

    test('folderRuleKey: leading slash on, trailing slash off', () {
      expect(folderRuleKey('music/Live'), '/music/Live');
      expect(folderRuleKey('/music/Live/'), '/music/Live');
      expect(folderRuleKey('/'), '/');
      expect(folderRuleKey(''), '/');
    });

    test('kept quality: new entity rules take it, existing ones are re-keyed, library rules stay original', () {
      final s = Server('http://h:1', null, null, null, 'home');
      final m = MirrorManager();
      final ix = LibraryIndexManager().index!;
      m.setKeepFullCopy(s, 'music', true);
      m.setRule(s, RuleKind.album, 'Alpha', true);
      m.setRatedThreshold(s, 8);
      expect(ix.subscriptionsFor('home').map((r) => r.quality), everyElement('original'));

      m.setKeepQuality(s, 'opus-96');
      expect(s.mirrorQuality, 'opus-96');
      expect({for (final r in ix.subscriptionsFor('home')) '${r.kind}:${r.key}': r.quality},
          {'library:music': 'original', 'album:Alpha': 'opus-96', 'rated:8': 'opus-96'});
      m.setRule(s, RuleKind.artist, 'Ann', true);
      expect(ix.subscriptionsFor('home').last.quality, 'opus-96');
      expect(m.keepsRule(s, RuleKind.album, 'Alpha'), isTrue, reason: 'quality-blind');
      expect(m.ratedThreshold(s), 8);
      expect(m.entityRules(s), hasLength(2));

      m.setKeepQuality(s, 'flac');
      expect(s.mirrorQuality, 'opus-96', reason: 'not a tier: ignored');
      m.setKeepQuality(s, 'original');
      expect(ix.subscriptionsFor('home').map((r) => r.quality), everyElement('original'));
      expect(ix.subscriptionsFor('home'), hasLength(4));
      m.setRule(s, RuleKind.album, 'Alpha', false);
      expect(m.keepsRule(s, RuleKind.album, 'Alpha'), isFalse);
    });
  });

  group('MirrorManager rules, seen from another connection', () {
    late Directory tmp;
    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('mirror_manager_');
      await LibraryIndexManager().open(path: p.join(tmp.path, 'index.db'));
    });
    tearDown(() {
      LibraryIndexManager().close();
      try {
        tmp.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('a change of quality or of the rated threshold lands as one commit', () async {
      // A run reads the rules through a connection of its own, on a worker.
      // Between an old rule's removal and its successor's arrival it would
      // find neither — and send every copy only that rule keeps to the trash.
      final s = Server('http://h:1', null, null, null, 'home');
      final m = MirrorManager();
      final ix = LibraryIndexManager().index!;
      m.setRule(s, RuleKind.album, 'Alpha', true);
      m.setRule(s, RuleKind.artist, 'Ann', true);
      m.setRule(s, RuleKind.playlist, 'Mix', true);
      m.setRatedThreshold(s, 8);
      var commits = 0;
      final sub = ix.commits.listen((_) => commits++);
      addTearDown(sub.cancel);
      Future<int> committed() async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        final n = commits;
        commits = 0;
        return n;
      }

      await committed();
      m.setKeepQuality(s, 'opus-96');
      expect(await committed(), 1, reason: 'four rules, re-keyed one commit at a time');
      expect(ix.subscriptionsFor('home').map((r) => r.quality), everyElement('opus-96'));
      m.setRatedThreshold(s, 9);
      expect(await committed(), 1, reason: 'the old threshold went before the new one came');
      expect(m.ratedThreshold(s), 9);
      m.setRatedThreshold(s, null);
      expect(await committed(), 1);
      expect(m.ratedThreshold(s), isNull);
    });
  });

  group('MirrorManager runs', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final m = MirrorManager();
    final dirOf0 = m.downloadDirOf;
    final onWifi0 = m.onWifi;
    final transport0 = m.wifiTransport;
    final mobile0 = m.mobile;
    final ios0 = m.ios;
    final cancel0 = m.cancelTasks;
    final enqueue0 = m.enqueueTask;
    late Directory tmp;
    late Server s;
    late _Library lib;
    late List<DownloadTask> queued;
    late List<String> cancelled;
    late bool wifi;

    LibraryIndex ix() => LibraryIndexManager().index!;

    /// No run for [s] — and its last status is out. The two are a turn
    /// apart: the status follows the run by what the end of a run awaits.
    bool idle() => !m.isRunning(s) && m.statusFor(s)?.running != true;

    /// Polls until [cond] holds — the runs are real futures on real timers.
    Future<void> until(bool Function() cond, {String what = 'condition'}) async {
      for (var i = 0; i < 400; i++) {
        if (cond()) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('timed out waiting for $what');
    }

    /// The system finished a transfer: the bytes are where the task was told
    /// to put them, and the completion comes back like any other update.
    void land(DownloadTask t) {
      final uri = Uri.parse(t.url);
      final asked = Uri.decodeComponent(uri.path);
      // A task under BaseDirectory.root keeps its directory without the
      // leading separator.
      final dir = p.isAbsolute(t.directory) ? t.directory : '/${t.directory}';
      final file = File(p.join(dir, t.filename));
      if (asked.startsWith('/transcode')) {
        // The server's conversion: a real stream of the codec asked for,
        // carrying the source's bytes so a test can tell whose it is.
        final source = lib.files[asked.replaceFirst('/transcode', '')]!.$1;
        file.writeAsBytesSync(
            transcodeOf(uri.queryParameters['codec']!, ms: 3000, mark: 't:$source'));
      } else {
        file.writeAsStringSync(lib.files[asked.replaceFirst('/media', '')]!.$1);
      }
      m.onTaskUpdate(TaskStatusUpdate(t, TaskStatus.complete));
    }

    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('mirror_runs_');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              (_) async => tmp.path);
      await LibraryIndexManager().open(path: p.join(tmp.path, 'index.db'));
      s = Server('http://h:1', null, null, 'jwt', 'home')..syncAvailable = true;
      ServerManager().serverList.add(s);
      m.stopWait = const Duration(milliseconds: 200);
      lib = _Library({
        '/music/A/1.mp3': ('one', 'Alpha'),
        '/music/A/2.mp3': ('two', 'Alpha'),
        '/music/B/3.mp3': ('three', 'Beta'),
      });
      queued = [];
      cancelled = [];
      wifi = true;
      final dl = Directory(p.join(tmp.path, 'dl'))..createSync();
      m.downloadDirOf = (_) async => dl;
      m.onWifi = () async => wifi;
      m.wifiTransport = () async => wifi;
      m.mobile = true;
      m.enqueueTask = (t) async {
        queued.add(t);
        return true;
      };
      m.cancelTasks = (ids) async => cancelled.addAll(ids);
      m.clientsFor = (srv, dir) => (
            manifest: lib,
            downloader: m.downloaderFor(srv),
            lists: null,
            art: null,
            freeSpace: null,
            nameProblem: null,
          );
    });
    tearDown(() async {
      m.cancel(s);
      await m.stop(s);
      m.downloadDirOf = dirOf0;
      m.onWifi = onWifi0;
      m.wifiTransport = transport0;
      m.mobile = mobile0;
      m.ios = ios0;
      m.cancelTasks = cancel0;
      m.enqueueTask = enqueue0;
      m.clientsFor = null;
      m.stopWait = const Duration(seconds: 5);
      OutboxManager().sender = OutboxManager.post;
      await m.forget(s);
      ServerManager().serverList.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'), null);
      LibraryIndexManager().close();
      try {
        tmp.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('Wi-Fi only without Wi-Fi: the index is refreshed, nothing is handed to the system, and Wi-Fi starts it', () async {
      wifi = false;
      m.setKeepFullCopy(s, 'music', true);
      await until(() => idle() && ix().lastRun('home') != null, what: 'the held run');
      expect(queued, isEmpty, reason: 'a held transfer would sit with the system and park the run');
      expect(ix().remoteCount('home'), 3, reason: 'the manifest was still pulled');
      expect(m.statusFor(s)!.waiting, 3);
      expect(m.statusFor(s)!.failed, 0);
      expect(m.statusFor(s)!.running, isFalse);

      // Still no Wi-Fi: a connectivity change starts nothing.
      await m.onConnectivityChanged();
      expect(m.isRunning(s), isFalse);

      wifi = true;
      await m.onConnectivityChanged();
      await until(() => queued.length == 3, what: 'the transfers');
      expect(queued.every((t) => t.requiresWiFi), isTrue);
      expect(queued.every((t) => t.group == kMirrorGroup), isTrue);
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => idle(), what: 'the run to end');
      expect(m.statusFor(s)!.files, 3);
      expect(m.statusFor(s)!.waiting, 0);
      expect(File(p.join(tmp.path, 'dl', 'media', 'home', 'music', 'A', '1.mp3')).readAsStringSync(), 'one');
    });

    test('Cancel ends a run whose transfers are sitting with the system, and nothing counts as failed', () async {
      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      expect(m.isRunning(s), isTrue);
      m.cancel(s);
      await until(() => idle(), what: 'the cancelled run to end');
      expect(cancelled, unorderedEquals([for (final t in queued) t.taskId]),
          reason: 'the system is told to drop them');
      expect(ix().localFailed('home'), isEmpty);
      expect(m.statusFor(s)!.failed, 0);

      // The server is not stuck: the next run starts and fetches.
      queued.clear();
      final next = m.sync(s);
      await until(() => queued.length == 3, what: 'the next run');
      for (final t in List.of(queued)) {
        land(t);
      }
      expect((await next)!.downloaded, 3);
    });

    test('Wi-Fi lost mid-run stops it instead of leaving it parked, and its return picks it up', () async {
      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      land(queued.first);
      wifi = false;
      await m.onConnectivityChanged();
      await until(() => idle(), what: 'the run to stop');
      expect(cancelled, isNotEmpty);
      expect(m.statusFor(s)!.waiting, greaterThan(0));
      expect(ix().localFailed('home'), isEmpty);

      queued.clear();
      wifi = true;
      await m.onConnectivityChanged();
      await until(() => queued.length == 2, what: 'the rest');
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => idle(), what: 'the run to end');
      expect(m.statusFor(s)!.files, 3);
      expect(m.statusFor(s)!.waiting, 0);
    });

    test('a pin made while a run is under way is fetched by a run right after it', () async {
      m.setRule(s, RuleKind.album, 'Alpha', true);
      await until(() => queued.length == 2, what: 'Alpha\'s transfers');
      // The run read the rules when it started: Beta is not in its plan.
      m.setRule(s, RuleKind.album, 'Beta', true);
      expect(m.isRunning(s), isTrue);
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => queued.length == 3, what: 'Beta\'s transfer, in the follow-up run');
      expect(lib.calls, greaterThanOrEqualTo(2), reason: 'a second run asked the manifest');
      land(queued.last);
      await until(() => idle(), what: 'the follow-up run to end');
      expect(m.statusFor(s)!.files, 3);
      expect(ix().localFile('home', '/music/B/3.mp3')!.state, LocalState.ok);

      // An un-pin mid-run is acted on the same way, and no third run follows.
      final before = lib.calls;
      m.setRule(s, RuleKind.album, 'Beta', false);
      await until(() => idle() && ix().localFile('home', '/music/B/3.mp3') == null,
          what: 'Beta to be let go');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(m.isRunning(s), isFalse);
      expect(lib.calls, before + 1);
    });

    test('a run does its index work — and the counting for its status — through a connection of its own, not the UI\'s', () async {
      // This isolate's connection is the one the UI reads through. Every
      // call on it whose cost grows with the library is recorded: a run
      // that walked the manifest, planned or counted rows through it would
      // leave a trail here — and hold up every frame for as long on a
      // library of tens of thousands of tracks. (That the run's own
      // connection is on another isolate is the engine's test.)
      final trace = ix().bulkTrace = [];
      Future<void> ended() => until(idle, what: 'the run to end');

      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      for (final t in List.of(queued)) {
        land(t);
      }
      await ended();
      // The work was done — all of it — and the numbers came with it.
      expect(ix().remoteCount('home'), 3);
      expect(ix().localFile('home', '/music/A/1.mp3')!.state, LocalState.ok);
      final done = m.statusFor(s)!;
      expect(done.files, 3);
      expect(done.bytes, 'one'.length + 'two'.length + 'three'.length);
      expect(done.failed, 0);
      expect(done.lastRun!.downloaded, 3);

      // A run with nothing to do, the library changing under a rule, a rule
      // switched off, and the status asked for with no run at all.
      expect((await m.sync(s))!.unchanged, 3);
      lib.files.remove('/music/B/3.mp3');
      lib.revision = 'r2';
      expect((await m.sync(s))!.trashed, 1);
      expect(m.statusFor(s)!.files, 2);
      m.setKeepFullCopy(s, 'music', false);
      await until(() => idle() && m.statusFor(s)?.files == 0,
          what: 'the copy to be let go');
      await m.refreshStatus(['home']);
      expect(m.statusFor(s)!.files, 0);
      expect(m.statusFor(s)!.lastRun!.trashed, 2);

      expect(trace, isEmpty,
          reason: 'index work that grows with the library went through the '
              'UI\'s connection');
      ix().bulkTrace = null;
    });

    test('the server\'s own manifest client: pages cross to the worker as they came', () async {
      final asked = <String?>[];
      m.clientsFor = (srv, dir) => (
            manifest: ServerManifestClient(srv,
                client: () => MockClient((r) async {
                      asked.add(r.headers['If-None-Match']);
                      if (r.headers['If-None-Match'] == '"r1"') {
                        return http.Response('', 304);
                      }
                      var id = 0;
                      return http.Response.bytes(
                          utf8.encode(jsonEncode({
                            'revision': 'r1',
                            'scanning': false,
                            'next': null,
                            'entries': [
                              for (final e in lib.files.entries)
                                {
                                  'filepath': e.key.substring(1),
                                  'id': ++id,
                                  'file-size': utf8.encode(e.value.$1).length,
                                  'modified': 1700000000000,
                                  'metadata': {'title': 'Tïtle $id', 'album': e.value.$2},
                                },
                            ],
                          })),
                          200,
                          headers: {'content-type': 'application/json; charset=utf-8'});
                    })),
            downloader: m.downloaderFor(srv),
            lists: null,
            art: null,
            freeSpace: null,
            nameProblem: null,
          );
      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(idle, what: 'the run to end');
      expect(ix().remoteTrack('home', '/music/A/1.mp3')!.title, 'Tïtle 1');
      expect(ix().remoteTrack('home', '/music/B/3.mp3')!.album, 'Beta');
      expect(m.statusFor(s)!.files, 3);
      // The second run sends the revision and gets "nothing changed".
      expect((await m.sync(s))!.unchanged, 3);
      expect(asked, [null, '"r1"']);
    });

    test('a run that cannot be made is on record, and the next one runs', () async {
      // What this isolate is asked for cannot even be set up.
      var broken = true;
      final clients0 = m.clientsFor!;
      m.clientsFor = (srv, dir) =>
          broken ? throw StateError('no clients today') : clients0(srv, dir);
      expect(await m.sync(s), isNull);
      await until(() => m.statusFor(s)?.lastRun?.error != null, what: 'the failed run\'s record');
      expect(m.isRunning(s), isFalse);
      expect(m.statusFor(s)!.running, isFalse);
      expect(m.statusFor(s)!.lastRun!.error, contains('no clients today'));
      expect(ix().lastRun('home')!.error, contains('no clients today'));

      broken = false;
      final run = await m.sync(s);
      expect(run!.error, isNull);
      await until(() => m.statusFor(s)?.lastRun?.error == null, what: 'the good run\'s status');
    });

    test('the worker cannot open the index: the run fails where the user sees it, and the numbers are read here for once', () async {
      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(idle, what: 'the run to end');
      expect(m.statusFor(s)!.files, 3);

      // The index file is gone from under the app: this isolate still holds
      // it open, a worker finds nothing to open.
      for (final f in tmp.listSync().whereType<File>()) {
        if (p.basename(f.path).startsWith('index.db')) f.deleteSync();
      }
      Directory(p.join(tmp.path, 'index.db')).createSync(); // nothing can be opened here
      expect(await m.sync(s), isNull);
      await until(() => m.statusFor(s)?.lastRun?.error != null, what: 'the failed run\'s record');
      expect(m.statusFor(s)!.lastRun!.error, contains('sync worker failed'));
      expect(m.statusFor(s)!.files, 3, reason: 'read through this connection when no worker could');
      expect(m.isRunning(s), isFalse);
      Directory(p.join(tmp.path, 'index.db')).deleteSync();
    }, skip: Platform.isWindows ? 'an open file cannot be removed there' : null);

    test('on an iPhone a file its player cannot decode is kept as an MP3 stand-in, asked for as bulk work', () async {
      m.ios = true;
      s
        ..transcodeAvailable = true
        ..transcodeBulk = 2;
      lib.files['/music/A/4.opus'] = ('four', 'Alpha');
      m.setKeepFullCopy(s, 'music', true);
      // Three at a time: each is landed as it is handed over.
      var landed = 0;
      await until(() {
        while (landed < queued.length) {
          land(queued[landed++]);
        }
        return idle() && landed == 4;
      }, what: 'the four transfers');
      final converted = queued.singleWhere((t) => t.url.contains('4.opus'));
      expect(Uri.parse(converted.url).path, '/transcode/music/A/4.opus');
      expect(Uri.parse(converted.url).queryParameters,
          {'codec': 'mp3', 'bitrate': '192k', 'bulk': '1', 'token': 'jwt'});
      expect(queued.where((t) => t != converted).map((t) => Uri.parse(t.url).path),
          everyElement(startsWith('/media/')),
          reason: 'what the player plays is fetched as it is');
      expect(m.statusFor(s)!.files, 4);
      expect(m.statusFor(s)!.failed, 0);
      final dl = p.join(tmp.path, 'dl');
      final standIn = File(p.join(dl, 'media-transcoded', 'mp3-192', 'home', 'music', 'A', '4.mp3'));
      expect(carries(standIn.readAsBytesSync(), 't:four'), isTrue);
      expect(File(p.join(dl, 'media', 'home', 'music', 'A', '4.opus')).existsSync(), isFalse,
          reason: 'no copy that cannot play');
      // And it is what plays: the stand-in is found for the track's path.
      expect(s.mirrorTiers, {'mp3-192'});
      expect(playableLocalCopy(s, Directory(dl), '/music/A/4.opus', isIOS: true), standIn.path);
      // Nothing to do the next time.
      expect((await m.sync(s))!.unchanged, 4);
      expect(queued, hasLength(4));
    });

    test('a server with no room for a bulk transcode: left for later, nothing failed', () async {
      s
        ..transcodeAvailable = true
        ..transcodeBulk = 1
        ..mirrorQuality = 'mp3-128';
      ix().addSubscription(const Subscription(
          server: 'home', kind: RuleKind.album, key: 'Alpha', quality: 'mp3-128'));
      final running = m.sync(s);
      await until(() => queued.length == 1, what: 'the first transcode');
      expect(queued.single.url, contains('bulk=1'));
      // Its queue for such work is full: the downloader gives up with the
      // server's 503.
      m.onTaskUpdate(TaskStatusUpdate(queued.single, TaskStatus.failed,
          TaskHttpException('Service Unavailable', 503)));
      final run = await running;
      expect(run!.error, isNull);
      expect(run.failed, 0);
      expect(run.deferred, 2, reason: 'that one and the one behind it');
      expect(queued, hasLength(1), reason: 'the second was not asked for');
      expect(ix().localFailed('home'), isEmpty);
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.failed, 0);
      // And the screen has it to say: two files wait on the server.
      expect(m.statusFor(s)!.deferred, 2);

      // A run that could not reach the server says nothing of them: they
      // are still waiting.
      lib.down = true;
      final unreachable = await m.sync(s);
      expect(unreachable!.error, isNotNull);
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.deferred, 2);
      lib.down = false;

      // Any other failure of the same request is the file's own.
      queued.clear();
      final again = m.sync(s);
      await until(() => queued.length == 1, what: 'the transcode, asked again');
      m.onTaskUpdate(TaskStatusUpdate(queued.single, TaskStatus.failed,
          TaskHttpException('Internal Server Error', 500)));
      await until(() => queued.length == 2, what: 'the next one');
      land(queued.last);
      final second = await again;
      expect(second!.failed, 1);
      expect(second.downloaded, 1);
      expect(second.deferred, 0);
      // The server took them this time: nothing waits on it any more.
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.deferred, 0);
    });

    test('a server caught without its ffmpeg does not cost the kept quality', () async {
      // A newer server: the copy is kept at a rate only it makes.
      s
        ..transcodeAvailable = true
        ..transcodeBulk = 2
        ..transcodeBitrates = {
          'mp3': ['128k', '192k', '256k', '320k']
        }
        ..mirrorQuality = 'mp3-320';
      ix().addSubscription(const Subscription(
          server: 'home', kind: RuleKind.album, key: 'Alpha', quality: 'mp3-320'));
      final first = m.sync(s);
      await until(() => queued.length == 2, what: 'the transcodes');
      expect(queued.map((t) => Uri.parse(t.url).queryParameters['bitrate']), everyElement('320k'));
      queued.toList().forEach(land);
      expect((await first)!.downloaded, 2);

      // It restarts, and a ping lands before its ffmpeg is up.
      ServerManager().applyServerInfoForTest(s, {
        'server': '6.35.0',
        'features': {'sync': true, 'transcode': false},
        'user': {'vpaths': ['music']},
      });
      expect(s.transcodeAvailable, isFalse);
      expect(s.transcodes('mp3', 320), isTrue, reason: 'what it takes is as last heard');
      queued.clear();
      final during = await m.sync(s);
      expect(during!.error, isNull);
      expect(s.mirrorQuality, 'mp3-320');
      expect(ix().subscriptionsFor('home').map((r) => r.quality), everyElement('mp3-320'));
      expect(queued, isEmpty);
      expect(during.unchanged, 2);
      expect(during.trashed, 0);
      // Nor is the kept quality judged at all while the server cannot
      // transcode — even with nothing heard of its rates (a server object
      // from before they were kept).
      s.transcodeBitrates = null;
      final unheard = await m.sync(s);
      expect(unheard!.error, isNull);
      expect(s.mirrorQuality, 'mp3-320');
      expect(queued, isEmpty);

      // And against a server that truly does not make the rate (an older
      // one), the copy moves to the best it does make.
      ServerManager().applyServerInfoForTest(s, {
        'server': '6.30.0',
        'features': {'sync': true, 'transcode': {'defaultCodec': 'opus', 'defaultBitrate': '96k'}},
        'user': {'vpaths': ['music']},
      });
      final older = m.sync(s);
      await until(() => queued.length == 2, what: 'the transcodes at the older rate');
      expect(s.mirrorQuality, 'mp3-192');
      expect(queued.map((t) => Uri.parse(t.url).queryParameters['bitrate']), everyElement('192k'));
      queued.toList().forEach(land);
      expect((await older)!.downloaded, 2);
    });

    test('only the server\'s own word makes it busy: a request that timed out is a failed transfer', () async {
      s
        ..transcodeAvailable = true
        ..transcodeBulk = 1
        ..mirrorQuality = 'mp3-128';
      ix().addSubscription(const Subscription(
          server: 'home', kind: RuleKind.album, key: 'Alpha', quality: 'mp3-128'));
      // Every way the downloader has of saying "timed out": its limit on
      // how long one task may run (a transcode that takes too long to
      // arrive, at every run), and a server silent for too long. Taken for
      // a busy server, the first would hold back every transcode behind it
      // for good; as a failure it is counted, and given up on in its turn.
      for (final timeout in const [
        'Task timed out',
        'java.net.SocketTimeoutException: timeout',
        'java.net.SocketTimeoutException: Read timed out',
        'The request timed out.',
      ]) {
        queued.clear();
        final running = m.sync(s, trigger: 'periodic');
        await until(() => queued.length == 1, what: 'the first transcode ($timeout)');
        final first = Uri.decodeComponent(Uri.parse(queued.single.url).path);
        m.onTaskUpdate(TaskStatusUpdate(
            queued.single, TaskStatus.failed, TaskConnectionException(timeout)));
        // The run goes on to the one behind it.
        await until(() => queued.length == 2, what: 'the next transcode ($timeout)');
        m.onTaskUpdate(TaskStatusUpdate(
            queued.last, TaskStatus.failed, TaskConnectionException(timeout)));
        final run = await running;
        expect(run!.deferred, 0, reason: timeout);
        expect(run.failed, 2, reason: timeout);
        expect(first, startsWith('/transcode/'));
      }
      // Four runs in which both failed — the first let off as a run in
      // which nothing came, three counted: given up on. The fifth asks for
      // neither.
      queued.clear();
      final fifth = await m.sync(s, trigger: 'periodic');
      expect(fifth!.failed, 0);
      expect(fifth.deferred, 0);
      expect(queued, isEmpty);

      // And an original that timed out is a failed transfer, as ever.
      ix().addSubscription(const Subscription(server: 'home', kind: RuleKind.album, key: 'Beta'));
      final third = m.sync(s, trigger: 'periodic');
      await until(() => queued.length == 1, what: 'the original');
      expect(queued.single.url, contains('/media/'));
      m.onTaskUpdate(TaskStatusUpdate(queued.single, TaskStatus.failed,
          TaskConnectionException('java.net.SocketTimeoutException: timeout')));
      final last = await third;
      expect(last!.deferred, 0);
      expect(last.failed, 1);
    });

    test('a server that cannot transcode does not keep "Sync now" owed: giving up resumes', () async {
      // A tier rule on a server with no ffmpeg: every run leaves its two
      // transcodes for later. Beside it, an original that always fails.
      s
        ..transcodeAvailable = false
        ..mirrorQuality = 'mp3-128';
      ix().addSubscription(const Subscription(
          server: 'home', kind: RuleKind.album, key: 'Alpha', quality: 'mp3-128'));
      ix().addSubscription(const Subscription(server: 'home', kind: RuleKind.album, key: 'Beta'));
      Future<SyncRun?> failing(String trigger) async {
        final before = queued.length;
        final running = m.sync(s, trigger: trigger);
        await until(() => queued.length == before + 1, what: 'the original ($trigger)');
        expect(queued.last.url, contains('/media/'));
        m.onTaskUpdate(TaskStatusUpdate(queued.last, TaskStatus.failed,
            TaskHttpException('Internal Server Error', 500)));
        return running;
      }

      for (var i = 0; i < 3; i++) {
        final run = await failing('periodic');
        expect(run!.failed, 1);
        expect(run.deferred, 2);
      }
      var before = queued.length;
      expect((await m.sync(s, trigger: 'periodic'))!.failed, 0);
      expect(queued, hasLength(before), reason: 'given up on');

      // By hand: tried again, fails again — one run against it.
      expect((await failing('manual'))!.deferred, 2);
      // The timer's runs go on asking twice more, and then no longer:
      // the transcodes still waiting do not keep the user's retry alive.
      await failing('periodic');
      await failing('periodic');
      before = queued.length;
      for (var i = 0; i < 3; i++) {
        final run = await m.sync(s, trigger: 'periodic');
        expect(run!.failed, 0, reason: 'timer run ${i + 1} after giving up again');
        expect(run.deferred, 2);
      }
      expect(queued, hasLength(before));
    });

    test('"Sync now" off Wi-Fi still gets the files that were given up on their try, when Wi-Fi is back', () async {
      ix().addSubscription(const Subscription(server: 'home', kind: RuleKind.album, key: 'Beta'));
      for (var i = 0; i < 3; i++) {
        final before = queued.length;
        final running = m.sync(s, trigger: 'periodic');
        await until(() => queued.length == before + 1, what: 'the transfer');
        m.onTaskUpdate(TaskStatusUpdate(queued.last, TaskStatus.failed,
            TaskHttpException('Internal Server Error', 500)));
        expect((await running)!.failed, 1);
      }
      expect((await m.sync(s, trigger: 'periodic'))!.failed, 0, reason: 'given up on');
      expect(queued, hasLength(3));

      // Asked for by hand on cellular, with Wi-Fi only: nothing moves, and
      // the file waits for Wi-Fi like any other.
      wifi = false;
      final held = await m.sync(s);
      expect(held!.pending, 1, reason: 'counted among what waits: it will be tried');
      expect(queued, hasLength(3));

      // Wi-Fi: the run that follows is not the user's own — and makes the
      // try they asked for.
      wifi = true;
      await m.onConnectivityChanged();
      await until(() => queued.length == 4, what: 'the transfer, on Wi-Fi');
      land(queued.last);
      await until(idle, what: 'the run');
      expect(ix().localFailed('home'), isEmpty);
      expect(ix().localCount('home', state: LocalState.ok), 1);

      // Made once: a file that fails from here on is given up on again by
      // the timer's runs, with no try owed.
      lib.files['/music/B/4.mp3'] = ('four', 'Beta');
      lib.revision = 'r2';
      for (var i = 0; i < 3; i++) {
        final before = queued.length;
        final running = m.sync(s, trigger: 'periodic');
        await until(() => queued.length == before + 1, what: 'the new file\'s transfer');
        m.onTaskUpdate(TaskStatusUpdate(queued.last, TaskStatus.failed,
            TaskHttpException('Internal Server Error', 500)));
        expect((await running)!.failed, 1);
      }
      final before = queued.length;
      expect((await m.sync(s, trigger: 'periodic'))!.failed, 0);
      expect(queued, hasLength(before));
    });

    test('"Sync now" on a server with no room still owes the given-up transcodes their try', () async {
      s
        ..transcodeAvailable = true
        ..transcodeBulk = 1
        ..mirrorQuality = 'mp3-128';
      ix().addSubscription(const Subscription(
          server: 'home', kind: RuleKind.album, key: 'Beta', quality: 'mp3-128'));
      for (var i = 0; i < 3; i++) {
        final before = queued.length;
        final running = m.sync(s, trigger: 'periodic');
        await until(() => queued.length == before + 1, what: 'the transcode');
        m.onTaskUpdate(TaskStatusUpdate(queued.last, TaskStatus.failed,
            TaskHttpException('Internal Server Error', 500)));
        expect((await running)!.failed, 1);
      }
      expect((await m.sync(s, trigger: 'periodic'))!.failed, 0, reason: 'given up on');
      final before = queued.length;

      // Asked for by hand while the server's queue is full: asked, refused,
      // left for later — the try was not made.
      final byHand = m.sync(s);
      await until(() => queued.length == before + 1, what: 'the transcode, by hand');
      m.onTaskUpdate(TaskStatusUpdate(queued.last, TaskStatus.failed,
          TaskHttpException('Service Unavailable', 503)));
      expect((await byHand)!.deferred, 1);

      // The timer's next run makes it.
      final later = m.sync(s, trigger: 'periodic');
      await until(() => queued.length == before + 2, what: 'the transcode, once there is room');
      land(queued.last);
      expect((await later)!.downloaded, 1);
      expect(ix().localFailed('home'), isEmpty);
    });

    test('a stop the user asked for leaves no "waiting for the server" behind', () async {
      s
        ..transcodeAvailable = true
        ..transcodeBulk = 1
        ..mirrorQuality = 'mp3-128';
      ix().addSubscription(const Subscription(
          server: 'home', kind: RuleKind.album, key: 'Alpha', quality: 'mp3-128'));
      final busy = m.sync(s);
      await until(() => queued.length == 1, what: 'the first transcode');
      m.onTaskUpdate(TaskStatusUpdate(queued.single, TaskStatus.failed,
          TaskHttpException('Service Unavailable', 503)));
      await busy;
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.deferred, 2);

      // The next run meets the same full queue, and the user stops it in
      // that moment. What is missing now is missing because of the stop:
      // neither the note from before nor this run's own count stays.
      queued.clear();
      final stopped = m.sync(s);
      await until(() => queued.length == 1, what: 'the transcode, asked again');
      m.onTaskUpdate(TaskStatusUpdate(queued.single, TaskStatus.failed,
          TaskHttpException('Service Unavailable', 503)));
      m.cancel(s);
      final run = await stopped;
      expect(run!.deferred, greaterThan(0), reason: 'the run did meet the full queue');
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.deferred, 0);
    });

    test('a file that keeps failing is left alone by the timer\'s runs, and tried again when the user asks', () async {
      ix().addSubscription(const Subscription(server: 'home', kind: RuleKind.album, key: 'Beta'));
      Future<SyncRun?> failing(String trigger) async {
        final before = queued.length;
        final running = m.sync(s, trigger: trigger);
        await until(() => queued.length == before + 1, what: 'the transfer');
        m.onTaskUpdate(TaskStatusUpdate(queued.last, TaskStatus.failed,
            TaskHttpException('Internal Server Error', 500)));
        return running;
      }

      for (var i = 0; i < 3; i++) {
        expect((await failing('periodic'))!.failed, 1);
      }
      // Given up on: the next scheduled run does not spend the transfer.
      final quiet = await m.sync(s, trigger: 'periodic');
      expect(quiet!.failed, 0);
      expect(queued, hasLength(3));
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.failed, 1, reason: 'still listed, with its reason');

      // "Sync now" tries it once more — and this time it comes.
      final byHand = m.sync(s);
      await until(() => queued.length == 4, what: 'the transfer, by hand');
      land(queued.last);
      expect((await byHand)!.downloaded, 1);
      await until(idle, what: 'the status');
      expect(m.statusFor(s)!.failed, 0);
    });

    test('two calls in the same turn start one run; stop waits for it to end', () async {
      m.setKeepFullCopy(s, 'music', true); // the first call
      final second = m.sync(s);
      expect(await second, isNull);
      await until(() => queued.length == 3, what: 'the transfers');
      expect(lib.calls, 1);
      var stopped = false;
      final stop = m.stop(s).then((_) => stopped = true);
      await until(() => stopped, what: 'stop to return');
      await stop;
      expect(m.isRunning(s), isFalse);
    });

    test('Wi-Fi lost before the first transfer stops the run: nothing is handed over to sit with the system', () async {
      lib.gate = Completer<void>();
      m.setKeepFullCopy(s, 'music', true);
      await until(() => lib.calls == 1, what: 'the manifest request');
      // Still asking the server what it has — no transfer exists yet.
      wifi = false;
      await m.onConnectivityChanged();
      lib.gate!.complete();
      await until(() => idle(), what: 'the run to stop');
      expect(queued, isEmpty);
      expect(m.statusFor(s)!.waiting, greaterThan(0));
      expect(ix().localFailed('home'), isEmpty);

      wifi = true;
      lib.gate = null;
      await m.onConnectivityChanged();
      await until(() => queued.length == 3, what: 'the transfers, on Wi-Fi');
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => idle(), what: 'the run to end');
      expect(m.statusFor(s)!.waiting, 0);
    });

    test('Wi-Fi arriving while a held-back run is still under way is not missed', () async {
      wifi = false;
      lib.gate = Completer<void>();
      m.setKeepFullCopy(s, 'music', true);
      await until(() => lib.calls == 1, what: 'the manifest request');
      // Wi-Fi comes up mid-run; no connectivity event follows the run.
      wifi = true;
      lib.gate!.complete();
      lib.gate = null;
      await until(() => queued.length == 3, what: 'the follow-up run, with transfers');
      expect(lib.calls, greaterThanOrEqualTo(2));
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => idle(), what: 'the run to end');
      expect(m.statusFor(s)!.files, 3);
      expect(m.statusFor(s)!.waiting, 0);
    });

    test('on a wired link the system\'s Wi-Fi hold is not asked for: it would sit on every transfer', () async {
      m.wifiTransport = () async => false; // unmetered, but not Wi-Fi itself
      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      expect(queued.any((t) => t.requiresWiFi), isFalse);
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => idle(), what: 'the run to end');
    });

    test('what waits for Wi-Fi keeps waiting through a run that could not reach the server', () async {
      wifi = false;
      m.setKeepFullCopy(s, 'music', true);
      await until(() => idle() && (m.statusFor(s)?.waiting ?? 0) == 3, what: 'the held run');
      // Another Wi-Fi, from which the server cannot be reached.
      wifi = true;
      lib.down = true;
      await m.onConnectivityChanged();
      await until(() => idle() && ix().lastRun('home')?.error != null, what: 'the failed run');
      expect(m.statusFor(s)!.waiting, 3, reason: 'a run that never planned says nothing about what is left');
      // Back where it can be reached.
      lib.down = false;
      await m.onConnectivityChanged();
      await until(() => queued.length == 3, what: 'the transfers');
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => idle(), what: 'the run to end');
      expect(m.statusFor(s)!.waiting, 0);

      // A stop the user asked for leaves nothing "waiting for Wi-Fi".
      lib.files['/music/B/4.mp3'] = ('four', 'Beta');
      lib.revision = 'r2';
      queued.clear();
      final run = m.sync(s);
      await until(() => queued.length == 1, what: 'the new transfer');
      m.cancel(s);
      await run;
      expect(m.statusFor(s)!.waiting, 0);
    });

    test('writes queued offline are sent before the run reads the lists back', () async {
      final sent = <String>[];
      OutboxManager().sender = (_, e) async => sent.add('${e.op}@${lib.calls}');
      OutboxManager().enqueue(s, OutboxOp.rate, {'filepath': 'music/A/1.mp3', 'rating': 8});
      final run = await m.sync(s);
      expect(run!.error, isNull);
      expect(sent, ['rate@0'], reason: 'sent before the first request of the run');
      expect(OutboxManager().pending(s), 0);
    });

    test('a server removed while its run is winding down leaves no rows behind — unless it is back already', () async {
      lib.gate = Completer<void>();
      m.setKeepFullCopy(s, 'music', true);
      await until(() => lib.calls == 1, what: 'the manifest request');
      // Removed: its rows go at once, the run is told to stop, and the
      // caller does not wait a minute for a request to come back.
      ServerManager().serverList.remove(s);
      LibraryIndexManager().removeServer('home');
      await m.forget(s);
      expect(m.isRunning(s), isTrue, reason: 'still inside its request');
      expect(m.statusFor(s), isNull);
      // The request returns; what the run wrote meanwhile is cleared.
      ix().upsertTracks('home', [const RemoteTrack(id: 9, path: '/music/x.mp3')], 'r0');
      lib.gate!.complete();
      await until(() => idle(), what: 'the run to end');
      expect(ix().remoteCount('home'), 0);
      expect(queued, isEmpty);

      // The same, but a server of that name is configured again before the
      // old run has ended: its rows are not the old run's to clear.
      ServerManager().serverList.add(s);
      lib.gate = Completer<void>();
      final run = m.sync(s);
      // And nothing of the removed server's last run comes back with it.
      expect(m.statusFor(s)!.lastRun, isNull,
          reason: 'the dead run of a removed server is shown as this one\'s last sync');
      expect(m.statusFor(s)!.files, 0);
      await until(() => lib.calls == 2, what: 'the second manifest request');
      ServerManager().serverList.remove(s);
      await m.forget(s);
      final again = Server('http://h:1', null, null, 'jwt', 'home')..syncAvailable = true;
      ServerManager().serverList.add(again);
      ix().upsertTracks('home', [const RemoteTrack(id: 9, path: '/music/x.mp3')], 'r0');
      lib.gate!.complete();
      await run;
      expect(ix().remoteCount('home'), 1);
      ServerManager().serverList.remove(again);
      ServerManager().serverList.add(s);
    });

    test('a connected server is never kept, whatever it says about itself', () async {
      final peer = Server('federated://home/7', null, null, null, 'peer-den')
        ..federationParent = 'home'
        ..federationPeerId = 7
        ..parentServer = s;
      // A peer on 6.27+ reports the manifest for ITSELF; the federation
      // allowlist does not carry it.
      ServerManager().applyServerInfoForTest(peer, {
        'server': '6.30.0',
        'features': {'sync': true},
        'user': {'vpaths': ['music']},
      });
      expect(peer.syncAvailable, isFalse);
      peer.syncAvailable = true; // even a stale stored flag offers nothing
      expect(m.canKeep(peer), isFalse);
      expect(await m.sync(peer), isNull);
      expect(lib.calls, 0);
      expect(m.canKeep(s), isTrue);
    });

    test('a removed server leaves nothing behind that only it could reach', () async {
      final dl = p.join(tmp.path, 'dl');
      File touch(String rel) => File(p.join(dl, rel))
        ..createSync(recursive: true)
        ..writeAsStringSync('x');
      final mine = [
        touch('media/home/music/A/1.mp3'),
        touch('media-transcoded/opus-96/home/music/A/1.ogg'),
        touch('media-transcoded/mp3-128/home/music/A/1.mp3'),
        touch('.mstream-trash/home/2026-09-12/music/A/old.mp3'),
        touch('.mstream-tmp/home/abc.part'),
      ];
      final others = [
        touch('media/other/music/A/1.mp3'),
        touch('media-transcoded/opus-96/other/music/A/1.ogg'),
        touch('.mstream-trash/other/2026-09-12/x.mp3'),
      ];
      // Unticked: the synced music stays — downloads and transcoded copies
      // alike — and only what the copy kept for itself goes (its trash and
      // its partials).
      await m.deleteFiles(s, downloads: false);
      expect(mine.map((f) => f.existsSync()), [true, true, true, false, false]);
      expect(others.every((f) => f.existsSync()), isTrue);
      // Ticked: the music too — and still nobody else's.
      await m.deleteFiles(s, downloads: true);
      expect(mine.any((f) => f.existsSync()), isFalse);
      expect(others.every((f) => f.existsSync()), isTrue);
      // A name that is not a folder name deletes nothing at all.
      for (final bad in ['', '.', '..', '../other', 'a/b']) {
        await m.deleteFiles(Server('http://x', null, null, null, bad), downloads: true);
      }
      expect(others.every((f) => f.existsSync()), isTrue);
      expect(Directory(p.join(dl, 'media')).existsSync(), isTrue);
    });
  });

  test('the qualities offered on iOS leave out what AVPlayer cannot decode', () {
    expect(MirrorManager.qualitiesFor(isIOS: false),
        ['original', 'mp3-192', 'mp3-128', 'opus-128', 'opus-96', 'opus-64', 'aac-128']);
    final ios = MirrorManager.qualitiesFor(isIOS: true);
    expect(ios, ['original', 'mp3-192', 'mp3-128', 'aac-128']);
    expect(ios.any((q) => q.startsWith('opus')), isFalse);
  });

  group('what the server\'s /transcode takes', () {
    Server pinged(Map<String, dynamic>? transcode) {
      final s = Server('http://h:1', null, null, 'jwt', 'home');
      ServerManager().applyServerInfoForTest(s, {
        'server': '6.35.0',
        'features': {'sync': true, 'transcode': transcode ?? false},
        'user': {'vpaths': ['music']},
      });
      return s;
    }

    const newer = {
      'defaultCodec': 'opus',
      'defaultBitrate': '96k',
      'codecs': {
        'mp3': {'bitrates': ['64k', '96k', '128k', '192k', '256k', '320k'], 'sampleRates': [44100, 48000]},
        'opus': {'bitrates': ['64k', '96k', '128k', '192k']},
        'aac': {'bitrates': ['64k', '96k', '128k', '192k']},
      },
      'bulk': {'concurrency': 2},
    };

    test('a newer server lists its rates and takes bulk work; an older one says neither', () {
      final s = pinged(newer);
      expect(s.transcodeAvailable, isTrue);
      expect(s.transcodeBulk, 2);
      expect(s.transcodes('mp3', 320), isTrue);
      expect(s.transcodes('opus', 320), isFalse, reason: 'Opus stops at 192k');
      expect(s.transcodes('flac', 128), isFalse, reason: 'a codec it does not list');
      // The two survive a restart, like the rest of what a ping says.
      final back = Server.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
      expect(back.transcodeBulk, 2);
      expect(back.transcodes('mp3', 256), isTrue);
      expect(back.transcodeOptionsKey, s.transcodeOptionsKey);

      final older = pinged({'defaultCodec': 'opus', 'defaultBitrate': '96k'});
      expect(older.transcodeAvailable, isTrue);
      expect(older.transcodeBulk, isNull);
      expect(older.transcodeBitrates, isNull);
      expect(older.transcodes('mp3', 192), isTrue, reason: 'the four every server takes');
      expect(older.transcodes('mp3', 320), isFalse);
      expect(older.transcodeOptionsKey, isNot(s.transcodeOptionsKey));

      // No ffmpeg right now (it is still starting, or its set-up failed):
      // the server cannot transcode — and what it takes when it can stays
      // as last heard, so nothing kept at one of its rates is taken for a
      // rate it does not make.
      ServerManager().applyServerInfoForTest(s, {
        'server': '6.35.0',
        'features': {'sync': true, 'transcode': false},
        'user': {'vpaths': ['music']},
      });
      expect(s.transcodeAvailable, isFalse);
      expect(s.transcodeBulk, 2);
      expect(s.transcodes('mp3', 320), isTrue);
      // It answers again, as an older server would: that is heard.
      ServerManager().applyServerInfoForTest(s, {
        'server': '6.30.0',
        'features': {'sync': true, 'transcode': {'defaultCodec': 'opus', 'defaultBitrate': '96k'}},
        'user': {'vpaths': ['music']},
      });
      expect(s.transcodeAvailable, isTrue);
      expect(s.transcodeBulk, isNull);
      expect(s.transcodes('mp3', 320), isFalse);
      // Shapes a fork might send instead never throw.
      expect(pinged({'codecs': 'yes', 'bulk': true}).transcodeBulk, isNull);
      expect(pinged({'codecs': {'mp3': ['320k']}, 'bulk': {'concurrency': 0}}).transcodes('mp3', 320), isFalse);
    });

    test('a kept quality the server does not make falls to the closest one it offers', () {
      final older = pinged({'defaultCodec': 'opus', 'defaultBitrate': '96k'});
      String closest(Server s, String kept, {bool isIOS = false}) =>
          MirrorManager.closestQuality(s, Tier.parse(kept)!, isIOS: isIOS);
      expect(closest(older, 'mp3-320'), 'mp3-192');
      expect(closest(older, 'mp3-256'), 'mp3-192');
      // Nothing of its codec at or below it: the lowest above.
      final high = pinged({'codecs': {'opus': {'bitrates': ['96k', '128k']}, 'mp3': {'bitrates': ['320k']}}});
      expect(closest(high, 'opus-64'), 'opus-96');
      expect(closest(high, 'mp3-128'), 'mp3-320');
      // Nothing of its codec at all: the files as they are.
      expect(closest(high, 'aac-128'), Quality.original);
      // Only what is offered on this device: no Opus tier on an iPhone.
      expect(closest(high, 'opus-64', isIOS: true), Quality.original);
    });

    test('the rates offered follow the server, and the stand-in is the best MP3 it makes', () {
      final s = pinged(newer);
      expect(MirrorManager.qualitiesFor(isIOS: false, server: s),
          ['original', 'mp3-320', 'mp3-256', 'mp3-192', 'mp3-128', 'opus-128', 'opus-96', 'opus-64', 'aac-128']);
      expect(MirrorManager.qualitiesFor(isIOS: true, server: s),
          ['original', 'mp3-320', 'mp3-256', 'mp3-192', 'mp3-128', 'aac-128']);
      final older = pinged({'defaultCodec': 'opus', 'defaultBitrate': '96k'});
      expect(MirrorManager.qualitiesFor(isIOS: false, server: older), isNot(contains('mp3-320')));

      // Only an iPhone's player leaves anything out.
      expect(MirrorManager.deviceFor(s, isIOS: false).unplayable, isEmpty);
      expect(MirrorManager.deviceFor(s, isIOS: false).standIn, isNull);
      final iphone = MirrorManager.deviceFor(s, isIOS: true);
      expect(iphone.standIn, 'mp3-320');
      expect(iphone.plays('/music/a.flac'), isTrue);
      expect(iphone.plays('/music/a.opus'), isFalse);
      expect(iphone.plays('/music/a.OGG'), isFalse);
      expect(MirrorManager.deviceFor(older, isIOS: true).standIn, 'mp3-192');
      // A server that makes no MP3 has nothing to stand in.
      final noMp3 = pinged({'codecs': {'opus': {'bitrates': ['96k', '128k']}}});
      expect(MirrorManager.deviceFor(noMp3, isIOS: true).standIn, isNull);
      expect(tierPlayable(iphone.standIn!, isIOS: true), isTrue);
    });
  });

  group('Server library-copy settings', () {
    const base = {'url': 'u', 'username': null, 'password': null, 'jwt': null, 'localname': 'l'};

    test('defaults: 30 days, Wi-Fi only, sync flag unknown, original quality', () {
      final s = Server.fromJson(Map.of(base));
      expect(s.mirrorRetentionDays, 30);
      expect(s.mirrorWifiOnly, isTrue);
      expect(s.syncAvailable, isNull);
      expect(s.mirrorQuality, 'original');
      expect(s.mirrorTiers, isEmpty);
    });

    test('round-trips', () {
      final s = Server.fromJson({...base, 'mirrorRetentionDays': 0, 'mirrorWifiOnly': false,
        'syncAvailable': true, 'mirrorQuality': 'opus-96'});
      final back = Server.fromJson(s.toJson());
      expect(back.mirrorRetentionDays, 0);
      expect(back.mirrorWifiOnly, isFalse);
      expect(back.syncAvailable, isTrue);
      expect(back.mirrorQuality, 'opus-96');
    });

    test('junk values fall back to the defaults', () {
      final s = Server.fromJson({...base, 'mirrorRetentionDays': 'x', 'mirrorWifiOnly': 3,
        'syncAvailable': 'yes', 'mirrorQuality': 5});
      expect(s.mirrorRetentionDays, 30);
      expect(s.mirrorWifiOnly, isTrue);
      expect(s.syncAvailable, isNull);
      expect(s.mirrorQuality, 'original');
    });
  });
}
