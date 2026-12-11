import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'transport.dart';

/// One mStream server as the headless transports see it: the base URL
/// (scheme, host, port, optional path prefix) and the token from
/// `POST /api/v1/auth/login` — or none in public mode. The URL shapes match
/// the app's (`buildServerDownloadUrl`, `buildAlbumArtUrl`) so a copy made
/// by the CLI and one made by the app are the same files.
class MirrorServer {
  final String base;
  final String? token;

  MirrorServer(String base, {this.token})
      : base = base.replaceFirst(RegExp(r'/+$'), '');

  Uri api(String location) => Uri.parse('$base$location');

  Map<String, String> get headers => {'x-access-token': token ?? ''};

  Map<String, String> get jsonHeaders =>
      {...headers, 'Content-Type': 'application/json'};

  /// The file behind a data path (`/<vpath>/<rel>`).
  Uri media(String dataPath) => Uri.parse(
      '$base/media${encodeDataPath(dataPath)}${token == null ? '' : '?token=$token'}');

  /// The server's transcode of a data path at [tier] (`/transcode/<path>`
  /// with `codec` and `bitrate`), streamed chunked — no size to expect.
  /// With [bulk], as one file of a long job (`bulk=1`, mStream 6.33): kept
  /// out of the cache the listeners' transcodes are served from, and
  /// queued behind the server's cap for such work.
  Uri transcode(String dataPath, Tier tier, {bool bulk = false}) => Uri.parse(
      '$base/transcode${encodeDataPath(dataPath)}'
      '?codec=${tier.codec}&bitrate=${tier.bitrate}'
      '${bulk ? '&bulk=1' : ''}'
      '${token == null ? '' : '&token=$token'}');

  /// What the server's `GET /api/` says of its /transcode, in
  /// `features.transcode`:
  ///
  ///  - `able`: false on a server with no working ffmpeg (the field is
  ///    `false` there), true on one that describes its transcoder, null
  ///    where nothing was said (it did not answer, or predates the field);
  ///  - `bulk`: how many bulk transcodes it runs at once
  ///    (`bulk.concurrency`), or null when it does not take `bulk=1` (an
  ///    older server, one that cannot transcode, one that did not answer).
  Future<({bool? able, int? bulk})> transcoding(http.Client client) async {
    try {
      final res = await client
          .get(api('/api/'), headers: headers)
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) return (able: null, bulk: null);
      final features = (jsonDecode(res.body) as Map)['features'];
      final transcode = features is Map ? features['transcode'] : null;
      if (transcode == false) return (able: false, bulk: null);
      if (transcode is! Map) return (able: null, bulk: null);
      final bulk = transcode['bulk'];
      final n = bulk is Map ? bulk['concurrency'] : null;
      return (able: true, bulk: n is int && n >= 1 ? n : null);
    } catch (_) {
      return (able: null, bulk: null);
    }
  }

  /// [transcoding]'s `bulk` alone.
  Future<int?> bulkTranscodes(http.Client client) async =>
      (await transcoding(client)).bulk;

  /// A cover by its content-addressed name, at the list-row size.
  Uri art(String artFile, {String compress = 'm'}) => Uri.parse(Uri.encodeFull(
      '$base/album-art/$artFile?compress=$compress${token == null ? '' : '&token=$token'}'));

  /// Each path segment percent-encoded, leading slash kept.
  static String encodeDataPath(String dataPath) => [
        for (final e in dataPath.split('/'))
          if (e.isNotEmpty) '/${Uri.encodeComponent(e)}'
      ].join();

  /// Signs in and returns the server bound to its token.
  static Future<MirrorServer> login(
      String base, String username, String password,
      {http.Client? client}) async {
    final c = client ?? http.Client();
    try {
      final s = MirrorServer(base);
      final res = await c
          .post(s.api('/api/v1/auth/login'),
              body: {'username': username, 'password': password})
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        throw HttpException('login: HTTP ${res.statusCode}');
      }
      final token = (jsonDecode(res.body) as Map)['token'];
      if (token is! String || token.isEmpty) {
        throw const HttpException('login: no token in the reply');
      }
      return MirrorServer(base, token: token);
    } finally {
      if (client == null) c.close();
    }
  }
}

