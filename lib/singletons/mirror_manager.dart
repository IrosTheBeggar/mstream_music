import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;
import 'package:rxdart/rxdart.dart';

import '../native/iroh_tunnel.dart' show IrohTunnelStatus;
import '../objects/server.dart';
import '../util/connectivity_probe.dart';
import '../util/decode_json.dart';
import '../util/local_copy.dart';
import '../util/stream_url.dart';
import 'art_cache.dart';
import 'browser_list.dart';
import 'file_explorer.dart';
import 'library_index.dart';
import 'migration_manager.dart';
import 'log_manager.dart';
import 'outbox.dart';
import 'server_list.dart';

/// A folder rule's key: the folder's data path with the leading slash and
/// no trailing one — the form the engine's prefix match expects. The
/// explorer's rows carry either form depending on the source.
String folderRuleKey(String dataPath) {
  var p = dataPath.trim();
  if (!p.startsWith('/')) p = '/$p';
  while (p.length > 1 && p.endsWith('/')) {
    p = p.substring(0, p.length - 1);
  }
  return p;
}

/// background_downloader group of the mirror's transfers. DownloadManager
/// hands their updates to [MirrorManager.onTaskUpdate] instead of the
/// manual-download path: they complete into a temp tree the runner owns.
const String kMirrorGroup = 'mirror';

/// What the Library copy screen shows for one server.
class MirrorStatus {
  final bool running;
  final MirrorProgress? progress;
  final SyncRun? lastRun;

  /// Mirror-owned files on disk, their total size, and rows whose last
  /// transfer failed.
  final int files;
  final int bytes;
  final int failed;

  /// Transfers held back until the phone is on Wi-Fi (Wi-Fi only is on and
  /// it is not); 0 when nothing is waiting.
  final int waiting;

  const MirrorStatus({
    required this.running,
    required this.progress,
    required this.lastRun,
    required this.files,
    required this.bytes,
    required this.failed,
    this.waiting = 0,
  });
}

/// Runs the mirror engine for every server with a "keep a full copy" rule:
/// once shortly after boot, every six hours while the app is open, and on
/// demand. One run per server at a time. Also owns the plumbing between the
/// engine's [Downloader] and background_downloader.
///
/// A3 of BACKUP_SYNC_IMPLEMENTATION.md. Nothing here runs without the index
/// (see LibraryIndexManager) or on a server without the `sync` flag.
class MirrorManager {
  MirrorManager._();
  static final MirrorManager _instance = MirrorManager._();
  factory MirrorManager() => _instance;

  static const Duration bootDelay = Duration(minutes: 2);
  static const Duration period = Duration(hours: 6);

  final BehaviorSubject<Map<String, MirrorStatus>> _status =
      BehaviorSubject.seeded(const {});
  Stream<Map<String, MirrorStatus>> get statusStream => _status.stream;
  Map<String, MirrorStatus> get current => _status.value;
  MirrorStatus? statusFor(Server s) => _status.value[s.localname];

  final Set<String> _running = {};
  final Set<String> _cancelRequested = {};

  /// Servers whose rules or settings changed while their run was under way:
  /// it wraps up and another starts right after it.
  final Set<String> _again = {};

  /// Transfers the last run of a server held back for Wi-Fi — what
  /// [onConnectivityChanged] starts a run for when Wi-Fi arrives.
  final Map<String, int> _waiting = {};

  /// Servers whose run under way hands transfers to the system under
  /// Wi-Fi only — the runs a loss of Wi-Fi has to stop.
  final Set<String> _gated = {};

  /// Servers removed from the app while their run was still winding down:
  /// what it wrote to the index meanwhile goes when it has ended.
  final Set<String> _gone = {};

  /// Quick Connect servers whose tunnel answered a scheduled run's dial
  /// with a refusal (the pairing has to be repaired): not dialled again by
  /// the timer, only when the user asks for a run.
  final Set<String> _tunnelRefused = {};

  /// The run under way per server, for [stop] to wait on.
  final Map<String, Future<void>> _runs = {};

  /// The transfers in flight, by task id, with the server they are for.
  final Map<String, ({String server, Completer<void> done})> _tasks = {};
  Timer? _bootTimer;
  Timer? _periodicTimer;
  StreamSubscription<MigrationProgress?>? _migrationSub;

  LibraryIndex? get _index => LibraryIndexManager().index;

