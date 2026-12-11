import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import '../singletons/server_list.dart';
import '../singletons/settings.dart';
import '../singletons/migration_manager.dart';
import '../singletons/file_explorer.dart';
import '../singletons/downloads.dart';
import '../objects/display_item.dart';
import '../objects/genre_source.dart';
import '../objects/mood_filter.dart';
import '../objects/server.dart';
import '../theme/velvet_theme.dart';
import '../util/browse_keep_leads.dart' show FolderRef;
import 'library_index.dart';

/// The open folder of a file-explorer frame, from its path (the server's
/// `path`, a slash at each end: "/music/Boukmanflow/"): its folders,
/// library first, and which kind of place it is — the top of a server that
/// shares several libraries (`/`, one row per library), a library's root
/// (one folder), or a folder below it, the only kind Keep a copy offers.
class FolderContext {
  /// The frame's server (a connected server's virtual Server while browsing
  /// it).
  final Server? server;

  /// Its path: a leading slash, no trailing one; '/' at the top.
  final String path;
  final List<String> segments;

  const FolderContext._(this.server, this.path, this.segments);

  /// [path] as a folder context, or null for a frame that is no folder.
  static FolderContext? of(String? path, {Server? server}) {
    if (path == null) return null;
    final segs = path
        .replaceAll('\\', '/')
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    return FolderContext._(
        server, segs.isEmpty ? '/' : '/${segs.join('/')}', List.unmodifiable(segs));
  }

  /// Its own name ('' at the top).
  String get name => segments.isEmpty ? '' : segments.last;

  /// The library it is in (null at the top).
  String? get library => segments.isEmpty ? null : segments.first;

  /// The folder as Keep a copy takes it — null at a library's own root
  /// ("/music") and at the top (`/`, whose rows are the libraries of a
  /// server that shares more than one).
  FolderRef? get ref => FolderRef.of(path);
}

class BrowserManager {
  /// Whether [list] is the home section list: its first row that is not a
  /// note is a section shortcut. A federated peer's home leads with a
  /// read-only note, and that must not demote it to a plain list — the home
  /// treatment (card grid, the whole-server search field) is what makes the
  /// sections usable.
  static bool isHomeList(List<DisplayItem> list) {
    for (final it in list) {
      if (it.type == 'note' || it.type == 'banner' || it.type == 'section') {
        continue;
      }
      return it.type == 'execAction';
    }
    return false;
  }

  /// Whether the home's SERVER section shows "Copies" for a server (what the
  /// user's server is copying for them from connected servers). The copies
  /// hub answers once it is installed (screens/discovery/copies_hub.dart);
  /// until then, never.
  static bool Function(Server server) homeCopiesRow = noCopiesRow;
  static bool noCopiesRow(Server server) => false;

  /// Whether the home's SERVER section shows "Add from YouTube" for
  /// [server] (the build shows it, an own server whose account may upload,
  /// audio conversion not off, a library). The YouTube hub answers once it
  /// is installed (singletons/ytdl_hub.dart, YtdlHub.entryAllowed); until
  /// then, never.
  static bool Function(Server server) homeYtdlRow = noYtdlRow;
  static bool noYtdlRow(Server server) => false;

  /// Moving onto a connected server: its own server's Keep a copy gate is
  /// read in parallel with the ping (screens/discovery/copies_hub.dart
  /// installs CopiesHub.holdPeerHome). The answer is null when there is
  /// nothing to wait for (the gate is known already), else the read: the
  /// home holds its taps — the loading bar shows — until it answers or
  /// [kPeerGateWait] passes, so the first page opened from it already knows
  /// whether to offer Keep a copy (no way in pops in under the thumb).
  static Future<void>? Function(Server peer) peerHomeGate = noPeerHomeGate;
  static Future<void>? noPeerHomeGate(Server peer) => null;

  /// The longest a connected server's home waits for the gate; past it the
  /// gate counts as closed for that visit.
  static const Duration kPeerGateWait = Duration(seconds: 4);

  /// The home's "Browse offline" card's second line, in its machine form:
  /// the copy browsed by choice or because the server is unreachable, else
  /// whether the index holds the server's library yet.
  static String offlineCardState(Server server) => server.browseOffline
      ? (server.offlineAuto ? 'offline:auto' : 'offline:on')
      : ((LibraryIndexManager().index?.remoteCount(server.localname) ?? 0) > 0
          ? 'offline:ready'
          : 'offline:none');

  /// Whether [home]'s "Browse offline" card no longer says what state the
  /// copy is in — a sync landed, or the server went away or came back,
  /// while the home was drawn.
  static bool _offlineCardStale(List<DisplayItem> home) {
    for (final i in home) {
      if (i.type == 'execAction' && i.data == 'browseOffline') {
        return i.server != null && i.subtext != offlineCardState(i.server!);
      }
    }
    return false;
  }

  /// Draws the home again when it is in front and its Offline card is
  /// stale — never otherwise, so a background sync does not reset it.
  void refreshOfflineCard() {
    if (browserCache.length != 1 || !isHomeList(browserList)) return;
    if (_offlineCardStale(browserList)) goToNavScreen();
  }

