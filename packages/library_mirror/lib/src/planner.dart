import 'models.dart';

/// Tunables. The defaults copy the server's own backup worker
/// (`src/backup/worker.mjs`): a 2 s mtime window, with the ±1 h carve-out
/// FAT volumes need after a DST change, and case-insensitive collision
/// detection for the filesystems that fold case.
class PlanOptions {
  /// The server is mid-scan: rows can be transiently absent, so nothing is
  /// trashed on this pass.
  final bool scanning;

  /// Trash mirror-owned files no enabled rule wants any more.
  final bool trashUnwanted;
  final int mtimeToleranceMs;
  final int dstSkewMs;

  /// A copy whose fetch failed this many runs in a row is passed over for
  /// as long as the server's file is the one that failed
  /// ([LocalFile.tries], [LocalFile.failedAs]): fetching it again every run
  /// only spends the data again. 0: never give up. A port of the SD card
  /// transfer's rule (mstream-terminal-player, `GIVE_UP_RUNS`).
  final int giveUpAfter;

  /// Try the copies that were given up on once more — a run the user asked
  /// for by hand. They are planned like any other, and named in
  /// [Plan.retried]; one that fails again starts its count over.
  final bool retryGivenUp;

  const PlanOptions({
    this.scanning = false,
    this.trashUnwanted = true,
    this.mtimeToleranceMs = 2000,
    this.dstSkewMs = 3600 * 1000,
    this.giveUpAfter = 3,
    this.retryGivenUp = false,
  });
}

/// What the device a copy is kept for can play, and what stands in for a
/// file it cannot.
///
/// A port of the SD card transfer's rule (mstream-terminal-player,
/// `src/device/card/plan.rs`, `decide`): a file goes on the device as the
/// server has it when its player plays it, and is converted by the server
/// when it does not. There the player's abilities are read off the card;
/// here the app says what its platform's player cannot decode.
class DeviceProfile {
  /// Extensions (lower case, no dot) the device's player cannot decode.
  final Set<String> unplayable;

  /// The tier a file the player cannot decode is kept at INSTEAD of the
  /// original — only the stand-in is kept: the original could not be
  /// played, and would take its room twice. Null: such files are kept as
  /// they are (a server that cannot transcode; no player to care).
  final String? standIn;

  const DeviceProfile({this.unplayable = const {}, this.standIn});

  /// Every file as the rule says: no player to convert for.
  static const DeviceProfile any = DeviceProfile();

  bool plays(String path) => !unplayable.contains(extensionOf(path));
}

/// The quality the copy of [t] is kept at when a rule asks for it at
/// [quality], on [device]:
///
///  - a rule for the ORIGINAL files keeps the original where the device
///    plays it, and its stand-in ([DeviceProfile.standIn]) where it does
///    not;
///  - a rule for a TIER converts — but not a file that is already in the
///    tier's codec at no more than its bitrate ([Tier.keepsOriginal]) and
///    that the device plays: that one is kept as it is. Unless the server
///    would not serve it as it is ([isHiddenPath]: `/media` answers 404
///    under a dot-named folder or file, while its transcoder reads the
///    file itself): then the tier's conversion is the copy that can come.
///
/// Pure. The answer names the tree the copy lives in, so a mixed rule is
/// simply two plans: its originals with the originals, the rest with the
/// tier.
String resolveQuality(RemoteTrack t, String quality, DeviceProfile device) {
  final plays = device.plays(t.path);
  final tier = Tier.parse(quality);
  if (tier == null) {
    return plays || device.standIn == null ? Quality.original : device.standIn!;
  }
  return plays && tier.keepsOriginal(t) && !isHiddenPath(t.path)
      ? Quality.original
      : quality;
}

/// A local file the server now lists under a different path: moved, not
/// re-downloaded.
class Rename {
  final LocalFile from;
  final RemoteTrack to;
  const Rename(this.from, this.to);
}

/// A copy the mirror did not write (an imported or manual download) whose
/// size matches the server's: verified and stamped in place, never
/// re-downloaded.
class Adoption {
  final RemoteTrack remote;
  final LocalFile local;
  const Adoption(this.remote, this.local);
}