  // Seams for the unit tests; the defaults are the real things.
  @visibleForTesting
  Future<Directory?> Function(Server s) downloadDirOf = (s) =>
      FileExplorer().getDownloadDir(s.storageMode, s.storageBasePath);
  /// Whether Wi-Fi-only transfers may run now: on Wi-Fi, or on a wired link.
  @visibleForTesting
  Future<bool> Function() onWifi = () => hasConnectivity(lanOnly: true);

  /// Whether the link is Wi-Fi itself. The system's own Wi-Fi-only hold
  /// (a task's `requiresWiFi`) wants exactly that transport: on a wired
  /// link it would sit on every transfer forever, so the flag is only
  /// passed down when it is true.
  @visibleForTesting
  Future<bool> Function() wifiTransport = onWifiTransport;
  @visibleForTesting
  bool mobile = Platform.isAndroid || Platform.isIOS;
  @visibleForTesting
  MirrorRunner Function(Server s, LibraryIndex index, Directory dir)? runnerFor;
  @visibleForTesting
  Future<void> Function(List<String> taskIds) cancelTasks = (ids) async {
    await FileDownloader().cancelTasksWithIds(ids);
  };
  @visibleForTesting
  Future<bool> Function(DownloadTask task) enqueueTask =
      (task) => FileDownloader().enqueue(task);

  /// The engine's downloader for [s], over background_downloader.
  @visibleForTesting
  Downloader downloaderFor(Server s) => _MirrorDownloader(s, this);

  Future<void> init() async {
    if (_index == null) return;
    // Transfers left over from a previous process would complete into a temp
    // tree nobody is waiting on; the next run re-plans them anyway.
    try {
      final stale = await FileDownloader().allTasks(group: kMirrorGroup);
      if (stale.isNotEmpty) {
        await FileDownloader()
            .cancelTasksWithIds([for (final t in stale) t.taskId]);
        appLog('[mirror] cancelled ${stale.length} stale transfers');
      }
    } catch (e) {
      appLog('[mirror] stale-transfer sweep failed: $e');
    }
    _bootTimer = Timer(bootDelay, () => syncAll(trigger: 'boot'));
    _periodicTimer = Timer.periodic(period, (_) => syncAll(trigger: 'periodic'));
    // A storage move that just finished put the files where the rows have
    // to follow them — and no run was allowed while it lasted (see sync).
    _migrationSub = MigrationManager().progressStream.listen((p) {
      // On a timer: the mover reports "done" a beat before it stops
      // counting as running.
      if (p != null && p.done) {
        Timer(const Duration(seconds: 1),
            () => unawaited(syncAll(trigger: 'storage')));
      }
    });
    await ServerManager().ensureLoaded();
    for (final s in ServerManager().serverList) {
      _publish(s.localname);
    }
  }

  void dispose() {
    _bootTimer?.cancel();
    _periodicTimer?.cancel();
    _migrationSub?.cancel();
  }

  // ── rules ─────────────────────────────────────────────────────────────

  bool keepsFullCopy(Server s, String vpath) =>
      keepsRule(s, RuleKind.library, vpath);

  /// Whether an enabled rule of [kind] pins [key] (a vpath, an album or an
  /// artist name).
  bool keepsRule(Server s, String kind, String key) =>
      (_index?.subscriptionsFor(s.localname) ?? const []).any(
          (r) => r.kind == kind && r.key == key && r.enabled);

  /// Whether "Keep offline" can be offered for [s]: it speaks the manifest
  /// and the index is open. Never for a connected (federated) server: a
  /// peer says what IT can do, and the manifest route is not on the
  /// federation allowlist, so a rule there could only ever fail.
  bool canKeep(Server s) =>
      s.syncAvailable == true && !s.isFederated && _index != null;

  /// The album, artist, playlist and folder rules of [s] — what "Keep
  /// offline" is switched on for, oldest first.
  List<Subscription> entityRules(Server s) => [
        for (final r
            in _index?.subscriptionsFor(s.localname) ?? const <Subscription>[])
          if (r.enabled &&
              (r.kind == RuleKind.album ||
                  r.kind == RuleKind.artist ||
                  r.kind == RuleKind.playlist ||
                  r.kind == RuleKind.folder))
            r
      ];

  /// The rated rule's threshold on the server's 0–10 scale, null without one.
  int? ratedThreshold(Server s) {
    for (final r
        in _index?.subscriptionsFor(s.localname) ?? const <Subscription>[]) {
      if (r.enabled && r.kind == RuleKind.rated) return int.tryParse(r.key);
    }
    return null;
  }