  final List<List<DisplayItem>> browserCache = [];
  final List<double> scrollCache = [];
  // 1:1 with browserCache. Drives whether the letter-scrub strip
  // overlays the current screen. Tracked per stack frame so back-nav
  // brings the strip back when returning to an alphabetical screen.
  final List<bool> alphabeticalCache = [];
  // 1:1 with browserCache. The File Explorer's current directory path per frame
  // (null for non-file-explorer frames), so the path row shows the right folder
  // and reverts on back-nav. Display-only — no navigation logic reads it.
  final List<String?> pathCache = [];
  // 1:1 with browserCache. The DB-search query per frame (null for non-search
  // frames), so the search-results subheader shows the term and reverts on
  // back-nav, mirroring pathCache. Display-only.
  final List<String?> searchTermCache = [];
  // 1:1 with browserCache. The playlist name per frame (null for non-playlist
  // frames), so the grey subheader names the open playlist and reverts on
  // back-nav — and so the toolbar and the empty state can tell "a playlist
  // with no songs" apart from "a folder with no songs".
  final List<String?> playlistCache = [];
  // 1:1 with browserCache. The server of a playlist frame (null for every
  // other frame): two servers can each have a playlist of the same name, and
  // an edit's late answer must land on its own server's page only — an empty
  // page has no rows to tell it by.
  final List<Server?> playlistServerCache = [];
  // 1:1 with browserCache. The Genres list's state per frame (null for every
  // other frame): which kind it lists and what the server has, so the toolbar
  // draws the Tags | Generated | Both switch there and nowhere else, and
  // back-nav from a genre's songs brings it back as it was.
  final List<GenreListFrame?> genreFrameCache = [];
  // 1:1 with browserCache. An Albums or Artists list whose server can filter
  // by mood (its answer echoed `moods`), null for every other frame: the
  // toolbar offers Filters there, and back-nav from an artist's albums
  // brings the Artists list back with it.
  final List<MoodListFrame?> moodFrameCache = [];
  // 1:1 with browserCache. The bar's label per frame, as the call that
  // pushed it set it (setBrowserLabel before addListToStack), so Back
  // restores the label of the frame it lands on — "Artists" again under an
  // artist's page that read "Boukmanflow".
  final List<String> labelCache = [];
  // 1:1 with browserCache. Whose page an artist frame is (getArtistAlbums),
  // else null.
  final List<ArtistContext?> artistCache = [];

  final List<DisplayItem> browserList = [];

  // True from launch until a configured non-browser "startup view" finishes
  // loading. While set, the browser shows a loading spinner instead of the home
  // grid, so the app lands directly on the chosen section without a home-grid
  // flash. Set in MStreamApp.initState; cleared once the section loads (or the
  // load fails). See _maybeOpenStartupView.
  bool awaitingStartupView = false;

  bool get isAlphabetical =>
      alphabeticalCache.isNotEmpty ? alphabeticalCache.last : false;

  /// Current File Explorer directory path for the top frame, or null when the
  /// current view isn't the file explorer.
  String? get currentPath => pathCache.isNotEmpty ? pathCache.last : null;

  /// The DB-search query for the top frame, or null when the current view
  /// isn't a search-results list.
  String? get currentSearchTerm =>
      searchTermCache.isNotEmpty ? searchTermCache.last : null;

  /// The open playlist's name for the top frame, or null when the current
  /// view isn't a playlist's contents.
  String? get currentPlaylist =>
      playlistCache.isNotEmpty ? playlistCache.last : null;

  /// The Genres list's state for the top frame, or null when the current
  /// view isn't the genre list.
  GenreListFrame? get currentGenreFrame =>
      genreFrameCache.isNotEmpty ? genreFrameCache.last : null;

  /// The top frame's mood state, or null when the current view is not an
  /// Albums / Artists list its server can filter.
  MoodListFrame? get currentMoodFrame =>
      moodFrameCache.isNotEmpty ? moodFrameCache.last : null;

  /// The artist the top frame lists, or null when it is no artist page.
  ArtistContext? get currentArtist =>
      artistCache.isNotEmpty ? artistCache.last : null;

  /// Whether the bar's [label] is the library's own words, not a section's
  /// name: an artist's page reads its artist's name ("Boukmanflow"), which
  /// is shown as it is — an artist named "Recent" or "Library" is never
  /// read as the chrome word and translated.
  bool labelIsData(String? label) =>
      label != null && currentArtist?.name == label;

  /// The top frame's open folder, or null when it is no file-explorer
  /// frame. Its server is the frame's rows' (an empty folder's: the
  /// current server).
  FolderContext? get currentFolder {
    final path = currentPath;
    if (path == null) return null;
    final rows = browserCache.isNotEmpty ? browserCache.last : const <DisplayItem>[];
    final server = rows.isNotEmpty ? rows.first.server : ServerManager().currentServer;
    return FolderContext.of(path, server: server);
  }

  String listName = 'Welcome';

  // In-flight server-call tracking. makeServerCall (the chokepoint every browse
  // fetch passes through) brackets each request with beginLoading()/endLoading().
  // This drives three things:
  //   1. the browser's global loading bar (the _loading stream),
  //   2. the tap-guard — the browser ignores item taps while [isLoading] is
  //      true, so tapping a second folder before the first resolves can't kick
  //      off a racing request (whichever finished last used to win the screen),
  //   3. Back-to-cancel — [cancelLoading] aborts every in-flight request via the
  //      registered cancelers (which close the http client) and marks their
  //      tokens cancelled so a late response is dropped instead of navigated to.
  // Each call gets a monotonic token and we track the live set (not a bare
  // counter) so a cancelled call's late endLoading() can't zero out a newer one.
  final Set<int> _inFlight = {};
  final Map<int, void Function()> _loadCancelers = {};
  int _lastLoadToken = 0;
  // Tokens <= this were cancelled by Back; their results must be discarded.
  int _cancelledThrough = 0;
  late final BehaviorSubject<bool> _loading =
      BehaviorSubject<bool>.seeded(false);
  Stream<bool> get loadingStream => _loading.stream;
  bool get isLoading => _inFlight.isNotEmpty;

