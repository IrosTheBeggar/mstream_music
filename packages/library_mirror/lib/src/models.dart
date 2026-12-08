import 'dart:convert';

import 'package:meta/meta.dart';

int? _int(Object? v) => v is num ? v.toInt() : null;
double? _double(Object? v) => v is num ? v.toDouble() : null;
String? _str(Object? v) => v is String ? v : null;

final RegExp _separators = RegExp(r'[/\\]');

/// Whether [path] is a data path the mirror may turn into a file under one
/// of its roots: `/<vpath>/<rel>`, no `.` or `..` segment (by either
/// separator, so a backslash cannot smuggle one in on Windows) and no NUL.
/// The manifest is the server's word; a path that fails this never reaches
/// the index, so a server cannot name a file outside the music folder.
bool isSafeDataPath(String path) {
  if (path.length < 2 || !path.startsWith('/') || path.contains('\u0000')) {
    return false;
  }
  for (final seg in path.split(_separators)) {
    if (seg == '.' || seg == '..') return false;
  }
  return true;
}

/// Whether [name] is a bare file name — what an album-art file must be to
/// be cached under the art folder.
bool isSafeFileName(String name) =>
    name.isNotEmpty &&
    name != '.' &&
    name != '..' &&
    !name.contains(_separators) &&
    !name.contains('\u0000');

/// One track as the server's manifest describes it. `path` is the app's
/// data path — `'/<vpath>/<rel>'` with the leading slash the browser,
/// queue extras and download tree all use — so it joins directly against
/// `LocalFile.path` and `localCopyCandidates`.
@immutable
class RemoteTrack {
  final int id;
  final String path;
  final int? size;
  final int? modified;
  final String? hash;
  final String? audioHash;
  final int? hashV;
  final int? albumId;
  final int? artistId;
  final String? art;
  final String? createdAt;
  final String? title;
  final String? artist;
  final String? album;
  final int? track;
  final int? disc;
  final int? year;
  final double? duration;
  final String? format;
  final List<String> genres;
  final int? rating;

  /// The server has lyrics for the track (`has-lyrics`): the app's lyrics
  /// button follows it.
  final bool hasLyrics;

  const RemoteTrack({
    required this.id,
    required this.path,
    this.size,
    this.modified,
    this.hash,
    this.audioHash,
    this.hashV,
    this.albumId,
    this.artistId,
    this.art,
    this.createdAt,
    this.title,
    this.artist,
    this.album,
    this.track,
    this.disc,
    this.year,
    this.duration,
    this.format,
    this.genres = const [],
    this.rating,
    this.hasLyrics = false,
  });

  /// The file's average bitrate in kbit/s — its bytes over its length, so a
  /// little over the audio's own where it carries a cover — or null when
  /// the manifest gives no size or no length.
  int? get kbps => size != null && duration != null && duration! > 0
      ? (size! * 8 / duration! / 1000).round()
      : null;

  /// The server's file as the manifest says it now, for telling "the file
  /// that failed" from "another file under its name": its modified time and
  /// its size (0 where the manifest gives none).
  String get version => '${modified ?? 0}:${size ?? 0}';

  /// The same row with the caller's [rating] (the rated list is fresher
  /// than the manifest's lite block).
  RemoteTrack withRating(int? rating) => RemoteTrack(
        id: id, path: path, size: size, modified: modified, hash: hash,
        audioHash: audioHash, hashV: hashV, albumId: albumId, artistId: artistId,
        art: art, createdAt: createdAt, title: title, artist: artist, album: album,
        track: track, disc: disc, year: year, duration: duration, format: format,
        genres: genres, rating: rating, hasLyrics: hasLyrics,
      );

  /// Parses one `entries[]` element of `POST /api/v1/sync/manifest`: the lite
  /// `{filepath, metadata}` row every list endpoint returns, plus the
  /// kebab-cased sync fields beside it (mStream #984).
  factory RemoteTrack.fromManifestEntry(Map<String, dynamic> e) {
    final m = (e['metadata'] as Map?)?.cast<String, dynamic>() ?? const {};
    final fp = e['filepath'] as String;
    return RemoteTrack(
      id: (e['id'] as num).toInt(),
      path: fp.startsWith('/') ? fp : '/$fp',
      size: _int(e['file-size']),
      modified: _int(e['modified']),
      hash: _str(e['hash']),
      audioHash: _str(e['audio-hash']),
      hashV: _int(e['hash-v']),
      albumId: _int(e['album-id']),
      artistId: _int(e['artist-id']),
      art: _artName(m['album-art']),
      createdAt: _str(e['created-at']),
      title: _str(m['title']),
      artist: _str(m['artist']),
      album: _str(m['album']),
      track: _int(m['track']),
      disc: _int(m['disk']),
      year: _int(m['year']),
      duration: _double(m['duration']),
      format: _str(e['format']),
      genres: [for (final g in (m['genres'] as List?) ?? const []) '$g'],
      rating: _int(m['rating']),
      hasLyrics: m['has-lyrics'] == true,
    );
  }

