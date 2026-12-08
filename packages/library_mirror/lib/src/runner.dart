import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'audio_length.dart';
import 'index_db.dart';
import 'models.dart';
import 'planner.dart';
import 'transport.dart';

/// Above this the server's `hash` is a sampled digest, not a whole-file MD5
/// (`src/db/audio-hash.js`, hash_v 2) — size is the only byte-exact check.
const int kFullHashMaxBytes = 25 * 1024 * 1024;

/// Where one server's mirror lives. All three roots sit under the same
/// download location so a finished temp file renames into place atomically
/// and a trashed file is a move, not a copy. The trash and temp trees are
/// siblings of `media/`, so the Local Files browser never lists them.
class MirrorConfig {
  final String server;
  final String mediaRoot;
  final String trashRoot;
  final String tmpRoot;

  /// Where the transcoded tiers live — `<transcodedRoot>/<tier>/<server>/…`,
  /// a sibling of `media/` so the Local Files browser never lists them.
  final String transcodedRoot;

  /// Where album-art files for mirrored tracks are cached (flat, by their
  /// content-addressed server name); null = no art caching.
  final String? artRoot;

  /// Days a trashed file survives; 0 = keep forever.
  final int retentionDays;
  final bool wifiOnly;

  /// Whether this run may fetch files and covers at all. Off — Wi-Fi only
  /// and no Wi-Fi right now — the run still refreshes the index and does
  /// everything that needs no network (renames, the trash, copies it can
  /// take back out of the trash), and reports the transfers it held back
  /// as [SyncRun.pending] instead of handing them to a downloader that
  /// would sit on them.
  final bool transfers;
  final int concurrency;
  final int pageSize;

  /// What this device's player can decode, and the tier that stands in for
  /// a file it cannot — see [resolveQuality]. The default converts nothing
  /// on the player's account.
  final DeviceProfile device;

  /// Whether the server can transcode at all right now (it has an ffmpeg).
  /// Off, no transcode is asked for — each would only fail — and what
  /// needs one waits ([SyncRun.deferred]): a copy that is here stays, an
  /// original that was to give way to its stand-in is not let go.
  final bool transcodes;

  /// How many transcodes are asked of the server at once; null = as many
  /// as [concurrency]. A server that queues bulk transcodes behind a cap
  /// says how many it runs (`features.transcode.bulk.concurrency`): asking
  /// for more only fills its queue.
  final int? transcodeConcurrency;

  /// See [PlanOptions.giveUpAfter] and [PlanOptions.retryGivenUp].
  final int giveUpAfter;
  final bool retryGivenUp;

  const MirrorConfig({
    required this.server,
    required this.mediaRoot,
    required this.trashRoot,
    required this.tmpRoot,
    required this.transcodedRoot,
    this.artRoot,
    this.retentionDays = 30,
    this.wifiOnly = false,
    this.transfers = true,
    this.concurrency = 3,
    this.pageSize = 2000,
    this.device = DeviceProfile.any,
    this.transcodes = true,
    this.transcodeConcurrency,
    this.giveUpAfter = 3,
    this.retryGivenUp = false,
  });

  /// The standard layout under the app's download location:
  /// `<downloadDir>/media/<server>` (the same tree manual downloads use),
  /// `<downloadDir>/.mstream-trash/<server>`, `<downloadDir>/.mstream-tmp/<server>`,
  /// and `<downloadDir>/media-transcoded/<tier>/<server>` for the tiers.
  factory MirrorConfig.under(String downloadDir, String server,
          {String? artRoot,
          int retentionDays = 30,
          bool wifiOnly = false,
          bool transfers = true,
          int concurrency = 3,
          int pageSize = 2000,
          DeviceProfile device = DeviceProfile.any,
          bool transcodes = true,
          int? transcodeConcurrency,
          int giveUpAfter = 3,
          bool retryGivenUp = false}) =>
      MirrorConfig(
        server: server,
        mediaRoot: p.join(downloadDir, 'media', server),
        trashRoot: p.join(downloadDir, '.mstream-trash', server),
        tmpRoot: p.join(downloadDir, '.mstream-tmp', server),
        transcodedRoot: p.join(downloadDir, 'media-transcoded'),
        artRoot: artRoot,
        retentionDays: retentionDays,
        wifiOnly: wifiOnly,
        transfers: transfers,
        concurrency: concurrency,
        pageSize: pageSize,
        device: device,
        transcodes: transcodes,
        transcodeConcurrency: transcodeConcurrency,
        giveUpAfter: giveUpAfter,
        retryGivenUp: retryGivenUp,
      );

  /// The tree the copies of [quality] live in: [mediaRoot] for the
  /// originals, [transcodedRoot]`/<tier>/<server>` for a tier.
  String rootFor(String quality) {
    final tier = Tier.parse(quality);
    return tier == null ? mediaRoot : p.join(transcodedRoot, tier.id, server);
  }

  /// [dataPath] as the '/'-separated name of its copy under [rootFor]: the
  /// path itself for the original, with the tier's extension for a
  /// transcode.
  static String relativeName(String dataPath, String quality) {
    final rel = dataPath.replaceFirst(RegExp(r'^/+'), '');
    return Tier.parse(quality)?.pathFor(rel) ?? rel;
  }

  /// The on-disk file for a data path (`/<vpath>/<rel>`): under [mediaRoot]
  /// for the original; under [transcodedRoot]`/<tier>/<server>/`, with the
  /// tier's extension, for a transcode.
  ///
  /// Throws a [FormatException] for a path that would not stay inside its
  /// tree (a `..` segment, a drive letter): the path is the server's word,
  /// and every file the mirror writes, moves or deletes is named through
  /// here.
  String localPathFor(String dataPath, {String quality = Quality.original}) {
    final root = rootFor(quality);
    final rel = relativeName(dataPath, quality);
    final out = p.normalize(p.join(root, rel));
    if (rel.isEmpty ||
        !isSafeDataPath('/$rel') ||
        !p.isWithin(p.normalize(root), out)) {
      throw FormatException('path leaves the library copy', dataPath);
    }
    return out;
  }

  /// Where a trashed copy of [dataPath] at [quality] sits inside the dated
  /// [bucket]: under its data path — a tier's under `<tier>/`, with the
  /// tier's extension — so the originals and every tier lie side by side.
  /// Guarded like [localPathFor].
  String trashPathFor(String bucket, String dataPath, String quality) {
    final tier = Tier.parse(quality);
    final rel = relativeName(dataPath, quality);
    final base = p.normalize(p.join(trashRoot, bucket));
    final out =
        p.normalize(p.join(base, tier == null ? rel : p.join(tier.id, rel)));
    if (rel.isEmpty || !isSafeDataPath('/$rel') || !p.isWithin(base, out)) {
      throw FormatException('path leaves the trash', dataPath);
    }
    return out;
  }
}

class MirrorProgress {
  final String phase;
  final int done;
  final int total;
  final int failed;
  const MirrorProgress(this.phase, this.done, this.total, this.failed);
}