  /// Begin tracking a server call. [onCancel] (e.g. closing the http client) is
  /// invoked if Back cancels the load while it's still in flight. Returns a
  /// token to pass to [endLoading] / [isLoadCancelled].
  int beginLoading({void Function()? onCancel}) {
    final token = ++_lastLoadToken;
    _inFlight.add(token);
    if (onCancel != null) _loadCancelers[token] = onCancel;
    if (_inFlight.length == 1) _loading.add(true);
    return token;
  }

  void endLoading(int token) {
    _loadCancelers.remove(token);
    if (_inFlight.remove(token) && _inFlight.isEmpty) _loading.add(false);
  }

  /// True if load [token] was cancelled (Back pressed) — the caller should drop
  /// whatever the request returned rather than pushing it onto the stack.
  bool isLoadCancelled(int token) => token <= _cancelledThrough;

  /// Cancel every in-flight server call — used by Back to stop a long load.
  /// Fires each canceler (aborting the http request) and marks the tokens
  /// cancelled so any response that still lands is discarded. Returns true if
  /// anything was in flight (so the Back handler knows it consumed the press).
  bool cancelLoading() {
    if (_inFlight.isEmpty) return false;
    _cancelledThrough = _lastLoadToken;
    final cancelers = List.of(_loadCancelers.values);
    _loadCancelers.clear();
    _inFlight.clear();
    _loading.add(false);
    for (final c in cancelers) {
      c(); // closes the http client → the pending request throws → dropped
    }
    return true;
  }

  late final BehaviorSubject<List<DisplayItem>> _browserStream =
      BehaviorSubject<List<DisplayItem>>.seeded(browserList);
  late final BehaviorSubject<String> _browserLabel =
      BehaviorSubject<String>.seeded(listName);

  // Album-detail overlay. When non-null, the browser body shows the album detail
  // view over the file list (same browser model — no Navigator route — so the
  // mini-player stays visible). Cleared by Back and by a server switch.
  late final BehaviorSubject<DisplayItem?> _albumDetail =
      BehaviorSubject<DisplayItem?>.seeded(null);

  // The album-detail view publishes its loaded songs here so the top toolbar's
  // Play / Shuffle / download / add-all act on them (the songs live in the
  // view's state).
  //
  // Stream-backed, not a plain field: the songs arrive from an async fetch
  // AFTER _albumDetail has emitted, so a toolbar that renders those controls
  // conditionally would build once against null and never learn about them —
  // leaving an album bar with nothing but Back on it.
  late final BehaviorSubject<List<DisplayItem>?> _albumDetailSongs =
      BehaviorSubject<List<DisplayItem>?>.seeded(null);
  List<DisplayItem>? _albumSongs;
  List<DisplayItem>? get albumDetailSongs => _albumSongs;
  set albumDetailSongs(List<DisplayItem>? songs) {
    _albumSongs = songs;
    if (!_albumDetailSongs.isClosed) _albumDetailSongs.add(songs);
  }

  Stream<List<DisplayItem>?> get albumDetailSongsStream =>
      _albumDetailSongs.stream;

  // Browser local-search state, shared so the top toolbar owns the field/toggle
  // while the body does the filtering. open = field shown; query = filter text.
  late final BehaviorSubject<({bool open, String query})> _search =
      BehaviorSubject<({bool open, String query})>.seeded(
          (open: false, query: ''));

  // Whether the home "search the whole server" field is focused. The toolbar
  // owns the field and reports focus here; the body shows a subheader previewing
  // which categories a search will cover, so stale defaults are visible before
  // the user types.
  late final BehaviorSubject<bool> _searchFocused =
      BehaviorSubject<bool>.seeded(false);

  StreamSubscription<int>? _letterStripSub;
  StreamSubscription<MigrationProgress?>? _migrationSub;

  BrowserManager._privateConstructor() {
    // When the letter-strip threshold changes, re-emit the current
    // list so the browser rebuilds — row builders and the strip both
    // read the threshold at build time, so a rebuild applies the new
    // value (strip visibility + folder/file title wrapping) without
    // requiring the user to navigate away and back.
    _letterStripSub =
        SettingsManager().letterStripStream.listen((_) => updateStream());
        SettingsManager().letterStripSideStream.listen((_) => updateStream());
    // When a storage move finishes, re-check on-device download badges so a
    // background "Move them" re-marks files now present at the new location
    // (the edit-time refresh ran before the move had finished).
    _migrationSub = MigrationManager().progressStream.listen((p) {
      if (p?.done == true) refreshAllDownloadStatus();
    });
  }
  static final BrowserManager _instance = BrowserManager._privateConstructor();

  // scroll controller in stream format
  ScrollController sc = ScrollController();

  factory BrowserManager() {
    return _instance;
  }

  void setBrowserLabel(String label) {
    listName = label;
    _browserLabel.sink.add(label);
  }

  /// Show the album-detail view over the browser body (no route).
  void openAlbumDetail(DisplayItem album) {
    albumDetailSongs = null; // new album — its songs load asynchronously
    _albumDetail.add(album);
  }

  /// Hide the album-detail view. Returns true if it was open, so the back
  /// handler knows it consumed the gesture.
  bool closeAlbumDetail() {
    if (_albumDetail.value == null) return false;
    albumDetailSongs = null;
    _albumDetail.add(null);
    return true;
  }

  // ── browser local search (field lives in the top toolbar) ──
  // Each mutation re-emits the browser list so the body re-filters live (the
  // body reads `search` synchronously at build time).
  void openSearch() {
    if (_search.value.open) return;
    _search.add((open: true, query: ''));
    updateStream();
  }

  void setSearchQuery(String q) {
    _search.add((open: _search.value.open, query: q));
    updateStream();
  }

  /// Clears an active search. Returns true if there was one (so the back
  /// handler can consume the gesture).
  bool closeSearch() {
    final s = _search.value;
    if (!s.open && s.query.isEmpty) return false;
    _search.add((open: false, query: ''));
    updateStream();
    return true;
  }