class Plan {
  final List<RemoteTrack> downloads;
  final List<RemoteTrack> replaces;
  final List<Rename> renames;
  final List<Adoption> adoptions;
  final List<LocalFile> trashes;

  /// Wanted paths that would collide on a case-folding filesystem. Skipped,
  /// never clobbered.
  final List<String> conflicts;

  /// Wanted paths passed over: their fetch failed
  /// [PlanOptions.giveUpAfter] runs in a row, and the server's file has not
  /// changed since.
  final List<String> givenUp;

  /// Wanted paths that had been given up on and are planned all the same,
  /// because the run was told to try them again
  /// ([PlanOptions.retryGivenUp]). Each is among [downloads] or [replaces].
  final List<String> retried;
  final int unchanged;

  /// Bytes the transfers need: the new copies. A replace's old copy is not
  /// added — it is already on the disk the free-space probe measured, and
  /// moving it to the trash takes no room.
  final int bytesNeeded;

  /// What was planned: [Quality.original] or a [Tier] id. One plan per
  /// quality — the tiers never see each other's rows.
  final String quality;

  const Plan({
    required this.downloads,
    required this.replaces,
    required this.renames,
    required this.adoptions,
    required this.trashes,
    required this.conflicts,
    required this.unchanged,
    required this.bytesNeeded,
    this.givenUp = const [],
    this.retried = const [],
    this.quality = Quality.original,
  });

  bool get hasWork =>
      downloads.isNotEmpty ||
      replaces.isNotEmpty ||
      renames.isNotEmpty ||
      adoptions.isNotEmpty ||
      trashes.isNotEmpty;
}

/// Whether a local mtime and the server's agree — within the tolerance, or
/// off by exactly one hour (a FAT volume after a DST switch).
bool mtimesAgree(int deltaMs, PlanOptions o) {
  final d = deltaMs.abs();
  return d < o.mtimeToleranceMs || (d - o.dstSkewMs).abs() < o.mtimeToleranceMs;
}

