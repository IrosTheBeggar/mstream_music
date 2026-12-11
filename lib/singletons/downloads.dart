import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart' show MediaItem;
import 'package:mstream_music/singletons/file_explorer.dart';
import 'package:mstream_music/singletons/media.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/singletons/browser_list.dart';
import 'package:mstream_music/singletons/app_messenger.dart';
import 'package:mstream_music/singletons/migration_manager.dart';
import 'package:mstream_music/singletons/log_manager.dart';
import 'package:mstream_music/singletons/settings.dart';
import 'package:mstream_music/singletons/auto_download_ledger.dart';
import 'package:mstream_music/singletons/library_index.dart';
import 'package:mstream_music/singletons/mirror_manager.dart';
import 'package:mstream_music/l10n/app_localizations.dart';
import 'package:rxdart/rxdart.dart';
import 'package:background_downloader/background_downloader.dart';
import 'package:path/path.dart' as path;

import 'package:library_mirror/library_mirror.dart' show LibraryIndex;
import '../objects/download_tracker.dart';
import '../objects/display_item.dart';
import '../objects/server.dart';
import '../util/local_copy.dart';
import '../util/stream_url.dart' show avPlayerCanPlay;
import '../media/cast_origin.dart' show irohLoopbackUri;

class DownloadManager {
  DownloadManager._privateConstructor();
  static final DownloadManager _instance =
      DownloadManager._privateConstructor();
  factory DownloadManager() {
    return _instance;
  }

  // streams
  late final BehaviorSubject<Map<String, DownloadTracker>> _downloadStream =
      BehaviorSubject<Map<String, DownloadTracker>>.seeded(downloadMap);

  Map<String, DownloadTracker> downloadMap = {};
  // Destination keys (serverName+filepath) of downloads currently in
  // flight, so a duplicate tap / second "Download all" can't enqueue the
  // same file twice and interleave writes to the same path.
  final Set<String> _inFlight = {};
  // Throttle the "unsupported name" warning so a "Download all" to an SD card
  // doesn't queue one snackbar per skipped file.
  DateTime? _lastFatWarn;
  StreamSubscription<TaskUpdate>? _updatesSub;
  // Cap on how many times a single download is re-resolved onto a fresh iroh
  // tunnel URL after a hard rebuild, so a repeatedly-rotating tunnel can't loop.
  static const int _kMaxReResolves = 2;
  // Files the keep-queue-offline sweep has already enqueued once this session
  // (keyed serverName+filepath), so a failing source can't re-enqueue on every
  // queue emission. Manual downloads bypass this — user-driven retries stay
  // possible — and flipping the setting ON clears it (sweepQueueNow).
  final Set<String> _autoAttempted = {};

  Future<void> initDownloader() async {
    // background_downloader delivers status + progress for every task on a
    // single stream, so the old flutter_downloader background-isolate /
    // SendPort plumbing is no longer needed.
    _updatesSub = FileDownloader().updates.listen(_onUpdate);
    // The downloader's patience with a silent server, raised so a server's
    // "no room to transcode now" can arrive (see
    // MirrorManager.kBulkRequestTimeout). First of all: iOS reads it when
    // its session is made, which the first call below does.
    try {
      await FileDownloader().configure(globalConfig: (
        Config.requestTimeout,
        MirrorManager.kBulkRequestTimeout
      ));
    } catch (e) {
      appLog('[dl] setting the request timeout failed: $e');
    }
    // Fold the pre-A8 auto-download ledger into the index before the first
    // sweep's completion enforces the cap.
    await AutoDownloadLedger().load();
    // Rehydrate tasks that survived a process death in WorkManager (a
    // Wi-Fi-held keep-queue-offline transfer routinely does). Without this a
    // relaunch sweep re-enqueues DUPLICATES of every held task — the guards
    // below are in-memory only — and the survivors' completions would be
    // dropped (no tracker → no queue patch, downloads invisible on the
    // Downloads screen).
    try {
      for (final t in await FileDownloader().allTasks()) {
        if (t is! DownloadTask) continue;
        // downloadTo is '<base>/media/<serverName><filepath>' — recover the
        // dedupe key (serverName+filepath) from the path under /media/.
        final marker = t.directory.indexOf('/media/');
        if (marker < 0) continue;
        final key = '${t.directory.substring(marker + 7)}/${t.filename}';
        final slash = key.indexOf('/');
        if (slash <= 0) continue;
        _inFlight.add(key);
        _autoAttempted.add(key);
        downloadMap[t.taskId] = DownloadTracker(t.url, key)
          ..serverName = key.substring(0, slash)
          ..dataPath = key.substring(slash)
          ..localPath = '${t.directory}/${t.filename}'
          ..requiresWiFi = t.requiresWiFi
          // A Wi-Fi-held survivor is a keep-queue-offline transfer — manual
          // downloads never set requiresWiFi — so recovering its auto flag from
          // that can't mislabel a user download as evictable.
          ..auto = t.requiresWiFi;
      }
      if (downloadMap.isNotEmpty) _downloadStream.add(downloadMap);
    } catch (e) {
      appLog('[dl] task rehydration failed: $e');
    }
  }

