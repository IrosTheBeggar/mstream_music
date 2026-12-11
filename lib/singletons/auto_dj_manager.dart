// App-level AutoDJ configuration.
//
// Filters here apply across whichever server is currently driving
// AutoDJ — they aren't tied to any specific library. (Per-server
// fields like minRating + vpath inclusion still live on the Server
// object since those depend on the library.)
//
// Persisted to auto_dj.json next to settings.json. Mirrors the
// webapp's localStorage namespace structurally — same fields, same
// defaults (everything off), same caps.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';

import '../objects/mood_filter.dart';
import '../objects/server.dart';
import '../util/auto_dj_seeds.dart';
import '../util/auto_dj_wire.dart' show mixInParams;
import '../util/write_chain.dart';
import 'log_manager.dart';

/// How the session's sonic seeds move: the Seeds page's Drift | Stay close.
/// The seeds are two lists, More like (sent as random-songs' `similarTo`)
/// and Less like (sent as its `lessLike` negatives, mStream #1108). They live
/// on the audio handler, modelled in lib/util/auto_dj_seeds.dart. The rows
/// the user pinned stay through new queues, Stop/Start and app restarts
/// ([AutoDJManager.pinnedSeeds]) until they are unpinned or removed, or a
/// queue clear takes them with the Seeds page's box ticked
/// ([AutoDJManager.clearPinsOnQueueClear]). The server keeps nothing between
/// picks and reads whatever lists arrive, so this is a pure client-side
/// policy:
///   rolling — Drift: each DJ pick joins More like when it starts playing,
///             and the oldest unpinned one rotates out, so the session
///             follows its own vibe and can slowly evolve. The DJ's own
///             unpinned picks start over with each new start (a new queue,
///             Stop/Start, a server switch, an app restart), and at its
///             first pick the song playing joins, unpinned, beside the pins.
///             A quick skip of a DJ pick takes the song out of More like
///             and, with Learn from skips on ([AutoDJManager.learnFromSkips]),
///             puts it in Less like, whose unpinned rows expire after 30
///             minutes. A quick skip of the user's own song that a start
///             blended in only takes it out, and the lane's picks pass over
///             it from then on. A row the user pins stays.
///   locked  — Stay close: both lists are frozen, and every row shows as
///             pinned. Nothing joins, leaves or expires on its own, though
///             the user can still add, move and remove rows. A lane with
///             nothing to stay close to (rows a server refused count as
///             nothing) gets one song to start: the explicit seed, else the
///             playing track, at the first sonic pick whose request can
///             carry it. A start from a song the user chose adds that song
///             as Add song does, pinned. After that nothing is added or
///             removed, so with every row removed the picks ignore sonic
///             similarity until the user adds a song.
///             Every row it shows outlives new queues, Stop/Start and app
///             restarts, the skips with their clocks paused.
/// Switching back to Drift restores the user's own pins, which Stay close
/// never changed. Persisted under the JSON 'sonicAnchorMode' key by name.
/// The names predate the Seeds page and are kept, so a stored choice reads
/// the same. Changed only through [AutoDJManager.setSonicAnchorMode]; the UI
/// names them Drift and Stay close (autoDjDrift, autoDjStayClose).
enum SonicAnchorMode { rolling, locked }

/// What Auto DJ does when it is switched on with NOTHING queued. With a queue
/// it never applies: the DJ takes its cue from the tracks already there.
///
/// [ask] shows the chooser each time; the other two are what "remember this"
/// stores, so the toggle becomes one tap.
enum EmptyQueueStart {
  /// Ask on every empty-queue start.
  ask,

  /// Pull a random song from the library and build outward from it.
  random,

  /// Drop into the library so the user picks the opening track.
  pick,

  /// Offer the songs this phone played last on the DJ's server, in a
  /// dropdown, and open on the one picked. What is remembered is the way to
  /// start, not a song: each start asks which.
  recent,
}

class AutoDJManager {
  AutoDJManager._privateConstructor();
  static final AutoDJManager _instance = AutoDJManager._privateConstructor();
  factory AutoDJManager() => _instance;

  static const _filename = 'auto_dj.json';

  // Caps mirror webapp/alpha/auto-dj.js — defence against runaway
  // payloads to /api/v1/db/random-songs (which Joi-validates max 200
  // genres / max 50 keywords).
  static const int maxKeywords = 50;
  static const int maxGenres = 200;

  // Keyword filter — applied client-side after the server responds.
  // The server doesn't know about this; we retry the request up to
  // 5 times if responses get blocked.
  bool keywordFilterEnabled = false;
  List<String> keywordFilterWords = [];

  // Genre filter — MOVED to the Server object (autoDJGenreEnabled /
  // autoDJGenreMode / autoDJGenres). Genre strings are a library's own
  // vocabulary, so a list built against one server never made sense applied
  // to another.
  //
  // These three hold what an older auto_dj.json still carries, in memory
  // only, until migrateGenreFilterToServers copies it onto the servers. Null
  // means "nothing left to migrate", which is also the state of every file
  // written since: _save only writes the legacy keys while they are non-null,
  // so the first save after migrating drops them for good. Their presence in
  // the file IS the migration flag — no separate bookkeeping key.
  bool? _legacyGenreEnabled;
  String? _legacyGenreMode;
  List<String>? _legacyGenreValues;

  // BPM continuity — prefer next picks within ±tolerance of the
  // currently playing track's BPM. Server-side via `bpmRanges` (a
  // tight window) plus `bpmRangesWide` (fallback). Tolerance is in
  // raw BPM units (1–20, default 8 matching the webapp slider).
  bool bpmContinuityEnabled = false;
  int bpmTolerance = 8;

