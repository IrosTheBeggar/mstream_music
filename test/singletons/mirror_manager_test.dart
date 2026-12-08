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

  group('MirrorManager runs', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final m = MirrorManager();
    final dirOf0 = m.downloadDirOf;
    final onWifi0 = m.onWifi;
    final transport0 = m.wifiTransport;
    final mobile0 = m.mobile;
    final cancel0 = m.cancelTasks;
    final enqueue0 = m.enqueueTask;
    late Directory tmp;
    late Server s;
    late _Library lib;
    late List<DownloadTask> queued;
    late List<String> cancelled;
    late bool wifi;

    LibraryIndex ix() => LibraryIndexManager().index!;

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
      final path = Uri.decodeComponent(Uri.parse(t.url).path)
          .replaceFirst('/media', '');
      // A task under BaseDirectory.root keeps its directory without the
      // leading separator.
      final dir = p.isAbsolute(t.directory) ? t.directory : '/${t.directory}';
      File(p.join(dir, t.filename)).writeAsStringSync(lib.files[path]!.$1);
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
      m.runnerFor = (srv, index, dir) => MirrorRunner(
          index: index, manifest: lib, downloader: m.downloaderFor(srv));
    });
    tearDown(() async {
      m.cancel(s);
      await m.stop(s);
      m.downloadDirOf = dirOf0;
      m.onWifi = onWifi0;
      m.wifiTransport = transport0;
      m.mobile = mobile0;
      m.cancelTasks = cancel0;
      m.enqueueTask = enqueue0;
      m.runnerFor = null;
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
      await until(() => !m.isRunning(s) && ix().lastRun('home') != null, what: 'the held run');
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
      await until(() => !m.isRunning(s), what: 'the run to end');
      expect(m.statusFor(s)!.files, 3);
      expect(m.statusFor(s)!.waiting, 0);
      expect(File(p.join(tmp.path, 'dl', 'media', 'home', 'music', 'A', '1.mp3')).readAsStringSync(), 'one');
    });

    test('Cancel ends a run whose transfers are sitting with the system, and nothing counts as failed', () async {
      m.setKeepFullCopy(s, 'music', true);
      await until(() => queued.length == 3, what: 'the transfers');
      expect(m.isRunning(s), isTrue);
      m.cancel(s);
      await until(() => !m.isRunning(s), what: 'the cancelled run to end');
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
      await until(() => !m.isRunning(s), what: 'the run to stop');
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
      await until(() => !m.isRunning(s), what: 'the run to end');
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
      await until(() => !m.isRunning(s), what: 'the follow-up run to end');
      expect(m.statusFor(s)!.files, 3);
      expect(ix().localFile('home', '/music/B/3.mp3')!.state, LocalState.ok);

      // An un-pin mid-run is acted on the same way, and no third run follows.
      final before = lib.calls;
      m.setRule(s, RuleKind.album, 'Beta', false);
      await until(() => !m.isRunning(s) && ix().localFile('home', '/music/B/3.mp3') == null,
          what: 'Beta to be let go');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(m.isRunning(s), isFalse);
      expect(lib.calls, before + 1);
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
      await until(() => !m.isRunning(s), what: 'the run to stop');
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
      await until(() => !m.isRunning(s), what: 'the run to end');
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
      await until(() => !m.isRunning(s), what: 'the run to end');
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
      await until(() => !m.isRunning(s), what: 'the run to end');
    });

    test('what waits for Wi-Fi keeps waiting through a run that could not reach the server', () async {
      wifi = false;
      m.setKeepFullCopy(s, 'music', true);
      await until(() => !m.isRunning(s) && (m.statusFor(s)?.waiting ?? 0) == 3, what: 'the held run');
      // Another Wi-Fi, from which the server cannot be reached.
      wifi = true;
      lib.down = true;
      await m.onConnectivityChanged();
      await until(() => !m.isRunning(s) && ix().lastRun('home')?.error != null, what: 'the failed run');
      expect(m.statusFor(s)!.waiting, 3, reason: 'a run that never planned says nothing about what is left');
      // Back where it can be reached.
      lib.down = false;
      await m.onConnectivityChanged();
      await until(() => queued.length == 3, what: 'the transfers');
      for (final t in List.of(queued)) {
        land(t);
      }
      await until(() => !m.isRunning(s), what: 'the run to end');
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
      await until(() => !m.isRunning(s), what: 'the run to end');
      expect(ix().remoteCount('home'), 0);
      expect(queued, isEmpty);

      // The same, but a server of that name is configured again before the
      // old run has ended: its rows are not the old run's to clear.
      ServerManager().serverList.add(s);
      lib.gate = Completer<void>();
      final run = m.sync(s);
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
    expect(MirrorManager.qualitiesFor(isIOS: false), MirrorManager.allQualities);
    final ios = MirrorManager.qualitiesFor(isIOS: true);
    expect(ios, ['original', 'mp3-192', 'mp3-128', 'aac-128']);
    expect(ios.any((q) => q.startsWith('opus')), isFalse);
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