  Future<void> _onUpdate(TaskUpdate update) async {
    // The mirror's transfers live in their own group and complete into a
    // temp tree the runner owns — hand them over instead of looking for a
    // tracker that was never registered.
    if (update.task.group == kMirrorGroup) {
      MirrorManager().onTaskUpdate(update);
      return;
    }
    final DownloadTracker? dt = downloadMap[update.task.taskId];
    if (dt == null) return;

    bool terminal = false;
    if (update is TaskProgressUpdate) {
      // progress is 0.0–1.0; negative values signal error/special states,
      // so ignore those and keep the last good value.
      if (update.progress >= 0) dt.progress = update.progress;
    } else if (update is TaskStatusUpdate) {
      switch (update.status) {
        case TaskStatus.complete:
          dt.progress = 1.0;
          terminal = true;
          // Flip already-queued copies of this track from streaming to the
          // fresh local file (an extras patch; the playing track is never
          // interrupted, an upcoming one reloads from disk at its turn).
          // Cheap no-op if not queued.
          if (dt.localPath != null &&
              dt.serverName != null &&
              dt.dataPath != null) {
            _patchQueue(dt.serverName!, dt.dataPath!, dt.localPath!);
            LibraryIndexManager().recordDownloaded(
                dt.serverName!, dt.dataPath!, dt.localPath!,
                auto: dt.auto);
            // The index row above is the ledger entry (origin `auto`, newest
            // by its stamp). Enforce the cap only here (a fresh auto-download
            // landing, i.e. online) — never on startup or a connectivity
            // change, so waking up offline can't trigger a sweep that deletes
            // what you're about to play.
            if (dt.auto) {
              // A transfer that lands after the queue downloads were turned
              // off is kept and recorded (the index row above), but deletes
              // nothing: off means the queue stops changing what is on the
              // phone.
              if (SettingsManager().offlineQueue) {
                await _enforceAutoDownloadCap();
              }
              // A slot just freed: pull the next unmarked track in. The
              // queue patch above usually re-sweeps too; this makes sure of
              // it when the patch changed nothing.
              unawaited(autoDownloadQueue(
                  MediaManager().audioHandler.queue.value));
            }
          }
          break;
        case TaskStatus.failed:
          // An iroh download's URL bakes in the loopback port + __lt token, and a
          // hard tunnel rebuild rotates both (background_downloader's own retries
          // reuse the same dead URL). Re-resolve against the live tunnel and
          // re-enqueue before giving up — only then is it a genuine failure. The
          // re-enqueued task carries its own tracker, so bail here without a toast.
          if (await _reEnqueueOnLiveTunnel(dt, update.task)) return;
          appLog('[dl] failed: ${_fileOf(dt)} (${_reasonOf(update)}) '
              'for=${dt.serverName}');
          dt.progress = 0;
          terminal = true;
          _unmarkAutoAttempt(dt);
          _warnDownloadFailed();
          break;
        case TaskStatus.notFound:
          // 404 — the source is genuinely gone; re-resolving wouldn't help.
          appLog('[dl] failed: ${_fileOf(dt)} (http 404) for=${dt.serverName}');
          dt.progress = 0;
          terminal = true;
          _unmarkAutoAttempt(dt);
          _warnDownloadFailed();
          break;
        case TaskStatus.canceled:
          dt.progress = 0;
          terminal = true;
          break;
        case TaskStatus.waitingToRetry:
          // Up to five per task, with backoff — a peer answering 429 to
          // every transfer was invisible without them.
          appLog('[dl] retrying ${_fileOf(dt)} (${_reasonOf(update)}) '
              'for=${dt.serverName}');
          break;
        default:
          break; // enqueued / running / paused
      }
    }

    // Drive the originating browser row's inline progress bar, if any.
    // Quantize to 5% buckets so a full-list repaint fires at most ~20
    // times per download instead of up to 100× — this matters when
    // "Download all" runs many downloads concurrently. Completion still
    // lands on 100 (a multiple of 5).
    final DisplayItem? row = dt.referenceDisplayItem;
    if (row != null) {
      final int pct = ((dt.progress.clamp(0.0, 1.0) * 100).round() ~/ 5) * 5;
      if (row.downloadProgress != pct) {
        row.downloadProgress = pct;
        BrowserManager().updateStreamCoalesced();
      }
    }

    // On a terminal status, release the tracker (and the DisplayItem it
    // retains) and clear the in-flight guard so the file can be retried.
    if (terminal) {
      _inFlight.remove(dt.filePath);
      dt.referenceDisplayItem = null;
      downloadMap.remove(update.task.taskId);
    }

    // Re-emit so the Downloads screen's StreamBuilder rebuilds.
    _downloadStream.add(downloadMap);
  }