  // Songs per fetch — how many songs one Auto DJ turn asks the server for,
  // as `limit` on POST /api/v1/db/random-songs (mStream #966, 6.26.0+). The
  // server answers up to that many distinct songs out of one bounded pool,
  // best tier first, so a batch costs one round trip and keeps the queue
  // several tracks deep instead of one. Continuity filters judge the whole
  // batch against the song that was playing when it was fetched.
  //
  // Default 4: enough runway that a slow tunnel or a flaky connection never
  // leaves the queue dry between turns, small enough that a changed setting
  // (a new genre, a tighter match) shows within a few songs. Older servers
  // never see the key — ServerCapabilities strips it below the floor and
  // learns a rejection from anything the table misjudged.
  int songsPerFetch = defaultSongsPerFetch;

  static const int defaultSongsPerFetch = 4;

  /// The server's ceiling (src/api/random.js PICK_LIMIT_MAX); above it the
  /// server 400s, so the slider stops here.
  static const int maxSongsPerFetch = 25;

  // Track-length window — server-side via `minDuration` / `maxDuration` on
  // POST /api/v1/db/random-songs, in SECONDS. The server applies it at the
  // base-conditions layer and NEVER relaxes it in the waterfall (unlike the
  // BPM windows), so an over-tight window 400s rather than quietly widening.
  //
  // The ends are the off positions: [durationFloorSec] means "no minimum"
  // and [durationCeilSec] means "no maximum", so a bound at either end is
  // simply not sent. That keeps one setting able to express min-only,
  // max-only, both, or neither — which is exactly the server's contract.
  bool durationFilterEnabled = false;
  int minDurationSec = 120; // the "skip interludes" default
  int maxDurationSec = durationCeilSec;
  // Tracks the scanner never read a length for are EXCLUDED by default,
  // matching the server: an unknown length can't be shown to satisfy the
  // bound. On a partially-scanned library that can shrink the pool much more
  // than intended, which is what this opts back out of.
  bool allowUnknownDuration = false;

  // Mood — server-side via `moods` on POST /api/v1/db/random-songs (mStream
  // #1096): the browse lists' filter, kept to for every pick. Like the
  // track-length window it is a base condition the server never relaxes, so
  // a mood nothing in scope meets 400s rather than playing outside it. App-
  // level: a mood means the same on every server. Only sent while switched on
  // with something chosen (see [activeMoodFilter]).
  bool moodFilterEnabled = false;
  MoodFilter moodFilter = MoodFilter.empty;

  /// "No minimum".
  static const int durationFloorSec = 0;

  /// "No maximum": a day, the server's own cap, one second past the longest
  /// length the Length sheet's timer wheels can set (23:59:59).
  static const int durationCeilSec = 86400;

  /// What meant "no maximum" in a file written before the Length sheet took
  /// any length: 20 minutes, the top of the slider it replaced.
  static const int _legacyDurationCeilSec = 1200;

  // Harmonic mixing — prefer keys that mix well with the currently
  // locked Camelot anchor (which AudioPlayerHandler sets from the
  // first DJ-picked song of a session). Server-side via
  // `musicalKeys` (anchor + 5 neighbours).
  bool harmonicMixingEnabled = false;

  // Sonic similarity — constrain picks to the session's vibe, server-side
  // via the `similarTo` + `minSimilarity` fields on POST
  // /api/v1/db/random-songs (the sonic pool is a hard base constraint the
  // BPM/key waterfall relaxes within). Its seeds are the session's More like
  // and Less like lists on the audio handler (see [SonicAnchorMode]). Only
  // effective when the DJ server advertised `discovery` on ping
  // (Server.discoveryAvailable).
  /// On by default. It is the feature that makes Auto DJ feel like a DJ
  /// rather than shuffle, and leaving it off meant most people never found it.
  ///
  /// Safe to default only because the failure paths degrade now: a server
  /// without the capability disables the switch, one below 6.15.2 disables it
  /// too, and a server that has discovery but no scan data yet drops the
  /// constraint on the first pick and keeps playing (see the suppression in
  /// audio_stuff's autoDJ). Before that, defaulting this on would have meant
  /// Auto DJ producing nothing on any unscanned library.
  ///
  /// This is the FIELD default, so it applies to fresh installs only —
  /// _save() writes every key, so anyone who has ever touched an Auto DJ
  /// setting has an explicit value in auto_dj.json and keeps it.
  bool sonicSimilarityEnabled = true;
  // Raw cosine threshold 0..1 for the sonic pool (server default contract;
  // webapp default 0.55). The Auto DJ screen's slider exposes 0.30–0.80.
  double sonicMinSimilarity = 0.55;

  // Drift | Stay close for the session's seeds — see [SonicAnchorMode].
  SonicAnchorMode sonicAnchorMode = SonicAnchorMode.rolling;

  /// Learn from skips, the Auto DJ screen's switch under Sonic similarity: a
  /// quick skip of a DJ pick puts the song in the session's Less like seeds,
  /// so the picks steer away from songs like it. Off by default. It counts
  /// only in Drift, with sonic similarity on and a server in the session
  /// that takes negatives (Server.lessLikeUsable). Sonic similarity going off
  /// leaves it as it was: the screen only dims the switch then, so it comes
  /// back the way the user left it. A quick skip of the user's own song that
  /// a lane's start blended into More like only takes it out: nothing is
  /// learned from it, whatever this says.
  bool learnFromSkips = false;

