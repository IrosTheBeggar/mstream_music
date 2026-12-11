// The section list a federated server gets. Playlists and Rated are the two
// nav entries whose routes are off the federation allowlist (every
// /api/v1/playlist/* route, and db/rated), so they can only ever 403 on a
// peer — everything else on this screen is allowlisted. The Offline group
// (the library copy) is a plain server's alone: a peer has no manifest.

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mstream_music/l10n/app_localizations.dart';
import 'package:mstream_music/l10n/enum_labels.dart';
import 'package:mstream_music/l10n/localizations_delegates.dart';
import 'package:mstream_music/media/audio_stuff.dart';
import 'package:mstream_music/objects/display_item.dart';
import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/screens/browser.dart';
import 'package:mstream_music/singletons/browser_list.dart';
import 'package:mstream_music/singletons/media.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:rxdart/rxdart.dart';

/// The player with nothing playing: the Auto DJ card's second line reads its
/// custom state, and nothing else is asked.
class _NothingPlaying implements AudioPlayerHandler {
  @override
  final BehaviorSubject<MediaItem?> mediaItem = BehaviorSubject.seeded(null);
  @override
  final BehaviorSubject<PlaybackState> playbackState =
      BehaviorSubject.seeded(PlaybackState());
  @override
  final BehaviorSubject<List<MediaItem>> queue =
      BehaviorSubject.seeded(const []);
  @override
  final BehaviorSubject<dynamic> customState = BehaviorSubject.seeded(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The `data` slug of every execAction row currently on the nav screen.
List<String?> _sections() => BrowserManager()
    .browserList
    .where((i) => i.type == 'execAction')
    .map((i) => i.data)
    .toList();

/// The group headers, in order.
List<String> _headers() => BrowserManager()
    .browserList
    .where((i) => i.type == 'section')
    .map((i) => i.name)
    .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final manager = ServerManager();

  setUp(() {
    manager.serverList.clear();
    manager.currentServer = null;
  });

  tearDown(() {
    manager.serverList.clear();
    manager.currentServer = null;
  });

  test('a plain server gets every section', () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home');
    manager.serverList.add(s);
    manager.currentServer = s;

    BrowserManager().goToNavScreen();

    expect(_sections(), [
      'fileExplorer',
      'playlists',
      'albums',
      'artists',
      'genres',
      'rated',
      'recent',
      'autoDj',
      'torrents',
      'libraryCopy',
      'browseOffline',
    ]);
    expect(BrowserManager().browserList.any((i) => i.type == 'note'), isFalse);
    // Grouped under headers: LIBRARY, LISTEN, SERVER — no NETWORK without a
    // peer, no Sonic path without the route advertised.
    expect(_headers(), ['Library', 'Listen', 'Server', 'Offline']);
  });