  /// Points queued copies of a track at the file that just landed — unless
  /// this platform cannot decode it: on iOS a downloaded `.ogg` or `.opus`
  /// would replace a stream the server transcodes for AVPlayer with a file
  /// AVPlayer fails on. The download is still on the device and still
  /// counts as one; it is just not what plays.
  void _patchQueue(String serverName, String dataPath, String localPath) {
    if (Platform.isIOS && !avPlayerCanPlay(localPath)) return;
    MediaManager()
        .audioHandler
        .onTrackDownloaded(serverName, dataPath, localPath);
  }

  // The log names a transfer by its file — the URL carries the token.
  static String _fileOf(DownloadTracker dt) =>
      path.basename(dt.dataPath ?? dt.filePath);

  static String _reasonOf(TaskStatusUpdate u) {
    final e = u.exception;
    if (e is TaskHttpException) return 'http ${e.httpResponseCode}';
    final d = e?.description ?? '';
    if (d.isEmpty) return u.status.name;
    return d.length > 80 ? '${d.substring(0, 80)}…' : d;
  }

  // A terminally-failed download must not eat the once-per-session sweep
  // guard: the keep-queue-offline retry pressure comes from the NEXT sweep
  // (queue change / connectivity- or tunnel-regained re-sweep), and each
  // attempt already costs background_downloader's full retries:5 backoff —
  // stranding the key until an app restart is what actually hurt.
  void _unmarkAutoAttempt(DownloadTracker dt) {
    final name = dt.serverName;
    final path = dt.dataPath;
    if (name != null && path != null) _autoAttempted.remove(name + path);
  }

  // Throttled like _warnFatSkip: a burst of terminal failures (dead server ×
  // whole-queue sweep) must not queue one snackbar per track — snackbars show
  // sequentially for ~4s each, so an unthrottled burst toasts for minutes.
  DateTime? _lastFailWarn;
  void _warnDownloadFailed() {
    final now = DateTime.now();
    if (_lastFailWarn != null &&
        now.difference(_lastFailWarn!) < const Duration(seconds: 3)) {
      return;
    }
    _lastFailWarn = now;
    final ctx = rootMessengerKey.currentContext;
    // Reset the row (handled by the caller) and tell the user it didn't work.
    showGlobalSnack(ctx != null
        ? AppLocalizations.of(ctx).dlFailed
        : 'A download failed — check your connection.');
  }

  // A failed iroh download may just have a stale loopback URL: the captured
  // http://127.0.0.1:<port>/...&__lt=<token> is invalidated by a hard tunnel
  // rebuild (server switch / re-pair / verify-when-down), and
  // background_downloader's retries reuse it. Bring the tunnel back up, re-origin
  // the URL onto the live port + token, and re-enqueue under a fresh task.
  // Returns true when it re-enqueued (the caller treats the failure as
  // non-terminal). Bounded by [_kMaxReResolves]; only fires when the URL actually
  // changed, so a genuinely dead source or an unchanged tunnel still fails.
  Future<bool> _reEnqueueOnLiveTunnel(DownloadTracker dt, Task failed) async {
    final name = dt.serverName;
    final dataPath = dt.dataPath;
    if (name == null || dataPath == null) return false;
    if (dt.reResolves >= _kMaxReResolves) return false;

    final Server server;
    try {
      server = ServerManager().lookupServer(name);
    } catch (_) {
      return false; // server removed while the download lingered
    }
    // Only loopback URLs rotate this way — an iroh server's, or a federated
    // peer's, whose download URL sits on its parent's loopback.
    if (!server.isIrohTransport) return false;

    // Bring the tunnel up (rebuilds it if hard-down) and wait for a live port;
    // if it can't connect, this is a real failure.
    if (!await ServerManager()
        .awaitTunnelReady(server: server, caller: 'download')) {
      return false;
    }
    final freshUrl = irohLoopbackUri(server, dt.serverUrl).toString();
    if (freshUrl == dt.serverUrl) return false; // port + token didn't rotate

    // Hand off to a fresh task: drop this one's bookkeeping so the re-enqueue's
    // existence / in-flight guards pass, then go through the normal enqueue path
    // (re-resolves the destination dir, applies retries) carrying the bumped count.
    downloadMap.remove(failed.taskId);
    _inFlight.remove(dt.filePath);
    await downloadOneFile(freshUrl, name, dataPath,
        referenceItem: dt.referenceDisplayItem,
        reResolves: dt.reResolves + 1,
        requiresWiFi: dt.requiresWiFi,
        auto: dt.auto, // keep it evictable across a tunnel re-resolve

        // This path already avoids toasts (see caller); a re-enqueue that
        // ultimately fails lands in the throttled terminal-failure warn.
        quiet: true);
    return true;
  }

