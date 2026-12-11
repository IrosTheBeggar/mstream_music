import 'dart:async';

import './file_explorer.dart';
import './server_capabilities.dart';
import './server_list.dart';
import './browser_list.dart';
import './app_messenger.dart';
import './log_manager.dart';
import './library_index.dart';
import './library_source.dart';
import './outbox.dart';
import './settings.dart';
import '../objects/server.dart';
import '../util/local_copy.dart';
import 'auto_dj_manager.dart';
import '../objects/discovery.dart';
import '../objects/display_item.dart';
import '../objects/genre_source.dart';
import '../objects/lyrics.dart';
import '../objects/mood_filter.dart';
import '../objects/metadata.dart';
import 'media.dart';
import '../util/decode_json.dart';
import '../util/album_songs_body.dart';
import '../util/media_format.dart';
import '../util/auto_dj_wire.dart' show EmbeddingsReading, readEmbeddingsAnswer;
import '../util/server_version.dart';
import '../util/stream_url.dart';
import '../theme/velvet_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:audio_service/audio_service.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';

/// Thrown by [ApiManager.makeServerCall] when the user backed out of the
/// browse (Back cancels the in-flight fetch) — not a failure to report.
class BrowseCancelled implements Exception {
  const BrowseCancelled();
  @override
  String toString() => 'BrowseCancelled';
}

/// What an album listing's item says beyond its name (mStream since 6.28),
/// kept on [item]: whether its `album_artist` key names one credit (known),
/// null (the group's rows disagree) or is absent (an older server: unknown);
/// `compilation`, its track `artists`, `track_count`, `duration` and the
/// years its rows span. A connected server's album whose credits disagree
/// reads as its artists ("ALM, Night Owl Radio") rather than a bare year.
void _keepAlbumFacts(DisplayItem item, Map e) {
  if (e.containsKey('album_artist')) {
    item.creditState = item.albumArtist != null
        ? AlbumCredit.known
        : AlbumCredit.disagree;
  }
  final c = e['compilation'];
  if (c is bool) item.compilation = c;
  final artists = e['artists'];
  if (artists is List) {
    item.artists = List.unmodifiable([
      for (final a in artists)
        if (a is String && a.trim().isNotEmpty) a,
    ]);
  }
  item.trackCount = _whole(e['track_count']);
  final d = e['duration'];
  if (d is num && d.isFinite && d > 0) {
    item.duration = Duration(milliseconds: (d * 1000).round());
  }
  item.yearMin = _whole(e['year_min']);
  item.yearMax = _whole(e['year_max']);
  if (item.creditState == AlbumCredit.disagree &&
      item.artists.isNotEmpty &&
      item.server?.isFederated == true) {
    item.subtext = item.artists.join(', ');
  }
}

/// A whole number from an int, a num or a numeric string; null otherwise.
int? _whole(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.isFinite ? v.toInt() : null;
  if (v is String) return int.tryParse(v.trim());
  return null;
}

class ApiManager {
  ApiManager._privateConstructor();
  static final ApiManager _instance = ApiManager._privateConstructor();
  factory ApiManager() {
    return _instance;
  }

  // One keep-alive client for the direct (non-browse) calls — ratings,
  // metadata / lyrics / discovery / search fetches fire in bursts (queue
  // enrichment posts one per track, the Discover screen 3-4 per seed), and
  // the top-level http.* functions create and close a Client per call, paying
  // a fresh TCP+TLS handshake every time. makeServerCall deliberately keeps
  // its per-request Client: closing that one is what makes Back-cancel
  // actually abort a browse fetch.
  http.Client _direct = http.Client();

  /// Drop pooled connections. Called when the server list changes so sockets
  /// to a removed or re-credentialed server don't linger.
  void resetDirectClient() {
    _direct.close();
    _direct = http.Client();
  }

  /// The pooled client itself, for the direct-call clients that live beside
  /// ApiManager (DiscoveryPluginsApi). Read it per call: [resetDirectClient]
  /// replaces it.
  http.Client get directClient => _direct;

  /// A browse fetch failed for a reason other than the user backing out:
  /// log it and say so on screen. Every browse getter used to swallow its
  /// failure with the log line alone, so a request that timed out — a
  /// tunnel mid-reconnect, a server that stopped answering — looked exactly
  /// like a tap that did nothing (mStream#1101: "click on albums, no
  /// response"). The status strip explains a Quick Connect state; this is
  /// the one line for the request itself, rate-limited so a burst of
  /// failures (a resume refresh plus a tap) reads as one.
  void _browseFailed(String what, Object err) {
    appLog('[api] $what failed: $err');
    if (err is BrowseCancelled) return;
    final now = DateTime.now();
    final last = _lastBrowseFailureSnack;
    if (last != null && now.difference(last) < const Duration(seconds: 5)) {
      return;
    }
    _lastBrowseFailureSnack = now;
    showGlobalSnack(appL10n().browseLoadFailed);
  }

  DateTime? _lastBrowseFailureSnack;

  /// Told when a connected server's browse call got no answer — the
  /// network, a timeout, a 5xx — so the app can say so: "Stage Peer B not
  /// answering" (screens/discovery/copies_hub.dart installs it). Never for a
  /// refusal (a 4xx), nor a call Back cancelled. The page stays as it was.
  static void Function(Server peer)? onPeerNotAnswering;

  /// When each connected server was last said not to answer: one browse
  /// step fires several calls, and says so once.
  final Map<Server, DateTime> _peerToldAt = Map.identity();