  /// Report whether the home server-search field is focused (called by the
  /// toolbar). Drives the search-category preview subheader in the body.
  void setSearchFocused(bool focused) {
    if (_searchFocused.value != focused) _searchFocused.add(focused);
  }

  void clear() {
    List<DisplayItem> hold = browserCache[0];
    bool holdAlpha = alphabeticalCache.isNotEmpty ? alphabeticalCache[0] : false;
    String? holdPath = pathCache.isNotEmpty ? pathCache[0] : null;
    String? holdTerm =
        searchTermCache.isNotEmpty ? searchTermCache[0] : null;
    String? holdPlaylist =
        playlistCache.isNotEmpty ? playlistCache[0] : null;
    Server? holdPlaylistServer =
        playlistServerCache.isNotEmpty ? playlistServerCache[0] : null;
    GenreListFrame? holdGenre =
        genreFrameCache.isNotEmpty ? genreFrameCache[0] : null;
    MoodListFrame? holdMood =
        moodFrameCache.isNotEmpty ? moodFrameCache[0] : null;
    String holdLabel = labelCache.isNotEmpty ? labelCache[0] : 'Browser';
    ArtistContext? holdArtist =
        artistCache.isNotEmpty ? artistCache[0] : null;

    browserCache.clear();
    browserList.clear();

    browserCache.add(hold);

    scrollCache.clear();
    alphabeticalCache
      ..clear()
      ..add(holdAlpha);
    pathCache
      ..clear()
      ..add(holdPath);
    searchTermCache
      ..clear()
      ..add(holdTerm);
    playlistCache
      ..clear()
      ..add(holdPlaylist);
    playlistServerCache
      ..clear()
      ..add(holdPlaylistServer);
    genreFrameCache
      ..clear()
      ..add(holdGenre);
    moodFrameCache
      ..clear()
      ..add(holdMood);
    labelCache
      ..clear()
      ..add(holdLabel);
    artistCache
      ..clear()
      ..add(holdArtist);
  }