  void disposeDownloader() {}

  void dispose() {
    _updatesSub?.cancel();
    _downloadStream.close();
  }

  // Cancel every in-flight download. Used before a storage-location change so
  // nothing lands at the old location after the switch (it would be stranded).
  // The canceled-task updates flow through _onUpdate, which resets each row and
  // removes its tracker.
  Future<void> cancelAll() async {
    try {
      final tasks = await FileDownloader().allTasks();
      if (tasks.isNotEmpty) {
        await FileDownloader()
            .cancelTasksWithIds(tasks.map((t) => t.taskId).toList());
      }
    } catch (_) {}
    _inFlight.clear(); // allow immediate re-download of the same files
  }

  // Show the "name not supported" warning, at most once every few seconds so
  // a batch download doesn't queue a snackbar per skipped file.
  void _warnFatSkip() {
    final now = DateTime.now();
    if (_lastFatWarn == null ||
        now.difference(_lastFatWarn!) > const Duration(seconds: 3)) {
      _lastFatWarn = now;
      final ctx = rootMessengerKey.currentContext;
      showGlobalSnack(ctx != null
          ? AppLocalizations.of(ctx).dlFatSkip
          : "Some tracks can't be saved on this card — their names aren't "
              'supported. They stream instead.');
    }
  }

  /// Re-attach in-flight downloads to a freshly-built list of browser rows.
  ///
  /// When a directory is re-fetched (e.g. navigating out and back in), its
  /// DisplayItems are NEW instances starting at 0 progress, while the active
  /// download still points at the discarded original row — so its inline bar
  /// vanishes. For each row matching an in-flight tracker (by serverName +
  /// filepath), seed the row's progress and re-point the tracker at it so
  /// subsequent ticks drive the row the user is actually looking at. Cheap
  /// no-op when nothing is downloading. (Same 5% quantization as _onUpdate.)
  void rebindActiveDownloads(Iterable<DisplayItem> rows) {
    if (downloadMap.isEmpty) return;
    final byPath = <String, DownloadTracker>{
      for (final t in downloadMap.values) t.filePath: t,
    };
    for (final r in rows) {
      if (r.type != 'file' || r.server == null || r.data == null) continue;
      final t = byPath[r.server!.localname + r.data!];
      if (t == null) continue;
      r.downloadProgress = ((t.progress.clamp(0.0, 1.0) * 100).round() ~/ 5) * 5;
      t.referenceDisplayItem = r;
    }
  }

  /// The queued items the offline sweep should enqueue: server tracks whose
  /// file isn't on disk and that weren't attempted before (marks them in
  /// [attempted], so repeat sweeps and same-track duplicates are skipped).
  /// [fileExists] probes a localPath — a queued copy whose downloaded file
  /// was deleted (folder cleaned, SD ejected) carries a DEAD localPath and
  /// must be a candidate again, mirroring how every playback consumer of
  /// localPath probes before using it. Pure over the inputs; unit-tested.
  /// The slice of the queue the cap says to keep on disk: at most [cap] items
  /// starting at [startIndex] (the playing track), i.e. "this many songs
  /// cached ahead of you". [cap] <= 0 means the whole queue.
  ///
  /// This is the ONE definition of the cache set — both the download sweep and
  /// the eviction pass read it, so the app can never fetch something it is
  /// about to delete, or protect something it never fetched. Before this, the
  /// cap only evicted tracks that had LEFT the queue, so a 100-track queue
  /// pulled all 100 files no matter what the cap said.
  ///
  /// Deliberately does NOT wrap past the end: without repeat enabled, tracks
  /// before the playing one are behind you and aren't coming back, so near the
  /// end of a queue the window is simply shorter — whatever the queue's
  /// length (a short queue used to come back whole, and the sweep then
  /// fetched the tracks behind the playhead first). Pure; unit-tested.
  static List<MediaItem> cacheWindow(
      List<MediaItem> items, int cap, int startIndex) {
    if (cap <= 0 || items.isEmpty) return items;
    final start = startIndex < 0
        ? 0
        : (startIndex >= items.length ? items.length - 1 : startIndex);
    final end = start + cap;
    return items.sublist(start, end > items.length ? items.length : end);
  }