  /// Keeps every track the caller rated at least [min] (0–10), or none when
  /// [min] is null: at most one rated rule per server, replaced in place.
  void setRatedThreshold(Server s, int? min) {
    final ix = _index;
    if (ix == null) return;
    for (final r in ix.subscriptionsFor(s.localname)) {
      if (r.kind == RuleKind.rated && r.id != null) {
        ix.removeSubscription(r.id!);
      }
    }
    if (min != null) {
      ix.addSubscription(Subscription(
          server: s.localname,
          kind: RuleKind.rated,
          key: '$min',
          quality: s.mirrorQuality));
    }
    _publish(s.localname);
    unawaited(sync(s, trigger: 'rule'));
  }

  bool hasRules(Server s) =>
      (_index?.subscriptionsFor(s.localname) ?? const []).any((r) => r.enabled);

  /// Every quality the engine can keep: the original files, then the
  /// transcode tiers (`<codec>-<kbps>`) worth a phone's storage.
  static const List<String> allQualities = [
    Quality.original,
    'mp3-192',
    'mp3-128',
    'opus-128',
    'opus-96',
    'opus-64',
    'aac-128',
  ];

  /// The qualities [setKeepQuality] offers on this device — see
  /// [qualitiesFor].
  static List<String> get qualities => qualitiesFor(isIOS: Platform.isIOS);

  /// [allQualities] without the tiers the platform's player cannot decode:
  /// an Opus tier is an Ogg file, which AVPlayer — iOS's only audio engine
  /// — does not play, so a copy kept in one would be chosen over the stream
  /// and then fail. Pure; unit-tested.
  static List<String> qualitiesFor({required bool isIOS}) => [
        for (final q in allQualities)
          if (tierPlayable(q, isIOS: isIOS)) q
      ];

  /// Keeps the entity rules — albums, artists, playlists and the rated rule
  /// — at [quality], the original files or a transcode tier, re-keying the
  /// existing ones so the next run swaps their copies: the old quality's
  /// files go to the trash, the new one's are fetched. Whole-library rules
  /// stay original. The choice lives on the server object; the caller
  /// persists it.
  void setKeepQuality(Server s, String quality) {
    final ix = _index;
    if (ix == null ||
        (quality != Quality.original && Tier.parse(quality) == null) ||
        !tierPlayable(quality, isIOS: Platform.isIOS)) {
      return;
    }
    s.mirrorQuality = quality;
    _rekeyRules(ix, s, quality);
    _publish(s.localname);
    unawaited(sync(s, trigger: 'rule'));
  }

  /// Moves every entity rule of [s] to [quality]; whole-library rules stay
  /// the originals.
  void _rekeyRules(LibraryIndex ix, Server s, String quality) {
    for (final r in ix.subscriptionsFor(s.localname)) {
      if (r.kind == RuleKind.library || r.quality == quality || r.id == null) {
        continue;
      }
      ix.removeSubscription(r.id!);
      ix.addSubscription(Subscription(
          server: s.localname,
          kind: r.kind,
          key: r.key,
          quality: quality,
          wifiOnly: r.wifiOnly));
    }
  }

  /// Adds or removes the whole-library rule for [vpath] and syncs right away:
  /// on, so the copy starts filling; off, so the files no rule wants any more
  /// move to the trash (recoverable for the retention period).
  void setKeepFullCopy(Server s, String vpath, bool on) =>
      setRule(s, RuleKind.library, vpath, on);

  /// Adds or removes the rule of [kind] for [key] — an album or artist's
  /// "Keep offline" (A6a) works exactly like the whole-library switch. An
  /// entity rule takes the server's kept quality ([setKeepQuality]); a
  /// library rule is always the originals.
  void setRule(Server s, String kind, String key, bool on) {
    final ix = _index;
    if (ix == null) return;
    if (on) {
      ix.addSubscription(Subscription(
          server: s.localname,
          kind: kind,
          key: key,
          quality:
              kind == RuleKind.library ? Quality.original : s.mirrorQuality));
    } else {
      for (final r in ix.subscriptionsFor(s.localname)) {
        if (r.kind == kind && r.key == key && r.id != null) {
          ix.removeSubscription(r.id!);
        }
      }
    }
    _publish(s.localname);
    unawaited(sync(s, trigger: 'rule'));
  }

  // ── runs ──────────────────────────────────────────────────────────────

  /// Every server that speaks the manifest, rules or not: without a rule a
  /// run is just the index refresh (manifest + lists, a 304 most of the time)
  /// that offline browsing lives on; transfers need a rule.
  Future<void> syncAll({required String trigger}) async {
    if (!await hasConnectivity()) return;
    await ServerManager().ensureLoaded();
    for (final s in List<Server>.of(ServerManager().serverList)) {
      if (s.syncAvailable != true || s.isFederated || s.browseOffline) continue;
      await sync(s, trigger: trigger);
    }
  }

