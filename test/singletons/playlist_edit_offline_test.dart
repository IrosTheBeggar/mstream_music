// Playlist editing (util/playlist_edit.dart) beside the library copy.
//
// Remove from playlist and Reorder playlist are online only: the app's
// other playlist writes go to the outbox while a server's copy is being
// browsed, but a queued write is replayed by path — which cannot say which
// of two copies of a file to remove — and a replayed playlist/save of a
// list held on this phone would drop whatever another device added. So:
//   • a page opened from the copy carries no row ids and offers neither;
//   • a page opened from the server stops offering both once the copy
//     takes over, and the editor itself refuses rather than queue;
//   • an edit the server took is written to the copy as well, so offline
//     browsing agrees with the server without waiting for a sync.
//
// The server is the playlist fake (http.runWithClient); the copy is a real
// index in a scratch folder.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:mstream_music/objects/display_item.dart';
import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/api.dart';
import 'package:mstream_music/singletons/browser_list.dart';
import 'package:mstream_music/singletons/library_index.dart';
import 'package:mstream_music/singletons/library_source.dart';
import 'package:mstream_music/singletons/outbox.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/util/playlist_edit.dart';
import 'package:path/path.dart' as p;

import 'playlist_fake.dart';

/// The playlist on the server (no leading slash) and in the copy (with it):
/// the same file twice, so a path alone cannot name a slot.
const _onServer = ['music/a.mp3', 'music/b.mp3', 'music/a.mp3', 'music/c.mp3'];
const _inCopy = ['/music/a.mp3', '/music/b.mp3', '/music/a.mp3', '/music/c.mp3'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  setUpAll(() {
    scratch = Directory.systemTemp.createTempSync('mstream-playlist-offline-');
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

  late Directory tmp;
  late Server server;
  late PlaylistFakeServer fake;
  late LibraryIndex ix;

  List<DisplayItem> page() => BrowserManager().playlistFrame('Road', server)!;
  List<String> copy() =>
      [for (final i in ix.playlistItems('home', 'Road')) i.path];
  Future<void> open() =>
      ApiManager().getPlaylistContents('Road', useThisServer: server);

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('playlist_offline_');
    LibraryIndexManager().close();
    await LibraryIndexManager().open(path: p.join(tmp.path, 'index.db'));
    ix = LibraryIndexManager().index!;
    server = Server('http://music.local:3000', null, null, 'JWT', 'home')
      ..serverVersion = '6.35.0';
    PlaylistEditor().reset();
    ServerManager().serverList
      ..clear()
      ..add(server);
    ServerManager().currentServer = server;
    BrowserManager().goToNavScreen();

    fake = PlaylistFakeServer()..seed('Road', _onServer);
    // The copy: the same three songs, each with a file on this device (the
    // copy shows only what can play here), and the playlist as synced.
    ix.upsertTracks('home', const [
      RemoteTrack(id: 1, path: '/music/a.mp3', title: 'A', artist: 'Ann'),
      RemoteTrack(id: 2, path: '/music/b.mp3', title: 'B', artist: 'Bob'),
      RemoteTrack(id: 3, path: '/music/c.mp3', title: 'C', artist: 'Cy'),
    ], 'r1');
    ix.upsertLocals([
      for (final path in const ['/music/a.mp3', '/music/b.mp3', '/music/c.mp3'])
        LocalFile(
            server: 'home',
            path: path,
            localPath: '/dl/home$path',
            state: LocalState.ok,
            origin: LocalOrigin.mirror),
    ]);
    ix.savePlaylist('home', 'Road', _inCopy);
  });
  tearDown(() {
    LibraryIndexManager().close();
    ServerManager().currentServer = null;
    ServerManager().serverList.clear();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('what a page is opened from', () {
    test('from the server, every row carries its row id and both edits are '
        'offered', () async {
      await fake.run(() async {
        final rows = await HttpLibrarySource(ApiManager())
            .playlistContents(server, 'Road');
        expect([for (final r in rows) r.playlistRowId], fake.ids('Road'));

        await open();
        expect([for (final r in page()) r.playlistRowId], fake.ids('Road'));
        expect(page().every(canRemoveFromPlaylist), isTrue);
        expect(canReorderPlaylist(page()), isTrue);
      });
    });

    test('from the library copy, no row carries one and neither edit is '
        'offered', () async {
      server.browseOffline = true;
      await fake.run(() async {
        await open();
        expect(fake.requests, isEmpty, reason: 'the copy answered');
        expect([for (final r in page()) r.data], _inCopy);
        expect(page().every((r) => r.playlistRowId == null), isTrue);
        expect(page().any(canRemoveFromPlaylist), isFalse);
        expect(canReorderPlaylist(page()), isFalse);
      });
    });
  });

  group('the copy takes over under a page opened from the server', () {
    test('neither edit is offered any more, and both are again once the '
        'server is back', () async {
      await fake.run(() async {
        await open();
        server.browseOffline = true; // the server stopped answering
        expect(page().every((r) => r.playlistRowId != null), isTrue,
            reason: 'the rows still hold their ids');
        expect(page().any(canRemoveFromPlaylist), isFalse);
        expect(canReorderPlaylist(page()), isFalse);

        server.browseOffline = false;
        expect(page().every(canRemoveFromPlaylist), isTrue);
        expect(canReorderPlaylist(page()), isTrue);
      });
    });

    test('a remove is refused: nothing sent, nothing queued, the page and '
        'the copy as they were', () async {
      await fake.run(() async {
        await open();
        final sent = fake.requests.length;
        final row = page()[1];
        server.browseOffline = true;

        expect(await PlaylistEditor().remove(server, 'Road', row), isFalse);
        expect(fake.requests.length, sent);
        expect(OutboxManager().pending(server), 0);
        expect(fake.paths('Road'), _onServer);
        expect(page().length, 4);
        expect(copy(), _inCopy);
      });
    });

    test('a reorder is refused: nothing read, saved or queued', () async {
      await fake.run(() async {
        await open();
        final sent = fake.requests.length;
        final ordered = page().reversed.toList();
        server.browseOffline = true;

        expect(await PlaylistEditor().reorder(server, 'Road', ordered),
            PlaylistReorderOutcome.failed);
        expect(fake.requests.length, sent);
        expect(OutboxManager().pending(server), 0);
        expect(fake.paths('Road'), _onServer);
        expect(copy(), _inCopy);
      });
    });

    test('it takes over while a reorder is reading the playlist: not saved, '
        'and not queued for later', () async {
      await fake.run(() async {
        await open();
        final ordered = page().reversed.toList();
        final held = Completer<void>();
        fake.hold['/api/v1/playlist/load'] = held;

        final done = PlaylistEditor().reorder(server, 'Road', ordered);
        await pumpEventQueue(); // the read is asked, and waits
        expect(fake.bodiesFor('/api/v1/playlist/load').length, 2);
        server.browseOffline = true;
        held.complete();

        expect(await done, PlaylistReorderOutcome.failed);
        expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);
        expect(OutboxManager().pending(server), 0,
            reason: 'a queued save would be replayed later, unchecked');
        expect(fake.paths('Road'), _onServer);
        expect(copy(), _inCopy);
      });
    });
  });

  group('the copy follows an edit the server took', () {
    test('a remove: that one slot goes from the copy as well', () async {
      await fake.run(() async {
        await open();
        final secondA = page()[2];
        expect(secondA.data, '/music/a.mp3');

        expect(await PlaylistEditor().remove(server, 'Road', secondA), isTrue);
        expect(fake.paths('Road'), ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
        expect(copy(), ['/music/a.mp3', '/music/b.mp3', '/music/c.mp3']);
        expect(OutboxManager().pending(server), 0,
            reason: 'the server already has it: nothing to replay');
      });
    });

    test('quick removes: the copy ends where the server does', () async {
      await fake.run(() async {
        await open();
        final first = page()[0];
        final last = page()[3];
        final a = PlaylistEditor().remove(server, 'Road', first);
        final b = PlaylistEditor().remove(server, 'Road', last);
        expect(await a, isTrue);
        expect(await b, isTrue);

        expect(fake.paths('Road'), ['music/b.mp3', 'music/a.mp3']);
        expect(copy(), ['/music/b.mp3', '/music/a.mp3']);
      });
    });

    test('a remove the server refused leaves the copy alone', () async {
      await fake.run(() async {
        await open();
        fake.failWith['/api/v1/playlist/remove-song'] = 500;

        expect(await PlaylistEditor().remove(server, 'Road', page()[1]),
            isFalse);
        expect(copy(), _inCopy);
        expect(OutboxManager().pending(server), 0);
      });
    });

    test('a reorder that saved: the copy has the new order', () async {
      await fake.run(() async {
        await open();
        final ordered = page().reversed.toList();

        expect(await PlaylistEditor().reorder(server, 'Road', ordered),
            PlaylistReorderOutcome.saved);
        expect(fake.paths('Road'), _onServer.reversed.toList());
        expect(copy(), _inCopy.reversed.toList());
        expect(OutboxManager().pending(server), 0);
      });
    });
  });
}