  /// The Seeds page's "Clear pins when the queue is cleared" checkbox. Off
  /// by default: the songs pinned in either seed list stay through new
  /// queues, Stop/Start and app restarts until the user unpins or removes
  /// them. On, a clear by the user of a queue that held a song (Clear queue,
  /// or a play that replaces the queue) also removes the rows the Seeds page
  /// shows pinned, in both lists, the stored ones included: in Drift the
  /// user's pins, while the DJ's unpinned picks start over as at any new
  /// queue and skips keep their 30-minute timer; in Stay close, where every
  /// row shows pinned, every row, and the next queue takes in one song to
  /// start (AudioPlayerHandler._resetAutoDJSession).
  bool clearPinsOnQueueClear = false;

  /// Mix in, the Auto DJ screen's two rows: blend the user's frequently
  /// played songs (their play history on each server) and the library's
  /// recently added ones into the picks, as random-songs' `mixFrequentlyPlayed`
  /// and `mixRecentlyAdded` (mStream Auto DJ generation 2). Each weight is
  /// the share of the picks steered toward that pool, [minMixInWeight] to 1
  /// in steps of 0.05. Both off by default, and a file from before them
  /// reads as off. Soft on the server: they only reorder equally good
  /// candidates, so they combine with every other setting here. Sent only to
  /// a server that takes them (Server.mixInUsable), see [mixInWire].
  bool mixFrequentlyPlayedEnabled = false;
  double mixFrequentlyPlayedWeight = defaultMixInWeight;
  bool mixRecentlyAddedEnabled = false;
  double mixRecentlyAddedWeight = defaultMixInWeight;

  /// About one song in four.
  static const double defaultMixInWeight = 0.25;
  static const double minMixInWeight = 0.05;

  /// The seed rows auto_dj.json keeps, as the audio handler last saved them
  /// (AudioPlayerHandler.loadPinnedSeeds takes them back in at launch), each
  /// with its own pin: in Drift the rows the user pinned, in Stay close
  /// every row the Seeds page showed (AutoDjSeeds.storedRows). In list
  /// order, More like's rows oldest first, then Less like's. Read entry by
  /// entry, an entry that isn't one skipped, and held as read: no server
  /// filter and no cap here, since the load runs before the server list is
  /// filled and a filter then would drop every row for good at the next
  /// save. The handler filters and caps ([restorablePinnedRows]). The name
  /// and its key predate the rows Stay close keeps.
  List<StoredSeed> pinnedSeeds = const [];

  /// When the lists [pinnedSeeds] holds stood frozen (Stay close) since, as
  /// the handler saved them with the rows; null when it saved them in Drift.
  /// A stored skip's clock stood still from then, so the launch load counts
  /// none of the time since as Drift time. Data only, like [pinnedSeeds],
  /// and read with storedTimeFromJson, which never throws.
  DateTime? seedsFrozenAt;

  // Explicit sonic seed — "start the session from THIS song" (webapp
  // sonicSeed parity). It wins over the playing track for a session's
  // first pick; the session's More like seeds take over once it has some.
  // Tied to the server it was picked from ([sonicSeedServer], a
  // Server.localname) — audio_stuff only sends it when the DJ runs on that
  // server.
  //
  // ONE-SHOT, like the webapp's (resetAnchors consumes it there): set by the
  // empty-queue start flow moments before the DJ is armed, and consumed by
  // the seeded start's own queue clear (_doClearPlaylist), so it never
  // outlives the session it opened. It used to persist forever, which made
  // any later empty-queue setAutoDJ — Android Auto's Shuffle All — silently
  // replay the last seed song instead of starting fresh.
  //
  // [sonicSeedChosen] marks a song the user chose (Recently played, or a
  // pick from the library), not one Random drew: a Stay close start adds a
  // chosen song to More like, pinned, as Add song does, and a Random one
  // not at all. Stored and cleared with the seed.
  String? sonicSeedPath; // vpath-form, no leading slash
  String? sonicSeedTitle; // display only
  String? sonicSeedServer;
  bool sonicSeedChosen = false;

  /// See [EmptyQueueStart]. Defaults to asking, because guessing wrong here
  /// either plays a song nobody chose or dumps the user in a browser they
  /// didn't ask for.
  EmptyQueueStart emptyQueueStart = EmptyQueueStart.ask;

  /// Play from's All servers: draw picks from EVERY eligible server, the ones
  /// added later included, rather than the ones [playFromServers] names.
  ///
  /// Stored under 'multiServerEnabled', the key that meant exactly this
  /// before a set of servers could be chosen, so a file reads the same in
  /// either version.
  bool playFromAll = false;

  /// [Server.localname]s Play from names when it is not [playFromAll]: the
  /// servers the DJ's picks come from, [playFromServer] among them. Empty
  /// until a set is chosen — the home alone stands in.
  ///
  /// One server is a plain session on it. Two or more fan every pick out
  /// across them: the seed still comes from what is playing, but it travels
  /// as a vector (see ApiManager.fetchEmbeddings) so servers that have never
  /// seen that file can still answer "something like this", and the closest
  /// match wins. That runs on sonic similarity, and needs servers new enough
  /// to take a vector seed.
  List<String> playFromServers = const [];

  /// Whether Play from names more than one server: the DJ fans each pick out.
  bool get multiServerEnabled => playFromAll || playFromServers.length > 1;

  /// [Server.localname] of Play from's home: where Start, the queue's Auto DJ
  /// button and CarPlay arm the DJ, whichever server is being browsed, and
  /// what a session across several servers falls back to when the others
  /// can't answer. Null until one is chosen (the current server stands in).
  String? playFromServer;

  /// [Server.localname] Auto DJ was last switched on for, or null when it was
  /// off. Written by the audio handler on every setAutoDJ, and read once at
  /// launch to bring the DJ back up where it was left — armed only, never
  /// playing (see AudioPlayerHandler.restoreAutoDJ).
  String? enabledServer;

