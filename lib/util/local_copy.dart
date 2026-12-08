import 'dart:io';

import 'package:library_mirror/library_mirror.dart' show Tier;
import 'package:path/path.dart' as p;

import '../objects/server.dart';
import 'stream_url.dart';

/// Whether a copy kept at [quality] — the original files or a transcode
/// tier — is one this platform's player can decode. Only an iOS question:
/// an Opus tier is an Ogg file, and AVPlayer does not play those. Pure.
bool tierPlayable(String quality, {required bool isIOS}) {
  if (!isIOS) return true;
  final tier = Tier.parse(quality);
  return tier == null || avPlayerCanPlay('x.${tier.extension}');
}

/// Where a local copy of [dataPath] (the server's `/<vpath>/<rel>` path) on
/// [s] may live, in preference order:
///
///  1. the app's own download tree — `<downloadDir>/media/<localname><data>`,
///     the same formula DownloadManager writes with, so a download is found
///     exactly where it landed;
///  2. the server's mirror root — a folder something else keeps in sync
///     (Syncthing, rclone, robocopy, a NAS mirror) in `<vpath>/<rel>` shape,
///     so `mirrorRoot + data` is the file. The app only ever reads it;
///  3. the library copy's transcoded tiers (A7) —
///     `<downloadDir>/media-transcoded/<tier>/<localname><data>` with the
///     tier's extension, one per tier in [Server.mirrorTiers]. Smaller
///     stand-ins, so last — and left out with [transcoded] false: a download
///     must never be satisfied by one. A tier this platform cannot play
///     ([tierPlayable]) is never offered: a stand-in exists only to be
///     played.
///
/// [dataPath] is taken with or without its leading slash — Auto DJ's picks
/// arrive without one, and a path glued on as it came named a file that is
/// not there.
///
/// [downloadDir] is the already-resolved download location (null = currently
/// unavailable, e.g. SD card out); callers that check many rows resolve it
/// once per server. Pure — no disk access — so a caller stats only what it
/// needs (see [firstExistingSync]).
List<String> localCopyCandidates(
    Server s, Directory? downloadDir, String dataPath,
    {bool transcoded = true, bool? isIOS}) {
  final root = s.mirrorRoot;
  final data = dataPath.startsWith('/') ? dataPath : '/$dataPath';
  final ios = isIOS ?? Platform.isIOS;
  return [
    if (downloadDir != null) '${downloadDir.path}/media/${s.localname}$data',
    // Normalised so a Windows root ('C:\Music') and the server's '/'
    // separators produce one well-formed native path.
    if (root != null && root.isNotEmpty) p.normalize(root + data),
    if (transcoded && downloadDir != null)
      for (final q in s.mirrorTiers)
        if (Tier.parse(q) case final tier? when tierPlayable(q, isIOS: ios))
          '${downloadDir.path}/media-transcoded/${tier.id}/${s.localname}'
              '${tier.pathFor(data)}',
  ];
}

/// The local copy of [dataPath] to PLAY, or null to stream: the first
/// candidate on disk that this platform's player can decode. On iOS a
/// downloaded `.ogg` or `.opus` is a file AVPlayer fails on, while the
/// stream of the same track is transcoded for it — so there the stream is
/// the copy that plays. (The downloaded badge and the download check keep
/// using [localCopyCandidates]: the file IS on the device.)
String? playableLocalCopy(Server s, Directory? downloadDir, String dataPath,
    {bool? isIOS}) {
  final ios = isIOS ?? Platform.isIOS;
  for (final c
      in localCopyCandidates(s, downloadDir, dataPath, isIOS: ios)) {
    if (ios && !avPlayerCanPlay(c)) continue;
    if (File(c).existsSync()) return c;
  }
  return null;
}

/// The first candidate that exists on disk, or null. Sync because every
/// caller already stats from a sync context (play-time resolution, the
/// per-row badge check) and a candidate list is a few paths at most.
String? firstExistingSync(Iterable<String> candidates) {
  for (final c in candidates) {
    if (File(c).existsSync()) return c;
  }
  return null;
}