  void goToNavScreen() {
    // The stack this reset discards is the one any in-flight browse fetch
    // would push onto — cancel them, or a late response (e.g. the OLD server's
    // folder surviving a server switch) lands on top of the NEW home screen.
    cancelLoading();
    _albumDetail.add(null);
    // Browsing the copy by choice lasts as long as the offline landing is
    // open: a reset that discards it (a server switch, the way home) ends
    // it. An automatic switch stays until the server answers.
    for (final frame in browserCache) {
      if (frame.isNotEmpty && frame.first.type == 'offlineHeader') {
        final s = frame.first.server;
        if (s != null && !s.offlineAuto) ServerManager().leaveOffline(s);
      }
    }
    browserCache.clear();
    browserList.clear();
    // Invariant: scrollCache.length == browserCache.length - 1.
    // Reset alongside the cache or pops will pull stale offsets.
    scrollCache.clear();
    alphabeticalCache.clear();
    pathCache.clear();
    searchTermCache.clear();
    playlistCache.clear();
    playlistServerCache.clear();
    genreFrameCache.clear();
    moodFrameCache.clear();
    labelCache.clear();
    artistCache.clear();

    final Server? server = ServerManager().currentServer;
    if (server == null) {
      return;
    }

    // A federated server is a read-only view of someone else's library: the
    // playlist routes and db/rated are off the federation allowlist, so those
    // two sections could only ever 403. Everything else here is allowlisted,
    // and Local Files is this device's own downloads either way.
    final bool federated = server.isFederated;

    // The home is grouped: LIBRARY (the browse destinations), LISTEN (what
    // plays for you), NETWORK (other libraries reachable through this
    // server) and SERVER (what the server does on your behalf). A group the
    // server cannot serve is left out with its header — hidden, never greyed,
    // the same rule the Auto DJ panel applies to its controls.
    //
    // A 'section' row is a header; browser.dart's home view renders it and
    // handleTap falls through it like a note. isHomeList skips both.
    DisplayItem header(String name) =>
        DisplayItem(server, name, 'section', null, null, null);
    // Peers reachable through this server (a peer's own peers are out of
    // reach, so a peer never gets the group).
    final peers = federated
        ? const <Server>[]
        : ServerManager()
            .federatedChildren(server)
            .where((p) => p.isSelectable)
            .toList();

    final List<DisplayItem> sections = [
      if (federated)
        DisplayItem(
            server,
            'Read-only server',
            'note',
            null,
            Icon(Icons.hub_outlined, color: VelvetColors.textSecondary),
            'Playlists and ratings stay on your own'),
      // Requests waiting on this operator: a banner above the sections (a
      // count is news, not a place) that opens Federation. Only our own
      // servers carry the count, and only for an admin (server-scoped).
      if (!federated && (server.federationInbox ?? 0) > 0)
        DisplayItem(
            server,
            'Federation requests',
            'banner',
            'federation',
            Icon(Icons.mark_email_unread_outlined,
                color: VelvetColors.primary),
            'federationInbox:${server.federationInbox}'),
      header('Library'),
      DisplayItem(server, 'File Explorer', 'execAction', 'fileExplorer',
          Icon(Icons.folder, color: VelvetColors.warning), null),
      if (!federated)
        DisplayItem(server, 'Playlists', 'execAction', 'playlists',
            Icon(Icons.queue_music, color: VelvetColors.textSecondary), null),
      DisplayItem(server, 'Albums', 'execAction', 'albums',
          Icon(Icons.album, color: VelvetColors.textSecondary), null),
      DisplayItem(server, 'Artists', 'execAction', 'artists',
          Icon(Icons.library_music, color: VelvetColors.textSecondary), null),
      DisplayItem(server, 'Genres', 'execAction', 'genres',
          Icon(Icons.category_outlined, color: VelvetColors.textSecondary),
          null),
      if (!federated)
        DisplayItem(server, 'Rated', 'execAction', 'rated',
            Icon(Icons.star, color: VelvetColors.textSecondary), null),
      DisplayItem(server, 'Recent', 'execAction', 'recent',
          Icon(Icons.query_builder, color: VelvetColors.textSecondary), null),
      // LISTEN. Auto DJ runs on every server, a peer included (random-songs
      // is on the federation allowlist since mStream #946). Sonic path only
      // where the server advertised the route (mStream #762) — the flag is
      // pinned false on a peer, whose path route is off the allowlist.
      header('Listen'),
      DisplayItem(server, 'Auto DJ', 'execAction', 'autoDj',
          Icon(Icons.all_inclusive, color: VelvetColors.textSecondary), null),
      if (server.discoveryPathAvailable == true)
        DisplayItem(server, 'Sonic path', 'execAction', 'sonicPath',
            Icon(Icons.route, color: VelvetColors.textSecondary), null),
      // Discover: songs to play now, seeded by this ACCOUNT's play history
      // on this server — one server's history, so a card here rather than a
      // drawer entry (mStream docs/discovery-page-plan.md §2.9). A browser
      // listing like Albums, not a screen of its own (discovery_listing.dart). Both flags: the
      // taste route 403s with discovery off. A peer never gets it (both
      // pinned false: the route wants a logged-in account, and a peer's
      // plays are its parent's).
      if (server.discoveryAvailable == true &&
          server.discoveryTasteAvailable == true)
        DisplayItem(server, 'Discover', 'execAction', 'discover',
            Icon(Icons.explore, color: VelvetColors.textSecondary), null),
      // Peer Recommendations: leads from the P2P network's snapshots on this
      // server's shelf, seeded by this account's finished songs (mStream
      // docs/peer-recommendations-plan.md §4.2). Full width (homeCardRows).
      // Pinned false on a peer, like Discover.
      if (server.peerRecsAvailable == true)
        DisplayItem(server, 'Peer Recommendations', 'execAction', 'peerRecs',
            Icon(Icons.travel_explore, color: VelvetColors.textSecondary),
            null),
      // Listening stats are one record across every server (this phone's,
      // plus each server's), so they live in the drawer, not under a server.
      // NETWORK: the libraries other servers share with this one. Only when
      // there are some — an empty group would be a header over nothing.
      // NETWORK: the Federation screen — for anyone with peers to browse,
      // and for every server whose build has federation at all: on with no
      // peers yet, or off and waiting for its admin (the screen says which).
      if (!federated &&
          (peers.isNotEmpty ||
              server.federationAvailable == true ||
              server.p2pAvailable == true ||
              server.discoveryP2pAvailable == true)) ...[
        header('Network'),
        if (peers.isNotEmpty || server.federationAvailable == true)
          DisplayItem(
              server,
              'Federation',
              'execAction',
              'federation',
              Icon(Icons.hub_outlined, color: VelvetColors.textSecondary),
              peers.isEmpty ? null : 'sharedLibraries:${peers.length}'),
        // The discovery network: the build has it (an admin can join from
        // here) or it is on (a member gets the catalog and the Discover
        // leads). The card's second line says on/off.
        if (server.p2pAvailable == true || server.discoveryP2pAvailable == true)
          DisplayItem(
              server,
              'P2P Network',
              'execAction',
              'p2pNetwork',
              Icon(Icons.public, color: VelvetColors.textSecondary),
              server.discoveryP2pAvailable == true ? 'p2p:on' : 'p2p:off'),
      ],
      // SERVER: work the server does for you. Torrents have no ping flag —
      // the screen's preflight probe is the gate — but the route is off the
      // federation allowlist, so a peer never gets it.
      // Add from YouTube: the server fetches a video's audio into the
      // library — beside Add torrent, where its gates allow it (the build,
      // uploads, audio conversion, a library; YtdlHub.entryAllowed).
      // Copies: what the server is copying for you from connected servers
      // (Discover's Keep a copy) — only where copies are possible: the
      // plug-ins on, the account may upload, the copy plug-in listed and
      // jobs allowed. Hidden, never grey.
      if (!federated) ...[
        header('Server'),
        DisplayItem(server, 'Add torrent', 'execAction', 'torrents',
            Icon(Icons.downloading, color: VelvetColors.textSecondary), null),
        if (homeYtdlRow(server))
          DisplayItem(server, 'Add from YouTube', 'execAction', 'ytdl',
              Icon(Icons.smart_display_outlined,
                  color: VelvetColors.textSecondary),
              null),
        if (homeCopiesRow(server))
          DisplayItem(server, 'Copies', 'execAction', 'copies',
              Icon(Icons.library_add_outlined,
                  color: VelvetColors.textSecondary),
              null),
      ],
      // A connected server's home: the same Copies card as the user's own
      // home — the copies on the user's own server (the hub's jobsFor(peer)
      // is the parent's) — so they are reached without going back.
      if (federated && homeCopiesRow(server)) ...[
        header('Server'),
        DisplayItem(server, 'Copies', 'execAction', 'copies',
            Icon(Icons.library_add_outlined,
                color: VelvetColors.textSecondary),
            null),
      ],
      // OFFLINE: the library copy on this device — its settings, and the
      // offline landing ([goToOfflineScreen]), which browses the copy for
      // as long as it is open; the second card's second line says what
      // state the copy is in. A federated peer has no copy: the manifest is
      // off its allowlist.
      if (!federated) ...[
        header('Offline'),
        DisplayItem(server, 'Library copy', 'execAction', 'libraryCopy',
            Icon(Icons.cloud_sync_outlined, color: VelvetColors.textSecondary),
            null),
        DisplayItem(
            server,
            'Browse offline',
            'execAction',
            'browseOffline',
            Icon(Icons.cloud_off_outlined, color: VelvetColors.textSecondary),
            offlineCardState(server)),
      ],
    ];

    browserCache.add(sections);
    // Nav screen isn't alphabetical content — just the section list.
    alphabeticalCache.add(false);
    pathCache.add(null); // home nav isn't the file explorer — no path row
    searchTermCache.add(null); // home nav isn't a search result — no term row
    playlistCache.add(null); // ...nor a playlist — no name row
    playlistServerCache.add(null);
    genreFrameCache.add(null); // ...nor the genre list — no source switch
    moodFrameCache.add(null); // ...nor a list to filter by mood
    labelCache.add('Browser');
    artistCache.add(null);
    browserList.addAll(sections);

    _browserLabel.sink.add('Browser');
    _browserStream.sink.add(browserList);
    if (federated) _holdForGate(server);
  }