/// One transfer for the worker pool: a track, whether it replaces the copy
/// that is there, and the quality.
typedef _Job = (RemoteTrack, bool, String);

/// How a planned rename went — see [MirrorRunner._rename].
enum _Renamed { moved, fetchInstead, refused }

/// Thrown between the phases of a run that was asked to stop before it got
/// to the transfers: it ends there, with no error.
class _Stopped implements Exception {
  const _Stopped();
}

/// Which of [paths] are files on disk (an empty path never is). A long list
/// is checked with plain stats on a worker isolate, so a library of tens of
/// thousands of rows costs the caller's isolate nothing.
Future<List<bool>> filesExist(List<String> paths) async {
  if (paths.length <= 256) {
    return [for (final x in paths) x.isNotEmpty && await File(x).exists()];
  }
  return Isolate.run(
      () => [for (final x in paths) x.isNotEmpty && File(x).existsSync()]);
}

/// One sync run for one server: refresh the manifest, bring the rows in
/// line with the disk, expand the rules, plan, then apply — renames and
/// trashes first, transfers through a small worker pool, each verified and
/// stamped before it lands. Every outcome is written to `sync_runs`;
/// per-file failures — of a transfer, a rename, a move to the trash — are
/// counted and recorded on the row, never fatal.
///
/// Each quality is planned on its own — the original files and every
/// transcoded tier a rule asks for, or a row still sits in — and the plans
/// are applied together: one preflight, one worker pool, one summary.
///
/// Runs for one server must not overlap; the app serialises them.
class MirrorRunner {
  final LibraryIndex index;
  final ManifestClient manifest;
  final Downloader downloader;

  /// The album / artist lists for offline browsing; refreshed whenever the
  /// manifest changed. Optional — the mirror works without them.
  final LibraryListsClient? lists;

  /// Album art for the mirrored tracks, cached under [MirrorConfig.artRoot].
  /// Optional and best-effort: art failures never mark a run.
  final ArtClient? art;

  /// Free bytes on the volume holding [MirrorConfig.mediaRoot]; null (or a
  /// null result) skips the preflight.
  final Future<int?> Function(String dir)? freeSpace;

  /// Why the volume cannot hold a copy named [relativeName] ('/'-separated,
  /// under [root], one of the config's trees) — a FAT card and a `?` or a
  /// `:` — or null when it can. Asked before a transfer or a rename, so a
  /// name that can never land is not fetched in full on every run just to
  /// be thrown away; the row is marked failed with this as its error.
  final Future<String?> Function(String root, String relativeName)?
      nameProblem;

  /// Below this size the server's `hash` is a whole-file MD5 and is
  /// compared; from it up, the hash is a sampled digest this side cannot
  /// reproduce ([kFullHashMaxBytes]). A parameter for the tests.
  final int fullHashMaxBytes;
  final DateTime Function() now;

  /// Partials (by file name) that broke off mid-transfer this run and stay
  /// in the temp tree for the next run to resume.
  final Set<String> _keepPartials = {};

  /// The copies this run failed to get, each with the server's file as it
  /// was ([RemoteTrack.version]) and whether a fetch was made for it —
  /// counted against them when the run ends ([_countMissed]).
  final List<({String path, String quality, String version, bool fetched})>
      _missed = [];