  /// Queued tracks past the far edge of [cacheWindow]: ahead of the playhead
  /// and beyond the cap. What lies behind the playhead was played, not
  /// clipped — the window starts at the playhead, so the plain difference
  /// between the queue and the window counted played tracks too (Galaxy
  /// smoke 2026-10-30: "1 queued track(s) beyond the cache window" on an
  /// 8-track queue under a cap of 50). Pure; unit-tested.
  static int clippedAhead(int length, int cap, int startIndex) {
    if (cap <= 0 || length == 0) return 0;
    final ahead = length - startIndex.clamp(0, length - 1);
    return ahead > cap ? ahead - cap : 0;
  }

  /// With [slotsFor], at most that many candidates per server are picked (and
  /// marked) in one sweep; the rest stay unmarked, so the next sweep — every
  /// queue change, every landing — picks them up as transfers finish.
  /// [streaming] (server + path) is the track the player is pulling from the
  /// network itself: never fetched beside it, and left unmarked so it is a
  /// candidate again once playback has moved on.
  static List<MediaItem> autoDownloadCandidates(
      List<MediaItem> items, Set<String> attempted,
      {required bool Function(String path) fileExists,
      int Function(String server)? slotsFor,
      String? streaming}) {
    final out = <MediaItem>[];
    final used = <String, int>{};
    for (final m in items) {
      final server = m.extras?['server'] as String?;
      final path = m.extras?['path'] as String?;
      if (server == null || path == null) continue;
      final localPath = m.extras?['localPath'] as String?;
      if (localPath != null && fileExists(localPath)) continue;
      if (attempted.contains(server + path)) continue;
      if (server + path == streaming) continue;
      if (slotsFor != null) {
        final taken = used[server] ?? 0;
        if (taken >= slotsFor(server)) continue; // unmarked: a later sweep
        used[server] = taken + 1;
      }
      attempted.add(server + path);
      out.add(m);
    }
    return out;
  }

  /// How many keep-queue-offline transfers may run against one server at
  /// once. A queued album used to fire every track together: a federated
  /// peer caps a key at 3 concurrent streams (guests share it with the
  /// parent and with the player's own stream), so most came back 429 to
  /// retry in another burst, and the burst competed with the player; a
  /// small self-hosted server is not happier about 26 range requests
  /// either. Two transfers beside the player's stream filled a peer's cap
  /// exactly, and every skip then tripped it (2026-10-20) — a peer gets one.
  /// Manual downloads are not held back. Pure; unit-tested.
  static int autoDownloadSlots({required bool federated}) =>
      federated ? 1 : 2;

  /// Auto-downloads of [server] still in flight, counted off the trackers:
  /// an in-flight key is `<serverName><filepath>`, and a queue path rarely
  /// starts with '/', so `peer-x` + `techno/a.flac` is `peer-xtechno/a.flac`
  /// — there is no prefix to match on. Pure; unit-tested.
  static int inFlightFor(Iterable<DownloadTracker> trackers,
          Set<String> inFlight, String server) =>
      trackers
          .where((t) => t.serverName == server && inFlight.contains(t.filePath))
          .length;

  int _inFlightFor(String server) =>
      inFlightFor(downloadMap.values, _inFlight, server);

  /// Whether a download of [path] on [server] (a queue row's `server` and
  /// `path` extras) is on its way: running, waiting to retry, or held for
  /// Wi-Fi. By the in-flight key, which a held transfer keeps even while a
  /// manual download takes its place, and by the trackers as well. The Auto
  /// DJ reads it before a re-roll replaces the picks ahead: a row whose file
  /// is coming stays, since there is no cancel for one transfer, and it
  /// would finish for a song no longer queued, holding one of its server's
  /// few transfer slots meanwhile. Read-only.
  bool isInFlight(String server, String path) =>
      _inFlight.contains(server + path) ||
      downloadMap.values
          .any((t) => t.serverName == server && t.dataPath == path);

  int _slotsFor(String server) =>
      autoDownloadSlots(
          federated:
              ServerManager().byLocalname(server)?.isFederated ?? false) -
      _inFlightFor(server);

  /// Keep-queue-offline sweep: enqueue a download for every queued server
  /// track not yet on disk. Fired on every queue change (audio_stuff._init)
  /// and on connectivity/tunnel recovery, and cheap when there's nothing to
  /// do — completed tracks carry localPath (patched on completion), in-flight
  /// ones are deduped by [_inFlight], and each file is attempted once per
  /// session (terminal failures un-mark themselves so a recovery re-sweep
  /// retries them). Quiet: no per-file snackbars — the user didn't tap
  /// anything, and a whole-queue sweep can fail dozens of times at once.
  // Last clipped-count logged by autoDownloadQueue, so the sweep says it
  // once per change instead of on every queue emission / advance.
  int _lastClippedLogged = 0;

  // Sweeps run one at a time. They fire on every queue emission — a new
  // queue emits several times in a row — and two running at once each read
  // the in-flight set before the other's enqueues have landed, so a queue's
  // birth started three transfers instead of two (measured on the rig: three
  // tasks plus the player's stream on a peer's 3-stream cap → eight 429s in
  // the first seven seconds, none afterwards).
  Future<void> _sweepChain = Future.value();