const Duration _timeout = Duration(seconds: 60);

Future<dynamic> _json(Future<http.Response> send, String what) async {
  final res = await send.timeout(_timeout);
  if (res.statusCode != 200) throw HttpException('$what: HTTP ${res.statusCode}');
  return jsonDecode(res.body);
}

/// `POST /api/v1/sync/manifest`, one page at a time, with the revision
/// ETag so an unchanged library is a 304.
class HttpManifestClient implements ManifestClient {
  final MirrorServer server;
  final http.Client client;
  HttpManifestClient(this.server, this.client);

  @override
  Future<ManifestPage?> fetchPage(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    final headers = {...server.jsonHeaders};
    if (ifNoneMatch != null) headers['If-None-Match'] = '"$ifNoneMatch"';
    final res = await client
        .post(server.api('/api/v1/sync/manifest'),
            headers: headers,
            body: jsonEncode({'cursor': ?cursor, 'limit': limit}))
        .timeout(_timeout);
    if (res.statusCode == 304) return null;
    if (res.statusCode != 200) {
      throw HttpException('manifest: HTTP ${res.statusCode}');
    }
    return ManifestPage.fromJson(
        (jsonDecode(res.body) as Map).cast<String, dynamic>());
  }
}

/// Streams `/media/<path>` — or, for a tier, `/transcode/<path>` — straight
/// to the destination file. An original whose destination already holds
/// bytes (the partial of an interrupted run) is resumed with a `Range`
/// request, guarded by `If-Range` on the server's mtime so a file that
/// changed meanwhile comes back whole; the server's answer decides between
/// appending (206), starting over (200) and dropping the partial (anything
/// else). Without an mtime there is nothing to guard the range with, so
/// the partial is not trusted: the transfer starts over.
///
/// A transfer that stops delivering bytes for [stall] fails instead of
/// hanging the run: the bytes that arrived stay for the next one.
///
/// With [bulk] a transcode is asked for as bulk work. The server then
/// answers 503 with `Retry-After` when its queue for such work is full:
/// that is waited out and asked again, for up to [busyWait] a file — after
/// which it is a [ServerBusy], the server's failure and not the file's.
class HttpDownloader implements Downloader {
  final MirrorServer server;
  final http.Client client;
  final Duration stall;
  final bool bulk;
  final Duration busyWait;
  HttpDownloader(this.server, this.client,
      {this.stall = const Duration(seconds: 60),
      this.bulk = false,
      this.busyWait = const Duration(minutes: 30)});

  @override
  Future<void> download(String path, String destination,
      {bool requiresWiFi = false, Tier? tier, int? modified}) async {
    if (tier == null || !bulk) {
      return _download(path, destination, tier: tier, modified: modified);
    }
    final waited = Stopwatch()..start();
    while (true) {
      try {
        return await _download(path, destination, tier: tier, modified: modified);
      } on _Busy catch (busy) {
        if (waited.elapsed + busy.retryAfter > busyWait) throw const ServerBusy();
        await Future<void>.delayed(busy.retryAfter);
      }
    }
  }

  Future<void> _download(String path, String destination,
      {Tier? tier, int? modified}) async {
    final file = File(destination);
    final req = http.Request(
        'GET',
        tier == null
            ? server.media(path)
            : server.transcode(path, tier, bulk: bulk));
    var offset = 0;
    if (tier == null && modified != null && await file.exists()) {
      offset = await file.length();
      if (offset > 0) {
        req.headers['Range'] = 'bytes=$offset-';
        req.headers['If-Range'] = HttpDate.format(
            DateTime.fromMillisecondsSinceEpoch(modified, isUtc: true));
      }
    }
    // A bulk transcode may sit in the server's queue for a minute before
    // its first byte.
    final res = await client
        .send(req)
        .timeout(tier != null && bulk ? _timeout * 3 : _timeout);
    final resume = res.statusCode == 206 && offset > 0;
    if (res.statusCode != 200 && !resume) {
      await res.stream.drain<void>();
      final retry = int.tryParse(res.headers['retry-after'] ?? '');
      if (tier != null && bulk && res.statusCode == 503 && retry != null) {
        throw _Busy(Duration(seconds: retry.clamp(1, 300)));
      }
      // A partial the server would not resume from (416 — or mStream's 500
      // for a range past the end) is discarded: the next run starts clean
      // instead of asking the same question again.
      if (offset > 0) await file.delete();
      throw HttpException(
          '${tier == null ? 'media' : 'transcode'}$path: HTTP ${res.statusCode}');
    }
    final sink =
        file.openWrite(mode: resume ? FileMode.append : FileMode.write);
    try {
      await sink.addStream(res.stream.timeout(stall));
    } catch (_) {
      // The bytes that arrived stay on disk for a later resume; the sink is
      // already dead, so close it quietly and surface the transfer error.
      try {
        await sink.close();
      } catch (_) {}
      rethrow;
    }
    await sink.close();
  }
}