  MirrorRunner({
    required this.index,
    required this.manifest,
    required this.downloader,
    this.lists,
    this.art,
    this.freeSpace,
    this.nameProblem,
    this.fullHashMaxBytes = kFullHashMaxBytes,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  Future<SyncRun> run(MirrorConfig c,
      {String trigger = 'manual',
      void Function(MirrorProgress)? onProgress,
      bool Function()? isCancelled}) async {
    _keepPartials.clear();
    _missed.clear();
    final started = now().millisecondsSinceEpoch;
    var downloaded = 0, replaced = 0, renamed = 0, trashed = 0, failed = 0;
    var unchanged = 0, conflicts = 0, bytes = 0, pending = 0, deferred = 0;
    // Fetches asked of the server, and those that came — see [_countMissed].
    var asked = 0, came = 0;
    String? error;
    bool cancelled() => isCancelled?.call() ?? false;
    // Between the phases that come before any transfer: a run asked to
    // stop does not first walk the whole manifest and every list.
    void checkpoint() {
      if (cancelled()) throw const _Stopped();
    }

    try {
      onProgress?.call(const MirrorProgress('manifest', 0, 0, 0));
      final refreshed = await _refreshManifest(c, checkpoint);
      await _refreshLists(c,
          manifestChanged: refreshed.changed, checkpoint: checkpoint);
      final scanning = refreshed.scanning;
      checkpoint();
      // The rows are only as good as the disk under them: check before
      // anything is planned from them.
      await _reconcile(c);
      checkpoint();
      // Everything the plan is made from is read from ONE state of the
      // index: the tracks, the local copies, the rules and what each rule
      // names. Read one query at a time, a change another connection
      // commits in between — a playlist renamed, and its rule with it —
      // is seen by one and missed by the next: the rule would expand to
      // nothing, and the files only it pins would go to the trash.
      final (remote, local, rules) = index.snapshot(() {
        final remote = index.remoteTracks(c.server);
        return (remote, index.localFilesAll(c.server), _expandRules(c, remote));
      });
      // The required-by edges are written once the snapshot is let go.
      // Each file is then kept at the quality its rule's wish comes to on
      // this device ([resolveQuality]): the original where the player plays
      // it and a stand-in where it does not; under a tier, the original
      // where converting it would gain nothing.
      final decides = c.device.unplayable.isNotEmpty ||
          rules.any((r) => Tier.parse(r.$1.quality) != null);
      final byPath =
          decides ? {for (final t in remote) t.path: t} : const <String, RemoteTrack>{};
      final wanted = <String, Set<String>>{};
      for (final (rule, paths) in rules) {
        index.setSubscriptionFiles(rule.id!, c.server, paths, rule: rule);
        // The rule's own quality is planned even when none of its files
        // end up there: what an earlier run kept at it is then let go.
        final asked = wanted[rule.quality] ??= {};
        if (!decides) {
          asked.addAll(paths);
          continue;
        }
        for (final path in paths) {
          final t = byPath[path];
          final quality =
              t == null ? rule.quality : resolveQuality(t, rule.quality, c.device);
          (quality == rule.quality ? asked : (wanted[quality] ??= {})).add(path);
        }
      }
      // One plan per quality: every tier a rule asks for, plus any a row
      // still sits in, so a tier nobody wants any more is let go.
      final qualities = <String>{
        Quality.original,
        ...wanted.keys,
        for (final f in local) f.quality,
      };
      final plans = [
        for (final q in qualities)
          plan(
            remote: remote,
            local: local,
            wanted: wanted[q] ?? const {},
            options: PlanOptions(
                scanning: scanning,
                giveUpAfter: c.giveUpAfter,
                retryGivenUp: c.retryGivenUp),
            quality: q,
          ),
      ];
      for (final pl in plans) {
        unchanged += pl.unchanged;
        conflicts += pl.conflicts.length;
      }
      // A run asked to try what was given up on: those copies start over
      // here, in the index — not only in this run's plan, which may not
      // get to them (held back, the server busy, a stop).
      final again = [
        for (final pl in plans)
          for (final path in pl.retried) (path: path, quality: pl.quality)
      ];
      if (again.isNotEmpty) index.forgive(c.server, again);
      // Expired trash goes first: it is room the run may count on.
      await _sweepTrash(c);

      // The qualities each track has a usable copy in.
      final have = <String, Set<String>>{};
      for (final f in local) {
        if (f.state == LocalState.ok) (have[f.path] ??= {}).add(f.quality);
      }
      // A copy no rule wants at ITS quality, while a rule wants the same
      // track at another one that is not on this device yet: the quality of
      // kept items was changed. The copy stays where it is — and playable —
      // until its replacement has landed, whenever that is (Wi-Fi may be
      // hours away, a transcode may fail); it is let go at the end of the
      // run that lands it.
      bool awaitsReplacement(LocalFile f) =>
          f.state == LocalState.ok &&
          wanted.entries.any((e) =>
              e.key != f.quality &&
              e.value.contains(f.path) &&
              !(have[f.path]?.contains(e.key) ?? false));

      final bucket = _bucketName(now());
      final jobs = <_Job>[];
      final waiting = <LocalFile>[];
      for (final pl in plans) {
        for (final r in pl.renames) {
          if (cancelled()) break;
          try {
            switch (await _rename(c, r, bucket, trashSource: !scanning)) {
              case _Renamed.moved:
                renamed++;
              case _Renamed.fetchInstead:
                jobs.add((r.to, false, pl.quality));
              case _Renamed.refused:
                failed++;
            }
          } catch (_) {
            failed++;
          }
        }
        for (final f in pl.trashes) {
          if (cancelled()) break;
          if (awaitsReplacement(f)) {
            waiting.add(f);
            continue;
          }
          try {
            if (await _trash(c, f, bucket)) trashed++;
          } catch (_) {
            failed++;
          }
        }
      }

      for (final pl in plans) {
        for (final t in pl.downloads) {
          jobs.add((t, false, pl.quality));
        }
        for (final t in pl.replaces) {
          jobs.add((t, true, pl.quality));
        }
      }
      // Copies the mirror did not write: keep them if the bytes check out
      // (counted as unchanged), otherwise they join the replace queue.
      for (final pl in plans) {
        for (final a in pl.adoptions) {
          if (cancelled()) break;
          var kept = false;
          try {
            kept = await _adopt(c, a);
          } catch (_) {}
          if (kept) {
            unchanged++;
          } else {
            jobs.add((a.remote, true, pl.quality));
          }
        }
      }

      // What this device can settle without the network comes before the
      // space check and the transfers: a copy already sitting at its
      // destination, one to take back out of the trash, a name the volume
      // will not hold. None of it needs room — and a check that counted it
      // would refuse the very run that only has to move files back (the
      // trash they sit in IS the space they would need).
      final transfers = <_Job>[];
      var needed = 0;
      if (jobs.isNotEmpty && !cancelled()) {
        final present = await filesExist(
            [for (final (t, _, q) in jobs) _pathOrEmpty(c, t.path, q)]);
        final trash = await _trashContents(c);
        for (var i = 0; i < jobs.length; i++) {
          if (cancelled()) break;
          final (t, replace, quality) = jobs[i];
          try {
            if (await _settleLocally(c, t,
                quality: quality,
                replace: replace,
                present: present[i],
                trash: trash)) {
              downloaded++;
            } else {
              transfers.add(jobs[i]);
              needed += Tier.parse(quality)?.estimateBytes(t) ?? t.size ?? 0;
            }
          } catch (_) {
            failed++;
          }
        }
      }

      try {
        if (!c.transfers) {
          pending = transfers.length;
        } else if (transfers.isNotEmpty && !cancelled()) {
          await _preflight(c, needed);
          var next = 0;
          var done = 0;
          // Transcodes are asked for a few at a time, whatever the pool's
          // size — and not at all once the server said it has no room: the
          // rest of them wait for a later run, the originals go on.
          final transcodes = _Gate(c.transcodeConcurrency ?? c.concurrency);
          var busy = !c.transcodes;
          // Said before the first file lands, which can be a while coming
          // (a large file, a transcode queued on a busy server): the run
          // is past its checks and on to the transfers.
          onProgress
              ?.call(MirrorProgress('transfer', 0, transfers.length, failed));
          Future<void> worker() async {
            while (!cancelled()) {
              final k = next++;
              if (k >= transfers.length) return;
              final (t, replace, quality) = transfers[k];
              final converted = Tier.parse(quality) != null;
              if (converted) await transcodes.enter();
              try {
                if (converted && busy) {
                  deferred++;
                } else {
                  asked++;
                  // Landed first, added after: `bytes += await …` would
                  // read the counter before the await and lose the other
                  // workers' adds.
                  final landed = await _fetch(c, t,
                      quality: quality,
                      replace: replace,
                      bucket: bucket,
                      cancelled: cancelled);
                  came++;
                  bytes += landed;
                  if (replace) {
                    replaced++;
                  } else {
                    downloaded++;
                  }
                }
              } on ServerBusy {
                // Not asked of the file, as far as its count goes.
                asked--;
                busy = true;
                deferred++;
              } catch (_) {
                // A transfer cut short by a cancel is not a failed file.
                if (!cancelled()) failed++;
              } finally {
                if (converted) transcodes.leave();
              }
              done++;
              onProgress?.call(
                  MirrorProgress('transfer', done, transfers.length, failed));
            }
          }

          await Future.wait([for (var i = 0; i < c.concurrency; i++) worker()]);
        }
      } catch (e) {
        // No room: what was settled locally stands, and so does the rest of
        // the run's housekeeping below.
        error = '$e';
      }
      // The copies kept waiting above: each one whose replacement is on
      // this device now is let go.
      for (final f in waiting) {
        final landed = wanted.entries.any((e) =>
            e.key != f.quality &&
            e.value.contains(f.path) &&
            index.localFile(c.server, f.path, quality: e.key)?.state ==
                LocalState.ok);
        if (!landed) continue;
        try {
          if (await _trash(c, f, bucket)) trashed++;
        } catch (_) {
          failed++;
        }
      }
      if (error == null && !cancelled() && c.transfers) {
        final pinned = {for (final s in wanted.values) ...s};
        await _fetchArt(c, [for (final t in remote) if (pinned.contains(t.path)) t]);
      }
      // A run that did not get to every transfer — stopped, out of room, or
      // holding them back — leaves the temp tree alone: the partials in it
      // belong to transfers a later run resumes.
      if (error == null && !cancelled() && pending == 0) await _purgeTmp(c);
    } on _Stopped {
      // Asked to stop before the transfers: nothing more to do.
    } catch (e) {
      error = '$e';
    }

    // What failed is counted against the files — or, when nothing came at
    // all, against the server.
    try {
      _countMissed(c,
          asked: asked,
          came: came,
          stopped: cancelled(),
          held: error != null || pending > 0 || deferred > 0);
    } catch (e) {
      error ??= '$e';
    }

    final run = SyncRun(
      server: c.server,
      started: started,
      finished: now().millisecondsSinceEpoch,
      trigger: trigger,
      downloaded: downloaded,
      replaced: replaced,
      renamed: renamed,
      trashed: trashed,
      unchanged: unchanged,
      failed: failed,
      conflicts: conflicts,
      bytes: bytes,
      error: error,
      pending: pending,
      deferred: deferred,
    );
    index.recordRun(run);
    onProgress?.call(MirrorProgress('done', downloaded + replaced, downloaded + replaced + failed, failed));
    return run;
  }

  // ── manifest ──────────────────────────────────────────────────────────

  /// Walks every page into the index and prunes what the server dropped.
  /// A 304 on the first page leaves the rows as they are — they are current.
  Future<({bool changed, bool scanning})> _refreshManifest(
      MirrorConfig c, void Function() checkpoint) async {
    final previous = index.meta(c.server, 'revision');
    var page = await manifest.fetchPage(
        limit: c.pageSize, ifNoneMatch: previous);
    // Asked to stop while the request was out: nothing of its answer is
    // written.
    checkpoint();
    if (page == null) return (changed: false, scanning: false);
    final rev = page.revision;
    var scanning = page.scanning;
    while (true) {
      index.upsertTracks(c.server, page!.entries, rev);
      final next = page.next;
      if (next == null) break;
      // Stopping mid-walk is safe: the revision is only stored once every
      // page is in, so the next run walks again.
      checkpoint();
      page = await manifest.fetchPage(cursor: next, limit: c.pageSize);
      if (page == null) throw StateError('manifest: 304 mid-walk');
      scanning = scanning || page.scanning;
    }
    // Rows are stamped with the FIRST page's revision even if a scan moved
    // it mid-walk: the next run then sees a changed tag and re-walks.
    index.pruneUnseen(c.server, rev);
    index.setMeta(c.server, 'revision', rev);
    return (changed: true, scanning: scanning);
  }

  /// The browse lists for offline use — a convenience the mirror itself
  /// does not depend on, so each is fetched on its own and a failure leaves
  /// the others as they were. Albums and artists follow the manifest (same
  /// source), so they are refetched when it moved — and again on every run
  /// until both have landed for the revision the index is at: a fetch that
  /// failed once is not left stale until the library next changes. The
  /// caller's playlists and ratings and the genre counts change on their
  /// own, so those are refreshed every run — except that the playlists and
  /// ratings are left alone while writes made offline are still waiting in
  /// the outbox: those are NEWER than what the server has, and replacing
  /// them would undo the user's edits on this device and, for a playlist
  /// renamed offline, leave its Keep offline rule pointing at a name the
  /// server's list does not have yet (its files would go to the trash).
  /// They are refreshed by the first run after the outbox has emptied.
  Future<void> _refreshLists(MirrorConfig c,
      {required bool manifestChanged,
      required void Function() checkpoint}) async {
    final client = lists;
    if (client == null) return;
    Future<bool> attempt(Future<void> Function() fetch) async {
      try {
        await fetch();
        return true;
      } catch (_) {
        return false;
      }
    }

    final rev = index.meta(c.server, 'revision');
    if (manifestChanged || index.meta(c.server, 'lists_revision') != rev) {
      checkpoint();
      final albums = await attempt(
          () async => index.replaceAlbums(c.server, await client.albums()));
      checkpoint();
      final artists = await attempt(
          () async => index.replaceArtists(c.server, await client.artists()));
      if (albums && artists) index.setMeta(c.server, 'lists_revision', rev);
    }
    checkpoint();
    await attempt(() async => index.replaceGenres(c.server, await client.genres()));
    if (index.outboxCount(c.server) > 0) return;
    checkpoint();
    await attempt(() async => index.replacePlaylists(c.server, await client.playlists()));
    checkpoint();
    await attempt(() async => index.replaceRated(c.server, await client.rated()));
  }

  /// Album art for [tracks], one fetch per distinct file not yet cached.
  /// Best-effort, sequential (art is small and the server compresses it on
  /// the fly); a failed file is simply tried again next run. Only a bare
  /// file name is ever joined to the art folder.
  Future<void> _fetchArt(MirrorConfig c, List<RemoteTrack> tracks) async {
    final client = art;
    final root = c.artRoot;
    if (client == null || root == null) return;
    final wanted = {
      for (final t in tracks)
        if (t.art != null && isSafeFileName(t.art!)) t.art!
    };
    if (wanted.isEmpty) return;
    await Directory(root).create(recursive: true);
    for (final file in wanted) {
      final dest = p.join(root, file);
      if (await File(dest).exists()) continue;
      final tmp = p.join(root, '.${_randomId()}.part');
      try {
        await client.fetchArt(file, tmp);
        await _move(File(tmp), dest);
      } catch (_) {
        try {
          await File(tmp).delete();
        } catch (_) {}
      }
    }
  }

  // ── the rows and the disk ─────────────────────────────────────────────

  /// Brings this server's local-copy rows in line with the disk, each
  /// checked where the CURRENT layout puts its file — not at the absolute
  /// path the row recorded, which goes stale whenever the download location
  /// changes and, on iOS, whenever the app's container moves (an update, a
  /// restore from a backup that leaves the music out).
  ///
  ///  - the file is there: the row follows it (its recorded path is
  ///    rewritten), and a copy that had gone missing is usable again;
  ///  - the file is gone: a mirror-owned row turns `stale` — it keeps its
  ///    owner, the planner fetches it again if a rule still wants it and
  ///    drops it otherwise; any other row (a download the user deleted
  ///    outside the app, a location left behind) is forgotten. Either way
  ///    nothing is listed or counted that cannot play.
  ///
  /// Rows of `external` origin live in a folder that is not the mirror's
  /// and are left alone.
  Future<void> _reconcile(MirrorConfig c) async {
    final rows = [
      for (final f in index.localFilesAll(c.server))
        if (f.origin != LocalOrigin.external) f
    ];
    if (rows.isEmpty) return;
    final at = <String>[
      for (final f in rows) _pathOrEmpty(c, f.path, f.quality)
    ];
    final there = await filesExist(at);
    // What the rows need is worked out first and written afterwards, a
    // batch at a time: a run that finds every row in order — nearly every
    // run — takes no write lock here at all, and one that has to rewrite
    // them all (the app's container moved) lets another connection write
    // between two batches.
    final changes = <void Function()>[];
    for (var i = 0; i < rows.length; i++) {
      final f = rows[i];
      final where = at[i];
      if (where.isEmpty) {
        // A path the mirror will not touch: the row is not its business.
        changes.add(
            () => index.removeLocal(c.server, f.path, quality: f.quality));
        continue;
      }
      if (!there[i] && f.state == LocalState.ok) {
        if (f.origin != LocalOrigin.mirror) {
          changes.add(
              () => index.removeLocal(c.server, f.path, quality: f.quality));
          continue;
        }
        changes.add(() => index.markState(c.server, f.path, LocalState.stale,
            quality: f.quality));
      } else if (there[i] && f.state == LocalState.stale) {
        changes.add(() => index.markState(c.server, f.path, LocalState.ok,
            quality: f.quality));
      }
      if (f.localPath != where) {
        changes.add(() => index.relocateLocal(c.server, f.path, where,
            quality: f.quality));
      }
    }
    index.inBatches(changes, (change) => change());
  }

  static String _pathOrEmpty(MirrorConfig c, String path, String quality) {
    try {
      return c.localPathFor(path, quality: quality);
    } on FormatException {
      return '';
    }
  }

  // ── rules ─────────────────────────────────────────────────────────────

  /// Every rule of the server with the paths it pins — none, for one that
  /// is switched off; see [expandRule] for what each kind claims. Reads
  /// only, for the caller's snapshot: the rule, and the playlist, ratings or
  /// albums it is expanded from, are of one state of the index.
  List<(Subscription, Set<String>)> _expandRules(
      MirrorConfig c, List<RemoteTrack> remote) {
    final out = <(Subscription, Set<String>)>[];
    List<AlbumRow>? albums;
    for (final s in index.subscriptionsFor(c.server)) {
      if (s.id == null) continue;
      var credited = const <String>{};
      var members = const <String>{};
      if (s.enabled) {
        switch (s.kind) {
          case RuleKind.artist:
            albums ??= index.albums(c.server);
            credited = {
              for (final a in albums)
                if (a.albumArtist == s.key) a.name
            };
          case RuleKind.playlist:
            members = {
              for (final i in index.playlistItems(c.server, s.key)) i.path
            };
          case RuleKind.rated:
            final min = int.tryParse(s.key) ?? 0;
            members = {
              for (final t in index.rated(c.server))
                if ((t.rating ?? 0) >= min) t.path
            };
        }
      }
      out.add((
        s,
        s.enabled
            ? expandRule(s, remote,
                creditedAlbums: credited, memberPaths: members).toSet()
            : const <String>{},
      ));
    }
    return out;
  }

  Future<void> _preflight(MirrorConfig c, int bytesNeeded) async {
    final probe = freeSpace;
    if (probe == null || bytesNeeded == 0) return;
    await Directory(c.mediaRoot).create(recursive: true);
    final free = await probe(c.mediaRoot);
    if (free == null) return;
    const headroom = 64 << 20;
    if (free < bytesNeeded + headroom) {
      throw StateError('not enough free space: need ${bytesNeeded + headroom} '
          'bytes, have $free');
    }
  }

  // ── apply ─────────────────────────────────────────────────────────────

  Future<String?> _nameProblemFor(
      MirrorConfig c, String dataPath, String quality) async {
    final ask = nameProblem;
    if (ask == null) return null;
    return ask(c.rootFor(quality), MirrorConfig.relativeName(dataPath, quality));
  }

  /// A copy the server now lists under another path is moved, not fetched
  /// again — guarded like a transfer, so one file that will not move never
  /// ends the run:
  ///
  ///  - the copy is not there after all: the row was wrong; it is dropped
  ///    and the caller fetches the track ([_Renamed.fetchInstead]);
  ///  - a file is already sitting at the new path: a rename would write
  ///    over it, and it may be the user's. It is left to the transfer path,
  ///    which takes it as the copy if it is the server's file and moves it
  ///    aside if it is not ([_Renamed.fetchInstead]); the copy under the old
  ///    path is let go by the next run, like any file the server dropped;
  ///  - the new name cannot be had (the volume refuses it): the new path is
  ///    recorded as failed, with the reason, like a transfer that did not
  ///    land, and — with [trashSource] — the copy under the old path goes
  ///    to the trash like any other file the server dropped, so the same
  ///    rename is not planned again on every run ([_Renamed.refused]).
  Future<_Renamed> _rename(MirrorConfig c, Rename r, String bucket,
      {required bool trashSource}) async {
    final quality = r.from.quality;
    final from = File(c.localPathFor(r.from.path, quality: quality));
    if (!await from.exists()) {
      index.removeLocal(c.server, r.from.path, quality: quality);
      return _Renamed.fetchInstead;
    }
    final target = index.localFile(c.server, r.to.path, quality: quality);
    try {
      final to = c.localPathFor(r.to.path, quality: quality);
      final problem = await _nameProblemFor(c, r.to.path, quality);
      if (problem != null) throw StateError(problem);
      if (await File(to).exists()) return _Renamed.fetchInstead;
      await _moveInto(from, to);
      await _pruneEmpty(p.dirname(from.path), c.rootFor(quality));
      index.removeLocal(c.server, r.from.path, quality: quality);
      index.upsertLocal(_row(c, r.to, to,
          size: r.from.size, origin: LocalOrigin.mirror, quality: quality));
      return _Renamed.moved;
    } catch (e) {
      if (trashSource) {
        try {
          await _trash(c, r.from, bucket);
        } catch (_) {}
      }
      _recordFailure(c, r.to, quality, e, old: target, fetched: false);
      return _Renamed.refused;
    }
  }

  /// Moves a copy into the dated bucket ([MirrorConfig.trashPathFor]) and
  /// forgets the row. True when a file actually moved — a row whose file
  /// was already gone is only forgotten.
  Future<bool> _trash(MirrorConfig c, LocalFile f, String bucket) async {
    final at = _pathOrEmpty(c, f.path, f.quality);
    var moved = false;
    if (at.isNotEmpty && await File(at).exists()) {
      await _moveToTrash(c, File(at), f.path, f.quality, bucket);
      moved = true;
    }
    index.removeLocal(c.server, f.path, quality: f.quality);
    return moved;
  }

  Future<void> _moveToTrash(MirrorConfig c, File src, String dataPath,
      String quality, String bucket) async {
    await _moveInto(src, c.trashPathFor(bucket, dataPath, quality));
    await _pruneEmpty(p.dirname(src.path), c.rootFor(quality));
  }

  /// What the trash holds, as `<path under a bucket>` → the buckets that
  /// have it, newest first — one listing per run, so looking for a copy to
  /// take back costs a map lookup per transfer, not a stat per bucket.
  Future<Map<String, List<String>>> _trashContents(MirrorConfig c) async {
    final out = <String, List<String>>{};
    final root = Directory(c.trashRoot);
    try {
      if (!await root.exists()) return out;
      final buckets = [
        await for (final e in root.list())
          if (e is Directory && DateTime.tryParse(p.basename(e.path)) != null)
            p.basename(e.path)
      ]..sort((a, b) => b.compareTo(a));
      for (final b in buckets) {
        final dir = p.join(c.trashRoot, b);
        await for (final e
            in Directory(dir).list(recursive: true, followLinks: false)) {
          if (e is! File) continue;
          final rel = p.split(p.relative(e.path, from: dir)).join('/');
          (out[rel] ??= []).add(b);
        }
      }
    } catch (_) {
      // A trash that cannot be read offers nothing to take back.
    }
    return out;
  }

  /// Settles the copy of [t] at [quality] without the network where that is
  /// possible — true when it is in place and nothing has to be fetched:
  ///
  ///  - a file already sitting at the destination ([present]) with the
  ///    server's bytes is taken as the copy: one that finished downloading
  ///    while the app was closed, or whose row was lost — the user's own
  ///    unless a row says the mirror wrote it; in a tier's tree, a transcode
  ///    made from the file as the server has it now;
  ///  - a copy an earlier run moved to the trash ([trash]) is moved back
  ///    ([_restore]).
  ///
  /// Neither applies to a replace, whose whole point is that the copy on
  /// disk is not the server's file any more. A name the volume cannot hold
  /// ([nameProblem]) fails here, recorded with its reason, before anything
  /// is fetched for it. Called for every job, one at a time, before the
  /// transfers start.
  Future<bool> _settleLocally(MirrorConfig c, RemoteTrack t,
      {required String quality,
      required bool replace,
      required bool present,
      required Map<String, List<String>> trash}) async {
    final tier = Tier.parse(quality);
    final dest = c.localPathFor(t.path, quality: quality);
    final old = index.localFile(c.server, t.path, quality: quality);
    // An original the server lists but will not serve: not asked for at
    // all (every run would get a 404 for it). A tier's conversion is read
    // off the disk by the server, and comes.
    if (tier == null && isHiddenPath(t.path)) {
      final e = StateError('the server does not serve a file under a name '
          'that starts with a dot');
      _recordFailure(c, t, quality, e, old: old, fetched: false);
      throw e;
    }
    final problem = await _nameProblemFor(c, t.path, quality);
    if (problem != null) {
      final e = StateError(problem);
      _recordFailure(c, t, quality, e, old: old, fetched: false);
      throw e;
    }
    if (replace) return false;
    final there = File(dest);
    if (present) {
      if (tier == null) {
        if (!await _matches(there, t)) return false;
        await _stamp(there, t);
        index.upsertLocal(_row(c, t, dest,
            size: await there.length(),
            origin: old?.origin ?? LocalOrigin.manual));
        return true;
      }
      // Only the mirror writes a tier's tree, and only whole, verified
      // files stamped with their source's mtime: one made from the file the
      // server has now is the copy, and its row was lost (a fresh index
      // over a download folder that outlived it, a location switched back).
      if (!await _madeFrom(there, t)) return false;
      index.upsertLocal(_row(c, t, dest,
          size: await there.length(),
          origin: old?.origin ?? LocalOrigin.mirror,
          quality: quality));
      return true;
    }
    if (!await _restore(c, t, quality, dest, trash)) return false;
    index.upsertLocal(_row(c, t, dest,
        size: await there.length(),
        origin: old?.origin ?? LocalOrigin.mirror,
        quality: quality));
    return true;
  }

  /// Fetches the copy of [t] at [quality] and returns the bytes that came
  /// over the network for it: download to a temp file, verify size (and the
  /// whole-file MD5 when the server's hash is one), stamp the server's
  /// mtime, then move into place — the file that was there goes to the
  /// trash first. A tier's transcode has no size or hash to check against:
  /// it has to be non-empty and, in an Ogg container, properly ended. The
  /// temp file is named for the transfer, so an original that broke off is
  /// resumed next run by a downloader that can. What needs no transfer was
  /// settled before this is called ([_settleLocally]).
  Future<int> _fetch(MirrorConfig c, RemoteTrack t,
      {required String quality,
      required bool replace,
      required String bucket,
      bool Function()? cancelled}) async {
    final tier = Tier.parse(quality);
    final dest = c.localPathFor(t.path, quality: quality);
    final old = index.localFile(c.server, t.path, quality: quality);
    final there = File(dest);
    // Who the copy belongs to once it is in place: whoever the row says,
    // and with no row the mirror — unless a file nobody recorded is sitting
    // where an original belongs. That one is the user's (it was not the
    // server's file, or it would have been taken as the copy), and so is
    // what replaces it: switching Keep offline off must not take it away.
    var origin = old?.origin ?? LocalOrigin.mirror;
    if (old == null && tier == null && await there.exists()) {
      origin = LocalOrigin.manual;
    }
    final tmp = _tmpFor(c, t, quality);
    var landed = false;
    try {
      await Directory(c.tmpRoot).create(recursive: true);
      await downloader.download(t.path, tmp,
          requiresWiFi: c.wifiOnly, tier: tier, modified: t.modified);
      landed = true;
      final f = File(tmp);
      final size = await f.length();
      if (tier == null) {
        if (t.size != null && size != t.size) {
          throw StateError('size mismatch: got $size, expected ${t.size}');
        }
        if (t.hash != null && size < fullHashMaxBytes) {
          final digest = (await md5.bind(f.openRead()).first).toString();
          if (digest != t.hash) throw StateError('checksum mismatch');
        }
      } else if (size == 0) {
        throw StateError('empty transcode');
      } else {
        // The server ends the response cleanly even when its encoder died
        // mid-file. The stream's own length says whether all of it came.
        final problem = await _transcodeProblem(f, tier, t);
        if (problem != null) throw StateError('incomplete transcode: $problem');
      }
      await _stamp(f, t);
      // The file in the way makes room: to the trash when it was somebody's
      // (the old version of a replace, a file of the user's that turned out
      // not to be the server's), deleted when it is a leftover in a tier's
      // tree, which only the mirror writes.
      if (await there.exists()) {
        if (tier == null || (old != null && old.state == LocalState.ok)) {
          await _moveToTrash(c, there, t.path, quality, bucket);
        } else {
          await there.delete();
        }
      }
      await _moveInto(f, dest);
      index.upsertLocal(
          _row(c, t, dest, size: size, origin: origin, quality: quality));
      return size;
    } catch (e) {
      // A transfer that broke off leaves its partial for the next run to
      // resume (originals only: a transcode has no byte range to ask for);
      // a copy that landed but failed its checks starts over.
      if (!landed && tier == null && await _hasBytes(tmp)) {
        _keepPartials.add(p.basename(tmp));
      } else {
        try {
          await File(tmp).delete();
        } catch (_) {}
      }
      // Stopped is not failed: no row says so, and the next run picks the
      // transfer up. Nor is a server with no room for the transcode.
      if (e is ServerBusy || (cancelled?.call() ?? false)) rethrow;
      // A replace that did not happen leaves the copy it was to replace —
      // still in place, still playable — and its row; the next run sees the
      // same difference and tries again (the failure is counted on that
      // row all the same: a replace that never works is given up on too).
      final intact = old != null &&
          old.state == LocalState.ok &&
          await there.exists();
      if (intact) {
        _missed.add(
            (path: t.path, quality: quality, version: t.version, fetched: true));
      } else {
        _recordFailure(c, t, quality, e, old: old, origin: origin);
      }
      rethrow;
    }
  }

  /// Why the transcode in [f] is not all of [t] at [tier] — its length read
  /// from its own bytes and held to the manifest's ([transcodeLength],
  /// [lengthProblem]) — or null when it is.
  Future<String?> _transcodeProblem(File f, Tier tier, RemoteTrack t) async {
    try {
      final heard = await transcodeLength(f, tier.codec);
      final seconds = t.duration;
      return lengthProblem(
          heard, seconds == null ? null : (seconds * 1000).round());
    } on FormatException catch (e) {
      return e.message;
    }
  }

  /// A `failed` row for a copy that did not land, with the reason — what
  /// the status screen lists. Keeps what an earlier row knew of the copy,
  /// its owner first of all, and how often its fetch has failed; this run
  /// is added to that count when it ends ([_countMissed]). [fetched]: a
  /// fetch was made for it (not: a name the volume cannot hold, a path the
  /// server does not serve).
  void _recordFailure(MirrorConfig c, RemoteTrack t, String quality, Object e,
      {LocalFile? old, String? origin, bool fetched = true}) {
    final at = _pathOrEmpty(c, t.path, quality);
    index.upsertLocal(LocalFile(
      server: c.server,
      path: t.path,
      quality: quality,
      localPath: at.isEmpty ? c.rootFor(quality) : at,
      state: LocalState.failed,
      origin: origin ?? old?.origin ?? LocalOrigin.mirror,
      size: old?.size,
      mtime: old?.mtime,
      hash: old?.hash,
      error: '$e',
      verifiedAt: now().millisecondsSinceEpoch,
      tries: old?.tries ?? 0,
      failedAs: old?.failedAs,
    ));
    _missed.add(
        (path: t.path, quality: quality, version: t.version, fetched: fetched));
  }

  /// Adds this run to the count of every copy it failed to get
  /// ([LocalFile.tries]) — unless the server is to blame: two or more
  /// fetches asked for and none came (one alone cannot tell a bad file from
  /// a bad server). Then the fetched ones are let off, once: files that
  /// always fail, with nothing else to fetch, look the same at every run,
  /// and the next such run counts them like any other. A port of the SD
  /// card transfer's rule (mstream-terminal-player, `servers_fault`).
  ///
  /// As there, only a run that went its course says anything. One that was
  /// [stopped] counts nothing: the fetches the stop cut short were not the
  /// server's failures, nor the files'. And one that was [held] from what
  /// it had to fetch — its listing failed, its transfers did not fit, were
  /// held back for Wi-Fi, or were left for a server with no room to
  /// transcode — leaves the mark of the last all-failed run as it found
  /// it: cleared there, every other all-failed run would be let off again.
  /// A run that had nothing to fetch is a run like any other: nothing
  /// failed in it, and the mark goes.
  void _countMissed(MirrorConfig c,
      {required int asked,
      required int came,
      required bool stopped,
      required bool held}) {
    if (stopped) return;
    final before = index.meta(c.server, 'fault_run') != null;
    final fault = held && asked == 0 ? before : asked >= 2 && came == 0;
    if (fault != before) index.setMeta(c.server, 'fault_run', fault ? '1' : null);
    if (c.giveUpAfter <= 0 || _missed.isEmpty) return;
    final letOff = fault && !before;
    index.countFailures(
        c.server,
        [
          for (final m in _missed)
            if (!(letOff && m.fetched))
              (path: m.path, quality: m.quality, version: m.version)
        ],
        giveUpAfter: c.giveUpAfter);
  }

  /// A copy of [t] at [quality] that an earlier run moved to the trash and
  /// that is still the server's file is moved back to [dest] instead of
  /// being fetched again: the quality of kept items was switched back, a
  /// rule was removed and added again, a file the server dropped returned.
  ///
  /// The trash also holds OLD versions under the same path (what a replace
  /// moved aside), so the check is the strict one: the size, and then the
  /// whole-file hash where the server's is one — or, where it is not (a
  /// file too large for it, or none given), the server mtime the copy was
  /// stamped with when it landed. A tier's copy is checked by that stamp
  /// alone. Newest bucket first.
  Future<bool> _restore(MirrorConfig c, RemoteTrack t, String quality,
      String dest, Map<String, List<String>> trash) async {
    final tier = Tier.parse(quality);
    final rel = MirrorConfig.relativeName(t.path, quality);
    final key = tier == null ? rel : '${tier.id}/$rel';
    final buckets = trash[key];
    if (buckets == null) return false;
    for (final b in List.of(buckets)) {
      final File f;
      try {
        f = File(c.trashPathFor(b, t.path, quality));
      } on FormatException {
        return false;
      }
      if (!await f.exists()) continue;
      final good = tier == null
          ? await _matches(f, t, strict: true)
          : await _madeFrom(f, t);
      if (!good) continue;
      await _moveInto(f, dest);
      await _stamp(File(dest), t);
      await _pruneEmpty(p.dirname(f.path), c.trashRoot);
      buckets.remove(b);
      return true;
    }
    return false;
  }

  /// Whether [f] holds the server's bytes for [t]: the size, and the
  /// whole-file MD5 where the server's hash is one. A track the server gave
  /// no size for cannot be vouched for. Where there is no whole-file hash
  /// to compare (a file too large for it, or none given) the size is all
  /// there is — unless [strict], which then also wants the file's mtime to
  /// be the server's (a copy the mirror landed carries that stamp): for a
  /// place that may hold an older version of the same size.
  Future<bool> _matches(File f, RemoteTrack t, {bool strict = false}) async {
    if (t.size == null) return false;
    final st = await f.stat();
    if (st.size != t.size) return false;
    if (t.hash != null && st.size < fullHashMaxBytes) {
      return (await md5.bind(f.openRead()).first).toString() == t.hash;
    }
    if (!strict) return true;
    final modified = t.modified;
    return modified != null &&
        mtimesAgree(st.modified.millisecondsSinceEpoch - modified,
            const PlanOptions());
  }

  /// Whether the transcode in [f] was made from the file the server lists
  /// for [t] now: a tier's copy carries its source's mtime ([_stamp]).
  static Future<bool> _madeFrom(File f, RemoteTrack t) async {
    final modified = t.modified;
    if (modified == null) return false;
    final st = await f.stat();
    return st.size > 0 &&
        mtimesAgree(st.modified.millisecondsSinceEpoch - modified,
            const PlanOptions());
  }

  /// Stamps the server's mtime on [f]. Best-effort: a volume that refuses
  /// the stamp costs a later comparison, not the copy.
  static Future<void> _stamp(File f, RemoteTrack t) async {
    final modified = t.modified;
    if (modified == null) return;
    try {
      await f.setLastModified(DateTime.fromMillisecondsSinceEpoch(modified));
    } catch (_) {}
  }

  /// Verifies an existing copy against the server's row — size, and the
  /// whole-file MD5 where the server's hash is one — then stamps the server
  /// mtime and records the hash so later runs compare it like any other.
  /// False when it does not check out (or is gone): the caller replaces it.
  /// An `external` copy lives in a folder that is not the mirror's: it is
  /// checked where its row says it is, and never written to.
  Future<bool> _adopt(MirrorConfig c, Adoption a) async {
    final t = a.remote;
    final external = a.local.origin == LocalOrigin.external;
    final at = external
        ? a.local.localPath
        : c.localPathFor(a.local.path, quality: a.local.quality);
    final f = File(at);
    if (!await f.exists()) return false;
    final size = await f.length();
    if (t.size != null && size != t.size) return false;
    if (t.hash != null && size < fullHashMaxBytes) {
      final digest = (await md5.bind(f.openRead()).first).toString();
      if (digest != t.hash) return false;
    }
    if (!external) await _stamp(f, t);
    index.upsertLocal(_row(c, t, at, size: size, origin: a.local.origin));
    return true;
  }

  /// An `ok` row for a landed copy. A tier row records the source's hash
  /// and mtime — what the planner compares next run — under its own size.
  LocalFile _row(MirrorConfig c, RemoteTrack t, String localPath,
          {int? size,
          required String origin,
          String quality = Quality.original}) =>
      LocalFile(
        server: c.server,
        path: t.path,
        quality: quality,
        localPath: localPath,
        size: size ?? t.size,
        mtime: t.modified,
        hash: t.hash,
        state: LocalState.ok,
        origin: origin,
        verifiedAt: now().millisecondsSinceEpoch,
      );

  /// The partial file of one transfer — stable across runs, so an
  /// interrupted original resumes where it stopped, and named for the
  /// VERSION of the file as well as its path: bytes of a file that has
  /// changed since are never the start of the new one.
  static String _tmpFor(MirrorConfig c, RemoteTrack t, String quality) =>
      p.join(
          c.tmpRoot,
          '${md5.convert(utf8.encode('$quality:${t.path}:${t.hash ?? ''}:'
              '${t.modified ?? ''}:${t.size ?? ''}'))}.part');