  bool isRunning(Server s) => _running.contains(s.localname);

  /// Stops [s]'s run for good: no file after the ones in flight is started,
  /// and the ones in flight — or sitting with the system until Wi-Fi is
  /// back, where no flag would ever reach them — are cancelled, so the run
  /// ends now. What had not landed is picked up by the next run the user
  /// or the timer starts; nothing is left "waiting" behind a stop the user
  /// asked for.
  void cancel(Server s) {
    final name = s.localname;
    if (!_running.contains(name)) return;
    _again.remove(name);
    _waiting.remove(name);
    _cancelRequested.add(name);
    _cancelTransfers(name);
  }

  /// [cancel], then the moment the run has ended — for a caller about to
  /// move the files it writes (a storage-location change). Bounded: a run
  /// in the middle of a request to the server ends when that request does,
  /// which can take a minute; from the cancel on it starts no transfer and
  /// moves no file, so past [wait] the caller may go ahead.
  Future<void> stop(Server s, {Duration? wait}) async {
    cancel(s);
    await _runs[s.localname]?.timeout(wait ?? stopWait, onTimeout: () {});
  }

  /// How long [stop] waits for a run to end before its caller goes ahead.
  @visibleForTesting
  Duration stopWait = const Duration(seconds: 5);

  /// [s] is gone from the app: its run ends, and nothing is kept about it.
  Future<void> forget(Server s) async {
    final name = s.localname;
    // A run still winding down writes index rows until it has ended: they
    // go then (see the end of [sync]).
    if (_runs.containsKey(name)) _gone.add(name);
    await stop(s);
    _again.remove(name);
    _waiting.remove(name);
    _tunnelRefused.remove(name);
    _status.add({..._status.value}..remove(name));
  }

  /// Clears what [s] left on this device once it is gone from the app.
  ///
  /// Always: what the library copy keeps for itself and nothing could reach
  /// again without the server — the files it had already removed (its
  /// trash), partial transfers, cached covers. With [downloads] — the
  /// Remove Server dialog's "Remove synced files" box — the music too: the
  /// downloads tree and the copies kept at a transcoded quality. Without
  /// it the music stays, as the box says.
  ///
  /// Best-effort; a location that is not there is skipped.
  Future<void> deleteFiles(Server s, {required bool downloads}) async {
    final name = s.localname;
    // A folder name, never a path: nothing above the server's own folders
    // may be named here.
    if (name.isEmpty ||
        name == '.' ||
        name == '..' ||
        name.contains('/') ||
        name.contains('\\')) {
      return;
    }
    // Folder names are unique per server by construction; should two
    // entries ever share one, the folders are the other server's too.
    if (ServerManager()
        .serverList
        .any((o) => !identical(o, s) && o.localname == name)) {
      return;
    }
    final targets = <String>[];
    final art = ArtCache().dirFor(name);
    if (art != null) targets.add(art);
    Directory? dir;
    try {
      dir = await downloadDirOf(s);
    } catch (_) {}
    if (dir != null) {
      final c = MirrorConfig.under(dir.path, name);
      targets
        ..add(c.trashRoot)
        ..add(c.tmpRoot);
      if (downloads) {
        targets.add(c.mediaRoot);
        try {
          await for (final e in Directory(c.transcodedRoot).list()) {
            if (e is Directory) targets.add(p.join(e.path, name));
          }
        } catch (_) {
          // No transcoded tree: nothing was ever kept at a tier.
        }
      }
    }
    var removed = 0;
    for (final t in targets) {
      try {
        final d = Directory(t);
        if (await d.exists()) {
          await d.delete(recursive: true);
          removed++;
        }
      } catch (e) {
        appLog('[mirror] $name: could not remove $t: $e');
      }
    }
    await ArtCache().reload(name);
    if (removed > 0) {
      appLog('[mirror] $name: removed $removed folder(s) of a deleted server'
          '${downloads ? ', synced music included' : ''}');
    }
  }

  /// A setting the run reads changed (Wi-Fi only, the download location):
  /// plan again with it — right after the run under way, if there is one.
  void settingsChanged(Server s) => unawaited(sync(s, trigger: 'rule'));