  Future<void> autoDownloadQueue(List<MediaItem> items) {
    final run = _sweepChain.then((_) => _autoDownloadQueue(items));
    _sweepChain = run.catchError((_) {});
    return run;
  }

  Future<void> _autoDownloadQueue(List<MediaItem> items) async {
    if (!SettingsManager().offlineQueue) return;
    final wifiOnly = SettingsManager().offlineQueueWifiOnly;
    // Only fetch what the cap actually allows on disk. Tracks outside the
    // window are never marked in _autoAttempted, so they become candidates the
    // moment playback advances far enough to pull them into it.
    final cap = SettingsManager().autoDownloadCap;
    final playing = _playingIndex();
    final window = cacheWindow(items, cap, playing);
    // Say when the cap clips a sweep — once per distinct count, not per
    // sweep (this runs on every queue change and advance). "Added N,
    // setting's on, two never downloaded" is indistinguishable from a
    // download bug without this line; the two were simply beyond the window.
    final clipped = clippedAhead(items.length, cap, playing);
    if (clipped != _lastClippedLogged) {
      _lastClippedLogged = clipped;
      if (clipped > 0) {
        appLog('[auto-dl] $clipped queued track(s) beyond the cache window '
            '(cap $cap) — they download as playback approaches them');
      }
    }
    for (final m in autoDownloadCandidates(window, _autoAttempted,
        fileExists: (p) => File(p).existsSync(),
        slotsFor: _slotsFor,
        streaming: MediaManager().audioHandler.streamingTrackKey)) {
      await downloadOneFile(m.id, m.extras!['server'], m.extras!['path'],
          requiresWiFi: wifiOnly, auto: true, quiet: true);
    }
  }

  /// Delete auto-downloads outside the cache window, oldest first. Runs after
  /// a fresh auto-download lands and when the user lowers the cap — both
  /// deliberate, online-ish moments; never from startup or a connectivity
  /// change. Protection is [cacheWindow], so tracks that fall BEHIND the
  /// playing one are reclaimed as you go. cap 0 = keep everything.
  ///
  /// Edge: a slide that pulls in nothing new (everything ahead already on
  /// disk) lands no download and so runs no eviction — disk can sit a little
  /// over the cap until the next fetch. Harmless, and it avoids deleting files
  /// on every track change.
  Future<void> enforceAutoDownloadCap() => _enforceAutoDownloadCap();

  /// What the cap must not evict: the cache window's tracks (keyed
  /// server + path) and anything a library-copy rule pins — the mirror would
  /// only fetch that again. Pure; unit-tested.
  static bool Function(String server, String path) cacheProtection(
          Set<String> queued, LibraryIndex? index) =>
      (s, p) =>
          queued.contains(s + p) || (index != null && index.requiredBy(s, p) > 0);

  Future<void> _enforceAutoDownloadCap() async {
    final cap = SettingsManager().autoDownloadCap;
    if (cap <= 0) return;
    // Protected = the cache window, keyed serverName+path (the same key the
    // ledger and the queue's extras share) — NOT the whole queue. Protecting
    // every queued track is what let disk usage grow to the queue's full size
    // regardless of the cap: as playback advanced, each track in turn became
    // protected and nothing was ever reclaimed.
    final queued = <String>{};
    for (final m in cacheWindow(MediaManager().audioHandler.queue.value, cap,
        _playingIndex())) {
      final s = m.extras?['server'], p = m.extras?['path'];
      if (s is String && p is String) queued.add(s + p);
    }
    final victims = AutoDownloadLedger().evictionsFor(
        cap, cacheProtection(queued, LibraryIndexManager().index));
    if (victims.isEmpty) return;
    for (final v in victims) {
      try {
        final f = File(v.localPath);
        if (f.existsSync()) f.deleteSync();
        LibraryIndexManager().forgetLocalPath(v.server, v.localPath);
      } catch (e) {
        appLog('[auto-dl] evict delete failed: $e');
      }
      // Drop the once-per-session sweep guard so the track can auto-download
      // again if it later re-enters the queue (its row went with the file).
      _autoAttempted.remove(v.key);
    }
    appLog('[auto-dl] evicted ${victims.length} over cap $cap');
    // The "downloaded" badge is file-existence derived; refresh any visible
    // rows so a deleted orphan stops claiming a local copy. Evicted tracks are
    // never in the queue, so no queue source needs reversing.
    unawaited(BrowserManager().refreshAllDownloadStatus());
  }