  static Future<bool> _hasBytes(String path) async {
    try {
      return await File(path).length() > 0;
    } catch (_) {
      return false;
    }
  }

  /// Removes [dir] and then each parent a move left empty, stopping at
  /// [root] (kept even when empty) — so the Local Files browser never lists
  /// hollow album folders.
  static Future<void> _pruneEmpty(String dir, String root) async {
    var d = p.normalize(dir);
    final stop = p.normalize(root);
    while (p.isWithin(stop, d)) {
      final entity = Directory(d);
      try {
        if (!await entity.exists() || !await entity.list().isEmpty) return;
        await entity.delete();
      } catch (_) {
        return;
      }
      d = p.dirname(d);
    }
  }

  /// Moves [from] to [to], creating the folder it goes into — and creating
  /// it again if it vanishes in between: with several transfers under way,
  /// another one moving the last file out of that folder prunes it
  /// ([_pruneEmpty]) in the few turns between this one's mkdir and its
  /// move, and the verified file in hand would be thrown away for nothing.
  static Future<void> _moveInto(File from, String to) async {
    for (var attempt = 1;; attempt++) {
      await Directory(p.dirname(to)).create(recursive: true);
      try {
        await _move(from, to);
        return;
      } on FileSystemException {
        if (attempt >= 3 || !await from.exists()) rethrow;
      }
    }
  }