  /// Wi-Fi came or went. With Wi-Fi only on:
  ///
  ///  - Wi-Fi is here and a run held transfers back: one starts now — and
  ///    if a held-back run is still under way, it wraps up and the next
  ///    one, with transfers, follows it;
  ///  - Wi-Fi is gone and a run is handing transfers to the system: it
  ///    stops, whether or not one is in flight at this moment (the next
  ///    file would only sit with the system until Wi-Fi is back, and the
  ///    run with it), and is picked up again when Wi-Fi returns.
  Future<void> onConnectivityChanged() async {
    if (_index == null || !mobile) return;
    final wifi = await onWifi();
    for (final s in List<Server>.of(ServerManager().serverList)) {
      final name = s.localname;
      if (!s.mirrorWifiOnly) continue;
      if (wifi) {
        if ((_waiting[name] ?? 0) == 0) continue;
        if (!_running.contains(name)) {
          unawaited(sync(s, trigger: 'wifi'));
        } else if (!_gated.contains(name)) {
          _again.add(name);
          _cancelRequested.add(name);
        }
      } else if (_running.contains(name) && _gated.contains(name)) {
        appLog('[mirror] $name: Wi-Fi lost — stopping until it is back');
        _waiting[name] = _waiting[name] ?? 1;
        _again.remove(name);
        _cancelRequested.add(name);
        _cancelTransfers(name);
      }
    }
  }

  void _cancelTransfers(String server) {
    final ids = [
      for (final e in _tasks.entries)
        if (e.value.server == server) e.key
    ];
    if (ids.isEmpty) return;
    unawaited(cancelTasks(ids).catchError((Object e) {
      appLog('[mirror] $server: cancelling transfers failed: $e');
    }));
    // The downloader's own "canceled" update may never come for a task it
    // was only holding: the waiters are released here.
    for (final id in ids) {
      final t = _tasks[id];
      if (t != null && !t.done.isCompleted) {
        t.done.completeError(StateError('cancelled'));
      }
    }
  }