  void _peerNotAnswering(Server server, int loadToken) {
    if (!server.isFederated) return;
    if (BrowserManager().isLoadCancelled(loadToken)) return;
    final tell = onPeerNotAnswering;
    if (tell == null) return;
    final now = DateTime.now();
    // The server's own line says it: [_browseFailed]'s generic one holds
    // back for the failure that follows.
    _lastBrowseFailureSnack = now;
    final last = _peerToldAt[server];
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      return;
    }
    _peerToldAt[server] = now;
    tell(server);
  }

  /// POST /api/v1/db/genres — returns the server's distinct genre
  /// list with track counts, of one [source] kind or both. Used by the
  /// Auto DJ Genres sheet.
  ///
  /// Each entry is `{ name: String, track_count: int }`; `sources` is how
  /// many genres each kind has, null from a server that can't tell.
  Future<({List<Map<String, dynamic>> genres, GenreSources? sources})>
      getGenres({
    Server? useThisServer,
    List<String>? ignoreVPaths,
    GenreSource source = GenreSource.both,
  }) async {
    final server = useThisServer ?? ServerManager().currentServer;
    if (server == null) throw Exception('No server selected');
    // Browsing the library copy: the counts the last run stored. The index
    // keeps no kind per genre, so it lists them all and says nothing of
    // `sources` — as a server that predates the filter does.
    final local = _localSource(server);
    if (local != null) {
      return (
        genres: <Map<String, dynamic>>[
          for (final g in local.index.genres(server.localname))
            {'name': g.name, 'track_count': g.trackCount},
        ],
        sources: null,
      );
    }

    // A server that predates the source filter ignores `source` and sends
    // no `sources` (genre_source.dart).
    final body = <String, dynamic>{...source.listBody};
    if (ignoreVPaths != null && ignoreVPaths.isNotEmpty) {
      body['ignoreVPaths'] = ignoreVPaths;
    }

    final response = await _direct
        .post(
          server.apiUri('/api/v1/db/genres'),
          body: jsonEncode(body),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode > 299) {
      throw Exception('Failed to fetch genres (HTTP ${response.statusCode})');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      genres: List<Map<String, dynamic>>.from(decoded['genres'] ?? []),
      sources: GenreSources.fromJson(decoded['sources']),
    );
  }

  /// POST /api/v1/share — creates a share link for [filepaths] on
  /// [server]. [expiresInDays] null means the link never expires.
  /// Returns the raw server response (notably `playlistId`).
  Future<Map<String, dynamic>> sharePlaylist({
    required Server server,
    required List<String> filepaths,
    int? expiresInDays,
  }) async {
    final uri = server.apiUri('/api/v1/share');
    final body = <String, dynamic>{'playlist': filepaths};
    if (expiresInDays != null) body['time'] = expiresInDays;

    final response = await _direct
        .post(
          uri,
          body: json.encode(body),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode > 299) {
      throw Exception('Share failed (HTTP ${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// `GET /api/v1/lyrics?path=<vpath/relpath>` — fetches the lyrics the server has
  /// stored for a track (embedded plain text and/or a synced LRC). Returns null
  /// when there are none for this track (404) or the server predates the lyrics
  /// API; throws only on an unexpected transport / HTTP error so the lyrics
  /// screen can offer a retry. Direct http (like [rateSong]) so it stays off the
  /// browser loading bar. [filepath] is the track's data path — a leading slash
  /// is tolerated, and each segment is encoded like the stream-URL builder so
  /// spaces / specials are escaped while the `/` separators stay literal.
  Future<LyricsResult?> fetchLyrics(Server server, String filepath) async {
    final encodedPath = filepath
        .split('/')
        .where((s) => s.isNotEmpty)
        .map(Uri.encodeComponent)
        .join('/');
    final uri = Uri.parse('${server.effectiveBaseUrl}/api/v1/lyrics'
        '?path=$encodedPath${server.localTokenQuery}');

    final response = await _direct
        .get(uri, headers: {'x-access-token': server.authToken ?? ''})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 404) return null; // no lyrics for this track
    if (response.statusCode > 299) {
      throw Exception('Lyrics fetch failed (HTTP ${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    final result = LyricsResult.fromJson(decoded);
    return result.isEmpty ? null : result;
  }

  Future makeServerCall(Server? currentServer, String location, Map payload,
      String getOrPost,
      {bool cancelable = true}) async {
    // Bracket every browse fetch so the browser can show one global loading bar,
    // block taps while it's in flight, and (when [cancelable]) let Back cancel
    // it. The per-call http.Client is what makes cancelLoading() actually abort
    // the request: closing the client makes the pending get/post throw. Mutating
    // calls (playlist create / rename / delete) pass cancelable: false so Back
    // can't abort them mid-flight — they still show the bar + block taps, they
    // just run to completion. The finally balances the in-flight set and closes
    // the client on every path (throw / HTTP error / cancel) so a socket is
    // never leaked.
    final client = http.Client();
    final int loadToken = BrowserManager()
        .beginLoading(onCancel: cancelable ? client.close : null);
    try {
      // The server the caller names — an item's own server — else the one
      // being browsed. Discover lists a connected server's albums and songs
      // while the user's own server is current: opening one of them must ask
      // that connected server (through the parent's proxy, server.apiUri),
      // not the current one. (Until 2026-10-20 the argument was ignored, so
      // such an album opened the current server's same-named album.)
      Server server = currentServer ??
          ServerManager().currentServer ??
          (throw Exception('No Server Selected'));

      Uri currentUri = server.apiUri(location);

      final sw = Stopwatch()..start();
      Future<http.Response> send() => getOrPost == 'GET'
          ? client.get(currentUri, headers: {'x-access-token': server.authToken ?? ''})
          : client.post(currentUri, body: json.encode(payload), headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? ''
            });
      http.Response response;
      // Transport, not identity: a peer of an iroh parent rides that tunnel.
      final bool isIroh = server.isIrohTransport;
      try {
        // For iroh, bound the request so a wedged tunnel fails fast instead of
        // hanging the global loading bar. HTTP gets a generous bound too — a
        // black-holed server (wrong LAN IP, firewalled port) used to hang the
        // bar for the OS TCP timeout, minutes. Back-cancel still aborts sooner.
        response = await send()
            .timeout(Duration(seconds: isIroh ? 20 : 30));
      } catch (e) {
        // The user backed out: closing the client is what made this throw.
        if (cancelable && BrowserManager().isLoadCancelled(loadToken)) {
          throw const BrowseCancelled();
        }
        // An iroh connection error usually means the tunnel is mid-drop; give the
        // self-healing tunnel a moment to recover, then retry once.
        if (isIroh) {
          // Wait for THIS call's server (the tunnel may be serving a background
          // playback server instead of the browsed one).
          final ready = await ServerManager()
              .awaitTunnelReady(server: server, caller: 'browse');
          if (!ready) {
            appLog('[api] iroh tunnel down; $getOrPost $location failed: $e');
            _peerNotAnswering(server, loadToken);
            rethrow;
          }
          currentUri = server.apiUri(location);
          response = await send().timeout(const Duration(seconds: 20));
        } else {
          appLog('[api] $getOrPost $location → error: $e '
              '(${sw.elapsedMilliseconds}ms)');
          _peerNotAnswering(server, loadToken);
          rethrow;
        }
      }
      appLog('[api] $getOrPost $location → ${response.statusCode} '
          '(${sw.elapsedMilliseconds}ms)');

      // A direct peer refusing our guest token: the parent can hand out a
      // fresh one, and the tunnel keeps its port meanwhile.
      if (response.statusCode == 401 && server.isDirect) {
        unawaited(ServerManager().onDirectAuthRejected(server));
      }
      if (response.statusCode > 299) {
        if (response.statusCode >= 500) _peerNotAnswering(server, loadToken);
        throw Exception('Server Call Failed');
      }

      // Back was pressed while this was in flight: drop the result so a slow
      // folder can't pop onto the stack after the user cancelled / navigated.
      // Skipped for non-cancelable mutations — those must run to completion.
      if (cancelable && BrowserManager().isLoadCancelled(loadToken)) {
        throw const BrowseCancelled();
      }

      // Whole-library payloads (artists / albums / playlist loads / recursive
      // listings) run multi-MB — decode those off the UI isolate. Awaited
      // here, inside the try, so the loading bar, the tap-guard and
      // Back-to-cancel cover the decode as well: a big library takes long
      // enough to decode that a second tap or a Back press lands in it.
      final decoded = await decodeJsonBody(response.body);
      if (cancelable && BrowserManager().isLoadCancelled(loadToken)) {
        throw const BrowseCancelled();
      }
      return decoded;
    } finally {
      client.close();
      BrowserManager().endLoading(loadToken);
    }
  }

  Future<void> getRecursiveFiles(String directory,
      {required Server useThisServer}) async {
    try {
      final List<String> paths;
      var meta = const <String, MusicMetadata>{};
      final local = _localSource(useThisServer);
      if (local != null) {
        // Offline: the index knows every path under the folder and its
        // metadata, no round-trip at all.
        (paths, meta) = await local.recursiveTracks(useThisServer, directory);
      } else {
        final res = await makeServerCall(useThisServer,
            '/api/v1/file-explorer/recursive', {"directory": directory}, 'POST');
        paths = [for (final e in res as List) e.toString()];
        // The recursive endpoint returns bare paths, so fetch the metadata in
        // ONE batched request — never per row, because a recursive folder can
        // be thousands of files. Version-gated and best-effort exactly like
        // prefillMetadata: on an older server, a request failure, or a track
        // the DB doesn't know, the row queues bare (today's behaviour) and
        // tops itself up as it becomes current.
        if (paths.isNotEmpty &&
            !metadataBatchKnownUnsupported(
                ServerVersion.tryParse(useThisServer.serverVersion))) {
          meta = await fetchTrackMetadataBatch(useThisServer, paths);
        }
      }
      if (paths.isEmpty) return;

      // Resolve the download dir ONCE; the per-file existence check is a
      // cheap stat. Carrying localPath means an already-downloaded copy
      // plays from disk immediately, instead of streaming until the offline
      // sweep happens to re-mark it.
      final dir = await FileExplorer().getDownloadDir(
          useThisServer.storageMode, useThisServer.storageBasePath);

      final items = <MediaItem>[];
      for (final p in paths) {
        final m = meta[p.startsWith('/') ? p.substring(1) : p];
        final artUrl = m?.albumArt != null
            ? buildAlbumArtUrl(useThisServer, m!.albumArt!, compress: 'l')
            : null;
        // The download tree (the same on-disk formula the sweep writes with),
        // the server's mirror root or a kept transcode — the first one this
        // platform can play; see playableLocalCopy.
        final localPath = playableLocalCopy(useThisServer, dir, p);
        final isLocal = localPath != null;
        items.add(MediaItem(
          // Same transcode-aware stream URL as the rest of the app (honors
          // the /transcode endpoint + codec/bitrate when transcoding is on).
          id: buildServerStreamUrl(useThisServer, p),
          title: m?.title ?? p.split("/").last,
          album: m?.album,
          artist: m?.artistDisplay ?? m?.artist,
          genre: m?.genreLabel,
          duration: m?.duration,
          artUri: artUrl == null ? null : Uri.parse(artUrl),
          extras: {
            if (m != null)
              // The same full map a browse-added track gets.
              ...queueExtras(m,
                  server: useThisServer.localname, path: p, artUrl: artUrl)
            else ...{
              // No metadata block — keep the bare shape. Deliberately NOT
              // queueExtras(null): that writes hasLyrics, whose presence
              // marks an item as complete and would stop _topUpExtras from
              // lazily filling it in as it plays.
              'server': useThisServer.localname,
              'path': p,
            },
            if (isLocal) 'localPath': localPath,
          },
        ));
      }
      final handler = MediaManager().audioHandler;
      final wasEmpty = handler.queue.value.isEmpty;
      // One batch append: a single queue emission + one backend call, instead
      // of N of each (every per-item add re-ran the whole-queue listeners —
      // iroh scan + offline sweep — making a big "Add all" O(N²)).
      await handler.addQueueItems(items);
      // "Add all" onto an EMPTY queue starts playing from the first track —
      // the same contract addRowsToQueue documents (a first add from a fresh
      // state shouldn't require a separate play press). addQueueItems parked
      // the spot on track 1, so the idle re-seed opens there rather than on
      // the idle stub's landing row.
      if (wasEmpty) await handler.play();
    } catch (err) {
      _browseFailed('getRecursiveFiles', err);
    }
  }

  Future<void> getPlaylists({Server? useThisServer}) async {
    try {
      final server = _browseServer(useThisServer);
      final list = await _sourceFor(server).playlists(server);
      BrowserManager().setBrowserLabel('Playlists');
      BrowserManager().addListToStack(list);
    } catch (err) {
      _browseFailed('getPlaylists', err);
    }
  }

  /// Re-fetches playlists and replaces the current view in place (no new
  /// back-stack frame) — used after a create / rename so the list updates
  /// without pushing a navigation entry.
  Future<void> refreshPlaylists() async {
    try {
      final server = _browseServer(null);
      BrowserManager().replaceTop(await _sourceFor(server).playlists(server));
    } catch (err) {
      appLog('[api] refreshPlaylists failed: $err');
    }
  }

  /// Creates an empty playlist (POST /playlist/new). Throws on failure (e.g. the
  /// server's 400 when the name already exists) so the caller can surface it.
  Future<void> createPlaylist(String title) async {
    final server = _browseServer(null);
    final payload = {'title': title};
    if (server.browseOffline) {
      if (!OutboxManager().enqueue(server, OutboxOp.playlistNew, payload)) {
        throw Exception('Playlist create failed (offline, no index)');
      }
    } else {
      await makeServerCall(server, '/api/v1/playlist/new', payload, 'POST',
          cancelable: false);
      OutboxManager().applyLocally(server, OutboxOp.playlistNew, payload);
    }
    await refreshPlaylists();
  }

  /// POST /api/v1/playlist/add-song — appends the track at [filepath] to
  /// [playlist] on [server], which creates the playlist server-side when it
  /// doesn't exist yet (so "new playlist" needs no separate create call).
  /// [server] is explicit so a mixed-server context adds to the track's own
  /// server. The endpoint stores the vpath-relative filepath — the same form
  /// playlist/load returns — so the client's leading slash is stripped
  /// ([rateSong] convention). Throws on failure so callers can surface it.
  Future<void> addSongToPlaylist(
      Server server, String playlist, String filepath) async {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    final payload = {'playlist': playlist, 'song': fp};
    if (server.browseOffline) {
      if (!OutboxManager().enqueue(server, OutboxOp.playlistAdd, payload)) {
        throw Exception('Add to playlist failed (offline, no index)');
      }
      return;
    }
    final response = await http
        .post(
          server.apiUri('/api/v1/playlist/add-song'),
          body: jsonEncode({'playlist': playlist, 'song': fp}),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode > 299) {
      throw Exception('Add to playlist failed (HTTP ${response.statusCode})');
    }
    OutboxManager().applyLocally(server, OutboxOp.playlistAdd, payload);
  }

  /// POST /api/v1/playlist/save — create-or-OVERWRITE [playlist] on
  /// [server] with exactly [filepaths] (vpath form; leading slashes
  /// stripped): the bulk, atomic counterpart of [addSongToPlaylist], used
  /// by "Save as playlist" flows. Throws on failure.
  Future<void> savePlaylist(
      Server server, String playlist, List<String> filepaths) async {
    final songs = [
      for (final f in filepaths) f.startsWith('/') ? f.substring(1) : f,
    ];
    final payload = {'title': playlist, 'songs': songs};
    if (server.browseOffline) {
      if (!OutboxManager().enqueue(server, OutboxOp.playlistSave, payload)) {
        throw Exception('Playlist save failed (offline, no index)');
      }
      return;
    }
    final response = await http
        .post(
          server.apiUri('/api/v1/playlist/save'),
          body: jsonEncode({'title': playlist, 'songs': songs}),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode > 299) {
      throw Exception('Playlist save failed (HTTP ${response.statusCode})');
    }
    OutboxManager().applyLocally(server, OutboxOp.playlistSave, payload);
  }

  /// Renames a playlist (POST /playlist/rename). Throws on failure.
  Future<void> renamePlaylist(String oldName, String newName) async {
    final server = _browseServer(null);
    final payload = {'oldName': oldName, 'newName': newName};
    if (server.browseOffline) {
      if (!OutboxManager().enqueue(server, OutboxOp.playlistRename, payload)) {
        throw Exception('Playlist rename failed (offline, no index)');
      }
    } else {
      await makeServerCall(server, '/api/v1/playlist/rename', payload, 'POST',
          cancelable: false);
      OutboxManager().applyLocally(server, OutboxOp.playlistRename, payload);
    }
    await refreshPlaylists();
  }

  Future<void> removePlaylist(String playlistId,
      {Server? useThisServer}) async {
    final server = _browseServer(useThisServer);
    final payload = {'playlistname': playlistId};
    if (server.browseOffline) {
      if (!OutboxManager().enqueue(server, OutboxOp.playlistDelete, payload)) {
        appLog('[api] removePlaylist failed: offline, no index');
        return;
      }
    } else {
      try {
        await makeServerCall(server, '/api/v1/playlist/delete', payload, 'POST',
            cancelable: false);
      } catch (err) {
        // TODO: Handle Errors
        appLog('[api] removePlaylist failed: $err');
        return;
      }
      OutboxManager().applyLocally(server, OutboxOp.playlistDelete, payload);
    }

    BrowserManager().removeAll(playlistId, server, 'playlist');
  }

  Future<void> searchServer(String search) async {
    try {
      final server = _browseServer(null);
      final list = await _sourceFor(server).search(server, search);
      BrowserManager().setBrowserLabel('Search');
      // Stash the query on the frame so the results view shows a "Results for
      // …" subheader (and it reverts on back-nav, like the file-explorer path).
      BrowserManager().addListToStack(list, searchTerm: search);
    } catch (err) {
      _browseFailed('searchServer', err);
    }
  }

  /// The server the browse lists are for: the one asked for, else the
  /// current one. Throws like makeServerCall did when there is none.
  Server _browseServer(Server? useThisServer) =>
      useThisServer ??
      ServerManager().currentServer ??
      (throw Exception('No Server Selected'));

  /// The library index, when this server is being browsed offline and the
  /// index is open — otherwise null and the server answers.
  LocalLibrarySource? _localSource(Server s) {
    final ix = LibraryIndexManager().index;
    return s.browseOffline && ix != null ? LocalLibrarySource(ix) : null;
  }

  LibrarySource _sourceFor(Server s) =>
      _localSource(s) ?? HttpLibrarySource(this);

  /// Shows a mood page's list that the library index answered (this server
  /// is browsed offline) where the server's answer would have gone. The
  /// index cannot filter by mood, so the list carries no mood frame — and a
  /// filter change ([replace]) on a list opened online swaps in the
  /// unfiltered rows.
  void _showIndexList(List<DisplayItem> list,
      {required MoodPage page,
      required String label,
      bool replace = false,
      bool alphabetical = false}) {
    if (replace) {
      BrowserManager().replaceMoodList(page, list, null);
      return;
    }
    BrowserManager().setBrowserLabel(label);
    BrowserManager().addListToStack(list, alphabetical: alphabetical);
  }

  /// The Albums list, under the page's mood filter when one is set (a POST
  /// with `moods`; a plain GET otherwise). [replace] re-lists the open list
  /// in place (a filter change) instead of pushing it. Browsed offline, the
  /// library index answers, unfiltered.
  Future<void> getAlbums({Server? useThisServer, bool replace = false}) async {
    try {
      final server = _browseServer(useThisServer);
      final local = _localSource(server);
      if (local != null) {
        _showIndexList(await local.albums(server),
            page: MoodPage.albums,
            label: 'Albums',
            replace: replace,
            alphabetical: true);
        return;
      }
      final asked = _moodAsk(MoodPage.albums);
      final res = await makeServerCall(
          useThisServer, '/api/v1/db/albums', asked.body, asked.method);
      if (replace && asked.generation != MoodFilters().generation(MoodPage.albums)) {
        return; // a newer filter was asked for meanwhile
      }
      final moodFrame =
          MoodListFrame.fromAnswer(res, useThisServer, MoodPage.albums);

      List<DisplayItem> newList = [];
      res['albums'].forEach((e) {
        // Newer servers include `album_artist`; fold it into the subtitle as
        // "Artist · Year" for the browse card/list. Older servers omit it, so
        // the subtitle gracefully falls back to just the year.
        final artist = (e['album_artist'] ?? e['albumArtist'] ?? e['artist'])
            ?.toString()
            .trim();
        final year = e['year']?.toString().trim();
        final subtitle = [
          if (artist != null && artist.isNotEmpty) artist,
          if (year != null && year.isNotEmpty) year,
        ].join(' · ');
        DisplayItem newItem = DisplayItem(
            useThisServer,
            e['name'],
            'album',
            e['name'],
            Icon(Icons.album, color: VelvetColors.textSecondary),
            subtitle);
        newItem.altAlbumArt = e['album_art_file'];
        // Carried so the album detail's album-songs call opens exactly this
        // album when two share a name (see albumSongsBody).
        newItem.albumArtist = albumArtistOf(e['album_artist']);
        newItem.year = albumYearOf(e['year']);
        _keepAlbumFacts(newItem, e);
        newList.add(newItem);
      });

      if (replace) {
        BrowserManager().replaceMoodList(MoodPage.albums, newList, moodFrame);
      } else {
        BrowserManager().setBrowserLabel('Albums');
        BrowserManager()
            .addListToStack(newList, alphabetical: true, moodFrame: moodFrame);
      }
    } catch (err) {
      _browseFailed('getAlbums', err);
    }
  }

  /// How a mood-filtered list is asked for: a POST carrying the page's
  /// filter, or the plain GET every server answers when there is none —
  /// and the filter's generation, so a re-list can tell it was overtaken.
  ({Map body, String method, int generation}) _moodAsk(MoodPage page) {
    final moods = MoodFilters().of(page).toJson();
    return (
      body: moods == null ? const {} : {'moods': moods},
      method: moods == null ? 'GET' : 'POST',
      generation: MoodFilters().generation(page),
    );
  }

  /// The Filters sheet's Done (or the strip's Clear) on an Albums, Artists,
  /// Rated or Recent list: remember [filter] (and a song list's [sort]) for
  /// the page and re-list the open list in place. The badge and the strip
  /// show the new choice at once; the rows follow when the answer lands (an
  /// older answer landing later is dropped). Nothing is asked again when
  /// the list would come back the same (a level picked with no mood set).
  Future<void> setMoodFilter(MoodListFrame frame, MoodFilter filter,
      {MoodSort? sort}) async {
    final ask = MoodFilters().set(frame.page, filter, sort: sort);
    BrowserManager().updateStream();
    if (!ask) return;
    if (frame.page == MoodPage.albums) {
      await getAlbums(useThisServer: frame.server, replace: true);
    } else if (frame.page == MoodPage.artists) {
      await getArtists(useThisServer: frame.server, replace: true);
    } else if (frame.page == MoodPage.rated) {
      await getRated(useThisServer: frame.server, replace: true);
    } else if (frame.page == MoodPage.recent) {
      await getRecentlyAdded(useThisServer: frame.server, replace: true);
    }
  }

  /// Fetches an album's songs as a list of `file` DisplayItems WITHOUT touching
  /// the browser stack — used by the album detail screen, which renders its own
  /// tracklist. Throws on a server error so the caller can show its own state.
  /// Browsed offline, the library index answers — by album name alone, as
  /// the index keeps no album identity to narrow by.
  Future<List<DisplayItem>> fetchAlbumSongs(String? album,
      {Server? useThisServer,
      int? year,
      String? albumArtist,
      String? artist}) async {
    final server = _browseServer(useThisServer);
    final local = _localSource(server);
    if (local != null) return local.albumSongs(server, album);
    final res = await makeServerCall(
        useThisServer,
        '/api/v1/db/album-songs',
        albumSongsBody(album,
            year: year, albumArtist: albumArtist, artist: artist),
        'POST');

    final List<DisplayItem> newList = [];
    res.forEach((e) {
      MusicMetadata m = MusicMetadata.fromServerMap(e['metadata']);

      DisplayItem newItem = DisplayItem(
          useThisServer,
          e['filepath'],
          'file',
          '/${e['filepath']}',
          Icon(Icons.music_note, color: VelvetColors.accent),
          null);

      newItem.metadata = m;

      newList.add(newItem);
    });
    return newList;
  }

  Future<void> getAlbumSongs(String? album,
      {Server? useThisServer, int? year, String? albumArtist}) async {
    List<DisplayItem> newList;
    try {
      newList = await fetchAlbumSongs(album,
          useThisServer: useThisServer, year: year, albumArtist: albumArtist);
    } catch (err) {
      _browseFailed('getAlbumSongs', err);
      return;
    }

    BrowserManager().addListToStack(newList);
  }

  /// A song list's mood filter (Rated, Recent): their answers are bare
  /// arrays with no echo, so the filters go by the server's flag
  /// (Server.moodFiltersAvailable — off for a connected server, whose routes
  /// may refuse the key). `moods` is the page's filter in its wire form, null
  /// when the server cannot filter or nothing is set; `sort` is the order to
  /// show the answer in; `generation` lets a re-list tell it was overtaken.
  ({
    MoodListFrame? frame,
    Map<String, dynamic>? moods,
    MoodSort sort,
    int generation
  }) _songListMoods(MoodPage page, Server? useThisServer) {
    final server = useThisServer ?? ServerManager().currentServer;
    final can = server?.moodFiltersAvailable == true;
    return (
      frame: can ? MoodListFrame(useThisServer, page) : null,
      moods: can ? MoodFilters().of(page).toJson() : null,
      sort: can ? MoodFilters().orderOf(page) : MoodSort.list,
      generation: MoodFilters().generation(page),
    );
  }

  /// The Recent list (the 100 newest songs), under the page's mood filter
  /// where the server can filter — then the 100 newest that match.
  /// [replace] re-lists the open list in place (a filter change). Browsed
  /// offline, the library index answers, unfiltered.
  Future<void> getRecentlyAdded(
      {Server? useThisServer, bool replace = false}) async {
    try {
      final server = _browseServer(useThisServer);
      final local = _localSource(server);
      if (local != null) {
        _showIndexList(await local.recent(server),
            page: MoodPage.recent, label: 'Recent', replace: replace);
        return;
      }
      final asked = _songListMoods(MoodPage.recent, useThisServer);
      final res = await makeServerCall(
          useThisServer,
          '/api/v1/db/recent/added',
          {'limit': 100, if (asked.moods != null) 'moods': asked.moods},
          'POST');
      if (replace &&
          asked.generation != MoodFilters().generation(MoodPage.recent)) {
        return; // a newer filter was asked for meanwhile
      }

      List<DisplayItem> newList = [];
      res.forEach((e) {
        MusicMetadata m = MusicMetadata.fromServerMap(e['metadata']);

        DisplayItem newItem = DisplayItem(
            useThisServer,
            e['filepath'],
            'file',
            '/${e['filepath']}',
            Icon(Icons.music_note, color: VelvetColors.accent),
            null);

        newItem.metadata = m;
        newItem.moodMatch = moodMatchOf(e);

        newList.add(newItem);
      });
      if (asked.sort == MoodSort.match) newList = byMoodMatch(newList);
      if (replace) {
        BrowserManager().replaceMoodList(MoodPage.recent, newList, asked.frame);
      } else {
        BrowserManager().setBrowserLabel('Recent');
        BrowserManager().addListToStack(newList, moodFrame: asked.frame);
      }
    } catch (err) {
      _browseFailed('getRecentlyAdded', err);
    }
  }

  /// The Rated list, under the page's mood filter where the server can
  /// filter (a POST with `moods`; the plain GET otherwise). [replace]
  /// re-lists the open list in place (a filter change). Browsed offline, the
  /// library index answers, unfiltered.
  Future<void> getRated({Server? useThisServer, bool replace = false}) async {
    try {
      final server = _browseServer(useThisServer);
      final local = _localSource(server);
      if (local != null) {
        _showIndexList(await local.rated(server),
            page: MoodPage.rated, label: 'Rated', replace: replace);
        return;
      }
      final asked = _songListMoods(MoodPage.rated, useThisServer);
      final res = await makeServerCall(
          useThisServer,
          '/api/v1/db/rated',
          asked.moods == null ? {} : {'moods': asked.moods},
          asked.moods == null ? 'GET' : 'POST');
      if (replace &&
          asked.generation != MoodFilters().generation(MoodPage.rated)) {
        return; // a newer filter was asked for meanwhile
      }

      List<DisplayItem> newList = [];
      res.forEach((e) {
        MusicMetadata m = MusicMetadata.fromServerMap(e['metadata']);

        DisplayItem newItem = DisplayItem(
            useThisServer,
            e['filepath'],
            'file',
            '/${e['filepath']}',
            Icon(Icons.music_note, color: VelvetColors.accent),
            m.artist);

        newItem.metadata = m;
        newItem.moodMatch = moodMatchOf(e);

        newList.add(newItem);
      });
      if (asked.sort == MoodSort.match) newList = byMoodMatch(newList);
      if (replace) {
        BrowserManager().replaceMoodList(MoodPage.rated, newList, asked.frame);
      } else {
        BrowserManager().setBrowserLabel('Rated');
        BrowserManager().addListToStack(newList, moodFrame: asked.frame);
      }
    } catch (err) {
      _browseFailed('getRated', err);
    }
  }

  /// POST /api/v1/db/rate-song — set [rating] (0–10 server scale, or null to
  /// clear) for the track at [filepath] on [server]. Per-user and server-side;
  /// [server] is explicit so a mixed-server queue rates each track on its own
  /// server. The endpoint resolves the track by its vpath-relative filepath, so
  /// strip the client's leading slash (DisplayItem.data / MediaItem 'path' carry
  /// a leading "/").
  Future<void> rateSong(Server server, String filepath, int? rating) async {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    final payload = {'filepath': fp, 'rating': rating};
    // Browsing the library copy: queued, replayed after the next good ping.
    if (server.browseOffline) {
      if (!OutboxManager().enqueue(server, OutboxOp.rate, payload)) {
        throw Exception('Rating failed (offline, no index)');
      }
      return;
    }
    // Timeout matters here: the star-rating UI updates optimistically and its
    // catch is the ONLY revert path — an unbounded hang against a black-holed
    // server left a rating showing that the server never received.
    final response = await _direct
        .post(
          server.apiUri('/api/v1/db/rate-song'),
          body: jsonEncode({'filepath': fp, 'rating': rating}),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode > 299) {
      throw Exception('Rating failed (HTTP ${response.statusCode})');
    }
    OutboxManager().applyLocally(server, OutboxOp.rate, payload);
  }

  /// One POST to [server] off the browse stack — no loading bar, no
  /// Back-cancel, no "not answering" toast: Keep a copy's quiet reads (a
  /// folder's count, a library's folders, an album's credit). JSON both
  /// ways, a large answer decoded off the UI isolate; throws on a non-2xx
  /// answer or a transport failure, bounded by [timeout].
  Future<dynamic> headlessPost(
    Server server,
    String location,
    Map<String, dynamic> body, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final res = await _direct
        .post(
          server.apiUri(location),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);
    if (res.statusCode < 200 || res.statusCode > 299) {
      throw http.ClientException('HTTP ${res.statusCode}', res.request?.url);
    }
    return decodeJsonBody(res.body);
  }

  /// POST /api/v1/file-explorer/recursive on [server], headless: every file
  /// under [directory] (its path there, library first), as the server lists
  /// them — what Keep a copy counts a connected server's folder by, never
  /// on a page view. Throws when the server does not answer one.
  Future<List<String>> recursiveListing(Server server, String directory,
      {Duration timeout = const Duration(seconds: 30)}) async {
    final res = await headlessPost(
        server, '/api/v1/file-explorer/recursive', {'directory': directory},
        timeout: timeout);
    if (res is! List) throw const FormatException('not a listing');
    return [for (final e in res) if (e is String) e];
  }

  /// POST /api/v1/file-explorer on [server] (the user's OWN server),
  /// headless: the folders in [directory] ("/copies/Borrowed Tapes"), by
  /// name, alphabetical — "Into a folder…"'s list. A folder that does not
  /// exist answers with an error, and so throws.
  Future<List<String>> ownFolderListing(Server server, String directory) async {
    final res = await headlessPost(
        server, '/api/v1/file-explorer', {'directory': directory});
    final dirs = res is Map ? res['directories'] : null;
    if (dirs is! List) throw const FormatException('not a folder');
    final names = [
      for (final d in dirs)
        if (d is Map && d['name'] is String && (d['name'] as String).isNotEmpty)
          d['name'] as String,
    ];
    names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return names;
  }

  /// POST /api/v1/db/metadata/batch — the full metadata block for many tracks
  /// in ONE request, keyed by the filepath as sent (leading slash stripped).
  /// Paths the server couldn't resolve are simply absent from the map.
  ///
  /// The same renderer as the single-track route, on every version that has
  /// this endpoint — 6.11+ resolves the whole list in one query, and 5.16
  /// through 6.10 looped pullMetaData per path. So a batched fetch is never a
  /// LITE fetch: the reduced 13-field shape belongs to search and discovery
  /// (server-side toLiteMetadata), which is what the callers of this are
  /// repairing in the first place.
  ///
  /// Best-effort like [fetchTrackMetadata] — an empty map on ANY failure,
  /// which the caller reads as "fall back to per-track". That covers a 404
  /// from a server below the floor, a timeout, and a body in a shape we don't
  /// recognise, so none of those needs a branch of its own.
  Future<Map<String, MusicMetadata>> fetchTrackMetadataBatch(
      Server server, List<String> filepaths) async {
    final fps = filepaths
        .map((p) => p.startsWith('/') ? p.substring(1) : p)
        .toSet()
        .toList();
    if (fps.isEmpty) return const {};
    try {
      final response = await http
          .post(
            server.apiUri('/api/v1/db/metadata/batch'),
            // A bare JSON ARRAY, not an object: the route iterates req.body
            // itself rather than reading a field off it.
            body: jsonEncode(fps),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
          )
          // Longer than the single-track 15s because it stands in for N of
          // them, but still bounded — the whole point of batching is that one
          // stalled connection must not cost N timeouts, and an unbounded
          // wait here would trade N bounded stalls for one unbounded one.
          .timeout(const Duration(seconds: 20));
      if (response.statusCode > 299) return const {};
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return const {};
      final out = <String, MusicMetadata>{};
      decoded.forEach((key, value) {
        // Each value is the {filepath, metadata} wrapper the single-track
        // route returns, with metadata null for a path this user cannot see.
        final md = value is Map ? value['metadata'] : null;
        if (md is Map) out[key.toString()] = MusicMetadata.fromServerMap(md);
      });
      return out;
    } catch (_) {
      return const {};
    }
  }

  /// Whether [filepath] is still in [server]'s library: true or false from
  /// POST /api/v1/db/metadata, which 200s with `metadata: null` both for a
  /// path that is gone and for one outside the caller's libraries (which
  /// /media would refuse too). Null when it can't tell — an error, a timeout,
  /// a non-2xx answer, an older server without the route. For a song from the
  /// phone's own history, which may have moved or gone since it played.
  Future<bool?> trackExists(Server server, String filepath) async {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    try {
      final response = await _direct
          .post(
            server.apiUri('/api/v1/db/metadata'),
            body: jsonEncode({'filepath': fp}),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode > 299) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || !decoded.containsKey('metadata')) return null;
      return decoded['metadata'] is Map;
    } catch (_) {
      return null;
    }
  }

  /// POST /api/v1/db/metadata — the full metadata block for a single track by its
  /// (library-prefixed) [filepath]. Used to enrich queue items built from the
  /// lightweight search endpoint, which returns only name/filepath/art. Returns
  /// null on a miss (the server 200s with `metadata: null`), any error, or an
  /// older server without the route — so callers degrade to what they already
  /// have. Best-effort: never throws. Direct http (like [rateSong]) so it stays
  /// off the browser loading bar. A leading slash on [filepath] is tolerated.
  Future<MusicMetadata?> fetchTrackMetadata(
      Server server, String filepath) async {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    try {
      // 15s, matching the other direct-http calls in this file. Untimed,
      // this had no deadline at all on a path that runs ONE POST PER TRACK,
      // serially, from a car tap (queue_actions -> buildServerFileMediaItem
      // for every row without a metadata block). A stalled connection there
      // hangs Android Auto for as long as the socket takes to give up, which
      // defeats the bounded wait AutoApi._call exists to provide. Returns
      // null on timeout like every other failure here — the caller falls back
      // to the row's own lite metadata.
      final response = await _direct
          .post(
            server.apiUri('/api/v1/db/metadata'),
            body: jsonEncode({'filepath': fp}),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode > 299) return null;
      final decoded = jsonDecode(response.body);
      final md = decoded is Map ? decoded['metadata'] : null;
      return md is Map ? MusicMetadata.fromServerMap(md) : null;
    } catch (_) {
      return null;
    }
  }

  /// Shared plumbing for the discovery (sonic-similarity) endpoints: POST
  /// [body] to [location] on [server] and classify the outcome per
  /// [DiscoveryFetchResult]. Direct http (like [fetchTrackMetadata]) so these
  /// stay off the browser loading bar; never throws. A 403 means the feature
  /// is switched off server-side — reported distinctly so the section hides
  /// itself for the session. Anything else that fails (including the server's
  /// uniform 404 for an unknown / not-yet-embedded seed) is a plain error and
  /// the caller just skips that refresh.
  Future<DiscoveryFetchResult<T>> _postDiscovery<T>(
      Server server,
      String location,
      Map<String, dynamic> body,
      T Function(Map) parse,
      {Duration timeout = const Duration(seconds: 15)}) async {
    try {
      final response = await _direct
          .post(
            server.apiUri(location),
            body: jsonEncode(body),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
          )
          .timeout(timeout);
      if (response.statusCode == 403) {
        return DiscoveryFetchResult<T>.disabled();
      }
      if (response.statusCode > 299) return DiscoveryFetchResult<T>.error();
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return DiscoveryFetchResult<T>.error();
      return DiscoveryFetchResult.ok(parse(decoded));
    } catch (err) {
      verboseLog('[api] discovery $location failed: $err');
      return DiscoveryFetchResult<T>.error();
    }
  }

  /// POST /api/v1/discovery/taste — the Discover page (plan §3.1): seeds from
  /// this account's play history, then library rows + album cards, P2P leads
  /// and federated peers' rows, as [req] asks. A 403 is the route's
  /// "discovery is off / no index" (and the account gate: a federation key,
  /// a guest or jukebox mode) → [DiscoveryFetchResult.disabled]; the caller
  /// latches and re-pings once. Gating on the Server flags is the caller's
  /// job (discoveryAvailable && discoveryTasteAvailable) — this only sends.
  ///
  /// A longer deadline than the per-seed routes: one call can pay an index
  /// rebuild, a library pass per seed and the P2P pass, and a `peers` call
  /// waits out a 4 s per-peer federation deadline on top.
  Future<DiscoveryFetchResult<TasteResponse>> fetchDiscoveryTaste(
      Server server, TasteRequest req) {
    return _postDiscovery(
      server,
      '/api/v1/discovery/taste',
      req.toJson(),
      (m) => TasteResponse.fromServerMap(m),
      timeout: const Duration(seconds: 30),
    );
  }

  /// POST /api/v1/discovery/local/similar/tracks — library tracks sonically
  /// similar to the seed at [filepath]. The endpoint wants the vpath-form path
  /// WITHOUT the client's leading slash (same convention as [rateSong]).
  /// Results carry standard library filepaths, so they queue/play like any
  /// browse row. Only call when the server advertised `discovery` on ping.
  Future<DiscoveryFetchResult<DiscoverySimilarTracks>>
      fetchDiscoverySimilarTracks(Server server, String filepath,
          {int limit = 10,
          bool excludeSameArtist = false,
          bool excludeSameAlbum = false}) {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    return _postDiscovery(
      server,
      '/api/v1/discovery/local/similar/tracks',
      {
        'filePath': fp,
        'limit': limit,
        if (excludeSameArtist) 'excludeSameArtist': true,
        if (excludeSameAlbum) 'excludeSameAlbum': true,
      },
      (m) => DiscoverySimilarTracks.fromServerMap(m),
    );
  }

  /// POST /api/v1/discovery/local/similar/artists — artists whose overall
  /// sound (centroid of their analyzed tracks) is closest to [artist]'s, each
  /// with up to two playable entry-point tracks.
  Future<DiscoveryFetchResult<DiscoverySimilarArtists>>
      fetchDiscoverySimilarArtists(Server server, String artist,
          {int limit = 5}) {
    return _postDiscovery(
      server,
      '/api/v1/discovery/local/similar/artists',
      {'artist': artist, 'limit': limit},
      (m) => DiscoverySimilarArtists.fromServerMap(m),
    );
  }

  /// POST /api/v1/discovery/p2p/similar — "From the network": similar tracks
  /// from fetched snapshots of public P2P peers. Metadata-only leads (nothing
  /// playable). Gated on the ping's `discoveryP2p` flag.
  Future<DiscoveryFetchResult<DiscoveryLeads>> fetchDiscoveryP2pSimilar(
      Server server, String filepath,
      {int limit = 10, bool newArtistsOnly = false}) {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    return _postDiscovery(
      server,
      '/api/v1/discovery/p2p/similar',
      {'filePath': fp, 'limit': limit, 'newArtistsOnly': newArtistsOnly},
      (m) => DiscoveryLeads.fromServerMap(m),
    );
  }

  /// POST /api/v1/discovery/local/path — an ordered, playable "journey" from
  /// [startPath] to [endPath]: waypoints along the arc between the two
  /// tracks' embeddings, snapped to real library tracks. Seeds are included
  /// in the results, and [length] counts the TOTAL rows (server clamps
  /// 4..32). Only call when the server advertised `discoveryPath` on ping —
  /// the flag means "this server version has the route" (mStream #762).
  Future<DiscoveryFetchResult<DiscoveryPath>> fetchDiscoveryPath(
      Server server, String startPath, String endPath,
      {int length = 14}) {
    String norm(String p) => p.startsWith('/') ? p.substring(1) : p;
    return _postDiscovery(
      server,
      '/api/v1/discovery/local/path',
      {
        'startFilePath': norm(startPath),
        'endFilePath': norm(endPath),
        'length': length,
      },
      (m) => DiscoveryPath.fromServerMap(m),
    );
  }

  /// POST /api/v1/db/search, titles only — data-returning song search for
  /// pickers (the Auto DJ sonic-seed sheet). Returns up to [limit] playable
  /// file rows with lite metadata attached; empty list on any error
  /// (best-effort, direct http like [fetchTrackMetadata], off the browser
  /// loading bar).
  Future<List<DisplayItem>> fetchSongSearch(Server server, String search,
      {int limit = 25}) async {
    try {
      final response = await _direct
          .post(
            server.apiUri('/api/v1/db/search'),
            // Pre-filtered for the same reason as [searchServer]: an
            // older server rejects `noLyrics` outright, and this method
            // swallows errors, so a blind send would turn every query in the
            // picker into "no results". Only reachable from sonic-path
            // surfaces today (6.18.1+, well past noLyrics), but the picker
            // shouldn't carry a version assumption its callers happen to
            // satisfy.
            body: jsonEncode(ServerCapabilities().filter(server, {
              'search': search,
              'noArtists': true,
              'noAlbums': true,
              'noTitles': false,
              'noFiles': true,
              'noLyrics': true,
            }).body),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode > 299) return const [];
      final decoded = jsonDecode(response.body);
      final hits = decoded is Map ? decoded['title'] : null;
      if (hits is! List) return const [];
      final out = <DisplayItem>[];
      for (final e in hits) {
        if (e is! Map) continue;
        final fp = e['filepath'];
        if (fp is! String || fp.isEmpty) continue;
        final md = e['metadata'];
        final item = DisplayItem(
            server,
            (e['name'] ?? fp.split('/').last).toString(),
            'file',
            '/$fp',
            Icon(Icons.music_note, color: VelvetColors.accent),
            null);
        item.altAlbumArt =
            e['album_art_file'] is String ? e['album_art_file'] : null;
        item.metadata = md is Map ? MusicMetadata.fromServerMap(md) : null;
        item.partialMetadata = true;
        out.add(item);
        if (out.length >= limit) break;
      }
      return out;
    } catch (err) {
      verboseLog('[api] song search failed: $err');
      return const [];
    }
  }

  /// The discovery embeddings for [filePaths] on [server], so a seed can be
  /// carried to a server that has never seen those files.
  ///
  /// Returns the model identity alongside the vectors: embeddings only
  /// compare within one model space, so a caller must know which space it is
  /// holding before offering the seed to anyone else. Null when the server
  /// can't answer at all (too old, discovery off, unreachable) — the caller
  /// treats that as "this server sits this session out", not an error.
  ///
  /// Vectors come back base64 float32 little-endian, the same wire form the
  /// server's federation routes use.
  ///
  /// Works for a federated peer too: the route is on the federation
  /// allowlist (mStream #946), and [Server.apiUri] / [Server.authToken] put
  /// the request on the parent's proxy or the peer's own tunnel.
  ///
  /// [readEmbeddings] without what the route said about each path: only the
  /// vectors that came back. notAnalyzed tracks come back with a null
  /// embedding, a normal transient state while the worker catches up, not a
  /// failure, and a payload that isn't exactly dim floats is skipped.
  Future<({String modelId, int dim, List<Float32List> vectors})?>
      fetchEmbeddings(Server server, List<String> filePaths) async =>
          (await readEmbeddings(server, filePaths)).found;

  /// The embeddings route asked about [filePaths] on [server] (at most
  /// eight: the route caps at 8 to match the sonic seed cap, so the rest are
  /// left out rather than the whole request 400 on a longer anchor), and
  /// what it said about each one ([readEmbeddingsAnswer]): its vector, not
  /// analysed yet, gone (a path asked alone), or nothing known. Nothing is
  /// known when nothing answered within 15 s or the connection dropped, and
  /// from an answer about the server rather than the song: discovery off, a
  /// build without the route, any other status. So the Auto DJ can tell a
  /// seed the server can't use from a server that just didn't answer, and
  /// drop only the first. Never throws.
  Future<EmbeddingsReading> readEmbeddings(
      Server server, List<String> filePaths) async {
    final asked = filePaths.take(8).toList();
    if (asked.isEmpty) return readEmbeddingsAnswer(asked);
    try {
      final res = await _direct
          .post(
            server.apiUri('/api/v1/discovery/local/embeddings'),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
            body: jsonEncode({'filePaths': asked}),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode > 299) {
        verboseLog('[dj] embeddings HTTP ${res.statusCode} on ${server.localname}');
      }
      return readEmbeddingsAnswer(asked,
          status: res.statusCode, body: res.body);
    } catch (e) {
      verboseLog('[dj] embeddings failed on ${server.localname}: $e');
      return readEmbeddingsAnswer(asked);
    }
  }

  /// GET /api/v1/federation/health — the model a server answers sonic
  /// queries in (`discovery.modelId`), read before a cross-server Auto DJ
  /// session sends it a vector: the server refuses a foreign one with a hard
  /// 400 (mStream #929), so a caller is expected to ask first. Served to a
  /// logged-in user on the server's own wall, to a peer through the parent's
  /// proxy and to a guest over a direct tunnel alike (it is on the federation
  /// allowlist). `modelId` is null when discovery is off there or nothing is
  /// analysed yet; the whole answer is null when the server did not answer.
  Future<({String? modelId, int analyzedCount})?> fetchFederationHealth(
      Server server) async {
    try {
      final res = await _direct
          .get(
            server.apiUri('/api/v1/federation/health'),
            headers: {'x-access-token': server.authToken ?? ''},
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode > 299) {
        verboseLog('[dj] health HTTP ${res.statusCode} on ${server.localname}');
        return null;
      }
      final decoded = jsonDecode(res.body);
      if (decoded is! Map) return null;
      final d = decoded['discovery'];
      if (d is! Map) return (modelId: null, analyzedCount: 0);
      final id = d['modelId'];
      final n = d['analyzedCount'];
      return (
        modelId: id is String && id.isNotEmpty ? id : null,
        analyzedCount: n is num ? n.toInt() : 0,
      );
    } catch (e) {
      verboseLog('[dj] health failed on ${server.localname}: $e');
      return null;
    }
  }

  /// Pick Auto DJ's opening track for a "Surprise me" start, and for
  /// Discover's random start, which opens an Auto DJ session the same way.
  ///
  /// Unlike [fetchRandomSong] this honours the Auto DJ library filters. The
  /// opener is part of the session, and handing back a track the user has
  /// explicitly filtered out is the one thing this must not do — which is
  /// exactly what it did before, since the plain random fetch sends only
  /// vpaths and rating.
  ///
  /// `noMatch` distinguishes "your filters leave nothing" from a network or
  /// auth failure. The server refuses an empty pool with a 400 rather than
  /// relaxing the window, so that is a real answer the user can act on, not
  /// an error to swallow.
  Future<({DisplayItem? item, bool noMatch})> fetchAutoDjSeed(
      Server server) async {
    final wanted = AutoDJManager().libraryFilters(server);
    // The same drop-what-this-server-cannot-take pass the DJ makes: one
    // unrecognised key 400s the whole request on a Joi-validated server, so
    // an older server would fail here for the wrong reason entirely.
    var filtered = ServerCapabilities().filter(server, wanted);
    Future<http.Response> post() => http
        .post(
          server.apiUri('/api/v1/db/random-songs'),
          body: jsonEncode(filtered.body),
          headers: {
            'Content-Type': 'application/json',
            'x-access-token': server.authToken ?? '',
          },
        )
        .timeout(const Duration(seconds: 15));
    try {
      var response = await post();
      // A key the version table could not rule out — a fork, a version not
      // read yet — is learned from the rejection and the pick sent again
      // without it, as the DJ's own picks do; otherwise "not allowed" would
      // read as "nothing matched". Each pass drops a key the body carried
      // (ServerCapabilities.retryWithout), so the cap is only a backstop.
      for (var tries = 0;
          response.statusCode > 299 && tries < wanted.length;
          tries++) {
        if (ServerCapabilities()
                .retryWithout(server, response.body, filtered.body) ==
            null) {
          break;
        }
        filtered = ServerCapabilities().filter(server, wanted);
        response = await post();
      }
      final constrained = filtered.body.isNotEmpty;
      if (response.statusCode > 299) {
        verboseLog('[api] auto-dj seed HTTP ${response.statusCode}');
        // Only a 400 means "nothing matched" — anything else (401, 5xx) is a
        // failure the user can't fix by loosening a filter.
        return (item: null, noMatch: response.statusCode == 400 && constrained);
      }
      final decoded = jsonDecode(response.body);
      final songs = decoded is Map ? decoded['songs'] : null;
      if (songs is! List || songs.isEmpty) {
        return (item: null, noMatch: constrained);
      }
      final song = songs.first;
      if (song is! Map) return (item: null, noMatch: false);
      final fp = song['filepath'];
      if (fp is! String || fp.isEmpty) return (item: null, noMatch: false);
      final md = song['metadata'];
      final item = DisplayItem(server, fp.split('/').last, 'file', '/$fp',
          Icon(Icons.music_note, color: VelvetColors.accent), null);
      item.metadata = md is Map ? MusicMetadata.fromServerMap(md) : null;
      return (item: item, noMatch: false);
    } catch (err) {
      verboseLog('[api] auto-dj seed failed: $err');
      return (item: null, noMatch: false);
    }
  }

  /// An unconstrained random track. Used by the song picker, which is no
  /// Auto DJ session and must not inherit its filters — see
  /// [fetchAutoDjSeed] for the openers that should (Auto DJ's Random start,
  /// Discover's random start).
  Future<DisplayItem?> fetchRandomSong(Server server) async {
    final ignoreVPaths = <String>[
      for (final e in server.autoDJPaths.entries)
        if (e.value == false) e.key,
    ];
    try {
      final response = await _direct
          .post(
            server.apiUri('/api/v1/db/random-songs'),
            body: jsonEncode({
              if (ignoreVPaths.isNotEmpty) 'ignoreVPaths': ignoreVPaths,
              if (server.autoDJminRating != null)
                'minRating': server.autoDJminRating,
            }),
            headers: {
              'Content-Type': 'application/json',
              'x-access-token': server.authToken ?? '',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode > 299) return null;
      final decoded = jsonDecode(response.body);
      final songs = decoded is Map ? decoded['songs'] : null;
      if (songs is! List || songs.isEmpty) return null;
      final song = songs.first;
      if (song is! Map) return null;
      final fp = song['filepath'];
      if (fp is! String || fp.isEmpty) return null;
      final md = song['metadata'];
      final item = DisplayItem(server, fp.split('/').last, 'file', '/$fp',
          Icon(Icons.music_note, color: VelvetColors.accent), null);
      item.metadata = md is Map ? MusicMetadata.fromServerMap(md) : null;
      return item;
    } catch (err) {
      verboseLog('[api] random-song seed failed: $err');
      return null;
    }
  }

  /// POST /api/v1/discovery/federation/similar — "From your peers": live
  /// similarity queries against paired federation peers. Leads only at this
  /// server version (peer-stream playback landed later upstream). Gated on
  /// the ping's `federationDiscovery` flag. Server caps limit at 50.
  Future<DiscoveryFetchResult<DiscoveryLeads>> fetchDiscoveryFederationSimilar(
      Server server, String filepath,
      {int limit = 10, bool newArtistsOnly = false}) {
    final fp = filepath.startsWith('/') ? filepath.substring(1) : filepath;
    return _postDiscovery(
      server,
      '/api/v1/discovery/federation/similar',
      {'filePath': fp, 'limit': limit, 'newArtistsOnly': newArtistsOnly},
      (m) => DiscoveryLeads.fromServerMap(m),
    );
  }

  /// The Artists list, under the page's mood filter when one is set — as
  /// [getAlbums], and from the library index when browsed offline.
  Future<void> getArtists({Server? useThisServer, bool replace = false}) async {
    try {
      final server = _browseServer(useThisServer);
      final local = _localSource(server);
      if (local != null) {
        _showIndexList(await local.artists(server),
            page: MoodPage.artists,
            label: 'Artists',
            replace: replace,
            alphabetical: true);
        return;
      }
      final asked = _moodAsk(MoodPage.artists);
      final res = await makeServerCall(
          useThisServer, '/api/v1/db/artists', asked.body, asked.method);
      if (replace && asked.generation != MoodFilters().generation(MoodPage.artists)) {
        return; // a newer filter was asked for meanwhile
      }
      final moodFrame =
          MoodListFrame.fromAnswer(res, useThisServer, MoodPage.artists);

      List<DisplayItem> newList = [];
      res['artists'].forEach((e) {
        DisplayItem newItem = DisplayItem(useThisServer, e, 'artist', e,
            Icon(Icons.library_music, color: VelvetColors.textSecondary), null);
        newList.add(newItem);
      });
      if (replace) {
        BrowserManager().replaceMoodList(MoodPage.artists, newList, moodFrame);
      } else {
        BrowserManager().setBrowserLabel('Artists');
        BrowserManager()
            .addListToStack(newList, alphabetical: true, moodFrame: moodFrame);
      }
    } catch (err) {
      _browseFailed('getArtists', err);
    }
  }

  Future<void> getArtistAlbums(String artist, {Server? useThisServer}) async {
    try {
      final server = _browseServer(useThisServer);
      final local = _localSource(server);
      if (local != null) {
        final list = await local.artistAlbums(server, artist);
        // The bar names whose page this is, as the server's answer does.
        BrowserManager().setBrowserLabel(artist);
        BrowserManager().addListToStack(list);
        return;
      }
      final res = await makeServerCall(useThisServer,
          '/api/v1/db/artists-albums', {'artist': artist}, 'POST');

      List<DisplayItem> newList = [];
      final albums = <Map<String, dynamic>>[];
      res['albums'].forEach((e) {
        if (e is Map) {
          albums.add({
            for (final x in e.entries)
              if (x.key is String) x.key as String: x.value,
          });
        }
        String name = e['name'] ?? 'SINGLES';

        // TODO: Errors on singles
        DisplayItem newItem = DisplayItem(
            useThisServer,
            name,
            'album',
            e['name'],
            Icon(Icons.album, color: VelvetColors.textSecondary),
            e['year']?.toString() ?? '');
        newItem.altAlbumArt = e['album_art_file'];
        newItem.albumArtist = albumArtistOf(e['album_artist']);
        newItem.year = albumYearOf(e['year']);
        // The singles bucket is no album: it keeps no credit.
        if (e['name'] != null) _keepAlbumFacts(newItem, e);

        newList.add(newItem);
      });

      // The bar names whose page this is ("Boukmanflow"), and the frame
      // keeps the answer: the artist header counts its albums from it, and
      // Keep a copy plans an artist copy from it without asking again.
      BrowserManager().setBrowserLabel(artist);
      BrowserManager().addListToStack(newList,
          artist: ArtistContext(
            server: useThisServer,
            name: artist,
            albums: List.unmodifiable(albums),
          ));
    } catch (err) {
      _browseFailed('getArtistAlbums', err);
    }
  }

  /// The Genres browser's list: POST /api/v1/db/genres for the kind the
  /// toolbar switch last chose (SettingsManager.genreSource — the files'
  /// tags, the server's generated genres, or both). A server with none of a
  /// single chosen kind lists the other; a server that predates the filter
  /// ignores it and sends every genre (see genre_source.dart). [replace]
  /// re-lists the open genre list in place (the switch) instead of pushing.
  Future<void> getGenreList(
      {Server? useThisServer, bool replace = false}) async {
    try {
      var source = SettingsManager().genreSource;
      var res = await makeServerCall(
          useThisServer, '/api/v1/db/genres', source.listBody, 'POST');
      final sources = GenreSources.fromJson(res['sources']);
      final fallback = genreSourceFallback(source, sources);
      if (fallback != null) {
        source = fallback;
        res = await makeServerCall(
            useThisServer, '/api/v1/db/genres', source.listBody, 'POST');
      }

      final frame = GenreListFrame(useThisServer, source, sources);
      final List<DisplayItem> newList = [];
      for (final g in (res['genres'] as List? ?? const [])) {
        final name = g['name']?.toString() ?? '';
        if (name.isEmpty) continue;
        // No leading icon: the row is the genre's name over its song count
        // (getSubText localizes it).
        final count = g['track_count'];
        newList.add(DisplayItem(useThisServer, name, 'genre', name, null,
            count is num ? '${count.toInt()}' : null));
      }

      if (replace) {
        BrowserManager().replaceGenreList(newList, frame);
      } else {
        BrowserManager().setBrowserLabel('Genres');
        BrowserManager()
            .addListToStack(newList, alphabetical: true, genreFrame: frame);
      }
    } catch (err) {
      _browseFailed('getGenreList', err);
    }
  }

  /// A genre's songs: POST /api/v1/db/genre-songs, with [source] when the
  /// list showed one kind, so a generated genre never brings in songs that
  /// carry it only from their tags (and the other way round).
  Future<void> getGenreSongs(String genre,
      {Server? useThisServer, GenreSource? source}) async {
    try {
      final res = await makeServerCall(
          useThisServer,
          '/api/v1/db/genre-songs',
          {
            'genre': genre,
            if (source?.apiValue != null) 'source': source!.apiValue,
          },
          'POST');

      final List<DisplayItem> newList = [];
      res.forEach((e) {
        final newItem = DisplayItem(
            useThisServer,
            e['filepath'],
            'file',
            '/${e['filepath']}',
            Icon(Icons.music_note, color: VelvetColors.accent),
            null);
        newItem.metadata = MusicMetadata.fromServerMap(e['metadata']);
        newList.add(newItem);
      });
      BrowserManager().addListToStack(newList);
    } catch (err) {
      _browseFailed('getGenreSongs', err);
    }
  }

  /// The browser rows for one `POST /api/v1/playlist/load` answer, in its
  /// order, each carrying its row id ([DisplayItem.playlistRowId]: `id`
  /// since 6.0, `lokiId` on 5.x — 6.x sends both, the same number). A row
  /// whose file is gone keeps its slot with `metadata: {}`.
  static List<DisplayItem> playlistRows(Server? server, dynamic res) {
    final List<DisplayItem> rows = [];
    for (final e in res as List) {
      final rawId = e['id'] ?? e['lokiId'];
      rows.add(DisplayItem(server, e['filepath'], 'file', '/${e['filepath']}',
          Icon(Icons.music_note, color: VelvetColors.accent), null)
        ..metadata = MusicMetadata.fromServerMap(e['metadata'])
        ..playlistRowId = rawId is num ? rawId.toInt() : null);
    }
    return rows;
  }

  /// A playlist's rows as the server has them now, without touching the
  /// back-stack (the playlist editor reloads the open page with it). Not
  /// cancelable by Back: an edit's reload must land. Throws on failure.
  ///
  /// Always the server, never the library copy ([_sourceFor] is not asked):
  /// an edit is checked against what the server holds, and the copy has no
  /// row ids to check by.
  Future<List<DisplayItem>> loadPlaylistRows(
      Server server, String playlistName) async {
    final res = await makeServerCall(server, '/api/v1/playlist/load',
        {'playlistname': playlistName}, 'POST', cancelable: false);
    return playlistRows(server, res);
  }

  /// POST /api/v1/playlist/remove-song — removes the ONE playlist row
  /// [rowId] (a playlist may hold the same file twice; the id says which).
  /// Sent as `lokiid`: 5.x accepts only that (an integer), 6.x either `id`
  /// or `lokiid` but never both. A row that is gone, or not the caller's,
  /// answers 404 on 6.x and 500 on 5.x. Throws on failure.
  ///
  /// Online only: unlike the other playlist writes this one is never
  /// queued (there is no [OutboxOp] for it — a queued write is replayed by
  /// path, and a path cannot say which of two copies to remove). The
  /// editor does not offer it while the library copy is being browsed, and
  /// keeps the copy in step itself afterwards ([mirrorPlaylist]).
  Future<void> removeSongFromPlaylist(Server server, int rowId) async {
    await makeServerCall(
        server, '/api/v1/playlist/remove-song', {'lokiid': rowId}, 'POST',
        cancelable: false);
  }

  /// Writes [playlist]'s songs, as the server now has them, into the
  /// library copy, so offline browsing agrees with the server without
  /// waiting for a sync. For a write the server has already taken (a
  /// remove-song): nothing is queued and nothing is sent. [filepaths] are
  /// the remaining rows' paths, in order. A no-op with no library index.
  void mirrorPlaylist(Server server, String playlist, List<String> filepaths) {
    OutboxManager().applyLocally(server, OutboxOp.playlistSave, {
      'title': playlist,
      'songs': [
        for (final f in filepaths) f.startsWith('/') ? f.substring(1) : f,
      ],
    });
  }

  Future<void> getPlaylistContents(String playlistName,
      {Server? useThisServer}) async {
    try {
      final server = _browseServer(useThisServer);
      // From the server, each row carries its row id (what the playlist
      // editor removes and reorders by); from the library copy none does —
      // the index keeps a playlist's paths, not the server's row ids — so
      // the editor's actions are not offered offline.
      final list =
          await _sourceFor(server).playlistContents(server, playlistName);
      // Name the frame so the subheader can label it, the toolbar can offer
      // the album-style controls, and an empty result reads as "playlist is
      // empty" rather than a blank list. And its server: an edit's late
      // answer finds its own page by both.
      BrowserManager().addListToStack(list,
          playlist: playlistName, playlistServer: server);
    } catch (err) {
      _browseFailed('getPlaylistContents', err);
    }
  }

  /// The browser rows for one `POST /api/v1/file-explorer` answer: its
  /// folders, then its files (each with the metadata the server attached
  /// when `pullMetadata` was sent). Shared by [getFileList] and the in-place
  /// re-list after an Add from YouTube settles in the folder on screen
  /// (screens/ytdl/ytdl_folder_strip.dart), so a re-listed folder draws
  /// exactly as a freshly opened one.
  List<DisplayItem> fileExplorerRows(Server? server, Map res) {
    final List<DisplayItem> rows = [];
    res['directories'].forEach((e) {
      rows.add(DisplayItem(
          server,
          e['name'],
          'directory',
          path.join(res['path'], e['name']),
          Icon(Icons.folder, color: VelvetColors.warning),
          null));
    });

    res['files'].forEach((e) {
      // A playlist file opens a list rather than playing, so it should not
      // wear the same icon as the tracks around it.
      final isPlaylistFile = isM3u(e['name']?.toString());
      DisplayItem newItem = DisplayItem(
          server,
          e['name'],
          'file',
          path.join(res['path'], e['name']),
          Icon(isPlaylistFile ? Icons.queue_music : Icons.music_note,
              color: VelvetColors.accent),
          null);

      // The server wraps each file's metadata as { filepath, metadata:
      // {…actual fields…} } — drill in one level. Only set when
      // pullMetadata=true was sent AND the file is in the library DB
      // (unscanned files still arrive without an inner metadata
      // object; we tolerate that and fall back to filename display).
      final outer = e['metadata'];
      final inner = outer is Map ? outer['metadata'] : null;
      if (inner is Map) {
        newItem.metadata = MusicMetadata.fromServerMap(inner);
      }

      rows.add(newItem);
    });
    return rows;
  }

  /// The explorer's listing of [directory], pushed onto the browse stack.
  /// False when it was not: the server did not list it (a folder that is
  /// not there answers 404), or the call went nowhere. A [quiet] caller says
  /// so itself ("Show in your library"): no snackbar.
  Future<bool> getFileList(String directory,
      {Server? useThisServer, bool quiet = false}) async {
    try {
      final server = _browseServer(useThisServer);
      final listing = await _sourceFor(server).fileList(server, directory);
      BrowserManager().setBrowserLabel('File Explorer');
      BrowserManager()
          .addListToStack(listing.items, alphabetical: true, path: listing.path);
      return true;
    } catch (err) {
      if (quiet) {
        appLog('[api] getFileList failed: $err');
      } else {
        _browseFailed('getFileList', err);
      }
      return false;
    }
  }

  /// POST /api/v1/file-explorer/m3u — read a playlist FILE and push what it
  /// names as a browse list.
  ///
  /// The alternative is what used to happen: an .m3u tapped in the file
  /// explorer went to the queue like any other file, and the player stalled
  /// trying to decode a text file. The server already parses these (since
  /// 4.7.0, below the support floor, so no gate) and resolves each entry
  /// against the playlist's own directory, dropping anything that escapes the
  /// library root.
  ///
  /// Pushed as a NON-alphabetical list: an m3u's order is the point of an
  /// m3u. Sorting it — or offering a letter strip over it — would throw away
  /// the one thing the file is for.
  Future<void> getM3uContents(String filepath,
      {Server? useThisServer}) async {
    dynamic res;
    try {
      res = await makeServerCall(useThisServer, '/api/v1/file-explorer/m3u',
          {'path': filepath}, 'POST');
    } catch (err) {
      _browseFailed('getM3uContents', err);
      return;
    }

    final List<DisplayItem> newList = [];
    for (final e in (res['files'] as List? ?? const [])) {
      final name = e['name']?.toString();
      final p = e['path']?.toString();
      if (name == null || p == null) continue;
      newList.add(DisplayItem(
        useThisServer ?? ServerManager().currentServer,
        name,
        'file',
        p.startsWith('/') ? p : '/$p',
        Icon(Icons.music_note, color: VelvetColors.accent),
        null,
      ));
    }

    // The server counts entries it refused to resolve. Saying nothing would
    // present a short playlist as a complete one.
    final skipped = res['skipped'];
    if (skipped is int && skipped > 0) {
      showGlobalSnack('$skipped track(s) in this playlist are outside '
          'the library and were skipped');
    }

    // Label stays "File Explorer" and the playlist's own path goes in the
    // breadcrumb: popBrowser restores the path stack but there is no label
    // stack, so a per-list title would still be showing after you backed out
    // of it. The breadcrumb names the file, which is the part that changed.
    BrowserManager()
        .addListToStack(newList, alphabetical: false, path: filepath);
  }

  // ── Torrent ─────────────────────────────────────────────────────────
  // Add a magnet / .torrent to the server's torrent client, into a library
  // directory — the webapp's torrent panel, driving /api/v1/torrent/*.
  // All URIs go through Server.apiUri so iroh-tunnel servers work.

  /// Capability + destination probe (GET /torrent/preflight): { active,
  /// clientType, displayName, noUpload, userAllowed, vpath, subPath,
  /// vpathConfirmed, daemonPath, reason }. Throws with the server's
  /// message when the route is missing/denied.
  Future<Map<String, dynamic>> torrentPreflight(String path,
      {Server? server}) async {
    final s = server ?? ServerManager().currentServer;
    if (s == null) throw Exception('No server selected');
    final uri = s.apiUri(
        '/api/v1/torrent/preflight?path=${Uri.encodeQueryComponent(path)}');
    final res = await http
        .get(uri, headers: {'x-access-token': s.authToken ?? ''})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception(_torrentError(res) ?? 'Torrent unavailable');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  /// Per-library destination templates (GET /torrent/path-templates):
  /// `{ vpaths: { <name>: { template } }, supportedVars, suggestedTemplate }`.
  Future<Map<String, dynamic>> torrentPathTemplates({Server? server}) async {
    final s = server ?? ServerManager().currentServer;
    if (s == null) throw Exception('No server selected');
    final res = await http
        .get(s.apiUri('/api/v1/torrent/path-templates'),
            headers: {'x-access-token': s.authToken ?? ''})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception(_torrentError(res) ?? 'Could not load path templates');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  /// Submit a torrent (POST /torrent/add, multipart). Provide exactly one
  /// of [magnet] or [torrentBytes]. Throws the server's message on failure;
  /// returns { ok, name, downloadPath, isDuplicate, renameWarning?, … }.
  Future<Map<String, dynamic>> torrentAdd({
    required String vpath,
    String? subPath,
    required String directoryName,
    bool renameRoot = false,
    String? magnet,
    List<int>? torrentBytes,
    String? torrentFilename,
    Server? server,
  }) async {
    final s = server ?? ServerManager().currentServer;
    if (s == null) throw Exception('No server selected');
    final req = http.MultipartRequest('POST', s.apiUri('/api/v1/torrent/add'));
    req.headers['x-access-token'] = s.authToken ?? '';
    req.fields['vpath'] = vpath;
    if (subPath != null && subPath.isNotEmpty) req.fields['subPath'] = subPath;
    req.fields['directoryName'] = directoryName;
    req.fields['renameRoot'] = renameRoot ? 'true' : 'false';
    if (magnet != null && magnet.isNotEmpty) {
      req.fields['magnet'] = magnet;
    } else if (torrentBytes != null) {
      req.files.add(http.MultipartFile.fromBytes('torrentFile', torrentBytes,
          filename: torrentFilename ?? 'upload.torrent'));
    }
    final res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 30)));
    Map<String, dynamic> body;
    try {
      body = res.body.isNotEmpty
          ? jsonDecode(res.body) as Map<String, dynamic>
          : <String, dynamic>{};
    } catch (_) {
      body = <String, dynamic>{};
    }
    if (res.statusCode != 200 || body['ok'] != true) {
      throw Exception(body['message']?.toString() ??
          body['error']?.toString() ??
          'Torrent add failed (HTTP ${res.statusCode})');
    }
    return body;
  }

  /// Server-side metadata detection for a .torrent (POST /auto-detect,
  /// multipart). Returns the raw body — the caller checks `ok` /
  /// `confidence` / `metadata` / `message`. [vpath] enables the server's
  /// tag-fetch tier.
  Future<Map<String, dynamic>> torrentAutoDetect({
    required List<int> torrentBytes,
    String? torrentFilename,
    String? vpath,
    Server? server,
  }) async {
    final s = server ?? ServerManager().currentServer;
    if (s == null) throw Exception('No server selected');
    final req = http.MultipartRequest(
        'POST', s.apiUri('/api/v1/torrent/auto-detect'));
    req.headers['x-access-token'] = s.authToken ?? '';
    if (vpath != null && vpath.isNotEmpty) req.fields['vpath'] = vpath;
    req.files.add(http.MultipartFile.fromBytes('torrentFile', torrentBytes,
        filename: torrentFilename ?? 'upload.torrent'));
    final res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 45)));
    try {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) return body;
    } catch (_) {}
    return {
      'ok': false,
      'message': 'Auto-detect failed (HTTP ${res.statusCode})'
    };
  }

  /// Check whether the torrent's files already exist on the server
  /// (POST /seed-existing, multipart). Returns the raw body — the caller
  /// switches on `outcome` (seeded / already_in_daemon / partial_match /
  /// no_match / invalid_torrent / daemon_error). Omitting [vpaths] scans
  /// all of the user's libraries.
  Future<Map<String, dynamic>> torrentSeedExisting({
    required List<int> torrentBytes,
    String? torrentFilename,
    List<String>? vpaths,
    Server? server,
  }) async {
    final s = server ?? ServerManager().currentServer;
    if (s == null) throw Exception('No server selected');
    final req = http.MultipartRequest(
        'POST', s.apiUri('/api/v1/torrent/seed-existing'));
    req.headers['x-access-token'] = s.authToken ?? '';
    if (vpaths != null && vpaths.isNotEmpty) {
      req.fields['vpaths'] = jsonEncode(vpaths);
    }
    req.files.add(http.MultipartFile.fromBytes('torrentFile', torrentBytes,
        filename: torrentFilename ?? 'upload.torrent'));
    final res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 45)));
    try {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) return body;
    } catch (_) {}
    return {
      'ok': false,
      'outcome': 'daemon_error',
      'error': 'Seed check failed (HTTP ${res.statusCode})'
    };
  }

  // Pull the server's { error: "…" } message out of a failed response.
  String? _torrentError(http.Response res) {
    try {
      final m = jsonDecode(res.body);
      if (m is Map && m['error'] != null) return m['error'].toString();
    } catch (_) {}
    return null;
  }
}