  /// The cover's content-addressed file name, or null for anything that is
  /// not a bare file name.
  static String? _artName(Object? v) =>
      v is String && isSafeFileName(v) ? v : null;

  factory RemoteTrack.fromRow(Map<String, Object?> r) => RemoteTrack(
        id: r['id'] as int,
        path: r['path'] as String,
        size: _int(r['size']),
        modified: _int(r['modified']),
        hash: _str(r['hash']),
        audioHash: _str(r['audio_hash']),
        hashV: _int(r['hash_v']),
        albumId: _int(r['album_id']),
        artistId: _int(r['artist_id']),
        art: _str(r['art']),
        createdAt: _str(r['created_at']),
        title: _str(r['title']),
        artist: _str(r['artist']),
        album: _str(r['album']),
        track: _int(r['track']),
        disc: _int(r['disc']),
        year: _int(r['year']),
        duration: _double(r['duration']),
        format: _str(r['format']),
        genres: [for (final g in jsonDecode(r['genres'] as String? ?? '[]')) '$g'],
        rating: _int(r['rating']),
        hasLyrics: r['has_lyrics'] == 1,
      );
}

/// Lifecycle of a local copy. `ok` is a file on this device; `failed` a
/// transfer that did not land (with its error); `stale` a mirror-owned copy
/// whose file is no longer where it belongs — the row stays so the copy
/// keeps its owner, and the next run fetches it again or lets it go.
abstract final class LocalState {
  static const pending = 'pending';
  static const downloading = 'downloading';
  static const ok = 'ok';
  static const stale = 'stale';
  static const trashed = 'trashed';
  static const failed = 'failed';
}

/// Who put a local copy on disk — decides who may remove it. Only `mirror`
/// rows are the mirror engine's to trash; `manual` is a user download,
/// `auto` the keep-queue-offline cache, `external` a file found under the
/// server's mirror root (never touched).
abstract final class LocalOrigin {
  static const mirror = 'mirror';
  static const manual = 'manual';
  static const auto = 'auto';
  static const external = 'external';
}

@immutable
class LocalFile {
  final String server;
  final String path;
  final String quality;
  final String localPath;
  final int? size;
  final int? mtime;
  final String? hash;
  final String state;
  final String origin;
  final int? verifiedAt;
  final String? error;

  /// The runs in a row the fetch of this copy failed in, for the server's
  /// file as [failedAs] names it ([RemoteTrack.version]). A copy that
  /// landed starts over at 0.
  final int tries;
  final String? failedAs;

  const LocalFile({
    required this.server,
    required this.path,
    required this.localPath,
    required this.state,
    required this.origin,
    this.quality = 'original',
    this.size,
    this.mtime,
    this.hash,
    this.verifiedAt,
    this.error,
    this.tries = 0,
    this.failedAs,
  });

  factory LocalFile.fromRow(Map<String, Object?> r) => LocalFile(
        server: r['server'] as String,
        path: r['path'] as String,
        quality: r['quality'] as String,
        localPath: r['local_path'] as String,
        size: _int(r['size']),
        mtime: _int(r['mtime']),
        hash: _str(r['hash']),
        state: r['state'] as String,
        origin: r['origin'] as String,
        verifiedAt: _int(r['verified_at']),
        error: _str(r['error']),
        tries: _int(r['tries']) ?? 0,
        failedAs: _str(r['failed_as']),
      );
}

@immutable
class Subscription {
  final int? id;
  final String server;
  final String kind;
  final String key;
  final String quality;
  final bool wifiOnly;
  final bool enabled;
  final int? lastRun;

  const Subscription({
    this.id,
    required this.server,
    required this.kind,
    required this.key,
    this.quality = 'original',
    this.wifiOnly = false,
    this.enabled = true,
    this.lastRun,
  });

  factory Subscription.fromRow(Map<String, Object?> r) => Subscription(
        id: r['id'] as int,
        server: r['server'] as String,
        kind: r['kind'] as String,
        key: r['key'] as String,
        quality: r['quality'] as String,
        wifiOnly: r['wifi_only'] == 1,
        enabled: r['enabled'] == 1,
        lastRun: _int(r['last_run']),
      );
}