/// The server's queue of bulk transcodes is full: ask again after this.
class _Busy implements Exception {
  final Duration retryAfter;
  const _Busy(this.retryAfter);
}

/// The browse lists the index keeps for offline use.
class HttpListsClient implements LibraryListsClient {
  final MirrorServer server;
  final http.Client client;
  HttpListsClient(this.server, this.client);

  Future<dynamic> _get(String location) =>
      _json(client.get(server.api(location), headers: server.headers), location);

  Future<dynamic> _post(String location, Map<String, dynamic> body) => _json(
      client.post(server.api(location),
          headers: server.jsonHeaders, body: jsonEncode(body)),
      location);

  static String _dataPath(String fp) => fp.startsWith('/') ? fp : '/$fp';

  @override
  Future<List<AlbumRow>> albums() async {
    final res = await _get('/api/v1/db/albums');
    return [
      for (final e in (res['albums'] as List? ?? const []))
        if (e is Map && e['name'] is String)
          AlbumRow(
            name: e['name'] as String,
            albumArtist: (e['album_artist'] ?? e['albumArtist'] ?? e['artist'])
                ?.toString(),
            year: (e['year'] as num?)?.toInt(),
            art: e['album_art_file'] as String?,
          ),
    ];
  }

  @override
  Future<List<String>> artists() async {
    final res = await _get('/api/v1/db/artists');
    return [
      for (final e in (res['artists'] as List? ?? const []))
        if (e is String)
          e
        else if (e is Map && e['name'] is String)
          e['name'] as String,
    ];
  }

  @override
  Future<Map<String, int>> genres() async {
    final res = await _post('/api/v1/db/genres', {});
    return {
      for (final e in (res['genres'] as List? ?? const []))
        if (e is Map && e['name'] is String)
          e['name'] as String: (e['track_count'] as num?)?.toInt() ?? 0,
    };
  }

  @override
  Future<List<PlaylistRow>> playlists() async {
    final names = await _get('/api/v1/playlist/getall');
    final out = <PlaylistRow>[];
    for (final e in (names as List? ?? const [])) {
      final name = e is Map ? e['name'] : null;
      if (name is! String) continue;
      final items =
          await _post('/api/v1/playlist/load', {'playlistname': name});
      out.add(PlaylistRow(id: name, name: name, paths: [
        for (final t in (items as List? ?? const []))
          if (t is Map && t['filepath'] is String)
            _dataPath(t['filepath'] as String),
      ]));
    }
    return out;
  }

  @override
  Future<Map<String, int>> rated() async {
    final res = await _get('/api/v1/db/rated');
    return {
      for (final e in (res as List? ?? const []))
        if (e is Map &&
            e['filepath'] is String &&
            (e['metadata'] as Map?)?['rating'] is num)
          _dataPath(e['filepath'] as String):
              ((e['metadata'] as Map)['rating'] as num).toInt(),
    };
  }
}

/// Album art by its content-addressed name.
class HttpArtClient implements ArtClient {
  final MirrorServer server;
  final http.Client client;
  HttpArtClient(this.server, this.client);

  @override
  Future<void> fetchArt(String artFile, String destination) async {
    final res = await client.get(server.art(artFile)).timeout(_timeout);
    if (res.statusCode != 200) {
      throw HttpException('album-art/$artFile: HTTP ${res.statusCode}');
    }
    await File(destination).writeAsBytes(res.bodyBytes, flush: true);
  }
}