  /// The hold [peerHomeGate] asks for: the browse calls' loading bar and
  /// tap guard ([beginLoading]) while the gate is read, at most
  /// [kPeerGateWait]. A switch or a Back while it waits lets go of it.
  void _holdForGate(Server peer) {
    final wait = peerHomeGate(peer);
    if (wait == null) return;
    final token = beginLoading();
    unawaited(wait
        .then<void>((_) {})
        .timeout(kPeerGateWait, onTimeout: () {})
        .catchError((_) {})
        .whenComplete(() => endLoading(token)));
  }

  void noServerScreen() {
    _albumDetail.add(null);
    browserCache.clear();
    browserList.clear();
    scrollCache.clear();
    alphabeticalCache.clear();
    pathCache.clear();
    searchTermCache.clear();
    playlistCache.clear();
    playlistServerCache.clear();
    genreFrameCache.clear();
    moodFrameCache.clear();
    labelCache.clear();
    artistCache.clear();

    browserList.add(DisplayItem(null, 'Welcome To mStream', 'addServer', '',
        Icon(Icons.add, color: VelvetColors.textSecondary), 'Click here to add server'));

    _browserStream.sink.add(browserList);
  }

  /// The offline landing: a list frame of what the copy on this device can
  /// browse, headed by a status row and ending with the way back. Its first
  /// row is not an action, so [isHomeList] leaves it a list rather than the
  /// home grid; the action rows dispatch exactly like the home's, and the
  /// browse flag routes them to the index.
  void goToOfflineScreen(Server server) {
    final ix = LibraryIndexManager().index;
    final files = ix?.localCount(server.localname) ?? 0;
    final bytes = ix?.localBytes(server.localname) ?? 0;
    Icon icon(IconData d) => Icon(d, color: VelvetColors.textSecondary);
    // Before the push: the frame keeps the label it is pushed under
    // ([labelCache]), which is what Back from a deeper list restores.
    setBrowserLabel('Offline copy');
    addListToStack([
      DisplayItem(server, 'Offline copy', 'offlineHeader', null,
          Icon(Icons.cloud_off_outlined, color: VelvetColors.primary),
          'offlineFiles:$files:$bytes'),
      DisplayItem(server, 'File Explorer', 'execAction', 'fileExplorer',
          Icon(Icons.folder, color: VelvetColors.warning), null),
      DisplayItem(server, 'Playlists', 'execAction', 'playlists',
          icon(Icons.queue_music), null),
      DisplayItem(server, 'Albums', 'execAction', 'albums', icon(Icons.album),
          null),
      DisplayItem(server, 'Artists', 'execAction', 'artists',
          icon(Icons.library_music), null),
      DisplayItem(server, 'Rated', 'execAction', 'rated', icon(Icons.star),
          null),
      DisplayItem(server, 'Recent', 'execAction', 'recent',
          icon(Icons.query_builder), null),
      DisplayItem(server, 'Back online', 'execAction', 'backOnline',
          icon(Icons.cloud_outlined), null),
    ]);
  }

  void addListToStack(List<DisplayItem> newList,
      {bool alphabetical = false,
      String? path,
      String? searchTerm,
      String? playlist,
      Server? playlistServer,
      GenreListFrame? genreFrame,
      MoodListFrame? moodFrame,
      ArtistContext? artist}) {
    // Capture the current screen's scroll position before navigating
    // forward. sc.hasClients is false when navigation is triggered
    // from a non-Browser context (e.g. tapping File Explorer in the
    // drawer while on the Queue tab) — in that case the user wasn't
    // viewing the previous screen anyway, so 0 is fine. Push happens
    // before the new entry so scrollCache.length stays at
    // browserCache.length - 1 after the next line.
    scrollCache.add(sc.hasClients ? sc.offset : 0.0);

    browserCache.add(newList);
    alphabeticalCache.add(alphabetical);
    pathCache.add(path);
    searchTermCache.add(searchTerm);
    playlistCache.add(playlist);
    playlistServerCache.add(playlist == null ? null : playlistServer);
    genreFrameCache.add(genreFrame);
    moodFrameCache.add(moodFrame);
    labelCache.add(listName);
    artistCache.add(artist);

    browserList
      ..clear()
      ..addAll(newList);

    // Re-attach any in-flight download to its new row instance (seed progress +
    // re-point the tracker) BEFORE emitting, so re-opening a folder mid-download
    // shows the progress bar immediately instead of a blank row.
    DownloadManager().rebindActiveDownloads(newList);

    // Reset to top synchronously BEFORE emitting so the upcoming
    // rebuild lays out at offset 0 in a single frame. Doing this
    // via addPostFrameCallback paints the new list at the inherited
    // offset for one frame, then visibly jumps to top.
    if (sc.hasClients) sc.jumpTo(0);

    _browserStream.sink.add(browserList);

    // Resolve the on-device download badges for this list's file rows in one
    // batched pass (replaces the per-item probe the DisplayItem constructor
    // used to fire). Fire-and-forget: the list is already on screen and the
    // badges flip in with a single re-emit once the disk checks finish.
    unawaited(_resolveDownloadBadges(newList));
  }