/// Decides what one sync run does for one [quality]. Pure over its inputs:
///
///  - [remote]: the server's current listing (the manifest rows);
///  - [local]: every local-copy row of the server, any origin or quality —
///    only the rows of [quality] take part;
///  - [wanted]: the paths the enabled rules of that quality pin.
///
/// Rules, per wanted path: a case-folded duplicate is a conflict; no usable
/// local copy is a download — unless a mirror-owned file with the same
/// content hash sits at a path the server no longer lists, which is a
/// rename; a copy without a recorded hash (imported or downloaded by hand,
/// so its mtime is when it landed, not the server's) is adopted when the
/// sizes agree and replaced when they differ; otherwise a size or mtime
/// disagreement is a replace, and the rest is unchanged. Then, unless the
/// server is scanning, mirror-owned rows the server dropped or no rule wants
/// are trashed. Manual, auto and external copies are never trashed or moved
/// — the mirror only ever removes what it created.
///
/// A transcoded tier ([Tier]) has no bytes to compare with the server's: its
/// rows carry the source's hash and mtime, so a copy is replaced when the
/// source changed and never for its size; there is nothing to adopt; the
/// bytes needed are estimated from the duration; and the duplicate check
/// runs on the tier's file names, since swapping extensions can make two
/// sources meet at one file.
Plan plan({
  required Iterable<RemoteTrack> remote,
  required Iterable<LocalFile> local,
  required Set<String> wanted,
  PlanOptions options = const PlanOptions(),
  String quality = Quality.original,
}) {
  final tier = Tier.parse(quality);
  final remoteByPath = {for (final t in remote) t.path: t};
  final localByPath = {
    for (final f in local)
      if (f.quality == quality) f.path: f,
  };
  int needed(RemoteTrack r) => tier?.estimateBytes(r) ?? r.size ?? 0;

  final byFoldedKey = <String, List<String>>{};
  for (final path in wanted) {
    final name = tier == null ? path : tier.pathFor(path);
    (byFoldedKey[name.toLowerCase()] ??= []).add(path);
  }
  final conflicts = <String>{
    for (final group in byFoldedKey.values)
      if (group.length > 1) ...group,
  };

  // Mirror-owned files the server no longer lists, by content hash: a wanted
  // path with the same hash is that file under a new name.
  final orphansByHash = <String, LocalFile>{};
  for (final f in localByPath.values) {
    if (f.origin != LocalOrigin.mirror || f.state != LocalState.ok) continue;
    if (remoteByPath.containsKey(f.path) || f.hash == null) continue;
    orphansByHash.putIfAbsent(f.hash!, () => f);
  }

  final downloads = <RemoteTrack>[];
  final replaces = <RemoteTrack>[];
  final renames = <Rename>[];
  final adoptions = <Adoption>[];
  final claimed = <String>{};
  final givenUp = <String>[];
  final retried = <String>[];
  var unchanged = 0;
  var bytes = 0;

  // The fetch of this copy has failed often enough, as the file the server
  // still has: not asked for again until it changes — unless this run was
  // told to try such copies once more, which is noted.
  bool passedOver(LocalFile? l, RemoteTrack r) {
    final spent = l != null &&
        options.giveUpAfter > 0 &&
        l.tries >= options.giveUpAfter &&
        l.failedAs == r.version;
    if (!spent) return false;
    if (!options.retryGivenUp) return true;
    retried.add(r.path);
    return false;
  }

  for (final path in wanted) {
    if (conflicts.contains(path)) continue;
    final r = remoteByPath[path];
    if (r == null) continue; // pinned by a rule but gone from the server
    final l = localByPath[path];
    if (l == null || l.state != LocalState.ok) {
      final orphan = r.hash == null ? null : orphansByHash[r.hash!];
      if (orphan != null && claimed.add(orphan.path)) {
        renames.add(Rename(orphan, r));
      } else if (passedOver(l, r)) {
        givenUp.add(path);
      } else {
        downloads.add(r);
        bytes += needed(r);
      }
    } else if (tier == null && l.hash == null) {
      if (r.size != null && l.size != null && r.size != l.size) {
        if (passedOver(l, r)) {
          givenUp.add(path);
        } else {
          replaces.add(r);
          bytes += r.size ?? 0;
        }
      } else {
        adoptions.add(Adoption(r, l));
      }
    } else if (_changed(r, l, options, tier)) {
      // The copy that is there stays, and goes on playing.
      if (passedOver(l, r)) {
        givenUp.add(path);
      } else {
        replaces.add(r);
        bytes += needed(r);
      }
    } else {
      unchanged++;
    }
  }

  final trashes = <LocalFile>[];
  if (!options.scanning) {
    for (final f in localByPath.values) {
      if (f.origin != LocalOrigin.mirror || claimed.contains(f.path)) continue;
      final gone = !remoteByPath.containsKey(f.path);
      final unwanted = options.trashUnwanted && !wanted.contains(f.path);
      if (gone || unwanted) trashes.add(f);
    }
  }

  return Plan(
    downloads: downloads,
    replaces: replaces,
    renames: renames,
    adoptions: adoptions,
    trashes: trashes,
    conflicts: conflicts.toList()..sort(),
    givenUp: givenUp,
    retried: retried,
    unchanged: unchanged,
    bytesNeeded: bytes,
    quality: quality,
  );
}

/// Whether the server's file moved on from the local copy. The original
/// compares bytes (size) and mtime; a tier compares the source it was made
/// from (the recorded hash) and mtime — its own size says nothing.
bool _changed(RemoteTrack r, LocalFile l, PlanOptions o, Tier? tier) {
  if (tier == null) {
    if (r.size != null && l.size != null && r.size != l.size) return true;
  } else if (r.hash != null && l.hash != null && r.hash != l.hash) {
    return true;
  }
  if (r.modified != null &&
      l.mtime != null &&
      !mtimesAgree(l.mtime! - r.modified!, o)) {
    return true;
  }
  return false;
}