@immutable
class SyncRun {
  final int? id;
  final String server;
  final int started;
  final int? finished;
  final String? trigger;
  final int downloaded, replaced, renamed, trashed, unchanged, failed, conflicts;
  final int bytes;
  final String? error;

  /// Transfers the run planned but was not allowed to make
  /// (`MirrorConfig.transfers` off: Wi-Fi only, no Wi-Fi). Known only to
  /// the caller of the run — not stored, so 0 on a row read back.
  final int pending;

  /// Transcodes the run left for a later one because the server had no
  /// room for them right now (`ServerBusy`: its queue of bulk transcodes
  /// was full). Not failures, and not stored either.
  final int deferred;

  const SyncRun({
    this.id,
    required this.server,
    required this.started,
    this.finished,
    this.trigger,
    this.downloaded = 0,
    this.replaced = 0,
    this.renamed = 0,
    this.trashed = 0,
    this.unchanged = 0,
    this.failed = 0,
    this.conflicts = 0,
    this.bytes = 0,
    this.error,
    this.pending = 0,
    this.deferred = 0,
  });

  factory SyncRun.fromRow(Map<String, Object?> r) => SyncRun(
        id: r['id'] as int,
        server: r['server'] as String,
        started: r['started'] as int,
        finished: _int(r['finished']),
        trigger: _str(r['trigger']),
        downloaded: r['downloaded'] as int,
        replaced: r['replaced'] as int,
        renamed: r['renamed'] as int,
        trashed: r['trashed'] as int,
        unchanged: r['unchanged'] as int,
        failed: r['failed'] as int,
        conflicts: r['conflicts'] as int,
        bytes: r['bytes'] as int,
        error: _str(r['error']),
      );
}

/// One row of the server's `db/albums` list, keyed by name like the API.
@immutable
class AlbumRow {
  final String name;
  final String? albumArtist;
  final int? year;
  final String? art;
  const AlbumRow({required this.name, this.albumArtist, this.year, this.art});

  factory AlbumRow.fromRow(Map<String, Object?> r) => AlbumRow(
        name: r['name'] as String,
        albumArtist: _str(r['album_artist']),
        year: _int(r['year']),
        art: _str(r['art']),
      );
}

/// A playlist with its tracks' data paths in order.
@immutable
class PlaylistRow {
  final String id;
  final String name;
  final List<String> paths;
  const PlaylistRow({required this.id, required this.name, this.paths = const []});
}

/// The rule kinds the runner expands (`subscriptions.kind`). `library` and
/// `folder` match by path (A3); `album` and `artist` by the track's own
/// tags (A6a); `genre`, `playlist` and `rated` arrive with A6b.
abstract final class RuleKind {
  static const String library = 'library';
  static const String folder = 'folder';
  static const String album = 'album';
  static const String artist = 'artist';
  static const String genre = 'genre';
  static const String playlist = 'playlist';
  static const String rated = 'rated';
}

/// Quality of a local copy or of a rule: [original] is the server's own
/// file; anything else names a [Tier].
abstract final class Quality {
  static const String original = 'original';
}

/// Whether the server lists [dataPath] (`/<library>/<rel>`) but will not
/// serve it: a part of it below its library starts with a dot — a folder
/// such as `.38 Special`, or a Mac's `._01 Song.mp3` beside each file it
/// copied. mStream serves `/media/<library>/` with express.static, whose
/// dotfiles policy answers 404 for any such part of the path, while its
/// scanner lists them all the same. (The library's own name may start with
/// a dot: that is the route, which it serves. `/transcode` reads the file
/// itself and has no such rule.) A port of the SD card transfer's `hidden`
/// (mstream-terminal-player, `src/device/card/plan.rs`).
bool isHiddenPath(String dataPath) {
  final parts = dataPath.split('/');
  // '', the library, then what lies below it.
  for (var i = 2; i < parts.length; i++) {
    if (parts[i].startsWith('.')) return true;
  }
  return false;
}

/// The extension of the file a data path names, lower case and without its
/// dot — '' when the name has none.
String extensionOf(String path) {
  final name = path.substring(path.lastIndexOf('/') + 1);
  final dot = name.lastIndexOf('.');
  return dot <= 0 ? '' : name.substring(dot + 1).toLowerCase();
}