  test('the Offline card says what state the copy is in', () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home');
    manager.serverList.add(s);
    manager.currentServer = s;
    DisplayItem card() =>
        BrowserManager().browserList.firstWhere((i) => i.data == 'browseOffline');

    BrowserManager().goToNavScreen();
    expect(card().name, 'Browse offline');
    expect(card().subtext, 'offline:none', reason: 'no index rows in this test');

    s.browseOffline = true;
    BrowserManager().goToNavScreen();
    expect(card().name, 'Browse offline', reason: 'the way back lives on the landing');
    expect(card().subtext, 'offline:on');

    s.offlineAuto = true;
    BrowserManager().goToNavScreen();
    expect(card().subtext, 'offline:auto');
  });

  test('a home whose Offline card went stale is drawn again — in front, or on the way back', () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home');
    manager.serverList.add(s);
    manager.currentServer = s;
    DisplayItem card() =>
        BrowserManager().browserList.firstWhere((i) => i.data == 'browseOffline');

    BrowserManager().goToNavScreen();
    expect(card().subtext, 'offline:none');
    final drawn = BrowserManager().browserCache.single;
    BrowserManager().refreshOfflineCard();
    expect(BrowserManager().browserCache.single, same(drawn),
        reason: 'nothing changed: the home is left as drawn');

    // The server went away while the home was in front.
    s.browseOffline = true;
    s.offlineAuto = true;
    BrowserManager().refreshOfflineCard();
    expect(card().subtext, 'offline:auto');

    // It came back while a list was in front: the list is left alone, and
    // the home is drawn again on the way back to it.
    BrowserManager().addListToStack([
      DisplayItem(s, 'An artist', 'artist', 'An artist', null, null),
    ]);
    s.browseOffline = false;
    s.offlineAuto = false;
    BrowserManager().refreshOfflineCard();
    expect(BrowserManager().browserCache, hasLength(2));
    BrowserManager().popBrowser();
    expect(BrowserManager.isHomeList(BrowserManager().browserList), isTrue);
    expect(card().subtext, 'offline:none');
  });

  test('the offline landing lists what the copy can browse, headed by its status, ending with the way back', () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home');
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    BrowserManager().goToOfflineScreen(s);
    final list = BrowserManager().browserList;
    expect(BrowserManager.isHomeList(list), isFalse, reason: 'a list frame, not the home grid');
    expect(list.first.type, 'offlineHeader');
    expect(list.first.subtext, 'offlineFiles:0:0', reason: 'no index in this test');
    expect(_sections(),
        ['fileExplorer', 'playlists', 'albums', 'artists', 'rated', 'recent', 'backOnline']);
    expect(BrowserManager().listName, 'Offline copy');
    expect(BrowserManager().browserCache, hasLength(2));
    BrowserManager().popBrowser();
    expect(BrowserManager.isHomeList(BrowserManager().browserList), isTrue);
  });

  test('browsing the copy by choice ends with the landing; an automatic switch stays', () {
    // A closed local port: the ping the exit fires fails fast and, without
    // an index, changes nothing.
    final s = Server('http://127.0.0.1:1', null, null, null, 'home');
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();

    s.browseOffline = true;
    s.offlineAuto = false;
    BrowserManager().goToOfflineScreen(s);
    BrowserManager().popBrowser();
    expect(s.browseOffline, isFalse, reason: 'back from the landing');

    s.browseOffline = true;
    BrowserManager().goToOfflineScreen(s);
    BrowserManager().goToNavScreen();
    expect(s.browseOffline, isFalse, reason: 'a reset that discards the landing');

    s.browseOffline = true;
    s.offlineAuto = true;
    BrowserManager().goToOfflineScreen(s);
    BrowserManager().popBrowser();
    expect(s.browseOffline, isTrue, reason: 'unreachable: the copy stays until the server answers');
    s.browseOffline = false;
    s.offlineAuto = false;
  });

  test('a server that advertises the path route gets Sonic path under Listen',
      () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..discoveryPathAvailable = true;
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    expect(_sections(), contains('sonicPath'));
    final i =
        BrowserManager().browserList.indexWhere((r) => r.data == 'sonicPath');
    final j =
        BrowserManager().browserList.indexWhere((r) => r.data == 'autoDj');
    expect(i, j + 1, reason: 'right after Auto DJ, in the same group');
  });

  test('a server that advertises discovery and the taste route gets Discover',
      () {
    // The card is the history-seeded page (Discover page plan §2.9): one
    // server account's history, so a per-server card under LISTEN, after
    // the DJ and the sonic path.
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..discoveryPathAvailable = true
      ..discoveryAvailable = true
      ..discoveryTasteAvailable = true;
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    expect(_sections(), [
      'fileExplorer',
      'playlists',
      'albums',
      'artists',
      'genres',
      'rated',
      'recent',
      'autoDj',
      'sonicPath',
      'discover',
      'torrents',
      'libraryCopy',
      'browseOffline',
    ]);
    expect(_headers(), ['Library', 'Listen', 'Server', 'Offline']);
    final card =
        BrowserManager().browserList.singleWhere((r) => r.data == 'discover');
    expect(card.name, 'Discover', reason: 'browserChromeLabel keys on it');
    expect(card.server, same(s));
  });

  test('Discover needs both flags — either alone shows no card', () {
    // Flags, never probes: the taste route 403s with discovery off, and a
    // server too old for the route never advertises it.
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..discoveryAvailable = true;
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    expect(_sections(), isNot(contains('discover')),
        reason: 'discovery on, taste route not advertised');

    s
      ..discoveryAvailable = false
      ..discoveryTasteAvailable = true;
    BrowserManager().goToNavScreen();
    expect(_sections(), isNot(contains('discover')),
        reason: 'taste route advertised, discovery switched off');

    s.discoveryAvailable = true;
    BrowserManager().goToNavScreen();
    expect(_sections(), contains('discover'));
    // Without the path route it follows Auto DJ directly.
    final i =
        BrowserManager().browserList.indexWhere((r) => r.data == 'discover');
    final j =
        BrowserManager().browserList.indexWhere((r) => r.data == 'autoDj');
    expect(i, j + 1);
  });

  test('a server with peers gets a NETWORK group above SERVER, counting them',
      () {
    final parent = Server('https://home.example.com', null, null, 'JWT', 'home');
    final peer = Server('federated://home/3', null, null, null, 'peer-basement')
      ..federationParent = 'home'
      ..federationPeerId = 3
      ..parentServer = parent;
    final hidden = Server('federated://home/4', null, null, null, 'peer-attic')
      ..federationParent = 'home'
      ..federationPeerId = 4
      ..parentServer = parent
      ..federationHidden = true;
    manager.serverList.addAll([parent, peer, hidden]);
    manager.currentServer = parent;
    BrowserManager().goToNavScreen();
    expect(_headers(), ['Library', 'Listen', 'Network', 'Server', 'Offline']);
    final fed = BrowserManager()
        .browserList
        .singleWhere((r) => r.data == 'federation');
    expect(fed.subtext, 'sharedLibraries:1',
        reason: 'a hidden peer is not counted');
  });

  test('a server whose build has federation gets NETWORK even with no peers',
      () {
    // The card leads to the Federation screen, which has something to say
    // on with no peers yet (share a library, add a peer) and off (turn it
    // on) — so the build having federation at all is the gate, and the
    // shared-library count only appears once there is one.
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..federationAvailable = true;
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    expect(_headers(), ['Library', 'Listen', 'Network', 'Server', 'Offline']);
    final fed = BrowserManager()
        .browserList
        .singleWhere((r) => r.data == 'federation');
    expect(fed.subtext, isNull, reason: 'no count without a peer');
  });

  test('a server that never reported federation gets no NETWORK group', () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..federationAvailable = false;
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    expect(_headers(), ['Library', 'Listen', 'Server', 'Offline']);
  });

  test('a server whose build has the discovery network gets the P2P card',
      () {
    // Off: the card still shows (an admin joins from it) and its second
    // line says so; on: the ping flag flips the line.
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..p2pAvailable = true;
    manager.serverList.add(s);
    manager.currentServer = s;
    BrowserManager().goToNavScreen();
    expect(_headers(), ['Library', 'Listen', 'Network', 'Server', 'Offline']);
    expect(_sections(), isNot(contains('federation')),
        reason: 'no federation without the flag or a peer');
    final p2p = BrowserManager()
        .browserList
        .singleWhere((r) => r.data == 'p2pNetwork');
    expect(p2p.subtext, 'p2p:off');
    s.discoveryP2pAvailable = true;
    BrowserManager().goToNavScreen();
    expect(
        BrowserManager()
            .browserList
            .singleWhere((r) => r.data == 'p2pNetwork')
            .subtext,
        'p2p:on');
  });

  test('a federated server loses Playlists and Rated', () {
    final parent = Server('https://home.example.com', null, null, 'JWT', 'home');
    final peer = Server('federated://home/3', null, null, null, 'peer-basement')
      ..federationParent = 'home'
      ..federationPeerId = 3
      ..federationPeerName = 'Basement'
      ..parentServer = parent;
    manager.serverList.addAll([parent, peer]);
    manager.currentServer = peer;

    BrowserManager().goToNavScreen();

    expect(_sections(), [
      'fileExplorer',
      'albums',
      'artists',
      'genres',
      'recent',
      'autoDj',
    ]);
    // A peer hosts the DJ (mStream #946) but takes no torrents and has no
    // peers of its own: LISTEN stays, NETWORK and SERVER go.
    expect(_headers(), ['Library', 'Listen']);
  });

  test('a peer never gets Discover, even when it advertises the route', () {
    // The taste route wants a logged-in account (a federation key 403s) and
    // a peer's plays are its parent's: Discover is the PARENT's card. The
    // peer's own GET /api answer goes through the real fold, which pins.
    final parent = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..discoveryAvailable = true
      ..discoveryTasteAvailable = true;
    final peer = Server('federated://home/3', null, null, null, 'peer-basement')
      ..federationParent = 'home'
      ..federationPeerId = 3
      ..parentServer = parent;
    manager.serverList.addAll([parent, peer]);
    manager.applyServerInfoForTest(peer, {
      'server': '6.32.0',
      'features': {
        'discovery': true,
        'discoveryReady': true,
        'discoveryTaste': 1,
        'discoveryPlugins': true,
      },
      'user': {'vpaths': ['music']},
    });

    manager.currentServer = peer;
    BrowserManager().goToNavScreen();
    expect(_sections(), isNot(contains('discover')));

    manager.currentServer = parent;
    BrowserManager().goToNavScreen();
    expect(_sections(), contains('discover'));
  });

  // Peer Recommendations (mStream docs/peer-recommendations-plan.md §4.2):
  // the network page's card under LISTEN, right after Discover, on the
  // server-wide flag alone (the four /api flags folded into one).
  group('the Peer Recommendations card', () {
    Server discoverServer() =>
        Server('https://home.example.com', null, null, 'JWT', 'home')
          ..discoveryPathAvailable = true
          ..discoveryAvailable = true
          ..discoveryTasteAvailable = true;

    test('the Peer Recommendations card follows Discover only with the flag',
        () {
      final s = discoverServer();
      manager.serverList.add(s);
      manager.currentServer = s;

      BrowserManager().goToNavScreen();
      expect(_sections(), isNot(contains('peerRecs')),
          reason: 'never reported: no card');

      s.peerRecsAvailable = false;
      BrowserManager().goToNavScreen();
      expect(_sections(), isNot(contains('peerRecs')));

      s.peerRecsAvailable = true;
      BrowserManager().goToNavScreen();
      expect(_sections(), [
        'fileExplorer',
        'playlists',
        'albums',
        'artists',
        'genres',
        'rated',
        'recent',
        'autoDj',
        'sonicPath',
        'discover',
        'peerRecs',
        'torrents',
        'libraryCopy',
        'browseOffline',
      ]);
      expect(_headers(), ['Library', 'Listen', 'Server', 'Offline'],
          reason: 'in the LISTEN group, no group of its own');
      final card =
          BrowserManager().browserList.singleWhere((r) => r.data == 'peerRecs');
      expect(card.type, 'execAction');
      expect(card.server, same(s));
      expect(card.icon?.icon, Icons.travel_explore,
          reason: 'the globe-magnifier of the Way in board and the lead rows');
      expect(card.subtext, isNull, reason: 'the board draws the label alone');

      // The flag going off takes the card away on the next home.
      s.peerRecsAvailable = false;
      BrowserManager().goToNavScreen();
      expect(_sections(), isNot(contains('peerRecs')));
    });

    test('absent on a federated peer whose /api says yes', () {
      // The page is the parent's: the peer's own GET /api answer goes
      // through the real fold, which pins the flag false after folding it.
      final parent = discoverServer()..peerRecsAvailable = true;
      final peer =
          Server('federated://home/3', null, null, null, 'peer-basement')
            ..federationParent = 'home'
            ..federationPeerId = 3
            ..parentServer = parent;
      manager.serverList.addAll([parent, peer]);
      manager.applyServerInfoForTest(peer, {
        'server': '6.33.0',
        'features': {
          'discovery': true,
          'discoveryReady': true,
          'discoveryTaste': 3,
          'discoveryPlugins': true,
          'discoveryP2p': true,
          'discoveryP2pPeers': 1,
        },
        'user': {'vpaths': ['music']},
      });
      expect(peer.peerRecsAvailable, isFalse);

      manager.currentServer = peer;
      BrowserManager().goToNavScreen();
      expect(_sections(), isNot(contains('peerRecs')));

      manager.currentServer = parent;
      BrowserManager().goToNavScreen();
      expect(_sections(), contains('peerRecs'));
    });

    test('its label is Peer Recommendations', () {
      final s = discoverServer()..peerRecsAvailable = true;
      manager.serverList.add(s);
      manager.currentServer = s;
      BrowserManager().goToNavScreen();
      final card =
          BrowserManager().browserList.singleWhere((r) => r.data == 'peerRecs');
      expect(card.name, 'Peer Recommendations',
          reason: 'browserChromeLabel keys on it');
      final en = lookupAppLocalizations(const Locale('en'));
      expect(browserChromeLabel(en, card.name), 'Peer Recommendations');
      expect(browserChromeLabel(en, card.name), en.peerRecsTitle);
      // In the user's language, from the title key (the toolbar's title
      // reads the same).
      final de = lookupAppLocalizations(const Locale('de'));
      expect(browserChromeLabel(de, card.name), de.peerRecsTitle);
      expect(de.peerRecsTitle, isNot('Peer Recommendations'));
    });

    testWidgets('Discover and Peer Recommendations lay out full width',
        (t) async {
      // The LISTEN group as the Way in board draws it: Auto DJ | Sonic path,
      // then Discover on its own row, then Peer Recommendations on its own.
      t.view.physicalSize = const Size(390 * 3, 844 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      MediaManager().audioHandler = _NothingPlaying();
      final s = discoverServer()..peerRecsAvailable = true;
      manager.serverList.add(s);
      manager.currentServer = s;
      BrowserManager().goToNavScreen();
      final home = BrowserManager().browserList;
      // The LISTEN group on its own, as a home list (a header, then cards).
      final from =
          home.indexWhere((e) => e.type == 'section' && e.name == 'Listen');
      final to = home.indexWhere(
          (e) => e.type == 'section' && e.name == 'Server', from + 1);
      BrowserManager().addListToStack(home.sublist(from, to));
      await t.pumpWidget(MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: const Scaffold(body: Browser()),
      ));
      await t.pump();
      expect(t.takeException(), isNull);

      Rect card(String label) => t.getRect(find
          .ancestor(of: find.text(label), matching: find.byType(Material))
          .first);
      final dj = card('Auto DJ');
      final path = card('Sonic path');
      final discover = card('Discover');
      final peer = card('Peer Recommendations');

      // Auto DJ and Sonic path pair up on the first row.
      expect(path.top, dj.top);
      expect(path.left, dj.right + 10);
      // Discover and Peer Recommendations each span the group's width
      // (both pair cards and the 10 px gap between them).
      for (final wide in [discover, peer]) {
        expect(wide.left, dj.left);
        expect(wide.right, path.right);
        expect(wide.width, moreOrLessEquals(dj.width * 2 + 10));
      }
      // One row each, in order, the home's 10 px apart.
      expect(discover.top, moreOrLessEquals(dj.bottom + 10));
      expect(peer.top, moreOrLessEquals(discover.bottom + 10));

      // Without the flag Discover still spans its row alone (an odd last
      // card), as before.
      s.peerRecsAvailable = false;
      BrowserManager().goToNavScreen();
      final again = BrowserManager().browserList;
      final f2 =
          again.indexWhere((e) => e.type == 'section' && e.name == 'Listen');
      final t2 = again.indexWhere(
          (e) => e.type == 'section' && e.name == 'Server', f2 + 1);
      BrowserManager().addListToStack(again.sublist(f2, t2));
      await t.pump();
      expect(find.text('Peer Recommendations'), findsNothing);
      expect(card('Discover').width, moreOrLessEquals(dj.width * 2 + 10));
      BrowserManager().goToNavScreen();
    });
  });

  test('a federated server explains itself with an inert note row', () {
    final parent = Server('https://home.example.com', null, null, 'JWT', 'home');
    final peer = Server('federated://home/3', null, null, null, 'peer-basement')
      ..federationParent = 'home'
      ..federationPeerId = 3
      ..parentServer = parent;
    manager.serverList.addAll([parent, peer]);
    manager.currentServer = peer;

    BrowserManager().goToNavScreen();

    final notes =
        BrowserManager().browserList.where((i) => i.type == 'note').toList();
    expect(notes, hasLength(1));
    // First row, so the explanation precedes what it explains.
    expect(BrowserManager().browserList.first.type, 'note');
    // No `data` and no handler for the type: browser.dart's handleTap falls
    // through every branch, so tapping it does nothing.
    expect(notes.single.data, isNull);
    expect(notes.single.subtext, isNotNull);
  });

  test('switching back to a plain server restores the full list', () {
    final parent = Server('https://home.example.com', null, null, 'JWT', 'home');
    final peer = Server('federated://home/3', null, null, null, 'peer-basement')
      ..federationParent = 'home'
      ..federationPeerId = 3
      ..parentServer = parent;
    manager.serverList.addAll([parent, peer]);

    manager.currentServer = peer;
    BrowserManager().goToNavScreen();
    expect(_sections(), isNot(contains('playlists')));

    manager.currentServer = parent;
    BrowserManager().goToNavScreen();
    expect(_sections(), contains('playlists'));
    expect(_sections(), contains('rated'));
    expect(BrowserManager().browserList.any((i) => i.type == 'note'), isFalse);
  });

  test('requests waiting on the operator put a banner above the sections', () {
    final s = Server('https://home.example.com', null, null, 'JWT', 'home')
      ..federationInbox = 2;
    manager.serverList.add(s);
    manager.currentServer = s;

    BrowserManager().goToNavScreen();

    final first = BrowserManager().browserList.first;
    expect(first.type, 'banner');
    expect(first.data, 'federation', reason: 'taps through like the card');
    expect(first.subtext, 'federationInbox:2');
    expect(BrowserManager.isHomeList(BrowserManager().browserList), isTrue);
    // The count alone is not a NETWORK group: that still needs the flag.
    expect(_headers(), ['Library', 'Listen', 'Server', 'Offline']);

    // Nothing waiting: no banner.
    s.federationInbox = 0;
    BrowserManager().goToNavScreen();
    expect(BrowserManager().browserList.any((i) => i.type == 'banner'),
        isFalse);
  });

  group('BrowserManager.isHomeList', () {
    DisplayItem row(String type) =>
        DisplayItem(null, type, type, null, null, null);
    test('a section list is home', () {
      expect(BrowserManager.isHomeList([row('execAction'), row('execAction')]),
          isTrue);
    });
    test("a peer's leading note does not demote its home", () {
      // The toolbar's whole-server search and the card grid key on this; the
      // note used to make a peer's home a plain list without the search.
      expect(BrowserManager.isHomeList([row('section'), row('execAction')]),
          isTrue);
      expect(BrowserManager.isHomeList([row('note'), row('execAction')]),
          isTrue);
    });
    test('anything else is not home', () {
      expect(BrowserManager.isHomeList([row('file'), row('execAction')]),
          isFalse);
      expect(BrowserManager.isHomeList([row('note')]), isFalse);
      expect(BrowserManager.isHomeList(const []), isFalse);
    });
  });
}