  /// Re-sweep the current queue immediately — used when the user flips the
  /// keep-queue-offline setting ON, so it acts now instead of on the next
  /// queue edit. Clears the once-per-session guard so earlier failures get a
  /// fresh chance.
  /// Index of the track playing right now, or 0 when nothing is (a queue
  /// restored but not started caches from the top, which is where it will
  /// begin). Drives [cacheWindow].
  // The handler's LOGICAL position, not the published queueIndex: a player
  // that failed a load reports 0, and a window recentred on that bogus 0
  // evicts the downloads sitting ahead of where the user really is — eating
  // the offline copies they need at exactly the moment the network broke.
  int _playingIndex() => MediaManager().audioHandler.logicalQueueIndex;

  Future<void> sweepQueueNow() async {
    _autoAttempted.clear();
    await autoDownloadQueue(MediaManager().audioHandler.queue.value);
  }

  /// Cancel keep-queue-offline transfers still waiting on Wi-Fi. Called when
  /// the setting turns OFF: those tasks would otherwise sit held in
  /// WorkManager indefinitely (surviving restarts) and fire long after the
  /// user said stop. Already-running transfers finish — they still patch the
  /// queue on completion, which is what the user asked for when they were
  /// enqueued.
  Future<void> cancelWifiHeld() async {
    final ids = [
      for (final e in downloadMap.entries)
        if (e.value.requiresWiFi) e.key,
    ];
    if (ids.isEmpty) return;
    try {
      await FileDownloader().cancelTasksWithIds(ids);
    } catch (e) {
      appLog('[dl] cancel of Wi-Fi-held tasks failed: $e');
    }
  }

  /// Cancel the queue's Wi-Fi-held, not-yet-started transfer of [key] so a
  /// manual download can replace it. Its tracker goes first, so the cancel
  /// update that follows finds nothing to tear down (and can't clear the
  /// replacement's in-flight guard). The guard itself stays: a second manual
  /// call for the same file arriving during the cancel finds no held tracker
  /// and returns, instead of enqueuing a duplicate. False when there is no
  /// such transfer — one that is running is left to finish.
  Future<bool> _releaseWifiHold(String key) async {
    final held = [
      for (final e in downloadMap.entries)
        if (e.value.filePath == key &&
            e.value.requiresWiFi &&
            e.value.progress <= 0)
          e.key,
    ];
    if (held.isEmpty) return false;
    for (final id in held) {
      downloadMap.remove(id);
    }
    try {
      await FileDownloader().cancelTasksWithIds(held);
    } catch (e) {
      appLog('[dl] cancel of a Wi-Fi-held task failed: $e');
    }
    return true;
  }