  /// rename(), with a copy + delete fallback for a target on another volume.
  static Future<void> _move(File from, String to) async {
    try {
      await from.rename(to);
    } on FileSystemException {
      await from.copy(to);
      await from.delete();
    }
  }

  // ── housekeeping ──────────────────────────────────────────────────────

  /// Deletes the trash buckets older than the retention. Best-effort,
  /// bucket by bucket: one that cannot be removed (a locked file, a
  /// permission lost on shared storage) is tried again next run and never
  /// costs this one its transfers.
  Future<void> _sweepTrash(MirrorConfig c) async {
    if (c.retentionDays <= 0) return;
    final root = Directory(c.trashRoot);
    final cutoff = now().subtract(Duration(days: c.retentionDays));
    try {
      if (!await root.exists()) return;
      await for (final e in root.list()) {
        if (e is! Directory) continue;
        final day = DateTime.tryParse(p.basename(e.path));
        if (day == null || !day.isBefore(cutoff)) continue;
        try {
          await e.delete(recursive: true);
        } catch (_) {}
      }
    } catch (_) {}
  }

  /// Clears the temp tree — except the partials of originals that broke off
  /// mid-transfer this run, which the next run resumes.
  Future<void> _purgeTmp(MirrorConfig c) async {
    final root = Directory(c.tmpRoot);
    if (!await root.exists()) return;
    if (_keepPartials.isEmpty) {
      await root.delete(recursive: true);
      return;
    }
    await for (final e in root.list()) {
      if (_keepPartials.contains(p.basename(e.path))) continue;
      await e.delete(recursive: true);
    }
  }

