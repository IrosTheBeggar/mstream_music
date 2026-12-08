import 'models.dart';

/// One page of `POST /api/v1/sync/manifest` (mStream #984).
class ManifestPage {
  final String revision;
  final bool scanning;
  final int? next;
  final List<RemoteTrack> entries;

  const ManifestPage({
    required this.revision,
    required this.scanning,
    required this.next,
    required this.entries,
  });

  factory ManifestPage.fromJson(Map<String, dynamic> j) => ManifestPage(
        revision: j['revision'] as String,
        scanning: j['scanning'] == true,
        next: (j['next'] as num?)?.toInt(),
        // An entry whose path could leave the music folder is not indexed
        // at all (see [isSafeDataPath]): nothing downstream ever sees it.
        entries: [
          for (final e in (j['entries'] as List? ?? const []))
            if (RemoteTrack.fromManifestEntry(
                    (e as Map).cast<String, dynamic>())
                case final t when isSafeDataPath(t.path))
              t,
        ],
      );
}

/// Fetches manifest pages. Returns null for a 304 — only possible on the
/// first page, when [ifNoneMatch] carried the revision the server still has.
abstract class ManifestClient {
  Future<ManifestPage?> fetchPage(
      {int? cursor, int limit = 2000, String? ifNoneMatch});
}

/// Moves one server file to [destination] (a temp path the runner owns) and
/// completes once every byte is on disk; throws on failure. With [tier], the
/// server's transcode of the file at that codec and bitrate instead of the
/// original bytes. [modified] is the server's mtime of the file (epoch ms):
/// a downloader that resumes a partial sends it as `If-Range`, so a file
/// that changed since comes back whole. The app backs this with
/// background_downloader, tests and the CLI with plain I/O.
abstract class Downloader {
  Future<void> download(String path, String destination,
      {bool requiresWiFi = false, Tier? tier, int? modified});
}

/// The two small whole-library lists the offline browser needs beside the
/// manifest: `db/albums` and `db/artists`, keyed by name like the API.
abstract class LibraryListsClient {
  Future<List<AlbumRow>> albums();
  Future<List<String>> artists();

  /// `db/genres`: name → track count.
  Future<Map<String, int>> genres();

  /// `playlist/getall` and `playlist/load` for each: the playlists with
  /// their tracks' data paths (leading slash, like the manifest).
  Future<List<PlaylistRow>> playlists();

  /// `db/rated`: data path → the caller's rating.
  Future<Map<String, int>> rated();
}

/// Fetches one album-art file (its content-addressed name on the server) to
/// [destination], a temp path the runner owns.
abstract class ArtClient {
  Future<void> fetchArt(String artFile, String destination);
}