  // Single "something changed" stream — the AutoDJ screen subscribes
  // once and rebuilds on each emit. Cheaper than one stream per field
  // for the small surface area here.
  final BehaviorSubject<int> _changeStream = BehaviorSubject<int>.seeded(0);
  int _tick = 0;
  Stream<int> get changeStream => _changeStream.stream;

  void _notify() {
    _tick++;
    _changeStream.add(_tick);
  }

  Future<File> get _file async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_filename');
  }

  // Memoized: the launch path reads this file from two places (the off-the-
  // critical-path warm-up and the Auto DJ restore, which needs the value to
  // actually be there), and one disk round-trip is enough for both.
  Future<void>? _loading;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final f = await _file;
      if (!await f.exists()) return;
      final raw = await f.readAsString();
      final m = jsonDecode(raw) as Map<String, dynamic>;
      keywordFilterEnabled = m['keywordFilterEnabled'] ?? false;
      keywordFilterWords = List<String>.from(m['keywordFilterWords'] ?? []);
      if (m.containsKey('genreFilterValues') ||
          m.containsKey('genreFilterEnabled')) {
        _legacyGenreEnabled = m['genreFilterEnabled'] == true;
        _legacyGenreMode =
            m['genreFilterMode'] == 'blacklist' ? 'blacklist' : 'whitelist';
        _legacyGenreValues = List<String>.from(m['genreFilterValues'] ?? []);
      }
      bpmContinuityEnabled = m['bpmContinuityEnabled'] ?? false;
      bpmTolerance = (m['bpmTolerance'] ?? 8).clamp(1, 20);
      songsPerFetch = _clampSongsPerFetch(m['songsPerFetch']);
      harmonicMixingEnabled = m['harmonicMixingEnabled'] ?? false;
      // ?? true matches the field default: a stored file that predates the
      // key (rather than one that stored `false`) reads as a fresh install
      // and gets the new default. An explicit false is still an explicit
      // false and survives.
      sonicSimilarityEnabled = m['sonicSimilarityEnabled'] ?? true;
      final sonicSim = m['sonicMinSimilarity'];
      sonicMinSimilarity =
          sonicSim is num ? sonicSim.toDouble().clamp(0.0, 1.0) : 0.55;
      // Hardened like genreFilterMode: stale/unknown stored values fall
      // back to rolling instead of rippling junk into request building.
      sonicAnchorMode = SonicAnchorMode.values.asNameMap()[m['sonicAnchorMode']] ??
          SonicAnchorMode.rolling;
      // A newer key, read with == true like moodFilterEnabled: a file from
      // before Learn from skips, or a junk value, reads as off instead of
      // throwing away every key after it.
      learnFromSkips = m['learnFromSkips'] == true;
      clearPinsOnQueueClear = m['clearPinsOnQueueClear'] == true;
      // Newer keys, read like learnFromSkips: a file from before Mix in, or a
      // junk value, reads as off at the default weight.
      mixFrequentlyPlayedEnabled = m['mixFrequentlyPlayedEnabled'] == true;
      mixFrequentlyPlayedWeight =
          snapMixInWeight(m['mixFrequentlyPlayedWeight']);
      mixRecentlyAddedEnabled = m['mixRecentlyAddedEnabled'] == true;
      mixRecentlyAddedWeight = snapMixInWeight(m['mixRecentlyAddedWeight']);
      // One entry at a time, and the reader never throws: this is one try
      // block, and a throw would drop every key after it.
      final pins = m['pinnedSeeds'];
      final readAt = DateTime.now();
      pinnedSeeds = pins is List
          ? List.unmodifiable([
              for (final e in pins) ?storedSeedFromJson(e, now: readAt),
            ])
          : const <StoredSeed>[];
      // Range-checked, and never a throw, for the same reason.
      seedsFrozenAt = storedTimeFromJson(m['seedsFrozenAt']);
      sonicSeedPath = m['sonicSeedPath'] is String ? m['sonicSeedPath'] : null;
      sonicSeedTitle =
          m['sonicSeedTitle'] is String ? m['sonicSeedTitle'] : null;
      sonicSeedServer =
          m['sonicSeedServer'] is String ? m['sonicSeedServer'] : null;
      sonicSeedChosen = m['sonicSeedChosen'] == true;
      // Hardened like sonicAnchorMode: an unknown stored value falls back to
      // asking rather than silently committing the user to a behaviour.
      emptyQueueStart =
          EmptyQueueStart.values.asNameMap()[m['emptyQueueStart']] ??
              EmptyQueueStart.ask;
      durationFilterEnabled = m['durationFilterEnabled'] ?? false;
      // Clamped on read: a hand-edited or future-written file must not send a
      // bound the server refuses, and an inverted pair would send a window
      // nothing can satisfy.
      minDurationSec = _clampDuration(m['minDurationSec'], 120);
      maxDurationSec = storedMaxDurationSec(m);
      if (minDurationSec > maxDurationSec) {
        minDurationSec = durationFloorSec;
        maxDurationSec = durationCeilSec;
      }
      allowUnknownDuration = m['allowUnknownDuration'] ?? false;
      // Cleaned on read: the route refuses an unknown value, so a hand-edited
      // or future-written filter must not 400 every pick.
      moodFilterEnabled = m['moodFilterEnabled'] == true;
      moodFilter = MoodFilter.fromJson(m['moodFilter']);
      enabledServer = m['enabledServer'] is String ? m['enabledServer'] : null;
      // A file from before Play from existed starts it where the DJ last ran,
      // so Start after an upgrade goes back there, not to the browsed server.
      playFromServer = m['playFromServer'] is String
          ? m['playFromServer']
          : enabledServer;
      playFromAll = m['multiServerEnabled'] == true;
      final chosen = m['playFromServers'];
      playFromServers = chosen is List
          ? List.unmodifiable(chosen.whereType<String>())
          : const <String>[];
      // Several servers run on sonic picks, so they can't stay chosen without
      // them — the Sonic similarity sheet enforces that; an older file may
      // not.
      if (!sonicSimilarityEnabled) {
        playFromAll = false;
        playFromServers = List.unmodifiable([?playFromServer]);
      }
      _notify();
    } catch (_) {
      // Corrupt or missing — defaults stand.
    }
  }

  /// The maximum length in a saved file [m]. One at the "no maximum" of the
  /// version that wrote it is still none: an older file's 20:00 is the end of
  /// the slider it was set on, not a cap.
  static int storedMaxDurationSec(Map<String, dynamic> m) {
    final noMax = m['durationCeilSec'] is num
        ? (m['durationCeilSec'] as num).round()
        : _legacyDurationCeilSec;
    final raw = m['maxDurationSec'];
    // 0 is no maximum too: the sheet's wheel says so, and the old slider
    // could save it with both thumbs at the left.
    return raw is num &&
            raw.round() > durationFloorSec &&
            raw.round() < noMax
        ? _clampDuration(raw, durationCeilSec)
        : durationCeilSec;
  }

  static int _clampDuration(dynamic raw, int fallback) {
    final v = raw is num ? raw.round() : fallback;
    return v.clamp(durationFloorSec, durationCeilSec);
  }

  /// Clamped on read like the duration bounds: the server rejects a value
  /// outside 1..[maxSongsPerFetch] — and a non-integer — so a hand-edited or
  /// future-written file must not be able to 400 every pick.
  static int _clampSongsPerFetch(dynamic raw) {
    final v = raw is num ? raw.round() : defaultSongsPerFetch;
    return v.clamp(1, maxSongsPerFetch);
  }

  // Serialized so overlapping saves can't interleave truncate+writes on
  // auto_dj.json (load() silently resets every setting on a corrupt file).
  final WriteChain _writeChain = WriteChain();

  /// Write auto_dj.json. A failure is logged, not thrown: every setter has
  /// already applied its value (and notified) by then, so a caller doing
  /// several steps — a sheet's Done — must not have the rest cut short by a
  /// full disk.
  Future<void> _save() => _write().catchError((Object e) {
        appLog('[dj] saving auto_dj.json failed: $e');
      });

  Future<void> _write() => _writeChain.run(() async {
    final f = await _file;
    await f.writeAsString(jsonEncode({
      // Held only until the migration runs; see the field declarations.
      if (_legacyGenreValues != null) ...{
        'genreFilterEnabled': _legacyGenreEnabled ?? false,
        'genreFilterMode': _legacyGenreMode ?? 'whitelist',
        'genreFilterValues': _legacyGenreValues,
      },
      'keywordFilterEnabled': keywordFilterEnabled,
      'keywordFilterWords': keywordFilterWords,
      'bpmContinuityEnabled': bpmContinuityEnabled,
      'bpmTolerance': bpmTolerance,
      'songsPerFetch': songsPerFetch,
      'harmonicMixingEnabled': harmonicMixingEnabled,
      'sonicSimilarityEnabled': sonicSimilarityEnabled,
      'sonicMinSimilarity': sonicMinSimilarity,
      'sonicAnchorMode': sonicAnchorMode.name,
      'learnFromSkips': learnFromSkips,
      'clearPinsOnQueueClear': clearPinsOnQueueClear,
      'mixFrequentlyPlayedEnabled': mixFrequentlyPlayedEnabled,
      'mixFrequentlyPlayedWeight': mixFrequentlyPlayedWeight,
      'mixRecentlyAddedEnabled': mixRecentlyAddedEnabled,
      'mixRecentlyAddedWeight': mixRecentlyAddedWeight,
      'pinnedSeeds': [for (final s in pinnedSeeds) storedSeedToJson(s)],
      'seedsFrozenAt': seedsFrozenAt?.millisecondsSinceEpoch,
      'sonicSeedPath': sonicSeedPath,
      'sonicSeedTitle': sonicSeedTitle,
      'sonicSeedServer': sonicSeedServer,
      'sonicSeedChosen': sonicSeedChosen,
      'emptyQueueStart': emptyQueueStart.name,
      'enabledServer': enabledServer,
      'playFromServer': playFromServer,
      'playFromServers': playFromServers,
      // All servers, under its old name; see [playFromAll].
      'multiServerEnabled': playFromAll,
      'durationFilterEnabled': durationFilterEnabled,
      'minDurationSec': minDurationSec,
      'maxDurationSec': maxDurationSec,
      // What "no maximum" was when this was written, for the next reader.
      'durationCeilSec': durationCeilSec,
      'allowUnknownDuration': allowUnknownDuration,
      'moodFilterEnabled': moodFilterEnabled,
      'moodFilter': moodFilter.toSavedJson(),
    }));
  });

  /// Remember which server Auto DJ is running on (null = off). Called from the
  /// audio handler's setAutoDJ, so every path that toggles the DJ — the queue
  /// header, the Auto DJ screen, Android Auto — records itself with no extra
  /// plumbing. No _notify(): the screens read the live on/off state off the
  /// handler's customState, not this field.
  Future<void> setEnabledServer(String? localname) async {
    if (enabledServer == localname) return;
    enabledServer = localname;
    await _save();
  }

  /// The Play from sheet, applied at once: [all], or the [servers] chosen,
  /// with [home] the one the session runs on. The home is always chosen.
  Future<void> setPlayFrom(
      {required bool all,
      required Iterable<String> servers,
      required String home}) async {
    final chosen = [...servers.toSet()];
    if (!chosen.contains(home)) chosen.insert(0, home);
    if (playFromAll == all &&
        playFromServer == home &&
        listEquals(playFromServers, chosen)) {
      return;
    }
    playFromAll = all;
    playFromServers = List.unmodifiable(chosen);
    playFromServer = home;
    _notify();
    await _save();
  }

  /// The DJ was switched on for [localname], whichever path did it — Start,
  /// a Discover play, Android Auto's Shuffle All. Play from always holds the
  /// server the DJ runs on, as its home: one outside the chosen servers joins
  /// them when there are several, and takes over from the one when it is
  /// alone.
  Future<void> setPlayFromHome(String localname) async {
    final joins = !playFromAll && !playFromServers.contains(localname);
    if (!joins && playFromServer == localname) return;
    if (joins) {
      playFromServers = List.unmodifiable(
          [if (playFromServers.length > 1) ...playFromServers, localname]);
    }
    playFromServer = localname;
    _notify();
    await _save();
  }

  /// Servers deleted from the app ([localnames]) leave Play from. A peer that
  /// is only hidden, or missing from its parent's list for now, is not
  /// deleted: it stays chosen, and takes part again once it is back.
  Future<void> forgetServers(Iterable<String> localnames) async {
    final gone = localnames.toSet();
    final kept = [
      for (final s in playFromServers)
        if (!gone.contains(s)) s,
    ];
    final homeGone = gone.contains(playFromServer);
    if (kept.length == playFromServers.length && !homeGone) return;
    playFromServers = List.unmodifiable(kept);
    if (homeGone) playFromServer = kept.firstOrNull;
    _notify();
    await _save();
  }

  // --- Track-length window ---

  Future<void> setDurationFilterEnabled(bool v) async {
    durationFilterEnabled = v;
    _notify();
    await _save();
  }

  /// Both bounds move together: letting them cross would produce a window
  /// with no possible match.
  Future<void> setDurationRange(int minSec, int maxSec) async {
    minDurationSec = minSec.clamp(durationFloorSec, durationCeilSec);
    maxDurationSec = maxSec.clamp(durationFloorSec, durationCeilSec);
    if (minDurationSec > maxDurationSec) {
      final swap = minDurationSec;
      minDurationSec = maxDurationSec;
      maxDurationSec = swap;
    }
    _notify();
    await _save();
  }

  Future<void> setAllowUnknownDuration(bool v) async {
    allowUnknownDuration = v;
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Length sheet, applied at once: a window at both
  /// rails is "Any", which is the filter switched off.
  Future<void> setDurationFilter(
      {required int minSec,
      required int maxSec,
      required bool allowUnknown}) async {
    minDurationSec = minSec.clamp(durationFloorSec, durationCeilSec);
    // 0 is no maximum, as on the sheet's wheel.
    maxDurationSec = maxSec <= durationFloorSec
        ? durationCeilSec
        : maxSec.clamp(durationFloorSec, durationCeilSec);
    if (minDurationSec > maxDurationSec) {
      final swap = minDurationSec;
      minDurationSec = maxDurationSec;
      maxDurationSec = swap;
    }
    durationFilterEnabled =
        minDurationSec > durationFloorSec || maxDurationSec < durationCeilSec;
    allowUnknownDuration = allowUnknown;
    _notify();
    await _save();
  }

  /// The bounds actually worth sending. A rail means "unbounded", so it is
  /// omitted; the server treats a missing bound as no constraint on that side.
  /// Null when the window is wide open, which is the cue to send nothing at
  /// all — including allowUnknownDuration, which the server no-ops without a
  /// window to apply it to.
  ({int? min, int? max})? get activeDurationBounds {
    if (!durationFilterEnabled) return null;
    final min = minDurationSec > durationFloorSec ? minDurationSec : null;
    final max = maxDurationSec > durationFloorSec &&
            maxDurationSec < durationCeilSec
        ? maxDurationSec
        : null;
    if (min == null && max == null) return null;
    return (min: min, max: max);
  }

  // --- Mood ---

  Future<void> setMoodFilterEnabled(bool v) async {
    moodFilterEnabled = v;
    _notify();
    await _save();
  }

  Future<void> setMoodFilter(MoodFilter f) async {
    moodFilter = f;
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Mood sheet: nothing chosen is the filter off.
  Future<void> setMood(MoodFilter f) async {
    moodFilter = f;
    moodFilterEnabled = !f.isEmpty;
    _notify();
    await _save();
  }

  /// The mood actually worth sending: null while switched off, or on with
  /// nothing chosen — the cue to send no `moods` key at all.
  MoodFilter? get activeMoodFilter =>
      moodFilterEnabled && !moodFilter.isEmpty ? moodFilter : null;

  // --- Keyword filter ---

  Future<void> setKeywordFilterEnabled(bool v) async {
    keywordFilterEnabled = v;
    _notify();
    await _save();
  }

  Future<void> addKeyword(String word) async {
    final trimmed = word.trim();
    if (trimmed.isEmpty) return;
    if (keywordFilterWords.contains(trimmed)) return;
    if (keywordFilterWords.length >= maxKeywords) return;
    keywordFilterWords.add(trimmed);
    _notify();
    await _save();
  }

  Future<void> removeKeyword(String word) async {
    keywordFilterWords.remove(word);
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Skip words sheet: the whole list at once, case-
  /// insensitively unique and capped like [addKeyword]; an empty list is the
  /// filter off.
  Future<void> setKeywords(List<String> words) async {
    final seen = <String>{};
    keywordFilterWords = [
      for (final w in words.map((w) => w.trim()))
        if (w.isNotEmpty && seen.add(w.toLowerCase())) w,
    ].take(maxKeywords).toList();
    keywordFilterEnabled = keywordFilterWords.isNotEmpty;
    _notify();
    await _save();
  }

  /// The Auto DJ constraints that describe the LIBRARY rather than the
  /// session: excluded vpaths, minimum rating, genre, track length, mood.
  ///
  /// Shared by the DJ's own picks and by the "Surprise me" opening track so
  /// the two cannot drift. They had: the opener sent only vpaths and rating,
  /// so a genre blacklist or a track-length window was silently skipped for
  /// track one and honoured from track two onward. Anything added here now
  /// reaches both.
  ///
  /// Deliberately EXCLUDES BPM continuity, harmonic mixing and sonic
  /// similarity. Each of those keys off a currently playing track or a locked
  /// anchor, and the caller that needs this most — a cold start on an empty
  /// queue — has neither.
  Map<String, dynamic> libraryFilters(Server server) {
    final out = <String, dynamic>{};
    final ignoreVPaths = <String>[
      for (final e in server.autoDJPaths.entries)
        if (e.value == false) e.key,
    ];
    if (ignoreVPaths.isNotEmpty) out['ignoreVPaths'] = ignoreVPaths;
    // Ratings are per-user; a peer is reached with a key (or a guest token)
    // that has none, and the server skips the clause for such a caller.
    if (server.autoDJminRating != null && !server.isFederated) {
      out['minRating'] = server.autoDJminRating;
    }
    if (server.autoDJGenreEnabled && server.autoDJGenres.isNotEmpty) {
      out['genres'] = server.autoDJGenres;
      out['genreMode'] = server.autoDJGenreMode;
      final source = server.autoDJGenreSource.apiValue;
      if (source != null) out['genreSource'] = source;
    }
    final bounds = activeDurationBounds;
    if (bounds != null) {
      if (bounds.min != null) out['minDuration'] = bounds.min;
      if (bounds.max != null) out['maxDuration'] = bounds.max;
      if (allowUnknownDuration) out['allowUnknownDuration'] = true;
    }
    // Only to a server that says it can filter by mood: the route refuses an
    // unknown key, and the flag is off for a peer, whose flags the app cannot
    // read (the rule Rated, Recent and Discover follow too).
    final mood = activeMoodFilter;
    if (mood != null && server.moodFiltersAvailable == true) {
      out['moods'] = mood.toJson();
    }
    return out;
  }

  // --- Genre filter migration (global -> per-server) ---

  /// Copy a pre-move global genre filter onto [servers], once.
  ///
  /// It goes onto EVERY server rather than a chosen one: globally it applied
  /// to whichever server the DJ happened to run on, so writing it everywhere
  /// is what actually preserves the behaviour the user had. A server that
  /// already carries its own genre list is left alone.
  ///
  /// No-ops when there is nothing to migrate, and — importantly — when
  /// [servers] is empty: the values stay in the file for a later launch
  /// rather than being dropped on a boot that raced the server list.
  /// [persistServers] must write the server list to disk — the caller owns
  /// that, so this stays free of ServerManager.
  Future<void> migrateGenreFilterToServers(
      List<Server> servers, Future<void> Function() persistServers) async {
    final values = _legacyGenreValues;
    if (values == null) return;
    if (servers.isEmpty) return;

    for (final s in servers) {
      if (s.autoDJGenres.isNotEmpty) continue;
      s.autoDJGenres = List<String>.from(values.take(maxGenres));
      s.autoDJGenreMode = _legacyGenreMode ?? 'whitelist';
      s.autoDJGenreEnabled = _legacyGenreEnabled ?? false;
    }

    // Order matters, and getting it wrong loses the filter outright: the new
    // home has to be on disk BEFORE the old one is cleared. Writing auto_dj
    // first would mean a failed or interrupted server write left the values
    // in neither file.
    await persistServers();

    _legacyGenreEnabled = null;
    _legacyGenreMode = null;
    _legacyGenreValues = null;
    _notify();
    await _save();
  }

  // --- BPM continuity & harmonic mixing ---

  Future<void> setBpmContinuityEnabled(bool v) async {
    bpmContinuityEnabled = v;
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Tempo sheet, applied at once.
  Future<void> setTempo({required bool enabled, required int tolerance}) async {
    bpmContinuityEnabled = enabled;
    bpmTolerance = tolerance.clamp(1, 20);
    _notify();
    await _save();
  }

  Future<void> setBpmTolerance(int v) async {
    bpmTolerance = v.clamp(1, 20);
    _notify();
    await _save();
  }

  // --- Songs per fetch ---

  Future<void> setSongsPerFetch(int v) async {
    songsPerFetch = v.clamp(1, maxSongsPerFetch);
    _notify();
    await _save();
  }

  /// The batch size as request fields — `limit`, when it changes anything.
  /// At 1 the key is left off: that is the pre-batch wire shape, and there is
  /// nothing for a server without the key to reject. Deliberately NOT part of
  /// [libraryFilters]: the "Surprise me" opener wants exactly one song.
  Map<String, dynamic> get batchParams =>
      songsPerFetch > 1 ? {'limit': songsPerFetch} : const {};

  Future<void> setHarmonicMixingEnabled(bool v) async {
    harmonicMixingEnabled = v;
    _notify();
    await _save();
  }

  Future<void> setSonicSimilarityEnabled(bool v) async {
    sonicSimilarityEnabled = v;
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Sonic similarity sheet, applied at once. The mode
  /// is not part of it: the Seeds page owns Drift | Stay close and changes it
  /// through [setSonicAnchorMode], so a sheet left open across a change there
  /// cannot put the old mode back on Done.
  Future<void> setSonic(
      {required bool enabled, required double minSimilarity}) async {
    sonicSimilarityEnabled = enabled;
    sonicMinSimilarity = minSimilarity.clamp(0.0, 1.0);
    _notify();
    await _save();
  }

  Future<void> setSonicMinSimilarity(double v) async {
    sonicMinSimilarity = v.clamp(0.0, 1.0);
    _notify();
    await _save();
  }

  /// Drift | Stay close, and the one way the mode changes. The Seeds page
  /// calls it through the audio handler's setSeedMode, which also freezes or
  /// thaws the session's seeds to match.
  Future<void> setSonicAnchorMode(SonicAnchorMode v) async {
    sonicAnchorMode = v;
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Learn from skips switch, applied at once.
  Future<void> setLearnFromSkips(bool v) async {
    if (learnFromSkips == v) return;
    learnFromSkips = v;
    _notify();
    await _save();
  }

  // --- Mix in ---

  /// A stored or chosen mix-in weight on the slider's steps: 0.05 to 1 in
  /// steps of 0.05. Anything that isn't a finite number is the default.
  static double snapMixInWeight(dynamic raw) {
    if (raw is! num || !raw.isFinite) return defaultMixInWeight;
    final steps = (raw.toDouble() * 20).round().clamp(1, 20);
    return steps / 20;
  }

  /// The Auto DJ screen's Frequently played sheet, and quick config's switch
  /// and weight slider, applied at once.
  Future<void> setMixFrequentlyPlayed(
      {required bool enabled, required double weight}) async {
    mixFrequentlyPlayedEnabled = enabled;
    mixFrequentlyPlayedWeight = snapMixInWeight(weight);
    _notify();
    await _save();
  }

  /// The Auto DJ screen's Recently added sheet, and quick config's switch
  /// and weight slider, applied at once.
  Future<void> setMixRecentlyAdded(
      {required bool enabled, required double weight}) async {
    mixRecentlyAddedEnabled = enabled;
    mixRecentlyAddedWeight = snapMixInWeight(weight);
    _notify();
    await _save();
  }

  /// The mix-in keys of a pick's random-songs body for [server]: each one
  /// switched on, at its weight, when [server] takes them
  /// (Server.mixInUsable), else none. Each server of a session across
  /// several is judged on its own. Deliberately NOT part of [libraryFilters]:
  /// the "Surprise me" opener is one random song, not a session's mix.
  Map<String, dynamic> mixInWire(Server server) => mixInParams(server,
      frequentlyPlayed:
          mixFrequentlyPlayedEnabled ? mixFrequentlyPlayedWeight : null,
      recentlyAdded: mixRecentlyAddedEnabled ? mixRecentlyAddedWeight : null);

  /// The Seeds page's "Clear pins when the queue is cleared" checkbox,
  /// applied at once. See [clearPinsOnQueueClear].
  Future<void> setClearPinsOnQueueClear(bool v) async {
    if (clearPinsOnQueueClear == v) return;
    clearPinsOnQueueClear = v;
    _notify();
    await _save();
  }

  /// The seed rows auto_dj.json keeps, saved for the next launch (see
  /// [pinnedSeeds]), with when their lists froze ([frozenAt], null in
  /// Drift; see [seedsFrozenAt]): always the two from one view, so the file
  /// agrees with itself. The audio handler calls this when what the file
  /// keeps changes. No notify: the Seeds page follows the handler's seeds
  /// stream already, and a tick here would rebuild the Auto DJ screen on
  /// every pin. Nothing is written when there were no rows and there are
  /// none.
  Future<void> setPinnedSeeds(List<StoredSeed> rows,
      {DateTime? frozenAt}) async {
    if (rows.isEmpty && pinnedSeeds.isEmpty) return;
    pinnedSeeds = List.unmodifiable(rows);
    seedsFrozenAt = frozenAt;
    await _save();
  }

  /// The one-shot opening song (see [sonicSeedPath]). [chosen]: the user
  /// chose it (Recently played, or a pick from the library), rather than
  /// Random drawing it.
  Future<void> setSonicSeed(
      {required String path,
      required String title,
      required String server,
      bool chosen = false}) async {
    final norm = path.startsWith('/') ? path.substring(1) : path;
    if (norm.isEmpty) return;
    sonicSeedPath = norm;
    sonicSeedTitle = title;
    sonicSeedServer = server;
    sonicSeedChosen = chosen;
    _notify();
    await _save();
  }

  Future<void> setEmptyQueueStart(EmptyQueueStart v) async {
    emptyQueueStart = v;
    _notify();
    await _save();
  }

  Future<void> clearSonicSeed() async {
    // No-op when nothing is stored: the seed is one-shot and this runs on
    // every queue clear (see AudioPlayerHandler._doClearPlaylist), so an
    // unconditional body would rewrite auto_dj.json and rebuild the Auto DJ
    // screen on each clear for nothing.
    if (sonicSeedPath == null &&
        sonicSeedTitle == null &&
        sonicSeedServer == null &&
        !sonicSeedChosen) {
      return;
    }
    sonicSeedPath = null;
    sonicSeedTitle = null;
    sonicSeedServer = null;
    sonicSeedChosen = false;
    _notify();
    await _save();
  }

  // Returns true if the song should be skipped per the client-side
  // keyword filter. Matches webapp behaviour: checks title/artist/
  // album/filepath joined and lowercased against the keyword list.
  bool isKeywordBlocked(Map<String, dynamic> song) {
    if (!keywordFilterEnabled || keywordFilterWords.isEmpty) return false;
    final meta = (song['metadata'] as Map?) ?? const {};
    final haystack = [
      meta['title'] ?? '',
      meta['artist'] ?? '',
      meta['album'] ?? '',
      song['filepath'] ?? '',
    ].join(' ').toLowerCase();
    for (final word in keywordFilterWords) {
      if (haystack.contains(word.toLowerCase())) return true;
    }
    return false;
  }

  void dispose() {
    _changeStream.close();
  }
}