  static String _bucketName(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  static final Random _rng = Random.secure();
  static String _randomId() =>
      List.generate(12, (_) => _rng.nextInt(36).toRadixString(36)).join();
}

/// The data paths rule [s] pins among [remote]. `library` is a whole vpath
/// and `folder` a data-path prefix; `album` is every track tagged with that
/// album name (the same identity the album screens use); `artist` is every
/// track by them plus the albums credited to them as album artist —
/// [creditedAlbums], the names from `remote_albums`; `playlist` and `rated`
/// name their tracks outright — [memberPaths], the playlist's slots or the
/// tracks rated at least the key, as the index resolved them. Unknown kinds
/// pin nothing.
List<String> expandRule(Subscription s, List<RemoteTrack> remote,
    {Set<String> creditedAlbums = const {},
    Set<String> memberPaths = const {}}) {
  switch (s.kind) {
    case RuleKind.library:
      final prefix = '/${s.key.replaceAll(RegExp(r'^/+|/+$'), '')}/';
      return [for (final t in remote) if (t.path.startsWith(prefix)) t.path];
    case RuleKind.folder:
      final prefix = s.key.endsWith('/') ? s.key : '${s.key}/';
      return [for (final t in remote) if (t.path.startsWith(prefix)) t.path];
    case RuleKind.album:
      return [for (final t in remote) if (t.album == s.key) t.path];
    case RuleKind.artist:
      return [
        for (final t in remote)
          if (t.artist == s.key ||
              (t.album != null && creditedAlbums.contains(t.album)))
            t.path
      ];
    case RuleKind.playlist:
    case RuleKind.rated:
      return [for (final t in remote) if (memberPaths.contains(t.path)) t.path];
    default:
      return const [];
  }
}

/// Lets a few through at a time: the rest wait their turn, in order.
class _Gate {
  int _free;
  final List<Completer<void>> _waiting = [];
  _Gate(int size) : _free = size < 1 ? 1 : size;

  Future<void> enter() async {
    if (_free > 0) {
      _free--;
      return;
    }
    final turn = Completer<void>();
    _waiting.add(turn);
    await turn.future;
  }

  void leave() {
    if (_waiting.isNotEmpty) {
      _waiting.removeAt(0).complete();
    } else {
      _free++;
    }
  }
}
