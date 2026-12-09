// Editing a server playlist from its open page (util/playlist_edit.dart)
// against a fake mStream that keeps a real playlist: rows with ids, the
// same file twice, a row whose file is gone. What remove-song and save are
// sent, what the open page shows during and after, and what happens when a
// call fails or the server's playlist changed under a reorder.
//
// Every request goes through http (makeServerCall's per-call client and
// savePlaylist's top-level post), so the fake's run() — a body inside
// http.runWithClient — answers it.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mstream_music/objects/display_item.dart';
import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/api.dart';
import 'package:mstream_music/singletons/browser_list.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/util/playlist_edit.dart';
import 'package:mstream_music/util/server_version.dart';

import 'playlist_fake.dart';

Server _newServer({String? version = '6.35.0'}) =>
    Server('http://music.local:3000', null, null, 'JWT', 'home')
      ..serverVersion = version;

/// The server the tests' pages are on (set per test).
late Server _current;

/// The open page's rows: the topmost playlist frame.
List<DisplayItem> _page(String name) =>
    BrowserManager().playlistFrame(name, _current)!;
List<String?> _pagePaths(String name) => [for (final r in _page(name)) r.data];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  setUpAll(() {
    scratch = Directory.systemTemp.createTempSync('mstream-playlist-edit-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => scratch.path);
  });
  tearDownAll(() {
    try {
      scratch.deleteSync(recursive: true);
    } catch (_) {}
  });

  late Server server;
  late PlaylistFakeServer fake;

  setUp(() {
    server = _current = _newServer();
    PlaylistEditor().reset();
    ServerManager().serverList
      ..clear()
      ..add(server);
    ServerManager().currentServer = server;
    BrowserManager().goToNavScreen();
    fake = PlaylistFakeServer();
  });
  tearDown(() {
    ServerManager().currentServer = null;
    ServerManager().serverList.clear();
  });

  Future<void> open(String name) => fake.run(
      () => ApiManager().getPlaylistContents(name, useThisServer: server));

  group('the load', () {
    test('every row carries its row id; a gone file keeps its slot', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/a.mp3']);
      fake.known.remove('music/b.mp3');
      await open('Mix');

      expect(BrowserManager().currentPlaylist, 'Mix');
      final rows = _page('Mix');
      expect([for (final r in rows) r.playlistRowId], fake.ids('Mix'));
      expect(_pagePaths('Mix'),
          ['/music/a.mp3', '/music/b.mp3', '/music/a.mp3']);
      expect(rows[1].metadata?.title, isNull,
          reason: 'metadata: {} — nothing known of a gone file');
    });

    test('a 5.x answer names the id lokiId', () {
      final rows = ApiManager.playlistRows(server, [
        {'lokiId': 7, 'filepath': 'music/x.mp3', 'metadata': {}},
        {'filepath': 'music/y.mp3', 'metadata': {}},
      ]);
      expect(rows.map((r) => r.playlistRowId), [7, null]);
    });
  });

  group('remove-song', () {
    test('is sent the row id as lokiid, and only that', () async {
      fake.seed('Mix', ['music/a.mp3']);
      final id = fake.ids('Mix').single;
      await fake.run(() => ApiManager().removeSongFromPlaylist(server, id));
      expect(fake.bodiesFor('/api/v1/playlist/remove-song'), [
        {'lokiid': id}
      ]);
    });

    test('throws on a row that is gone (404)', () async {
      fake.seed('Mix', ['music/a.mp3']);
      await expectLater(
          fake.run(() => ApiManager().removeSongFromPlaylist(server, 999)),
          throwsA(anything));
    });
  });

  group('Remove from playlist', () {
    test('removes that one row of a file held twice; a success sends no '
        'reload', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/a.mp3']);
      await open('Mix');
      final second = _page('Mix')[2];
      final ok = await fake
          .run(() => PlaylistEditor().remove(server, 'Mix', second));

      expect(ok, isTrue);
      expect(fake.bodiesFor('/api/v1/playlist/remove-song'), [
        {'lokiid': second.playlistRowId}
      ]);
      expect(fake.paths('Mix'), ['music/a.mp3', 'music/b.mp3']);
      expect(_pagePaths('Mix'), ['/music/a.mp3', '/music/b.mp3']);
      expect([for (final r in _page('Mix')) r.playlistRowId],
          fake.ids('Mix'));
      expect(BrowserManager().browserList.length, 2,
          reason: 'the page on screen, not only the cached frame');
      expect(fake.bodiesFor('/api/v1/playlist/load').length, 1,
          reason: 'only the open: remove-song leaves every other id as it was');
    });

    test('the row goes before the server has answered', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
      final done = fake.run(
          () => PlaylistEditor().remove(server, 'Mix', _page('Mix').first));
      await pumpEventQueue();
      expect(_pagePaths('Mix'), ['/music/b.mp3']);
      gate.complete();
      expect(await done, isTrue);
      expect(_pagePaths('Mix'), ['/music/b.mp3']);
    });

    test('a row with no metadata, and the last song left', () async {
      fake.seed('Mix', ['music/gone.mp3']);
      fake.known.clear();
      await open('Mix');
      final ok = await fake
          .run(() => PlaylistEditor().remove(server, 'Mix', _page('Mix').single));
      expect(ok, isTrue);
      expect(fake.paths('Mix'), isEmpty);
      expect(_page('Mix'), isEmpty);
      expect(BrowserManager().currentPlaylist, 'Mix',
          reason: 'still the playlist\'s page (its empty state)');
    });

    test('a failed call puts the row back and shows what the server has',
        () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      fake.failWith['/api/v1/playlist/remove-song'] = 500;
      final ok = await fake
          .run(() => PlaylistEditor().remove(server, 'Mix', _page('Mix')[1]));
      expect(ok, isFalse);
      expect(_pagePaths('Mix'), ['/music/a.mp3', '/music/b.mp3']);
      expect(fake.bodiesFor('/api/v1/playlist/load').length, 2,
          reason: 'the open, then the reload after the failure');
    });

    test('a failed call with the server unreachable still puts the row '
        'back where it was', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      fake.failWith['/api/v1/playlist/remove-song'] = 500;
      fake.failWith['/api/v1/playlist/load'] = 500;
      final ok = await fake
          .run(() => PlaylistEditor().remove(server, 'Mix', _page('Mix')[1]));
      expect(ok, isFalse);
      expect(_pagePaths('Mix'),
          ['/music/a.mp3', '/music/b.mp3', '/music/c.mp3']);
    });

    test('quick removes run in order and nothing is reloaded', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final rows = List.of(_page('Mix'));
      final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
      final first =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[0]));
      await pumpEventQueue();
      final second =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[2]));
      await pumpEventQueue();
      expect(_pagePaths('Mix'), ['/music/b.mp3'],
          reason: 'both gone from the page at once');
      gate.complete();
      expect(await first, isTrue);
      expect(await second, isTrue);

      expect(fake.bodiesFor('/api/v1/playlist/remove-song'), [
        {'lokiid': rows[0].playlistRowId},
        {'lokiid': rows[2].playlistRowId},
      ]);
      expect(fake.bodiesFor('/api/v1/playlist/load').length, 1,
          reason: 'the open only');
      expect(_pagePaths('Mix'), ['/music/b.mp3']);
    });

    test('a reload after a failure that lands after the next remove does '
        'not bring that row back', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final rows = List.of(_page('Mix'));
      final loadGate = Completer<void>();
      fake.failTimes['/api/v1/playlist/remove-song'] = 1;
      // Hold the reload the failed remove asks for; remove again meanwhile.
      fake.before['/api/v1/playlist/remove-song'] = () {
        fake.hold['/api/v1/playlist/load'] = loadGate;
      };
      final first =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[0]));
      while (fake.bodiesFor('/api/v1/playlist/load').length < 2) {
        await pumpEventQueue();
      }
      fake.before.clear();
      expect(_pagePaths('Mix'),
          ['/music/a.mp3', '/music/b.mp3', '/music/c.mp3'],
          reason: 'a is back');
      final second =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[1]));
      await pumpEventQueue();
      expect(_pagePaths('Mix'), ['/music/a.mp3', '/music/c.mp3']);
      fake.hold.remove('/api/v1/playlist/load');
      loadGate.complete();
      expect(await first, isFalse);
      expect(_pagePaths('Mix'), ['/music/a.mp3', '/music/c.mp3'],
          reason: 'the stale reload (b still there) is dropped');
      expect(await second, isTrue);
      expect(_pagePaths('Mix'), ['/music/a.mp3', '/music/c.mp3']);
      expect(fake.paths('Mix'), ['music/a.mp3', 'music/c.mp3']);
    });

    /// [order]: which of the page's rows to remove, in that order, while
    /// the server cannot be reached (both fail, and so does the reload).
    Future<void> failTogether(List<int> order) async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final rows = List.of(_page('Mix'));
      fake.failWith['/api/v1/playlist/remove-song'] = 500;
      fake.failWith['/api/v1/playlist/load'] = 500;
      final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
      final calls = <Future<bool>>[];
      for (final i in order) {
        calls.add(
            fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[i])));
        await pumpEventQueue();
      }
      expect(_page('Mix').length, 3 - order.length);
      gate.complete();
      for (final c in calls) {
        expect(await c, isFalse);
      }
      expect(_pagePaths('Mix'),
          ['/music/a.mp3', '/music/b.mp3', '/music/c.mp3'],
          reason: 'every row back in its own place');
      expect([for (final r in _page('Mix')) r.playlistRowId],
          [for (final r in rows) r.playlistRowId]);
    }

    test('two failed removes, server unreachable: A then B',
        () => failTogether([0, 1]));
    test('two failed removes, server unreachable: B then A',
        () => failTogether([1, 0]));
    test('two failed removes, server unreachable: A then C',
        () => failTogether([0, 2]));
    test('two failed removes, server unreachable: C then A',
        () => failTogether([2, 0]));

    test('one fails, one goes through: the failed row comes back in its '
        'place, the other stays gone', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final rows = List.of(_page('Mix'));
      final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
      fake.failTimes['/api/v1/playlist/remove-song'] = 1; // the first asked
      fake.failWith['/api/v1/playlist/load'] = 500;
      final first =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[2]));
      await pumpEventQueue();
      final second =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[0]));
      await pumpEventQueue();
      gate.complete();
      expect(await first, isFalse);
      expect(await second, isTrue);
      expect(_pagePaths('Mix'), ['/music/b.mp3', '/music/c.mp3']);
      expect(fake.paths('Mix'), ['music/b.mp3', 'music/c.mp3']);
    });

    test('an edit\'s late answer never lands on another server\'s playlist '
        'of the same name', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final rows = List.of(_page('Mix'));
      final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
      fake.failTimes['/api/v1/playlist/remove-song'] = 1;
      final removing =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', rows[0]));
      await pumpEventQueue();

      // Switch servers; the other one has a Mix of its own.
      final other =
          Server('http://other.local:3000', null, null, 'JWT2', 'other')
            ..serverVersion = '6.35.0';
      ServerManager().serverList.add(other);
      ServerManager().currentServer = other;
      BrowserManager().goToNavScreen();
      fake.playlists['Mix'] = [(id: 900, path: 'music/x.mp3')];
      await fake.run(
          () => ApiManager().getPlaylistContents('Mix', useThisServer: other));
      _current = other;
      expect(_pagePaths('Mix'), ['/music/x.mp3']);

      // The first server's failure: its restore, then its reload.
      fake.playlists['Mix'] = [(id: 901, path: 'music/z.mp3')];
      gate.complete();
      expect(await removing, isFalse);
      expect(fake.hosts.where((h) => h == 'music.local').length,
          greaterThan(2),
          reason: 'open, remove-song, then the reload, all to the first');
      expect(_pagePaths('Mix'), ['/music/x.mp3'],
          reason: 'the other server\'s page is untouched');
      expect(BrowserManager().playlistFrame('Mix', server), isNull);
    });
  });

  group('Reorder playlist', () {
    test('saves the new order (paths without a leading slash) and the page '
        'holds the new ids', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/a.mp3']);
      fake.known.remove('music/b.mp3');
      await open('Mix');
      final rows = List.of(_page('Mix'));
      final oldIds = fake.ids('Mix');
      final outcome = await fake.run(() => PlaylistEditor()
          .reorder(server, 'Mix', [rows[2], rows[1], rows[0]]));

      expect(outcome, PlaylistReorderOutcome.saved);
      expect(fake.bodiesFor('/api/v1/playlist/save'), [
        {
          'title': 'Mix',
          'songs': ['music/a.mp3', 'music/b.mp3', 'music/a.mp3']
        }
      ]);
      final newIds = [for (final r in _page('Mix')) r.playlistRowId];
      expect(newIds, fake.ids('Mix'));
      expect(newIds.toSet().intersection(oldIds.toSet()), isEmpty,
          reason: 'a save renumbers every row');
    });

    test('a row the user moved is saved where it was put', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      await fake.run(
          () => PlaylistEditor().reorder(server, 'Mix', [r[1], r[2], r[0]]));
      expect(fake.paths('Mix'), ['music/b.mp3', 'music/c.mp3', 'music/a.mp3']);
      expect(_pagePaths('Mix'),
          ['/music/b.mp3', '/music/c.mp3', '/music/a.mp3']);
    });

    test('a song another device added meanwhile: nothing saved, the page '
        'shows the server\'s playlist', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      fake.addFromElsewhere('Mix', 'music/new.mp3');
      final outcome = await fake
          .run(() => PlaylistEditor().reorder(server, 'Mix', [r[1], r[0]]));
      expect(outcome, PlaylistReorderOutcome.changed);
      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);
      expect(fake.paths('Mix'), ['music/a.mp3', 'music/b.mp3', 'music/new.mp3']);
      expect(_pagePaths('Mix'),
          ['/music/a.mp3', '/music/b.mp3', '/music/new.mp3']);
    });

    test('a row removed elsewhere (same count, other ids) is a change too',
        () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      // Another device rewrote it: same files, new ids.
      fake.playlists['Mix'] = [
        (id: 500, path: 'music/a.mp3'),
        (id: 501, path: 'music/b.mp3'),
      ];
      final outcome = await fake
          .run(() => PlaylistEditor().reorder(server, 'Mix', [r[1], r[0]]));
      expect(outcome, PlaylistReorderOutcome.changed);
      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);
      expect([for (final x in _page('Mix')) x.playlistRowId], [500, 501]);
    });

    test('a failed save: the page shows what the server has', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      fake.failWith['/api/v1/playlist/save'] = 500;
      final outcome = await fake
          .run(() => PlaylistEditor().reorder(server, 'Mix', [r[1], r[0]]));
      expect(outcome, PlaylistReorderOutcome.failed);
      expect(_pagePaths('Mix'), ['/music/a.mp3', '/music/b.mp3']);
      expect([for (final x in _page('Mix')) x.playlistRowId], fake.ids('Mix'));
    });

    test('the server unreachable: failed, the page as it was, and the same '
        'order saves once it is back', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      fake.failWith['/api/v1/playlist/load'] = 500;
      final first = await fake.run(
          () => PlaylistEditor().reorder(server, 'Mix', [r[2], r[0], r[1]]));
      expect(first, PlaylistReorderOutcome.failed);
      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);
      expect(_pagePaths('Mix'),
          ['/music/a.mp3', '/music/b.mp3', '/music/c.mp3']);

      fake.failWith.clear();
      final again = await fake.run(
          () => PlaylistEditor().reorder(server, 'Mix', [r[2], r[0], r[1]]));
      expect(again, PlaylistReorderOutcome.saved);
      expect(fake.paths('Mix'), ['music/c.mp3', 'music/a.mp3', 'music/b.mp3']);
      expect(_pagePaths('Mix'),
          ['/music/c.mp3', '/music/a.mp3', '/music/b.mp3']);
    });

    test('a save whose answer was lost, but which the reload shows done, is '
        'saved', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      fake.loseAnswer.add('/api/v1/playlist/save');
      final outcome = await fake
          .run(() => PlaylistEditor().reorder(server, 'Mix', [r[1], r[0]]));
      expect(outcome, PlaylistReorderOutcome.saved);
      expect(_pagePaths('Mix'), ['/music/b.mp3', '/music/a.mp3']);
      expect([for (final x in _page('Mix')) x.playlistRowId], fake.ids('Mix'),
          reason: 'the new ids');
    });

    test('saved but the reload failed: the new order, with no ids left to '
        'act on', () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      fake.before['/api/v1/playlist/save'] =
          () => fake.failWith['/api/v1/playlist/load'] = 500;
      final outcome = await fake
          .run(() => PlaylistEditor().reorder(server, 'Mix', [r[1], r[0]]));
      expect(outcome, PlaylistReorderOutcome.saved);
      expect(_pagePaths('Mix'), ['/music/b.mp3', '/music/a.mp3']);
      expect(_page('Mix').map((x) => x.playlistRowId), everyElement(isNull));
      expect(canReorderPlaylist(_page('Mix')), isFalse);
      expect(canRemoveFromPlaylist(_page('Mix').first), isFalse);
    });

    test('a remove queued before it runs first, so the check sees it',
        () async {
      fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
      await open('Mix');
      final r = List.of(_page('Mix'));
      final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
      final removing =
          fake.run(() => PlaylistEditor().remove(server, 'Mix', r[0]));
      await pumpEventQueue();
      final reordering = fake.run(
          () => PlaylistEditor().reorder(server, 'Mix', [r[2], r[1]]));
      await pumpEventQueue();
      expect(fake.bodiesFor('/api/v1/playlist/load').length, 1,
          reason: 'the reorder waits for the remove');
      gate.complete();
      expect(await removing, isTrue);
      expect(await reordering, PlaylistReorderOutcome.saved);
      expect(fake.paths('Mix'), ['music/c.mp3', 'music/b.mp3']);
      expect(_pagePaths('Mix'), ['/music/c.mp3', '/music/b.mp3']);
    });
  });

  group('what is offered', () {
    List<DisplayItem> rows(Server s, int n) => [
          for (var i = 0; i < n; i++)
            DisplayItem(s, 'x$i', 'file', '/x$i', null, null)
              ..playlistRowId = i + 1,
        ];

    test('remove: a playlist row with an id, on the user\'s own server', () {
      final own = rows(server, 1).single;
      expect(canRemoveFromPlaylist(own), isTrue);
      expect(canRemoveFromPlaylist(own..playlistRowId = null), isFalse);
      final peer = _newServer()..federationParent = 'home';
      expect(canRemoveFromPlaylist(rows(peer, 1).single), isFalse);
    });

    test('reorder: two rows or more, all with ids, on 6.0 or later', () {
      expect(canReorderPlaylist(rows(server, 2)), isTrue);
      expect(canReorderPlaylist(rows(server, 1)), isFalse);
      expect(canReorderPlaylist(rows(server, 3)..[1].playlistRowId = null),
          isFalse);
      expect(canReorderPlaylist(rows(_newServer(version: '5.16.0'), 2)),
          isFalse,
          reason: '5.x hides rows a save would then delete');
      expect(canReorderPlaylist(rows(_newServer(version: '6.0.0'), 2)),
          isTrue);
      expect(canReorderPlaylist(rows(_newServer(version: null), 2)), isTrue,
          reason: 'unknown is not known-unsupported (the rename rule)');
      expect(
          canReorderPlaylist(rows(_newServer()..federationParent = 'home', 2)),
          isFalse);
      expect(playlistReorderKnownUnsupported(ServerVersion.tryParse('5.16.0')),
          isTrue);
    });
  });
}