  Future<void> downloadOneFile(String downloadUrl, String serverName,
      String filepath,
      {DisplayItem? referenceItem,
      int reResolves = 0,
      bool requiresWiFi = false,
      // The keep-queue-offline sweep passes true: the download is tracked in
      // the ledger and eligible for cap eviction. A user-initiated download
      // (false) instead FORGETS the track from the ledger — an explicit
      // download promotes it to manual permanently, so the cap never deletes it.
      bool auto = false,
      // Suppress the per-call snackbars — the keep-queue-offline sweep passes
      // true (nothing user-initiated, and a whole-queue sweep can hit the
      // same error dozens of times); manual downloads keep their feedback.
      bool quiet = false}) async {
    // Normalize the URL before it reaches native code: callers build it by
    // string concatenation, so paths with spaces (routine in artist/album
    // names) arrive unencoded. Android's HTTP stack tolerates that, but iOS's
    // URL(string:) rejects the whole task ("Invalid url", silent no-op —
    // found on-device). Dart's Uri normalization percent-encodes exactly
    // what's needed and is idempotent on already-encoded URLs — the same
    // treatment stream URLs get via Uri.parse when the player loads them.
    try {
      downloadUrl = Uri.parse(downloadUrl).toString();
    } on FormatException catch (e) {
      appLog('[dl] unparseable download URL ($e)');
    }
    String downloadDirectory = serverName + filepath;

    // Manual wins: an explicit download of a track re-labels its index row
    // `manual` so it can never be evicted (a no-op when it isn't auto). Done
    // up front so it applies whether or not the file already exists below.
    // Also demote any in-flight auto-download of the same track, so when it
    // completes it records as manual instead of racing the re-label.
    if (!auto) {
      AutoDownloadLedger().forget(serverName, filepath);
      for (final t in downloadMap.values) {
        if (t.serverName == serverName && t.dataPath == filepath) {
          t.auto = false;
        }
      }
    }

    // The originating server may have been removed while this track lingered
    // in the queue — lookupServer is a bare firstWhere that would throw.
    final Server server;
    try {
      server = ServerManager().lookupServer(serverName);
    } catch (_) {
      if (quiet) return;
      final ctx = rootMessengerKey.currentContext;
      showGlobalSnack(ctx != null
          ? AppLocalizations.of(ctx).dlServerGone
          : 'That server is no longer configured.');
      return;
    }

    final dir = await FileExplorer()
        .getDownloadDir(server.storageMode, server.storageBasePath);
    if (dir == null) {
      // Storage location unavailable (e.g. SD card removed / chosen folder
      // deleted). Tell the user instead of silently doing nothing.
      if (quiet) return;
      final ctx = rootMessengerKey.currentContext;
      showGlobalSnack(ctx != null && ctx.mounted
          ? AppLocalizations.of(ctx).dlStorageUnavailable
          : 'Storage location unavailable — reconnect the SD card or change '
              "this server's storage location in Edit Server.");
      return;
    }

    // Any destination that can sit on a FAT/exFAT volume — the SD card
    // (sdCardApp) or a user-chosen Permanent/SD folder — may be unable to store
    // certain names. The name check is cheap; only when it trips do we probe the
    // actual destination filesystem (cached — the same source of truth migration
    // uses, rather than trusting the mode label) and skip the file (it would fail
    // to write anyway), warning once. Internal storage (ext4/f2fs) never trips
    // isFatLikeDir, so this is a no-op there.
    if (hasFatIllegalChars(downloadDirectory) && await isFatLikeDir(dir.path)) {
      _warnFatSkip();
      return;
    }

    String downloadTo = '${dir.path}/media/$downloadDirectory';

    // Already on disk — in the download tree or the server's mirror root —
    // so nothing to transfer; still patch any queued copies (self-healing:
    // covers a track downloaded before it was queued, and a patch lost to a
    // rare publish race — every later download attempt re-lands it).
    // Originals only: a transcoded stand-in is no reason to skip the fetch.
    final existing = firstExistingSync(
        localCopyCandidates(server, dir, filepath, transcoded: false));
    if (existing != null) {
      _patchQueue(serverName, filepath, existing);
      return;
    }
    if (_inFlight.contains(downloadDirectory)) {
      // A download for this exact file is already running — unless it is a
      // queue download still held for Wi-Fi and this one is the user's own:
      // theirs takes over, with no Wi-Fi hold and no auto flag (which the
      // restore step would otherwise read back from the hold).
      if (auto || !await _releaseWifiHold(downloadDirectory)) return;
    }

    String targetDir = path.dirname(downloadTo);
    String filename = path.basename(downloadTo);

    try {
      Directory(targetDir).createSync(recursive: true);

      // The destination is an absolute path (app docs, a permanent shared
      // folder, or the SD card), expressed to background_downloader via
      // BaseDirectory.root + the absolute directory.
      final DownloadTask task = DownloadTask(
        url: downloadUrl,
        filename: filename,
        baseDirectory: BaseDirectory.root,
        directory: targetDir,
        updates: Updates.statusAndProgress,
        // Survive a transient network interruption (Wi-Fi blip, Wi-Fi<->cellular
        // handover). Without this, background_downloader defaults to retries: 0,
        // so the moment the network drops WorkManager cancels the in-flight
        // worker and the download fails permanently instead of resuming when the
        // network returns. Retries back off exponentially and only surface a
        // terminal `failed` once exhausted; the intermediate `waitingToRetry`
        // status is already treated as non-terminal in _onUpdate.
        retries: 5,
        // Keep-queue-offline honors its Wi-Fi-only setting: the OS holds the
        // transfer until Wi-Fi is available instead of failing it.
        requiresWiFi: requiresWiFi,
      );

      _inFlight.add(downloadDirectory);
      downloadMap[task.taskId] =
          DownloadTracker(downloadUrl, downloadDirectory)
            ..referenceDisplayItem = referenceItem
            ..serverName = serverName
            ..dataPath = filepath
            ..localPath = downloadTo
            ..requiresWiFi = requiresWiFi
            ..reResolves = reResolves
            ..auto = auto;
      _downloadStream.add(downloadMap);

      if (!await FileDownloader().enqueue(task)) {
        // The native side refused the task (e.g. a URL its stricter parser
        // rejects). Without this check the failure is a SILENT no-op: the
        // tracker sits in the map forever and nothing transfers.
        appLog('[dl] enqueue rejected for $filename');
        downloadMap.remove(task.taskId);
        _downloadStream.add(downloadMap);
        throw StateError('download task rejected');
      }
    } catch (e) {
      // The volume could vanish between the null-check and the write.
      _inFlight.remove(downloadDirectory);
      if (quiet) return;
      final ctx = rootMessengerKey.currentContext;
      showGlobalSnack(ctx != null && ctx.mounted
          ? AppLocalizations.of(ctx).dlCouldNotStart
          : 'Could not start download — storage unavailable.');
    }
  }

  Stream<Map<String, DownloadTracker>> get downloadSream =>
      _downloadStream.stream;
}