  /// One run for [s]; null when it could not start (no index, already
  /// running, no `sync` flag, download location or tunnel unavailable).
  ///
  /// A call while a run for [s] is under way starts nothing — except that a
  /// change of rules or settings ([trigger] `rule`) is not lost: the run
  /// read them when it started, so it finishes the files it is on and
  /// stops, and a new one plans from them as they are now.
  Future<SyncRun?> sync(Server s, {String trigger = 'manual'}) async {
    final ix = _index;
    final name = s.localname;
    if (ix == null) return null;
    if (s.syncAvailable != true || s.isFederated) {
      appLog('[mirror] $name: server has no sync manifest');
      return null;
    }
    if (_running.contains(name)) {
      if (trigger == 'rule') {
        _again.add(name);
        _cancelRequested.add(name);
      }
      return null;
    }
    // While downloads are being moved to another storage location, half of
    // them are at neither place the rows could mean: a run now would take
    // every file still in transit for missing and fetch it again. The run
    // that follows the move ([init]) finds them all.
    if (MigrationManager().isRunning) {
      appLog('[mirror] $name: waiting for the storage move to finish');
      return null;
    }
    // A kept quality this platform cannot play (an Opus tier chosen on an
    // iPhone before the choice was taken away there) goes back to the
    // original files: its copies are never offered to the player, so
    // fetching them is wasted. The copies in place stay until the originals
    // have landed, like any change of quality.
    if (!tierPlayable(s.mirrorQuality, isIOS: Platform.isIOS)) {
      appLog('[mirror] $name: ${s.mirrorQuality} cannot play here — '
          'keeping the original files instead');
      s.mirrorQuality = Quality.original;
      _rekeyRules(ix, s, Quality.original);
      unawaited(ServerManager().writeServerFile());
    }
    // Claimed before the first await, so two calls in one turn cannot both
    // get past the check above.
    _running.add(name);
    _cancelRequested.remove(name);
    _again.remove(name);
    _publish(name);
    final ended = Completer<void>();
    _runs[name] = ended.future;
    var holdsTunnel = false;
    try {
      Directory? dir;
      try {
        dir = await downloadDirOf(s);
      } catch (e) {
        appLog('[mirror] $name: download location lookup failed: $e');
      }
      if (dir == null) {
        appLog('[mirror] $name: download location unavailable');
        return null;
      }
      // Quick Connect: the manifest and every transfer ride the tunnel, and
      // a server that is neither browsed nor queued has none until someone
      // asks for it — and keeps asking while the run lasts.
      if (s.isIrohTransport) {
        // A scheduled run for a server with nothing to keep is only the
        // index refresh: not worth dialling a tunnel nobody else wants,
        // every six hours, for every such server. It happens when the
        // tunnel is up anyway — the server is being browsed or played.
        final scheduled =
            trigger == 'boot' || trigger == 'periodic' || trigger == 'storage';
        if (scheduled && !ServerManager().tunnelServes(s)) {
          // Nor is a pairing that refused the last dial tried again by the
          // timer: that one waits for the user (a repair, or a run they
          // ask for).
          if (!hasRules(s) || _tunnelRefused.contains(name)) return null;
        }
        _tunnelRefused.remove(name);
        holdsTunnel = true;
        ServerManager().holdTunnel(s, reason: 'mirror');
        if (!await ServerManager().awaitTunnelReady(server: s, caller: 'mirror')) {
          if (ServerManager().tunnelStatusOf(s) == IrohTunnelStatus.rejected) {
            _tunnelRefused.add(name);
          }
          appLog('[mirror] $name: tunnel not connected');
          return null;
        }
        // Asked to stop while the tunnel was coming up.
        if (_cancelRequested.contains(name)) return null;
      }
      // What was written while the server could not be reached goes first:
      // the run reads the playlists and ratings back from it, and queued
      // edits it has not seen yet are newer than its answer. (The engine
      // leaves those lists alone for as long as anything is still queued.)
      try {
        await OutboxManager().replay(s);
      } catch (e) {
        appLog('[mirror] $name: outbox replay failed: $e');
      }
      // Wi-Fi only, and no Wi-Fi: the run still refreshes the index (a
      // conditional request, a few hundred bytes when nothing changed) and
      // does what needs no network; files and covers wait.
      final wifiOnly = s.mirrorWifiOnly && mobile;
      final transfers = !wifiOnly || await onWifi();
      if (wifiOnly && transfers) _gated.add(name);
      final runner = runnerFor?.call(s, ix, dir) ?? _runnerFor(s, ix, dir);
      final cfg = MirrorConfig.under(dir.path, name,
          artRoot: ArtCache().dirFor(name),
          retentionDays: s.mirrorRetentionDays,
          // The system's own hold only where the link is Wi-Fi itself.
          wifiOnly: wifiOnly && transfers && await wifiTransport(),
          transfers: transfers);
      final run = await runner.run(cfg,
          trigger: trigger,
          onProgress: (pr) => _publish(name, progress: pr),
          isCancelled: () => _cancelRequested.contains(name));
      // What is left for Wi-Fi is what a run that got through says is left.
      // One that was stopped, or that failed before it could plan (the
      // server was not reachable from this network), says nothing: what
      // was waiting still is.
      if (run.pending > 0) {
        _waiting[name] = run.pending;
        // Wi-Fi arrived while this run was holding back: the next one, with
        // transfers, follows it.
        if (!_cancelRequested.contains(name) && await onWifi()) {
          _again.add(name);
        }
      } else if (run.error == null && !_cancelRequested.contains(name)) {
        _waiting.remove(name);
      }
      appLog('[mirror] $name: ${run.error ?? 'ok'} — ${run.downloaded} new, '
          '${run.replaced} replaced, ${run.renamed} renamed, ${run.trashed} '
          'trashed, ${run.failed} failed, ${run.unchanged} unchanged'
          '${run.pending > 0 ? ', ${run.pending} waiting for Wi-Fi' : ''}');
      return run;
    } catch (e) {
      appLog('[mirror] $name: run crashed: $e');
      return null;
    } finally {
      if (holdsTunnel) ServerManager().releaseTunnel(s, reason: 'mirror');
      _running.remove(name);
      _gated.remove(name);
      _cancelRequested.remove(name);
      _runs.remove(name);
      ended.complete();
      if (_gone.remove(name)) {
        // The server was removed while this run wound down: what it wrote
        // to the index since goes now — unless a server of that name is
        // configured again already, whose rows these would be — and there
        // is no status left to publish for it.
        _again.remove(name);
        if (!ServerManager().serverList.any((o) => o.localname == name)) {
          LibraryIndexManager().removeServer(name);
        }
      } else {
        await ArtCache().reload(name);
        _publish(name);
        // Files landed or left: the browser's badges are existence-derived.
        unawaited(BrowserManager().refreshDownloadStatus(s));
        // A first run fills the index the home's Offline card reads.
        BrowserManager().refreshOfflineCard();
        if (_again.remove(name) && ServerManager().serverList.contains(s)) {
          unawaited(sync(s, trigger: 'rule'));
        }
      }
    }
  }