  void updateStream() {
    _browserStream.sink.add(browserList);
  }

  // Coalesced re-emit for the high-frequency download-progress path: a
  // "Download all" fires progress ticks across many rows (one per 5% bucket per
  // file), which can land dozens a second. Collapse them to <=1 emit / 100 ms so
  // the whole list isn't rebuilt on every tick. Interactive callers (live search
  // filtering, navigation) keep using updateStream() / the direct sink, so they
  // stay immediate.
  Timer? _downloadRefreshTimer;
  void updateStreamCoalesced() {
    if (_downloadRefreshTimer != null) return; // a flush is already scheduled
    _downloadRefreshTimer = Timer(const Duration(milliseconds: 100), () {
      _downloadRefreshTimer = null;
      _browserStream.sink.add(browserList);
    });
  }

  /// Replaces the current (top) frame's list in place — no push/pop, so the
  /// back-stack is unchanged. Used to refresh a view (e.g. after a playlist
  /// create/rename) without adding a navigation entry.
  void replaceTop(List<DisplayItem> newList) {
    if (browserCache.isNotEmpty) {
      browserCache[browserCache.length - 1] = newList;
    }
    browserList
      ..clear()
      ..addAll(newList);
    DownloadManager().rebindActiveDownloads(newList);
    _browserStream.sink.add(browserList);
    unawaited(_resolveDownloadBadges(newList));
  }

  /// The genre list again, as another kind (its toolbar switch): the top
  /// frame's rows and state replaced in place, no push. Dropped when the top
  /// frame is no longer the genre list (the user moved on mid-load).
  void replaceGenreList(List<DisplayItem> newList, GenreListFrame frame) {
    if (currentGenreFrame == null) return;
    genreFrameCache[genreFrameCache.length - 1] = frame;
    if (sc.hasClients) sc.jumpTo(0);
    replaceTop(newList);
  }

  /// The Albums or Artists list again under a new mood filter: the top
  /// frame's rows and state replaced in place, no push. Dropped when the
  /// top frame is no longer that [page]'s list (the user moved on
  /// mid-load). A [frame] of null — the server stopped echoing (its scores
  /// went) — takes the Filters button and strip away.
  void replaceMoodList(
      MoodPage page, List<DisplayItem> newList, MoodListFrame? frame) {
    if (currentMoodFrame?.page != page) return;
    moodFrameCache[moodFrameCache.length - 1] = frame;
    if (sc.hasClients) sc.jumpTo(0);
    replaceTop(newList);
  }

  /// Swaps the frame [old] (matched by identity) for [newList] wherever it
  /// sits in the back-stack: the top frame re-emits through [replaceTop], a
  /// frame under it is replaced silently and shows when Back reaches it.
  /// False when [old] is no longer on the stack (popped, or the stack was
  /// reset by a server switch) — the caller's view is gone and it should
  /// stop feeding it. Used by a list that fills itself in after it is shown
  /// (Discover: its answers land after the frame is pushed).
  bool replaceFrame(List<DisplayItem> old, List<DisplayItem> newList) {
    final at = browserCache.lastIndexWhere((f) => identical(f, old));
    if (at < 0) return false;
    if (at == browserCache.length - 1) {
      replaceTop(newList);
    } else {
      browserCache[at] = newList;
    }
    return true;
  }

  /// Where the topmost frame that is the open playlist [name] of [server]
  /// sits on the stack, or -1. Matched on the server too: two servers can
  /// each have a playlist of that name.
  int _playlistFrameAt(String name, Server server) {
    for (var i = browserCache.length - 1; i >= 0; i--) {
      if (i < playlistCache.length &&
          playlistCache[i] == name &&
          i < playlistServerCache.length &&
          identical(playlistServerCache[i], server)) {
        return i;
      }
    }
    return -1;
  }

  /// The rows of the topmost frame that is the open playlist [name] of
  /// [server], or null when no frame on the stack is (Back left it, or a
  /// server switch reset the stack).
  List<DisplayItem>? playlistFrame(String name, Server server) {
    final at = _playlistFrameAt(name, server);
    return at < 0 ? null : browserCache[at];
  }

  /// Swaps the rows of the topmost frame that is the open playlist [name]
  /// of [server] for [rows], in place: the top frame re-emits through
  /// [replaceTop], a frame under it is replaced silently. False when no
  /// frame is that playlist. Used by the playlist editor
  /// (util/playlist_edit.dart) to show an edit, then the server's own rows
  /// after it.
  bool replacePlaylistFrame(
      String name, Server server, List<DisplayItem> rows) {
    final at = _playlistFrameAt(name, server);
    if (at < 0) return false;
    if (at == browserCache.length - 1) {
      replaceTop(rows);
    } else {
      browserCache[at] = rows;
    }
    return true;
  }

  // Re-check the on-device download badge for cached file rows against their
  // server's CURRENT storage location, then refresh the browser once. Used
  // after a server's download location changes (and when a storage move
  // finishes) so a badge computed against the old path corrects itself —
  // including clearing a "downloaded" mark for a file that's no longer there.
  Future<void> refreshDownloadStatus(Server server) =>
      _refreshDownloadStatus((i) => i.server == server);

  Future<void> refreshAllDownloadStatus() =>
      _refreshDownloadStatus((_) => true);

