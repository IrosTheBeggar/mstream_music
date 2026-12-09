// A server playlist's open page, edited from the phone: holding a song
// offers Reorder playlist and, last and in red, Remove from playlist. Remove
// takes that one row off (the server and the page agree after); Reorder
// opens a page of drag handles whose Save rewrites the playlist in the new
// order. Neither is offered where it cannot work: a folder's songs, a
// one-song playlist (Reorder), a 5.x server (Reorder).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mstream_music/screens/browser.dart';
import 'package:mstream_music/screens/playlist_reorder_screen.dart';
import 'package:mstream_music/singletons/api.dart';
import 'package:mstream_music/singletons/browser_list.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/objects/display_item.dart';
import 'package:mstream_music/util/playlist_edit.dart';

import '../screens/browse_keep_fixtures.dart';
import '../screens/discovery_keep_fixtures.dart' show mockPathProvider;
import '../singletons/playlist_fake.dart';

final _remove = find.byKey(const ValueKey('track-sheet-remove-from-playlist'));
final _reorder = find.byKey(const ValueKey('track-sheet-reorder-playlist'));
final _save = find.byKey(const ValueKey('playlist-reorder-save'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = BrowseHarness();
  late PlaylistFakeServer fake;

  setUpAll(mockPathProvider);
  setUp(() {
    h.setUp();
    h.home.serverVersion = '6.35.0';
    fake = PlaylistFakeServer();
    PlaylistEditor().reset();
  });
  tearDown(h.tearDown);

  /// The Browser on the playlist [name]'s page, everything inside the
  /// fake's zone (taps included, so the calls they make reach it).
  Future<void> openPlaylist(WidgetTester tester, String name) async {
    ServerManager().currentServer = h.home;
    BrowserManager().goToNavScreen();
    await h.pump(tester, const Browser());
    await ApiManager().getPlaylistContents(name, useThisServer: h.home);
    await BrowseHarness.frames(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  Future<void> hold(WidgetTester tester, Finder row) async {
    await tester.longPress(row);
    await tester.pumpAndSettle();
  }

  List<String> pageTitles() => [
        for (final r in BrowserManager().playlistFrame('Mix', h.home)!)
          r.metadata?.title ?? r.data!.split('/').last
      ];

  testWidgets('a playlist song\'s sheet: Reorder playlist, and Remove from '
      'playlist last, in red', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('a.mp3'));
      expect(_reorder, findsOneWidget);
      expect(_remove, findsOneWidget);
      expect(find.text('Remove from playlist'), findsOneWidget);
      expect(find.text('Reorder playlist'), findsOneWidget);
      final dl = tester.getTopLeft(find.text('Download')).dy;
      expect(tester.getTopLeft(_remove).dy, greaterThan(dl),
          reason: 'the destructive row goes last');
      final text = tester.widget<Text>(find.text('Remove from playlist'));
      expect(text.style?.color, isNot(tester.widget<Text>(find.text('Download')).style?.color));
      await close(tester);
    });
  });

  testWidgets('a folder\'s song is offered neither', (tester) async {
    ServerManager().currentServer = h.home;
    BrowserManager().goToNavScreen();
    await h.pump(tester, const Browser());
    BrowserManager().setBrowserLabel('File Explorer');
    BrowserManager().addListToStack([
      DisplayItem(h.home, 'a.mp3', 'file', '/music/a.mp3',
          Icon(Icons.music_note), null)
        ..playlistRowId = 3, // even with an id: this page is no playlist
    ], path: '/music/');
    await BrowseHarness.frames(tester);
    await hold(tester, find.text('a.mp3'));
    expect(find.text('Play now'), findsOneWidget);
    expect(_remove, findsNothing);
    expect(_reorder, findsNothing);
    await close(tester);
  });

  testWidgets('Remove takes that one copy of a song held twice; the page '
      'and the server agree', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/a.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      final secondCopy = BrowserManager().playlistFrame('Mix', h.home)![2];
      await hold(tester, find.text('a.mp3').last);
      await tester.tap(_remove);
      await tester.pump();
      await BrowseHarness.frames(tester);

      expect(fake.bodiesFor('/api/v1/playlist/remove-song'), [
        {'lokiid': secondCopy.playlistRowId}
      ]);
      expect(fake.paths('Mix'), ['music/a.mp3', 'music/b.mp3']);
      expect(find.text('a.mp3'), findsOneWidget);
      expect(find.text('b.mp3'), findsOneWidget);
      expect(find.text('Removed from "Mix"'), findsOneWidget);
      expect(fake.bodiesFor('/api/v1/playlist/load').length, 1,
          reason: 'no reload after a remove that went through');
      expect(BrowserManager().isLoading, isFalse,
          reason: 'nothing holds row taps back afterwards');
      await close(tester);
    });
  });

  testWidgets('Reorder: a Save that cannot reach the server keeps the page '
      'and the moves; Save again once it is back', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('a.mp3'));
      await tester.tap(_reorder);
      await tester.pumpAndSettle();
      final g = await tester
          .startGesture(tester.getCenter(find.byIcon(Icons.drag_handle).first));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();
      List<String> screenOrder() => [
            for (final e in find
                .descendant(
                    of: find.byType(PlaylistReorderScreen),
                    matching: find.byType(ListTile))
                .evaluate())
              ((e.widget as ListTile).title as Text).data!
          ];
      final moved = screenOrder();
      expect(moved.first, isNot('a.mp3'));

      fake.failWith['/api/v1/playlist/load'] = 500; // unreachable
      await tester.tap(_save);
      await tester.pump();
      await BrowseHarness.frames(tester);
      await tester.pumpAndSettle();
      expect(find.byType(PlaylistReorderScreen), findsOneWidget,
          reason: 'the page stays');
      expect(find.byKey(const ValueKey('playlist-reorder-failed')),
          findsOneWidget);
      final semantics = tester.ensureSemantics();
      expect(
          tester.getSemantics(
              find.byKey(const ValueKey('playlist-reorder-failed'))),
          matchesSemantics(
              isLiveRegion: true,
              label: "Couldn't save the new order. Your moves are still "
                  'here; tap Save to try again.'),
          reason: 'a screen reader announces the failure');
      semantics.dispose();
      expect(
          find.text("Couldn't save the new order. Your moves are still here; "
              'tap Save to try again.'),
          findsOneWidget);
      expect(screenOrder(), moved, reason: 'the moves are kept');
      expect(tester.widget<TextButton>(_save).onPressed, isNotNull);
      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);

      // Back still asks.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard the new order?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();

      fake.failWith.clear(); // the server is back
      await tester.tap(_save);
      await tester.pump();
      await BrowseHarness.frames(tester);
      await tester.pumpAndSettle();
      expect(find.byType(PlaylistReorderScreen), findsNothing);
      expect(find.text('New order saved'), findsOneWidget);
      expect([for (final p in fake.paths('Mix')) p.split('/').last], moved);
      expect(pageTitles(), moved);
      await close(tester);
    });
  });

  testWidgets('removing the last song leaves the empty playlist page',
      (tester) async {
    fake.seed('Mix', ['music/gone.mp3']);
    fake.known.clear(); // a song whose file is gone: no metadata
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('gone.mp3'));
      expect(_reorder, findsNothing, reason: 'one song: nothing to reorder');
      await tester.tap(_remove);
      await tester.pump();
      await BrowseHarness.frames(tester);
      expect(fake.paths('Mix'), isEmpty);
      expect(find.text('Playlist is empty'), findsOneWidget);
      await close(tester);
    });
  });

  testWidgets('a failed remove keeps the song and says so', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
    fake.failWith['/api/v1/playlist/remove-song'] = 404;
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('a.mp3'));
      await tester.tap(_remove);
      await tester.pump();
      await BrowseHarness.frames(tester);
      expect(find.text('a.mp3'), findsOneWidget);
      expect(find.text("The song couldn't be removed. Try again."),
          findsOneWidget);
      await close(tester);
    });
  });

  testWidgets('a 5.x server offers Remove but not Reorder', (tester) async {
    h.home.serverVersion = '5.16.0';
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('a.mp3'));
      expect(_remove, findsOneWidget);
      expect(_reorder, findsNothing);
      await close(tester);
    });
  });

  testWidgets('Reorder: drag, Save, and the page shows the new order the '
      'server now has', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('b.mp3'));
      await tester.tap(_reorder);
      await tester.pumpAndSettle();
      expect(find.byType(PlaylistReorderScreen), findsOneWidget);
      expect(find.text('Reorder playlist'), findsOneWidget);
      expect(tester.widget<TextButton>(_save).onPressed, isNull,
          reason: 'nothing moved yet');

      // Drag a.mp3 (first) down past the other two.
      final handle = find.descendant(
          of: find.byType(PlaylistReorderScreen),
          matching: find.byIcon(Icons.drag_handle));
      final g = await tester.startGesture(tester.getCenter(handle.first));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(_save).onPressed, isNotNull);
      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty,
          reason: 'nothing is sent while dragging');

      await tester.tap(_save);
      await tester.pump();
      await BrowseHarness.frames(tester);
      await tester.pumpAndSettle();

      expect(find.byType(PlaylistReorderScreen), findsNothing);
      expect(find.text('New order saved'), findsOneWidget);
      final saved = fake.paths('Mix');
      expect(saved, isNot(['music/a.mp3', 'music/b.mp3', 'music/c.mp3']));
      expect(saved.first, isNot('music/a.mp3'));
      expect(saved.toSet(), {'music/a.mp3', 'music/b.mp3', 'music/c.mp3'});
      expect(pageTitles(), [for (final p in saved) p.split('/').last]);
      expect([for (final r in BrowserManager().playlistFrame('Mix', h.home)!) r.playlistRowId],
          fake.ids('Mix'),
          reason: 'the page holds the new ids');
      await close(tester);
    });
  });

  testWidgets('Reorder: Back with moves made asks; Discard sends nothing',
      (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('a.mp3'));
      await tester.tap(_reorder);
      await tester.pumpAndSettle();
      final handle = find.byIcon(Icons.drag_handle).first;
      final g = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 8; i++) {
        await g.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard the new order?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(PlaylistReorderScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-reorder-discard')));
      await tester.pumpAndSettle();
      expect(find.byType(PlaylistReorderScreen), findsNothing);
      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);
      expect(fake.paths('Mix'), ['music/a.mp3', 'music/b.mp3']);
      expect(pageTitles(), ['a.mp3', 'b.mp3']);
      await close(tester);
    });
  });

  testWidgets('Reorder after another device added a song: not saved, the '
      'page shows the server\'s playlist and says why', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await hold(tester, find.text('a.mp3'));
      await tester.tap(_reorder);
      await tester.pumpAndSettle();
      final g = await tester
          .startGesture(tester.getCenter(find.byIcon(Icons.drag_handle).first));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 8; i++) {
        await g.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();

      fake.addFromElsewhere('Mix', 'music/new.mp3');
      await tester.tap(_save);
      await tester.pump();
      await BrowseHarness.frames(tester);
      await tester.pumpAndSettle();

      expect(fake.bodiesFor('/api/v1/playlist/save'), isEmpty);
      expect(find.textContaining('changed on the server'), findsOneWidget);
      expect(pageTitles(), ['a.mp3', 'b.mp3', 'new.mp3']);
      await close(tester);
    });
  });

  testWidgets('quick removes: each row goes at once, the server ends with '
      'the rest', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3', 'music/c.mp3']);
    final gate = fake.hold['/api/v1/playlist/remove-song'] = Completer();
    // While the server holds its answer the clock must not run on to the
    // call's 30 s timeout: frames, no settling.
    Future<void> quickRemove(String title) async {
      await tester.longPress(find.text(title));
      await BrowseHarness.frames(tester, 10);
      await tester.tap(_remove);
      await BrowseHarness.frames(tester, 10);
    }

    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      await quickRemove('a.mp3');
      expect(find.text('a.mp3'), findsNothing, reason: 'gone before the answer');
      await quickRemove('c.mp3');
      expect(find.text('c.mp3'), findsNothing);
      expect(fake.bodiesFor('/api/v1/playlist/remove-song').length, 1,
          reason: 'the second waits for the first');
      gate.complete();
      await BrowseHarness.frames(tester);
      await tester.pumpAndSettle();
      expect(fake.paths('Mix'), ['music/b.mp3']);
      expect(pageTitles(), ['b.mp3']);
      await close(tester);
    });
  });

  // Beside the library copy (test/singletons/playlist_edit_offline_test.dart
  // has the rules): a page opened from the server stays up when the copy
  // takes over, its rows still holding their ids.
  testWidgets('once the library copy is being browsed, a page opened from '
      'the server offers neither', (tester) async {
    fake.seed('Mix', ['music/a.mp3', 'music/b.mp3']);
    await fake.run(() async {
      await openPlaylist(tester, 'Mix');
      h.home.browseOffline = true; // the server stopped answering
      await hold(tester, find.text('a.mp3'));
      expect(find.text('Play now'), findsOneWidget);
      expect(_remove, findsNothing);
      expect(_reorder, findsNothing);
      h.home.browseOffline = false;
      await close(tester);
    });
  });
}