/// A transcoded quality tier, `<codec>-<kbps>` (`mp3-192`, `opus-96`): what
/// the server's `/transcode` endpoint makes of the original at that codec
/// and bitrate (A7). A tier's copies live in their own tree
/// (`media-transcoded/<tier>/<server>/…`, extension swapped for the codec's
/// container) and are never checked against the original's size or hash —
/// the server streams them chunked, so completion is the only check.
@immutable
class Tier {
  final String codec;
  final int kbps;
  const Tier(this.codec, this.kbps);

  /// The codecs the endpoint accepts (its `codecMap`).
  static const List<String> codecs = ['mp3', 'opus', 'aac'];

  /// The tier [quality] names, or null for [Quality.original] and for
  /// anything not `<codec>-<kbps>`.
  static Tier? parse(String quality) {
    final m = RegExp(r'^(mp3|opus|aac)-(\d{2,3})$').firstMatch(quality);
    return m == null ? null : Tier(m.group(1)!, int.parse(m.group(2)!));
  }

  String get id => '$codec-$kbps';

  /// The `bitrate` the endpoint takes.
  String get bitrate => '${kbps}k';

  /// The container the server writes: opus in ogg, aac as ADTS, mp3 as is.
  String get extension => codec == 'opus' ? 'ogg' : codec;

  /// Whether a file named with [extension] (lower case, no dot) already
  /// holds this tier's codec, so that converting it would only decode and
  /// encode the same thing again. Going by the name, like the rest of the
  /// server's file model: `.m4a` is taken for AAC (a lossless one is far
  /// over any tier's bitrate, which is asked next — [keepsOriginal]); an
  /// Opus stream named `.ogg` is not recognised, and is converted.
  bool holds(String extension) => switch (codec) {
        'mp3' => extension == 'mp3',
        'opus' => extension == 'opus',
        'aac' => extension == 'aac' || extension == 'm4a',
        _ => false,
      };

  /// Whether [t] is kept as the server has it under this tier: it is
  /// already in the codec, at no more than the tier's bitrate. Converting
  /// it would make a larger file that sounds worse — a 128k MP3 made into
  /// a 192k one. Unknown bitrate (no size or length in the manifest):
  /// converted, as everything was.
  bool keepsOriginal(RemoteTrack t) {
    final rate = t.kbps;
    return holds(extensionOf(t.path)) && rate != null && rate <= kbps;
  }

  /// [dataPath] (or a relative path) with its extension swapped for the
  /// tier's; '/'-separated on every platform, like the data paths.
  String pathFor(String dataPath) {
    final dot = dataPath.lastIndexOf('.');
    final slash = dataPath.lastIndexOf('/');
    final stem = dot > slash + 1 ? dataPath.substring(0, dot) : dataPath;
    return '$stem.$extension';
  }

  /// Bytes the transcode of [t] will take, from its duration — or the
  /// original's size, an upper bound, when the duration is unknown.
  int estimateBytes(RemoteTrack t) => t.duration != null
      ? (t.duration! * kbps * 125).round()
      : (t.size ?? 0);

  @override
  bool operator ==(Object other) =>
      other is Tier && other.codec == codec && other.kbps == kbps;

  @override
  int get hashCode => Object.hash(codec, kbps);

  @override
  String toString() => id;
}

/// A genre and how many tracks carry it (`db/genres`).
@immutable
class GenreRow {
  final String name;
  final int trackCount;
  const GenreRow({required this.name, required this.trackCount});
}

/// One slot of a playlist: its position, the data path and — when the
/// manifest knows the path — the track. A slot whose file is gone stays
/// (the server keeps such entries too, with empty metadata).
typedef PlaylistItem = ({int pos, String path, RemoteTrack? track});

/// A write made while the server was unreachable, waiting to be replayed:
/// [op] names the endpoint, [payload] is the body as it will be sent.
@immutable
class OutboxEntry {
  final int id;
  final String server;
  final String op;
  final Map<String, dynamic> payload;
  final int created;
  final int attempts;
  final String? lastError;
  const OutboxEntry({
    required this.id,
    required this.server,
    required this.op,
    required this.payload,
    required this.created,
    this.attempts = 0,
    this.lastError,
  });

  factory OutboxEntry.fromRow(Map<String, Object?> r) => OutboxEntry(
        id: r['id'] as int,
        server: r['server'] as String,
        op: r['op'] as String,
        payload: (jsonDecode(r['payload'] as String) as Map).cast<String, dynamic>(),
        created: r['created'] as int,
        attempts: (r['attempts'] as int?) ?? 0,
        lastError: _str(r['last_error']),
      );
}
