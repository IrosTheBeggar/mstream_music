// The queue ⋮ menu's Save playlist (screens/save_queue_playlist.dart): the
// whole queue, in order, becomes a playlist on its server through
// playlist/save. The picker lists the server's playlists and New playlist;
// a name the server already has asks before its songs are replaced. A
// queue that can't be one playlist — empty, songs only on this device,
// several servers, a server no longer in the list, a connected server —
// says why and sends nothing. Share playlist reads the queue the same way.

import 'dart:convert';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mstream_music/l10n/localizations_delegates.dart';
import 'package:mstream_music/media/audio_stuff.dart';
import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/media.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/widgets/more_actions_sheet.dart';
import 'package:rxdart/rxdart.dart';

/// Only the queue: the More sheet and the save flow read nothing else.
class _Player implements AudioPlayerHandler {
  @override
  final BehaviorSubject<List<MediaItem>> queue =
      BehaviorSubject.seeded(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MediaItem _song(String path, {String? server = 'home'}) => MediaItem(
      id: '$server:$path',
      title: path.split('/').last,
      extras: {'server': ?server, 'path': path},
    );

final _openMenu = find.byKey(const ValueKey('open-menu'));
final _saveRow = find.byKey(const ValueKey('queue-menu-save-playlist'));

void main() {
  late Server home;
  late Server other;
  late _Player player;
  late List<http.Request> saves;
  late int status;

  final client = MockClient((req) async {
    saves.add(req);
    return http.Response('{}', status);
  });

  setUp(() {
    home = Server('http://home.local:3000', null, null, 'JWT', 'home');
    other = Server('http://other.local:3000', null, null, 'JWT2', 'other');
    ServerManager().serverList
      ..clear()
      ..addAll([home, other]);
    player = _Player();
    MediaManager().audioHandler = player;
    saves = [];
    status = 200;
  });

  tearDown(() => ServerManager().serverList.clear());

  Future<void> pumpHost(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              key: const ValueKey('open-menu'),
              onPressed: () => showModalBottomSheet(
                context: context,
                builder: (_) => MoreActionsSheet(parentContext: context),
              ),
              child: const Text('menu'),
            ),
          ),
        ),
      ),
    ));
  }

  /// Opens the queue ⋮ menu and taps Save playlist, all inside the zone
  /// whose http client is [client].
  Future<void> tapSave(WidgetTester tester) async {
    await pumpHost(tester);
    await tester.tap(_openMenu);
    await tester.pumpAndSettle();
    await tester.tap(_saveRow);
    await tester.pumpAndSettle();
  }

  /// Lets a shown snackbar time out so no timer outlives the test.
  Future<void> drainSnackBar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  testWidgets('Save playlist sits in the queue menu, just above Share '
      'playlist', (tester) async {
    await pumpHost(tester);
    await tester.tap(_openMenu);
    await tester.pumpAndSettle();

    expect(_saveRow, findsOneWidget);
    expect(find.text('Save playlist'), findsOneWidget);
    final save = tester.getTopLeft(_saveRow).dy;
    final share = tester.getTopLeft(find.text('Share playlist')).dy;
    expect(save, lessThan(share));
    expect(
        tester.getTopLeft(find.text('Play on…')).dy, lessThan(save),
        reason: 'the session rows stay first');
  });

  testWidgets('on a short screen the menu scrolls instead of overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpHost(tester);
    await tester.tap(_openMenu);
    await tester.pumpAndSettle();

    // An overflow would have thrown during layout.
    expect(tester.takeException(), isNull);
    final clear = find.text('Clear queue');
    await tester.scrollUntilVisible(clear, 50,
        scrollable: find.descendant(
            of: find.byType(MoreActionsSheet),
            matching: find.byType(Scrollable)));
    expect(tester.getBottomLeft(clear).dy, lessThanOrEqualTo(360));
  });

  testWidgets('New playlist saves the whole queue, in order, on its server',
      (tester) async {
    await http.runWithClient(() async {
      player.queue.add([_song('/music/b.mp3'), _song('/music/a.mp3')]);
      await tapSave(tester);

      // The picker, headed for what it does.
      expect(find.text('Save playlist'), findsOneWidget);
      await tester.tap(find.text('New playlist'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Road trip ');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(saves, hasLength(1));
      final req = saves.single;
      expect(req.method, 'POST');
      expect(req.url.toString(), 'http://home.local:3000/api/v1/playlist/save');
      expect(req.headers['x-access-token'], 'JWT');
      expect(jsonDecode(req.body), {
        'title': 'Road trip',
        'songs': ['music/b.mp3', 'music/a.mp3'],
      });
      expect(find.text('Saved the queue as Road trip'), findsOneWidget);
      // The pickers know it before the next ping.
      expect(home.playlists, ['Road trip']);
      await drainSnackBar(tester);
    }, () => client);
  });

  testWidgets('an existing playlist asks before its songs are replaced; '
      'Cancel sends nothing', (tester) async {
    await http.runWithClient(() async {
      home.playlists = ['Mix', 'Chill'];
      player.queue.add([_song('/music/a.mp3'), _song('/music/b.mp3')]);
      await tapSave(tester);

      await tester.tap(find.text('Mix'));
      await tester.pumpAndSettle();
      expect(find.text('Replace "Mix"?'), findsOneWidget);
      expect(find.text('Its songs will be replaced with the 2 songs in the '
          'queue.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(saves, isEmpty);
      expect(find.byType(SnackBar), findsNothing);

      // Again, and this time replace it.
      await tester.tap(_openMenu);
      await tester.pumpAndSettle();
      await tester.tap(_saveRow);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mix'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-queue-replace')));
      await tester.pumpAndSettle();

      expect(saves, hasLength(1));
      expect(jsonDecode(saves.single.body)['title'], 'Mix');
      expect(find.text('Saved the queue as Mix'), findsOneWidget);
      expect(home.playlists, ['Mix', 'Chill'], reason: 'no duplicate');
      await drainSnackBar(tester);
    }, () => client);
  });

  testWidgets('a "new" name the server already has asks too', (tester) async {
    await http.runWithClient(() async {
      home.playlists = ['Mix'];
      player.queue.add([_song('/music/a.mp3')]);
      await tapSave(tester);

      await tester.tap(find.text('New playlist'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Mix');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(find.text('Replace "Mix"?'), findsOneWidget);
      expect(find.text('Its songs will be replaced with the 1 song in the '
          'queue.'), findsOneWidget);
      expect(saves, isEmpty);
      await tester.tap(find.byKey(const ValueKey('save-queue-replace')));
      await tester.pumpAndSettle();
      expect(saves, hasLength(1));
      await drainSnackBar(tester);
    }, () => client);
  });

  testWidgets('a refused save says so and leaves the list alone',
      (tester) async {
    await http.runWithClient(() async {
      status = 500;
      player.queue.add([_song('/music/a.mp3')]);
      await tapSave(tester);

      await tester.tap(find.text('New playlist'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Road trip');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(saves, hasLength(1));
      expect(find.text("Couldn't save the playlist."), findsOneWidget);
      expect(home.playlists, isEmpty);
      await drainSnackBar(tester);
    }, () => client);
  });

  testWidgets('closing the picker saves nothing', (tester) async {
    await http.runWithClient(() async {
      player.queue.add([_song('/music/a.mp3')]);
      await tapSave(tester);
      expect(find.text('New playlist'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10)); // the scrim
      await tester.pumpAndSettle();
      expect(find.text('New playlist'), findsNothing);
      expect(saves, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    }, () => client);
  });

  group('a queue that cannot be one playlist says why and sends nothing', () {
    Future<void> expectBlocked(WidgetTester tester, List<MediaItem> queue,
        String title, String body) async {
      await http.runWithClient(() async {
        player.queue.add(queue);
        await tapSave(tester);

        expect(find.text(title), findsOneWidget);
        expect(find.text(body), findsOneWidget);
        expect(find.text('New playlist'), findsNothing, reason: 'no picker');
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text(body), findsNothing);
        expect(saves, isEmpty);
      }, () => client);
    }

    testWidgets('an empty queue', (tester) async {
      await expectBlocked(tester, const [], 'Empty queue',
          'Add songs to the queue before saving it.');
    });

    testWidgets('a song only on this device', (tester) async {
      await expectBlocked(
          tester,
          [_song('/music/a.mp3'), _song('/sdcard/b.mp3', server: null)],
          "Can't save this queue",
          'The queue contains songs that are only on this device (not on any '
              'server). A playlist is saved on a server, so every song in the '
              'queue has to come from a single server.');
    });

    testWidgets('songs from two servers', (tester) async {
      await expectBlocked(
          tester,
          [_song('/a.mp3', server: 'other'), _song('/b.mp3')],
          "Can't save this queue",
          'The queue mixes songs from 2 servers (home, other). A playlist is '
              'saved on one server, so every song has to come from a single '
              'server.');
    });

    testWidgets('a server no longer in the list', (tester) async {
      await expectBlocked(
          tester,
          [_song('/a.mp3', server: 'gone')],
          "Can't save this queue",
          'The server "gone" is no longer in your server list. Re-add it to '
              'save its queue.');
    });

    testWidgets('a connected server', (tester) async {
      final peer = Server('federated://home/1', null, null, null, 'peer-1')
        ..federationParent = 'home'
        ..federationPeerId = 1
        ..federationPeerName = 'Peer'
        ..parentServer = home;
      ServerManager().serverList.add(peer);
      await expectBlocked(
          tester,
          [_song('/a.mp3', server: 'peer-1')],
          "Can't save this queue",
          "Songs from a connected server can't go in a playlist — playlists "
              'stay on your own server.');
    });
  });

  testWidgets('Share playlist reads the queue the same way', (tester) async {
    player.queue.add([_song('/a.mp3', server: 'other'), _song('/b.mp3')]);
    await pumpHost(tester);
    await tester.tap(_openMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share playlist'));
    await tester.pumpAndSettle();

    expect(find.text("Can't share this queue"), findsOneWidget);
    expect(
        find.text('The queue mixes songs from 2 servers (home, other). '
            'Sharing only works when every song comes from a single server.'),
        findsOneWidget);
  });
}