  MirrorRunner _runnerFor(Server s, LibraryIndex ix, Directory dir) =>
      MirrorRunner(
        // The engine's preflight refuses a run the volume cannot hold (plus
        // 64 MiB headroom); the probe is the same StatFs call the storage
        // migration uses.
        freeSpace: (dir) => MigrationManager().freeBytes(dir),
        // A card that cannot store a name is asked before the transfer, as
        // the manual download path does — not found out by fetching the file
        // in full on every run and throwing it away.
        nameProblem: (root, name) async =>
            hasFatIllegalChars(name) && await isFatLikeDir(dir.path)
                ? 'this storage cannot hold a file named "${p.basename(name)}"'
                : null,
        index: ix,
        manifest: ServerManifestClient(s),
        downloader: downloaderFor(s),
        lists: ServerListsClient(s),
        art: ServerArtClient(s),
      );

  void _publish(String server, {MirrorProgress? progress}) {
    final ix = _index;
    if (ix == null) return;
    final st = MirrorStatus(
      running: _running.contains(server),
      progress: progress,
      lastRun: ix.lastRun(server),
      files: ix.localCount(server,
          origin: LocalOrigin.mirror, state: LocalState.ok),
      bytes: ix.localBytes(server, origin: LocalOrigin.mirror),
      failed: ix.localCount(server, state: LocalState.failed),
      waiting: _waiting[server] ?? 0,
    );
    _status.add({..._status.value, server: st});
    // What playback may fall back to — see localCopyCandidates.
    final tiers = ix.qualities(server).toSet();
    for (final s in ServerManager().serverList) {
      if (s.localname == server) s.mirrorTiers = tiers;
    }
  }

  // ── downloader plumbing ───────────────────────────────────────────────

  /// Terminal status of a mirror-group task → the completer its
  /// [_MirrorDownloader.download] call is waiting on.
  void onTaskUpdate(TaskUpdate u) {
    if (u is! TaskStatusUpdate) return;
    final done = _tasks[u.task.taskId]?.done;
    if (done == null || done.isCompleted) return;
    switch (u.status) {
      case TaskStatus.complete:
        done.complete();
      case TaskStatus.failed:
        done.completeError(StateError(
            'download failed: ${u.exception?.description ?? 'unknown error'}'));
      case TaskStatus.notFound:
        done.completeError(StateError('not found on the server'));
      case TaskStatus.canceled:
        done.completeError(StateError('cancelled'));
      default:
        break; // enqueued / running / paused / waitingToRetry
    }
  }
}

/// `POST /api/v1/sync/manifest` over the server's API transport (HTTP or the
/// iroh loopback), with the JWT in the header and `If-None-Match` for the
/// 304 fast path. Its own client: it must never touch the browser's loading
/// bar the way makeServerCall does.
class ServerManifestClient implements ManifestClient {
  final Server server;
  final http.Client Function() _newClient;

  ServerManifestClient(this.server, {http.Client Function()? client})
      : _newClient = client ?? http.Client.new;

  @override
  Future<ManifestPage?> fetchPage(
      {int? cursor, int limit = 2000, String? ifNoneMatch}) async {
    final client = _newClient();
    final headers = {
      'Content-Type': 'application/json',
      'x-access-token': server.authToken ?? '',
    };
    if (ifNoneMatch != null) headers['If-None-Match'] = '"$ifNoneMatch"';
    try {
      final res = await client
          .post(server.apiUri('/api/v1/sync/manifest'),
              headers: headers,
              body: jsonEncode({'cursor': ?cursor, 'limit': limit}))
          .timeout(const Duration(seconds: 60));
      if (res.statusCode == 304) return null;
      if (res.statusCode != 200) {
        throw HttpException('manifest: HTTP ${res.statusCode}');
      }
      final body = await decodeJsonBody(res.body);
      return ManifestPage.fromJson((body as Map).cast<String, dynamic>());
    } finally {
      client.close();
    }
  }
}

/// `GET /api/v1/db/albums` and `/db/artists` for the offline index — the
/// same two calls the browser makes, minus the browser.
class ServerListsClient implements LibraryListsClient {
  final Server server;
  final http.Client Function() _newClient;

  ServerListsClient(this.server, {http.Client Function()? client})
      : _newClient = client ?? http.Client.new;

  Future<dynamic> _get(String location) async {
    final client = _newClient();
    try {
      final res = await client
          .get(server.apiUri(location),
              headers: {'x-access-token': server.authToken ?? ''})
          .timeout(const Duration(seconds: 60));
      if (res.statusCode != 200) {
        throw HttpException('$location: HTTP ${res.statusCode}');
      }
      return await decodeJsonBody(res.body);
    } finally {
      client.close();
    }
  }