  Future<void> _refreshDownloadStatus(bool Function(DisplayItem) match) async {
    final items = <DisplayItem>{};
    for (final frame in browserCache) {
      for (final item in frame) {
        if (item.type == 'file' && match(item)) items.add(item);
      }
    }
    for (final item in browserList) {
      if (item.type == 'file' && match(item)) items.add(item);
    }
    await _resolveDownloadBadges(items);
  }

  // Resolve the on-device "downloaded" badge for the file rows in [items],
  // then re-emit the browser once — but only if a badge actually changed, so a
  // list with no local copies doesn't trigger a redundant full-list rebuild.
  //
  // Groups rows by their server's storage location so getDownloadDir() (a
  // platform-channel / stat call) runs ONCE per distinct location instead of
  // once per row — the per-item cost the DisplayItem constructor used to pay.
  // Within a location the File.exists() probes run in parallel. No-ops when
  // there are no file rows.
  Future<void> _resolveDownloadBadges(Iterable<DisplayItem> items) async {
    final byLocation = <(String, String?), List<DisplayItem>>{};
    for (final i in items) {
      if (i.type != 'file' || i.server == null || i.data == null) continue;
      final key = (i.server!.storageMode, i.server!.storageBasePath);
      (byLocation[key] ??= <DisplayItem>[]).add(i);
    }
    if (byLocation.isEmpty) return;

    var changed = false;
    for (final entry in byLocation.entries) {
      final (mode, base) = entry.key;
      final dir = await FileExplorer().getDownloadDir(mode, base);
      final rows = entry.value;
      final before = [for (final i in rows) i.downloadProgress];
      await Future.wait(rows.map((i) => i.recheckDownloadedIn(dir)));
      for (var k = 0; k < rows.length; k++) {
        if (rows[k].downloadProgress != before[k]) changed = true;
      }
    }
    if (changed) updateStream();
  }

  void popBrowser() {
    if (BrowserManager().browserCache.length < 2) {
      return;
    }

    // Backing out of the offline landing ends browsing the copy by choice.
    final leaving = browserCache.last;
    if (leaving.isNotEmpty && leaving.first.type == 'offlineHeader') {
      final s = leaving.first.server;
      if (s != null && !s.offlineAuto) ServerManager().leaveOffline(s);
    }
    browserCache.removeLast();
    if (alphabeticalCache.isNotEmpty) alphabeticalCache.removeLast();
    if (pathCache.isNotEmpty) pathCache.removeLast();
    if (searchTermCache.isNotEmpty) searchTermCache.removeLast();
    if (playlistCache.isNotEmpty) playlistCache.removeLast();
    if (playlistServerCache.isNotEmpty) playlistServerCache.removeLast();
    if (genreFrameCache.isNotEmpty) genreFrameCache.removeLast();
    if (moodFrameCache.isNotEmpty) moodFrameCache.removeLast();
    if (labelCache.isNotEmpty) labelCache.removeLast();
    if (artistCache.isNotEmpty) artistCache.removeLast();
    browserList
      ..clear()
      ..addAll(browserCache.last);

    // Back on a home drawn before the library copy changed: draw it again.
    if (browserCache.length == 1 && _offlineCardStale(browserList)) {
      goToNavScreen();
      return;
    }

    // Restore scroll BEFORE emitting so the rebuilt ListView lays
    // out at the target offset in its first frame. Going through
    // addPostFrameCallback paints the list at the top first, then
    // visibly jumps — the jank the user reported. Flutter auto-
    // clamps out-of-bounds offsets in the new layout (worst case:
    // content shrunk since we left, lands at the new bottom), so
    // no explicit clamp is needed here.
    if (scrollCache.isNotEmpty && sc.hasClients) {
      sc.jumpTo(scrollCache.removeLast());
    } else if (scrollCache.isNotEmpty) {
      // No clients to restore against, but keep the stack invariant.
      scrollCache.removeLast();
    }

    _browserStream.sink.add(browserList);

    // The label of the frame Back landed on (the home's is 'Browser').
    if (BrowserManager().browserCache.length == 1) {
      _browserLabel.sink.add('Browser');
    } else if (labelCache.isNotEmpty) {
      setBrowserLabel(labelCache.last);
    }
  }

  void removeAll(String data, Server? server, String type) {
    browserList.removeWhere(
        (e) => e.server == server && e.data == data && e.type == type);
    _browserStream.sink.add(browserList);

    for (var b in browserCache) {
      b.removeWhere(
          (e) => e.server == server && e.data == data && e.type == type);
    }
    // Known limitation: removing items shifts subsequent scroll
    // offsets but scrollCache isn't recalculated. On back-nav to a
    // filtered screen the saved offset may be too large — popBrowser
    // clamps to maxScrollExtent so the worst case is "lands at the
    // bottom" rather than crashing.
  }

  void dispose() {
    _migrationSub?.cancel();
    _letterStripSub?.cancel();
    _downloadRefreshTimer?.cancel();
    _browserStream.close();
    _browserLabel.close();
    _albumDetail.close();
    _albumDetailSongs.close();
    _search.close();
    _searchFocused.close();
    _loading.close();
  }

  Stream<List<DisplayItem>> get browserListStream => _browserStream.stream;
  Stream<String> get browserLabelStream => _browserLabel.stream;
  Stream<DisplayItem?> get albumDetailStream => _albumDetail.stream;
  DisplayItem? get albumDetail => _albumDetail.value;
  Stream<({bool open, String query})> get searchStream => _search.stream;
  ({bool open, String query}) get search => _search.value;
  Stream<bool> get searchFocusedStream => _searchFocused.stream;
  bool get searchFocused => _searchFocused.value;
}