  Future<dynamic> _post(String location, Map<String, dynamic> body) async {
    final client = _newClient();
    try {
      final res = await client
          .post(server.apiUri(location),
              body: jsonEncode(body),
              headers: {
                'Content-Type': 'application/json',
                'x-access-token': server.authToken ?? ''
              })
          .timeout(const Duration(seconds: 60));
      if (res.statusCode != 200) {
        throw HttpException('$location: HTTP ${res.statusCode}');
      }
      return await decodeJsonBody(res.body);
    } finally {
      client.close();
    }
  }

  static String _dataPath(String fp) => fp.startsWith('/') ? fp : '/$fp';

  @override
  Future<Map<String, int>> genres() async {
    final res = await _post('/api/v1/db/genres', {});
    return {
      for (final e in (res['genres'] as List? ?? const []))
        if (e is Map && e['name'] is String)
          e['name'] as String: (e['track_count'] as num?)?.toInt() ?? 0,
    };
  }

  /// Every playlist with its tracks: `getall` names them, `load` lists
  /// each. Paths get the leading slash the manifest uses.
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

  @override
  Future<List<AlbumRow>> albums() async {
    final res = await _get('/api/v1/db/albums');
    return [
      for (final e in (res['albums'] as List? ?? const []))
        if (e is Map && e['name'] is String)
          AlbumRow(
            name: e['name'] as String,
            albumArtist:
                (e['album_artist'] ?? e['albumArtist'] ?? e['artist'])?.toString(),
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
        if (e is String) e else if (e is Map && e['name'] is String) e['name'] as String,
    ];
  }
}

/// One album-art file at the medium size the list rows use, straight to the
/// runner's temp path.
class ServerArtClient implements ArtClient {
  final Server server;
  final http.Client Function() _newClient;

  ServerArtClient(this.server, {http.Client Function()? client})
      : _newClient = client ?? http.Client.new;

  @override
  Future<void> fetchArt(String artFile, String destination) async {
    final client = _newClient();
    try {
      final res = await client
          .get(Uri.parse(buildAlbumArtUrl(server, artFile, compress: 'm')))
          .timeout(const Duration(seconds: 60));
      if (res.statusCode != 200) {
        throw HttpException('album-art/$artFile: HTTP ${res.statusCode}');
      }
      await File(destination).writeAsBytes(res.bodyBytes, flush: true);
    } finally {
      client.close();
    }
  }
}

/// The engine's [Downloader] over background_downloader: one task per file
/// in the mirror group, resumable, retried, Wi-Fi-gated on request, landing
/// exactly where the runner asked (its temp tree).
class _MirrorDownloader implements Downloader {
  final Server server;
  final MirrorManager manager;
  _MirrorDownloader(this.server, this.manager);

  // [modified] is unused: background_downloader resumes its own tasks.
  @override
  Future<void> download(String path, String destination,
      {bool requiresWiFi = false, Tier? tier, int? modified}) async {
    final task = DownloadTask(
      // A tier fetches the server's transcode: chunked, no length, so the
      // task reports no progress — only its end.
      url: tier == null
          ? buildServerDownloadUrl(server, path)
          : buildServerTranscodeUrl(server, path,
              codec: tier.codec, bitrate: tier.bitrate),
      filename: p.basename(destination),
      baseDirectory: BaseDirectory.root,
      directory: p.dirname(destination),
      group: kMirrorGroup,
      updates: Updates.status,
      retries: 5,
      allowPause: true,
      requiresWiFi: requiresWiFi,
      // Below the default (5): a running mirror must not starve a track the
      // user just asked for.
      priority: 8,
    );
    final name = server.localname;
    // A run that was told to stop hands nothing more to the system: a
    // worker that checked the flag a moment ago would otherwise slip one
    // more task in behind the cancel, with nobody left to cancel it.
    if (manager._cancelRequested.contains(name)) throw StateError('cancelled');
    final done = Completer<void>();
    // A cancel may complete it with an error before anyone awaits it (the
    // hand-over below is still under way): that error is this call's own,
    // rethrown where it is awaited, not an uncaught one.
    done.future.ignore();
    manager._tasks[task.taskId] = (server: name, done: done);
    try {
      if (!await manager.enqueueTask(task)) {
        throw StateError('download task rejected');
      }
      // Stopped while the task was being handed over: the system has it
      // now, and nobody is waiting on it any more.
      if (done.isCompleted || manager._cancelRequested.contains(name)) {
        unawaited(manager.cancelTasks([task.taskId]).catchError((_) {}));
        if (!done.isCompleted) done.completeError(StateError('cancelled'));
      }
      await done.future;
    } finally {
      manager._tasks.remove(task.taskId);
    }
  }
}
