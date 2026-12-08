import 'dart:convert';
import 'dart:io' show sleep;

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'models.dart';
import 'schema.dart';

/// The local library index — one SQLite file per device, every table scoped
/// by `server` (the app's `Server.localname`). Synchronous: every call is a
/// handful of indexed statements; the heavy writers (a manifest page, an
/// import walk) wrap themselves in one transaction and are meant to run on
/// a background isolate with their own [LibraryIndex.open].
class LibraryIndex {
  final Database _db;

  LibraryIndex._(this._db);

  /// Opens (creating and migrating as needed) the index at [path]. WAL so a
  /// reader on the UI isolate never waits for a writer on a sync isolate;
  /// two writers wait for each other instead of failing ([_patiently]).
  static LibraryIndex open(String path) => _init(sqlite3.open(path));

  /// A throwaway in-memory index (tests).
  static LibraryIndex inMemory() => _init(sqlite3.openInMemory());

  static LibraryIndex _init(Database db) {
    // The waiting for another connection's write is done here, not by
    // SQLite — see [_patiently].
    db.execute('PRAGMA busy_timeout = 0');
    _patiently(() => db.execute('PRAGMA journal_mode = WAL'));
    db.execute('PRAGMA foreign_keys = ON');
    _patiently(() => migrate(db));
    return LibraryIndex._(db);
  }

  /// How long a statement waits for another connection to finish writing
  /// before it gives up with SQLITE_BUSY. (Not a constant so that a test of
  /// the giving up does not take this long.)
  static Duration busyWait = const Duration(seconds: 5);

  /// Runs [step] — a statement that needs the write lock — again while
  /// another connection holds it, a millisecond apart, for up to
  /// [busyWait].
  ///
  /// SQLite's own `busy_timeout` does the same with pauses that grow to a
  /// tenth of a second, and the lock goes to whoever asks first, not to
  /// whoever waited longest: a connection writing batch after batch
  /// ([inBatches]) has it back within microseconds of letting go, and one
  /// that only looks now and then can find it taken for as long as the
  /// batches go on. Looking every millisecond, it gets in at the first
  /// pause between two of them.
  static T _patiently<T>(T Function() step) {
    Stopwatch? waited;
    while (true) {
      try {
        return step();
      } on SqliteException catch (e) {
        // SQLITE_BUSY — but not BUSY_SNAPSHOT, which no waiting clears.
        if (e.resultCode != 5 || e.extendedResultCode == 517) rethrow;
        waited ??= Stopwatch()..start();
        if (waited.elapsed >= busyWait) rethrow;
        sleep(const Duration(milliseconds: 1));
      }
    }
  }

  /// One write statement of its own, waiting its turn.
  void _exec(String sql, [List<Object?> parameters = const []]) =>
      _patiently(() => _db.execute(sql, parameters));

  /// Brings [db] to [kSchemaVersion]. An index written by a NEWER app is
  /// refused: guessing at unknown columns is how data gets corrupted.
  static void migrate(Database db) {
    final v = db.select('PRAGMA user_version').first.columnAt(0) as int;
    if (v > kSchemaVersion) {
      throw StateError('library index is schema v$v; this app knows v$kSchemaVersion');
    }
    if (v == kSchemaVersion) return;
    db.execute('BEGIN');
    try {
      for (final s in upgradeStatements(v)) {
        db.execute(s);
      }
      db.execute('PRAGMA user_version = $kSchemaVersion');
      db.execute('COMMIT');
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  void close() => _db.close();

  /// When set, the name of every call on THIS connection whose cost grows
  /// with the library (a whole-table read, a bulk write, an aggregate over
  /// every row) is appended to it. For the tests that keep such work off the
  /// UI isolate: the connection the UI holds must stay out of this list
  /// while a sync runs on a worker with a connection of its own.
  List<String>? bulkTrace;

  void _bulk(String call) => bulkTrace?.add(call);

  /// Runs [fn] in one write transaction; rolls back on throw.
  T transaction<T>(T Function() fn) {
    _patiently(() => _db.execute('BEGIN IMMEDIATE'));
    try {
      final out = fn();
      _db.execute('COMMIT');
      return out;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  /// An event for every write THIS connection commits — a statement of its
  /// own, or a whole [transaction] — an event-loop turn after it. For the
  /// tests that hold a change of several rows to one commit: with a second
  /// connection reading, what lies between two commits is a state somebody
  /// can see.
  Stream<void> get commits => _db.commits;

  /// Runs [read] — queries only — against ONE state of the index: nothing
  /// another connection commits meanwhile is seen by one of its queries and
  /// missed by another. For what is worked out from several tables that
  /// have to agree (a rule and the playlist it names).
  T snapshot<T>(T Function() read) {
    _db.execute('BEGIN');
    try {
      return read();
    } finally {
      _db.execute('COMMIT');
    }
  }

  /// Rows to a transaction in [inBatches], at most.
  static const int kBatch = 500;

  /// How long a transaction of [inBatches] goes on taking rows: on a slow
  /// device, or where rows are slow to write, a batch ends by the clock
  /// before it is full — so what another connection waits for is this
  /// long (and the row being written), not however long [kBatch] rows take.
  static const Duration kBatchTime = Duration(milliseconds: 40);

  /// How long [inBatches] lets go of the write lock between two batches:
  /// long enough for a connection that looks every millisecond
  /// ([_patiently]) to look at least once, however late its timer wakes it.
  static const Duration kBreath = Duration(milliseconds: 4);

  /// Applies [each] to every one of [items] — a bulk write — a batch to a
  /// transaction ([kBatch] rows or [kBatchTime], whichever comes first),
  /// letting go of the write lock for a moment ([kBreath]) between two of
  /// them: a connection that is waiting to write (the UI's, on a tap, while
  /// a sync runs on a worker) gets its turn after one batch, however long
  /// the whole takes.
  ///
  /// The whole therefore does not land as one. That is for writes which are
  /// fine as far as they got: the rows of a manifest page, walked again by
  /// the next run; a record every run sets right. With [whileTrue] — asked
  /// inside each transaction, before it writes — a batch and everything
  /// after it are dropped once the answer is no (what they were for is
  /// gone).
  void inBatches<T>(Iterable<T> items, void Function(T item) each,
      {bool Function()? whileTrue}) {
    final it = items.iterator;
    var more = it.moveNext();
    var first = true;
    while (more) {
      if (!first) sleep(kBreath);
      first = false;
      final go = transaction(() {
        if (whileTrue != null && !whileTrue()) return false;
        final held = Stopwatch()..start();
        for (var n = 0; more && n < kBatch && held.elapsed < kBatchTime; n++) {
          each(it.current);
          more = it.moveNext();
        }
        return true;
      });
      if (!go) return;
    }
  }

  // ── meta ──────────────────────────────────────────────────────────────

  String? meta(String server, String key) {
    final r = _db.select(
        'SELECT value FROM meta WHERE server = ? AND key = ?', [server, key]);
    return r.isEmpty ? null : r.first['value'] as String?;
  }

  void setMeta(String server, String key, String? value) => _exec(
      'INSERT INTO meta (server, key, value) VALUES (?, ?, ?) '
      'ON CONFLICT (server, key) DO UPDATE SET value = excluded.value',
      [server, key, value]);

  // ── remote tracks (the manifest) ──────────────────────────────────────

  /// Upserts one manifest page, stamping every row with [rev] so
  /// [pruneUnseen] can find what the server stopped listing. A path already
  /// held under a different id (the server deleted and re-added the file)
  /// is replaced, not duplicated.
  ///
  /// Written [inBatches], not as one transaction: a page does not need to
  /// be atomic — a walk that stops halfway never stores its revision, so
  /// the next run walks again.
  void upsertTracks(String server, Iterable<RemoteTrack> rows, String rev) {
    _bulk('upsertTracks');
    final evict = _db.prepare(
        'DELETE FROM remote_tracks WHERE server = ? AND path = ? AND id <> ?');
    final upsert = _db.prepare('''
      INSERT INTO remote_tracks (server, id, path, size, modified, hash, audio_hash,
        hash_v, album_id, artist_id, art, created_at, title, artist, album, track,
        disc, year, duration, format, genres, rating, has_lyrics, seen_rev)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT (server, id) DO UPDATE SET
        path = excluded.path, size = excluded.size, modified = excluded.modified,
        hash = excluded.hash, audio_hash = excluded.audio_hash, hash_v = excluded.hash_v,
        album_id = excluded.album_id, artist_id = excluded.artist_id, art = excluded.art,
        created_at = excluded.created_at, title = excluded.title, artist = excluded.artist,
        album = excluded.album, track = excluded.track, disc = excluded.disc,
        year = excluded.year, duration = excluded.duration, format = excluded.format,
        genres = excluded.genres, rating = excluded.rating,
        has_lyrics = excluded.has_lyrics, seen_rev = excluded.seen_rev
    ''');
    try {
      inBatches(rows, (t) {
        evict.execute([server, t.path, t.id]);
        upsert.execute([
          server, t.id, t.path, t.size, t.modified, t.hash, t.audioHash,
          t.hashV, t.albumId, t.artistId, t.art, t.createdAt, t.title,
          t.artist, t.album, t.track, t.disc, t.year, t.duration, t.format,
          jsonEncode(t.genres), t.rating, t.hasLyrics ? 1 : 0, rev,
        ]);
      });
    } finally {
      evict.close();
      upsert.close();
    }
  }

  /// Removes every row of [server] the manifest at [rev] did not list, and
  /// returns their paths — the mirror engine's deletion list.
  ///
  /// Found with a read and removed [inBatches]: most runs find nothing to
  /// remove, and then take no write lock at all. A row is removed by its
  /// path and only if it is still unlisted, so one that was listed again in
  /// between — or belongs to another server by then — stays.
  List<String> pruneUnseen(String server, String rev) {
    _bulk('pruneUnseen');
    final gone = [
      for (final r in _db.select(
          'SELECT path FROM remote_tracks WHERE server = ? '
          'AND (seen_rev IS NULL OR seen_rev <> ?)',
          [server, rev]))
        r['path'] as String
    ];
    if (gone.isEmpty) return gone;
    final del = _db.prepare('DELETE FROM remote_tracks WHERE server = ? '
        'AND path = ? AND (seen_rev IS NULL OR seen_rev <> ?)');
    try {
      inBatches(gone, (path) => del.execute([server, path, rev]));
    } finally {
      del.close();
    }
    return gone;
  }

  int remoteCount(String server) => _db.select(
      'SELECT COUNT(*) AS n FROM remote_tracks WHERE server = ?',
      [server]).first['n'] as int;

  RemoteTrack? remoteTrack(String server, String path) {
    final r = _db.select(
        'SELECT * FROM remote_tracks WHERE server = ? AND path = ?',
        [server, path]);
    return r.isEmpty ? null : RemoteTrack.fromRow(r.first);
  }

  List<RemoteTrack> remoteTracks(String server) {
    _bulk('remoteTracks');
    return [
      for (final r in _db.select(
          'SELECT * FROM remote_tracks WHERE server = ? ORDER BY id', [server]))
        RemoteTrack.fromRow(r)
    ];
  }

  // ── the small lists: albums / artists / genres / playlists / rated ─────

  void replaceAlbums(String server, Iterable<AlbumRow> albums) =>
      _replace(server, 'remote_albums', () {
        final ins = _db.prepare(
            'INSERT OR REPLACE INTO remote_albums (server, name, album_artist, year, art) '
            'VALUES (?, ?, ?, ?, ?)');
        try {
          for (final a in albums) {
            ins.execute([server, a.name, a.albumArtist, a.year, a.art]);
          }
        } finally {
          ins.close();
        }
      });

  void replaceArtists(String server, Iterable<String> names) =>
      _replace(server, 'remote_artists', () {
        final ins = _db.prepare(
            'INSERT OR REPLACE INTO remote_artists (server, name) VALUES (?, ?)');
        try {
          for (final n in names) {
            ins.execute([server, n]);
          }
        } finally {
          ins.close();
        }
      });

  void replaceGenres(String server, Map<String, int> counts) =>
      _replace(server, 'remote_genres', () {
        final ins = _db.prepare(
            'INSERT OR REPLACE INTO remote_genres (server, name, track_count) '
            'VALUES (?, ?, ?)');
        try {
          counts.forEach((n, c) => ins.execute([server, n, c]));
        } finally {
          ins.close();
        }
      });

  void replacePlaylists(String server, Iterable<PlaylistRow> playlists) =>
      transaction(() {
        _bulk('replace:remote_playlists');
        _exec(
            'DELETE FROM remote_playlist_items WHERE server = ?', [server]);
        _exec('DELETE FROM remote_playlists WHERE server = ?', [server]);
        final pl = _db.prepare(
            'INSERT INTO remote_playlists (server, id, name) VALUES (?, ?, ?)');
        final item = _db.prepare(
            'INSERT INTO remote_playlist_items (server, playlist_id, pos, path) '
            'VALUES (?, ?, ?, ?)');
        try {
          for (final p in playlists) {
            pl.execute([server, p.id, p.name]);
            for (var i = 0; i < p.paths.length; i++) {
              item.execute([server, p.id, i, p.paths[i]]);
            }
          }
        } finally {
          pl.close();
          item.close();
        }
      });

  void replaceRated(String server, Map<String, int> ratingByPath) =>
      _replace(server, 'remote_rated', () {
        final ins = _db.prepare(
            'INSERT OR REPLACE INTO remote_rated (server, path, rating) '
            'VALUES (?, ?, ?)');
        try {
          ratingByPath.forEach((p, r) => ins.execute([server, p, r]));
        } finally {
          ins.close();
        }
      });

  void _replace(String server, String table, void Function() fill) {
    _bulk('replace:$table');
    transaction(() {
      _exec('DELETE FROM $table WHERE server = ?', [server]);
      fill();
    });
  }

  // ── local files ───────────────────────────────────────────────────────

  LocalFile? localFile(String server, String path,
      {String quality = 'original'}) {
    final r = _db.select(
        'SELECT * FROM local_files WHERE server = ? AND path = ? AND quality = ?',
        [server, path, quality]);
    return r.isEmpty ? null : LocalFile.fromRow(r.first);
  }

  /// Rows for [paths], keyed by path. Chunked so a whole-album or
  /// whole-listing lookup never trips SQLite's bound-variable limit.
  Map<String, LocalFile> localFiles(String server, Iterable<String> paths,
      {String quality = 'original'}) {
    final out = <String, LocalFile>{};
    final list = paths.toList();
    const chunk = 500;
    for (var i = 0; i < list.length; i += chunk) {
      final part = list.sublist(i, i + chunk > list.length ? list.length : i + chunk);
      final marks = List.filled(part.length, '?').join(',');
      for (final r in _db.select(
          'SELECT * FROM local_files WHERE server = ? AND quality = ? '
          'AND path IN ($marks)',
          [server, quality, ...part])) {
        out[r['path'] as String] = LocalFile.fromRow(r);
      }
    }
    return out;
  }

  /// `local_path` is stored normalised (`p.normalize`): the app builds
  /// download paths with '/' on every platform, so on Windows they arrive
  /// with mixed separators, and the prefix matches below need one form.
  void upsertLocal(LocalFile f) => _exec('''
      INSERT INTO local_files (server, path, quality, local_path, size, mtime, hash,
        state, origin, verified_at, error, tries, failed_as)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT (server, path, quality) DO UPDATE SET
        local_path = excluded.local_path, size = excluded.size, mtime = excluded.mtime,
        hash = excluded.hash, state = excluded.state, origin = excluded.origin,
        verified_at = excluded.verified_at, error = excluded.error,
        tries = excluded.tries, failed_as = excluded.failed_as
      ''', [
        f.server, f.path, f.quality, p.normalize(f.localPath), f.size, f.mtime,
        f.hash, f.state, f.origin, f.verifiedAt, f.error, f.tries, f.failedAs,
      ]);

  /// Adds one failed run to each of [missed] — a copy by its path and
  /// quality, with the server's file as it was when its fetch failed
  /// ([RemoteTrack.version]). A copy that failed before as that same file
  /// counts one more; one that failed as another, or was already given up
  /// on and failed its second chance, starts over at one. Whatever row is
  /// there carries the count: a failed one, or the copy a replace did not
  /// get to replace.
  void countFailures(String server,
      Iterable<({String path, String quality, String version})> missed,
      {required int giveUpAfter}) {
    final count = _db.prepare('''
      UPDATE local_files SET
        tries = CASE WHEN failed_as = ? AND tries < ? THEN tries + 1 ELSE 1 END,
        failed_as = ?
      WHERE server = ? AND path = ? AND quality = ?''');
    try {
      inBatches(
          missed,
          (m) => count.execute(
              [m.version, giveUpAfter, m.version, server, m.path, m.quality]));
    } finally {
      count.close();
    }
  }

  /// Lets the copies in [files] start over: the failed runs counted against
  /// each ([LocalFile.tries]) are forgotten, so it is asked for again until
  /// that many more have failed. What a run the user asked for by hand does
  /// for the copies that had been given up on — written here, before any
  /// transfer, so the try is theirs even when that run cannot make it (its
  /// transfers held back for Wi-Fi, the server with no room to transcode,
  /// a stop).
  void forgive(String server, Iterable<({String path, String quality})> files) {
    final clear = _db.prepare(
        'UPDATE local_files SET tries = 0 WHERE server = ? AND path = ? AND quality = ?');
    try {
      inBatches(files, (f) => clear.execute([server, f.path, f.quality]));
    } finally {
      clear.close();
    }
  }

  /// Batched [upsertLocal] in one transaction.
  void upsertLocals(Iterable<LocalFile> files) {
    _bulk('upsertLocals');
    transaction(() => files.forEach(upsertLocal));
  }

  /// Bulk insert that leaves existing rows untouched — for the import
  /// walk, which must never re-label a row a completed download or the old
  /// auto-download ledger already wrote. Written [inBatches]: the walk runs
  /// on a worker while the app starts, and a first import can be every
  /// download there is.
  void insertLocalsIfAbsent(Iterable<LocalFile> files) {
    _bulk('insertLocalsIfAbsent');
    final ins = _db.prepare('''
      INSERT OR IGNORE INTO local_files (server, path, quality, local_path,
        size, mtime, hash, state, origin, verified_at, error)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''');
    try {
      inBatches(
          files,
          (f) => ins.execute([
                f.server, f.path, f.quality, p.normalize(f.localPath), f.size,
                f.mtime, f.hash, f.state, f.origin, f.verifiedAt, f.error,
              ]));
    } finally {
      ins.close();
    }
  }

  /// Where each original-quality copy of [server] is recorded to be, by
  /// data path — what a walk of the download tree is compared with.
  Map<String, String> localPaths(String server) {
    _bulk('localPaths');
    return {
      for (final r in _db.select(
          'SELECT path, local_path FROM local_files WHERE server = ? '
          "AND quality = 'original'",
          [server]))
        r['path'] as String: r['local_path'] as String
    };
  }

  /// Every local-copy row of [server] — the planner's input.
  List<LocalFile> localFilesAll(String server) {
    _bulk('localFilesAll');
    return [
      for (final r in _db.select(
          'SELECT * FROM local_files WHERE server = ? ORDER BY path', [server]))
        LocalFile.fromRow(r)
    ];
  }

  void markState(String server, String path, String state,
          {String quality = 'original', String? error}) =>
      _exec(
          'UPDATE local_files SET state = ?, error = ? '
          'WHERE server = ? AND path = ? AND quality = ?',
          [state, error, server, path, quality]);

  /// Points a row at [localPath] — where its file is now that the download
  /// location (or, on iOS, the app's container) moved.
  void relocateLocal(String server, String path, String localPath,
          {String quality = 'original'}) =>
      _exec(
          'UPDATE local_files SET local_path = ? '
          'WHERE server = ? AND path = ? AND quality = ?',
          [p.normalize(localPath), server, path, quality]);

  void removeLocal(String server, String path, {String quality = 'original'}) =>
      _exec(
          'DELETE FROM local_files WHERE server = ? AND path = ? AND quality = ?',
          [server, path, quality]);

  /// Re-labels who owns a copy — e.g. an auto-cached track the user then
  /// downloaded explicitly becomes `manual` and can no longer be evicted.
  /// With [ifOrigin], only rows currently of that origin change.
  void setOrigin(String server, String path, String origin,
          {String? ifOrigin, String quality = 'original'}) =>
      _exec(
          'UPDATE local_files SET origin = ? WHERE server = ? AND path = ? '
          'AND quality = ? AND (? IS NULL OR origin = ?)',
          [origin, server, path, quality, ifOrigin, ifOrigin]);

  /// Forgets the row whose on-disk file is [localPath] (a user deleted it).
  /// [server] null = whichever server it belonged to.
  void removeLocalByLocalPath(String? server, String localPath) => _exec(
      'DELETE FROM local_files WHERE (? IS NULL OR server = ?) AND local_path = ?',
      [server, server, p.normalize(localPath)]);

  /// Forgets every row whose file lives under [dirPath] (a folder was
  /// deleted). Prefix-matched on the stored (normalised) absolute path.
  void removeLocalUnder(String? server, String dirPath) {
    final base = p.normalize(dirPath);
    final sep = base.endsWith('/') || base.endsWith('\\') ? '' : p.separator;
    final prefix = '$base$sep';
    _exec(
        'DELETE FROM local_files WHERE (? IS NULL OR server = ?) '
        'AND substr(local_path, 1, ?) = ?',
        [server, server, _chars(prefix), prefix]);
  }

  /// The length SQLite's `substr` counts in: characters (code points), not
  /// the UTF-16 units of [String.length] — they differ for an emoji or any
  /// other character outside the basic plane, and a prefix measured the
  /// Dart way then matches nothing.
  static int _chars(String s) => s.runes.length;

  int localCount(String server, {String? origin, String? state}) {
    _bulk('localCount');
    return _db.select(
        'SELECT COUNT(*) AS n FROM local_files WHERE server = ? '
        'AND (? IS NULL OR origin = ?) AND (? IS NULL OR state = ?)',
        [server, origin, origin, state, state]).first['n'] as int;
  }

  /// Bytes on disk for [server]'s rows (by [origin] when given), from the
  /// sizes recorded at verification time.
  int localBytes(String server, {String? origin}) {
    _bulk('localBytes');
    return _db.select(
        'SELECT COALESCE(SUM(size), 0) AS b FROM local_files WHERE server = ? '
        "AND state = 'ok' AND (? IS NULL OR origin = ?)",
        [server, origin, origin]).first['b'] as int;
  }

  /// Rows whose last transfer failed, with their error, for the status
  /// screen.
  List<LocalFile> localFailed(String server) => [
        for (final r in _db.select(
            "SELECT * FROM local_files WHERE server = ? AND state = 'failed' "
            'ORDER BY path',
            [server]))
          LocalFile.fromRow(r)
      ];

  /// Rows of [origin] — one server's, or every server's with null — oldest
  /// first by verification time: the keep-queue-offline eviction order (A8).
  List<LocalFile> localByOrigin(String? server, String origin) => [
        for (final r in _db.select(
            'SELECT * FROM local_files WHERE (? IS NULL OR server = ?) '
            'AND origin = ? ORDER BY verified_at, rowid',
            [server, server, origin]))
          LocalFile.fromRow(r)
      ];

  /// The transcoded tiers [server] has a usable copy in — what playback
  /// may fall back to when there is no original.
  List<String> qualities(String server) {
    _bulk('qualities');
    return [
      for (final r in _db.select(
          'SELECT DISTINCT quality FROM local_files WHERE server = ? '
          "AND quality != 'original' AND state = 'ok' ORDER BY quality",
          [server]))
        r['quality'] as String
    ];
  }

  // ── subscriptions (what to keep) ──────────────────────────────────────

  List<Subscription> subscriptionsFor(String server) => [
        for (final r in _db.select(
            'SELECT * FROM subscriptions WHERE server = ? ORDER BY id', [server]))
          Subscription.fromRow(r)
      ];

  /// Adds (or re-enables) a rule and returns its id.
  int addSubscription(Subscription s) {
    _exec('''
      INSERT INTO subscriptions (server, kind, key, quality, wifi_only, enabled)
      VALUES (?, ?, ?, ?, ?, 1)
      ON CONFLICT (server, kind, key, quality) DO UPDATE SET
        wifi_only = excluded.wifi_only, enabled = 1
      ''', [s.server, s.kind, s.key, s.quality, s.wifiOnly ? 1 : 0]);
    return _db.select(
        'SELECT id FROM subscriptions WHERE server = ? AND kind = ? AND key = ? '
        'AND quality = ?',
        [s.server, s.kind, s.key, s.quality]).first['id'] as int;
  }

  void removeSubscription(int id) =>
      _exec('DELETE FROM subscriptions WHERE id = ?', [id]);

  /// Brings the required-by edges of one rule in line with [paths] after
  /// expansion. Only the difference is written: a run that changes nothing
  /// — nearly every run — reads the edges and writes none, where rewriting
  /// them all was the largest single write of a run. What there is to write
  /// — every edge, the first time a whole library is pinned — goes
  /// [inBatches]: the edges are a record of the expansion, set right again
  /// by every run, and need not land as one.
  ///
  /// The rule may be gone by the time its edges are written — removed
  /// through another connection since the caller read it. Nothing is
  /// written then: its edges went with it. An id alone does not say so (a
  /// rule added since can have been given the same one), so a caller that
  /// read the rule a while ago passes it as [rule], and the edges are only
  /// written while that id is still that rule.
  void setSubscriptionFiles(int id, String server, Iterable<String> paths,
      {Subscription? rule}) {
    _bulk('setSubscriptionFiles');
    final want = paths is Set<String> ? paths : paths.toSet();
    final have = {
      for (final r in _db.select(
          'SELECT path FROM subscription_files '
          'WHERE subscription_id = ? AND server = ?',
          [id, server]))
        r['path'] as String
    };
    // (path, whether it is one to add): what goes first, then what comes.
    final changes = [
      for (final p in have)
        if (!want.contains(p)) (p, false),
      for (final p in want)
        if (!have.contains(p)) (p, true),
    ];
    if (changes.isEmpty) return;
    bool stillThere() => _db.select(
        'SELECT 1 FROM subscriptions WHERE id = ? AND (? IS NULL OR '
        '(server = ? AND kind = ? AND key = ? AND quality = ?))',
        [id, rule?.server, rule?.server, rule?.kind, rule?.key, rule?.quality],
      ).isNotEmpty;

    // By the whole key: without the server, each delete would walk every
    // edge of the rule.
    final del = _db.prepare('DELETE FROM subscription_files '
        'WHERE subscription_id = ? AND server = ? AND path = ?');
    final ins = _db.prepare(
        'INSERT OR IGNORE INTO subscription_files (subscription_id, server, path) '
        'VALUES (?, ?, ?)');
    try {
      inBatches(changes, (c) => (c.$2 ? ins : del).execute([id, server, c.$1]),
          whileTrue: stillThere);
    } finally {
      del.close();
      ins.close();
    }
  }

  /// How many enabled rules still pin [path] — zero means the mirror may
  /// let it go.
  int requiredBy(String server, String path) => _db.select(
      'SELECT COUNT(*) AS n FROM subscription_files sf '
      'JOIN subscriptions s ON s.id = sf.subscription_id '
      'WHERE sf.server = ? AND sf.path = ? AND s.enabled = 1',
      [server, path]).first['n'] as int;

  /// Every path some enabled rule pins.
  Set<String> wantedPaths(String server) => {
        for (final r in _db.select(
            'SELECT DISTINCT sf.path FROM subscription_files sf '
            'JOIN subscriptions s ON s.id = sf.subscription_id '
            'WHERE sf.server = ? AND s.enabled = 1',
            [server]))
          r['path'] as String
      };

  // ── runs ──────────────────────────────────────────────────────────────

  int recordRun(SyncRun r) {
    _exec('''
      INSERT INTO sync_runs (server, started, finished, trigger, downloaded, replaced,
        renamed, trashed, unchanged, failed, conflicts, bytes, error)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
      r.server, r.started, r.finished, r.trigger, r.downloaded, r.replaced,
      r.renamed, r.trashed, r.unchanged, r.failed, r.conflicts, r.bytes, r.error,
    ]);
    return _db.lastInsertRowId;
  }

  SyncRun? lastRun(String server) {
    final r = _db.select(
        'SELECT * FROM sync_runs WHERE server = ? ORDER BY started DESC, id DESC LIMIT 1',
        [server]);
    return r.isEmpty ? null : SyncRun.fromRow(r.first);
  }

  // ── offline browse ────────────────────────────────────────────────────

  /// SQL: the `remote_tracks` row aliased [t] has a usable copy on this
  /// device, at any quality — the offline browser's filter (`localOnly`).
  static String _hasCopy(String t) =>
      'EXISTS (SELECT 1 FROM local_files lf WHERE lf.server = $t.server '
      "AND lf.path = $t.path AND lf.state = 'ok')";

  /// Whether the offline browser has anything to show for [server]: a track
  /// the manifest lists with a usable copy on this device. Asked from the
  /// local side, so it is quick with nothing downloaded and with everything.
  bool hasOfflineTracks(String server) =>
      _db.select(
          'SELECT EXISTS (SELECT 1 FROM local_files lf '
          'JOIN remote_tracks rt ON rt.server = lf.server AND rt.path = lf.path '
          "WHERE lf.server = ? AND lf.state = 'ok') AS n",
          [server]).first['n'] ==
      1;

  List<AlbumRow> albums(String server, {bool localOnly = false}) => [
        for (final r in _db.select(
            localOnly
                ? 'SELECT rt.album AS name, ra.album_artist, ra.year, '
                    'COALESCE(ra.art, MIN(rt.art)) AS art FROM remote_tracks rt '
                    'LEFT JOIN remote_albums ra ON ra.server = rt.server '
                    'AND ra.name = rt.album '
                    'WHERE rt.server = ? AND rt.album IS NOT NULL '
                    'AND ${_hasCopy('rt')} '
                    'GROUP BY rt.album ORDER BY rt.album COLLATE NOCASE'
                : 'SELECT * FROM remote_albums WHERE server = ? '
                    'ORDER BY name COLLATE NOCASE',
            [server]))
          AlbumRow.fromRow(r)
      ];

  List<String> artists(String server, {bool localOnly = false}) => [
        for (final r in _db.select(
            localOnly
                ? 'SELECT DISTINCT rt.artist AS name FROM remote_tracks rt '
                    "WHERE rt.server = ? AND rt.artist IS NOT NULL AND rt.artist != '' "
                    'AND ${_hasCopy('rt')} ORDER BY name COLLATE NOCASE'
                : 'SELECT name FROM remote_artists WHERE server = ? '
                    'ORDER BY name COLLATE NOCASE',
            [server]))
          r['name'] as String
      ];

  /// Albums credited to [artist]: as the album artist, or holding a track
  /// by them — close to `db/artists-albums`, which unions the same sources.
  List<AlbumRow> artistAlbums(String server, String artist,
          {bool localOnly = false}) =>
      [
        for (final r in _db.select(
            'SELECT ra.* FROM remote_albums ra WHERE ra.server = ? '
            'AND (ra.album_artist = ? '
            'OR ra.name IN (SELECT album FROM remote_tracks WHERE server = ? '
            'AND artist = ? AND album IS NOT NULL)) '
            '${localOnly ? 'AND EXISTS (SELECT 1 FROM remote_tracks rt '
                'WHERE rt.server = ra.server AND rt.album = ra.name '
                'AND ${_hasCopy('rt')}) ' : ''}'
            'ORDER BY ra.year, ra.name COLLATE NOCASE',
            [server, artist, server, artist]))
          AlbumRow.fromRow(r)
      ];

  /// One level of the library as a folder tree: the sub-folders and the
  /// tracks directly under [dir] (a data path such as `/music/Artist`; `/`
  /// lists the libraries). Derived from the paths alone, so it works for
  /// every server the manifest has been pulled for.
  ({List<String> dirs, List<RemoteTrack> files}) directoryListing(
      String server, String dir,
      {bool localOnly = false}) {
    final prefix = dir.endsWith('/') ? dir : '$dir/';
    final n = prefix.length;
    final dirs = <String>{};
    final files = <RemoteTrack>[];
    // Prefix by substr, not LIKE: paths may contain '%' and '_'. substr
    // takes the length in characters ([_chars]); the Dart substring below
    // takes it in UTF-16 units.
    for (final r in _db.select(
        'SELECT rt.* FROM remote_tracks rt WHERE rt.server = ? '
        'AND substr(rt.path, 1, ?) = ? '
        '${localOnly ? 'AND ${_hasCopy('rt')} ' : ''}'
        'ORDER BY rt.path',
        [server, _chars(prefix), prefix])) {
      final rest = (r['path'] as String).substring(n);
      final slash = rest.indexOf('/');
      if (slash < 0) {
        files.add(RemoteTrack.fromRow(r));
      } else {
        dirs.add(rest.substring(0, slash));
      }
    }
    return (dirs: dirs.toList(), files: files);
  }

  /// Every track under [dir], in path order (the folder "play / download
  /// all" listing).
  List<RemoteTrack> tracksUnder(String server, String dir,
      {bool localOnly = false}) {
    final prefix = dir.endsWith('/') ? dir : '$dir/';
    return [
      for (final r in _db.select(
          'SELECT rt.* FROM remote_tracks rt WHERE rt.server = ? '
          'AND substr(rt.path, 1, ?) = ? '
          '${localOnly ? 'AND ${_hasCopy('rt')} ' : ''}'
          'ORDER BY rt.path',
          [server, _chars(prefix), prefix]))
        RemoteTrack.fromRow(r)
    ];
  }

  /// Tracks of the album named [album], in disc / track / path order — the
  /// same identity `db/album-songs` uses.
  List<RemoteTrack> albumSongs(String server, String album,
          {bool localOnly = false}) =>
      [
        for (final r in _db.select(
            'SELECT rt.* FROM remote_tracks rt WHERE rt.server = ? AND rt.album = ? '
            '${localOnly ? 'AND ${_hasCopy('rt')} ' : ''}'
            'ORDER BY rt.disc, rt.track, rt.path',
            [server, album]))
          RemoteTrack.fromRow(r)
      ];

  /// Prefix search over title / artist / album / path, best match first.
  /// Each whitespace-separated term must match; quotes in the input are
  /// escaped, never interpreted.
  List<RemoteTrack> search(String server, String query,
      {int limit = 50, bool localOnly = false}) {
    final q = ftsQuery(query);
    if (q.isEmpty) return const [];
    return [
      for (final r in _db.select(
          'SELECT rt.* FROM tracks_fts f '
          'JOIN remote_tracks rt ON rt.rt_id = f.rowid '
          'WHERE tracks_fts MATCH ? AND rt.server = ? '
          '${localOnly ? 'AND ${_hasCopy('rt')} ' : ''}'
          'ORDER BY f.rank LIMIT ?',
          [q, server, limit]))
        RemoteTrack.fromRow(r)
    ];
  }

  /// The FTS5 MATCH expression for a user query: every term quoted (so FTS
  /// syntax in the input is inert) and prefix-matched.
  static String ftsQuery(String raw) => raw
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .map((t) => '"${t.replaceAll('"', '""')}"*')
      .join(' ');

  // ── the other lists (A5) ──────────────────────────────────────────────

  List<GenreRow> genres(String server) => [
        for (final r in _db.select(
            'SELECT name, track_count FROM remote_genres WHERE server = ? '
            'ORDER BY name COLLATE NOCASE',
            [server]))
          GenreRow(
              name: r['name'] as String,
              trackCount: (r['track_count'] as int?) ?? 0)
      ];

  /// The playlists by name, without their tracks.
  /// SQL: the `remote_playlist_items` row aliased [i] names a file with a
  /// usable copy on this device.
  static String _slotHasCopy(String i) =>
      'EXISTS (SELECT 1 FROM local_files lf WHERE lf.server = $i.server '
      "AND lf.path = $i.path AND lf.state = 'ok')";

  /// With [localOnly], the playlists with a slot that can play here — and
  /// the ones with no slots at all: an empty playlist hides nothing, and
  /// one just created offline has to show up to be added to.
  List<PlaylistRow> playlists(String server, {bool localOnly = false}) => [
        for (final r in _db.select(
            'SELECT p.id, p.name FROM remote_playlists p WHERE p.server = ? '
            '${localOnly ? 'AND (EXISTS (SELECT 1 FROM remote_playlist_items i '
                'WHERE i.server = p.server AND i.playlist_id = p.id '
                'AND ${_slotHasCopy('i')}) '
                'OR NOT EXISTS (SELECT 1 FROM remote_playlist_items i '
                'WHERE i.server = p.server AND i.playlist_id = p.id)) ' : ''}'
            'ORDER BY p.name COLLATE NOCASE',
            [server]))
          PlaylistRow(id: r['id'] as String, name: r['name'] as String)
      ];

  /// The slots of playlist [id] in order, each with its track when the
  /// manifest knows the path — the shape `playlist/load` returns.
  List<PlaylistItem> playlistItems(String server, String id,
          {bool localOnly = false}) =>
      [
        for (final r in _db.select(
            'SELECT i.pos AS item_pos, i.path AS item_path, rt.* '
            'FROM remote_playlist_items i '
            'LEFT JOIN remote_tracks rt ON rt.server = i.server AND rt.path = i.path '
            'WHERE i.server = ? AND i.playlist_id = ? '
            '${localOnly ? 'AND ${_slotHasCopy('i')} ' : ''}'
            'ORDER BY i.pos',
            [server, id]))
          (
            pos: r['item_pos'] as int,
            path: r['item_path'] as String,
            track: r['rt_id'] == null ? null : RemoteTrack.fromRow(r),
          )
      ];

  /// The tracks the caller rated, best first — `db/rated`'s order. The
  /// rating comes from the rated list, which is fresher than the manifest's
  /// lite block.
  List<RemoteTrack> rated(String server, {bool localOnly = false}) => [
        for (final r in _db.select(
            'SELECT rt.*, rr.rating AS user_rating FROM remote_rated rr '
            'JOIN remote_tracks rt ON rt.server = rr.server AND rt.path = rr.path '
            'WHERE rr.server = ? AND rr.rating > 0 '
            '${localOnly ? 'AND ${_hasCopy('rt')} ' : ''}'
            'ORDER BY rr.rating DESC, rt.path',
            [server]))
          RemoteTrack.fromRow(r).withRating(r['user_rating'] as int?)
      ];

  /// The newest additions — `db/recent/added`'s order.
  List<RemoteTrack> recent(String server,
          {int limit = 100, bool localOnly = false}) =>
      [
        for (final r in _db.select(
            'SELECT rt.* FROM remote_tracks rt WHERE rt.server = ? '
            '${localOnly ? 'AND ${_hasCopy('rt')} ' : ''}'
            'ORDER BY rt.created_at DESC, rt.id DESC LIMIT ?',
            [server, limit]))
          RemoteTrack.fromRow(r)
      ];

  /// Artists whose name contains [query] (case-insensitive), for the
  /// grouped search offline. [albumsMatching] is the same over albums.
  List<String> artistsMatching(String server, String query,
          {int limit = 50, bool localOnly = false}) =>
      [
        for (final r in _db.select(
            localOnly
                ? 'SELECT DISTINCT rt.artist AS name FROM remote_tracks rt '
                    "WHERE rt.server = ? AND rt.artist LIKE ? ESCAPE '\\' "
                    'AND ${_hasCopy('rt')} ORDER BY name COLLATE NOCASE LIMIT ?'
                : "SELECT name FROM remote_artists WHERE server = ? "
                    "AND name LIKE ? ESCAPE '\\' ORDER BY name COLLATE NOCASE LIMIT ?",
            [server, _like(query), limit]))
          r['name'] as String
      ];

  List<AlbumRow> albumsMatching(String server, String query,
          {int limit = 50, bool localOnly = false}) =>
      [
        for (final r in _db.select(
            localOnly
                ? 'SELECT rt.album AS name, ra.album_artist, ra.year, '
                    'COALESCE(ra.art, MIN(rt.art)) AS art FROM remote_tracks rt '
                    'LEFT JOIN remote_albums ra ON ra.server = rt.server '
                    'AND ra.name = rt.album '
                    "WHERE rt.server = ? AND rt.album LIKE ? ESCAPE '\\' "
                    'AND ${_hasCopy('rt')} '
                    'GROUP BY rt.album ORDER BY rt.album COLLATE NOCASE LIMIT ?'
                : "SELECT * FROM remote_albums WHERE server = ? "
                    "AND name LIKE ? ESCAPE '\\' ORDER BY name COLLATE NOCASE LIMIT ?",
            [server, _like(query), limit]))
          AlbumRow.fromRow(r)
      ];

  static String _like(String q) =>
      '%${q.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_')}%';

  // ── the caller's own writes (mirrored so the offline copy shows them) ──

  /// Records the caller's rating for [path] in the rated list and on the
  /// track's row; null or 0 clears it.
  void setRating(String server, String path, int? rating) => transaction(() {
        final r = rating == null || rating <= 0 ? null : rating;
        if (r == null) {
          _exec('DELETE FROM remote_rated WHERE server = ? AND path = ?',
              [server, path]);
        } else {
          _exec(
              'INSERT OR REPLACE INTO remote_rated (server, path, rating) '
              'VALUES (?, ?, ?)',
              [server, path, r]);
        }
        _exec(
            'UPDATE remote_tracks SET rating = ? WHERE server = ? AND path = ?',
            [r, server, path]);
      });

  /// Creates playlist [name] when it does not exist. Playlists are keyed by
  /// name: the server puts no id on the wire.
  void createPlaylist(String server, String name) => _exec(
      'INSERT OR IGNORE INTO remote_playlists (server, id, name) VALUES (?, ?, ?)',
      [server, name, name]);

  /// Appends [path] to playlist [name], creating it first like
  /// `playlist/add-song` does.
  void addPlaylistItem(String server, String name, String path) =>
      transaction(() {
        createPlaylist(server, name);
        final next = _db.select(
            'SELECT COALESCE(MAX(pos), -1) + 1 AS n FROM remote_playlist_items '
            'WHERE server = ? AND playlist_id = ?',
            [server, name]).first['n'] as int;
        _exec(
            'INSERT INTO remote_playlist_items (server, playlist_id, pos, path) '
            'VALUES (?, ?, ?, ?)',
            [server, name, next, path]);
      });

  /// Replaces the tracks of playlist [name] (`playlist/save`).
  void savePlaylist(String server, String name, List<String> paths) =>
      transaction(() {
        createPlaylist(server, name);
        _exec(
            'DELETE FROM remote_playlist_items WHERE server = ? AND playlist_id = ?',
            [server, name]);
        final ins = _db.prepare(
            'INSERT INTO remote_playlist_items (server, playlist_id, pos, path) '
            'VALUES (?, ?, ?, ?)');
        try {
          for (var i = 0; i < paths.length; i++) {
            ins.execute([server, name, i, paths[i]]);
          }
        } finally {
          ins.close();
        }
      });

  /// Renames playlist [oldName] — and its Keep offline rule with it. A rule
  /// is keyed on the playlist's name (the server puts no id on the wire), so
  /// one left under the old name would expand to nothing on the next run and
  /// the files only it pinned would go to the trash.
  void renamePlaylist(String server, String oldName, String newName) =>
      transaction(() {
        _exec(
            'UPDATE remote_playlists SET id = ?, name = ? WHERE server = ? AND id = ?',
            [newName, newName, server, oldName]);
        _exec(
            'UPDATE remote_playlist_items SET playlist_id = ? '
            'WHERE server = ? AND playlist_id = ?',
            [newName, server, oldName]);
        if (oldName == newName) return;
        // A rule already under the new name (left by a playlist deleted
        // before rules followed deletions) gives way, quality by quality:
        // the key is unique per quality.
        _exec(
            'DELETE FROM subscriptions WHERE server = ? AND kind = ? AND key = ? '
            'AND quality IN (SELECT quality FROM subscriptions '
            'WHERE server = ? AND kind = ? AND key = ?)',
            [server, RuleKind.playlist, newName, server, RuleKind.playlist, oldName]);
        _exec(
            'UPDATE subscriptions SET key = ? WHERE server = ? AND kind = ? AND key = ?',
            [newName, server, RuleKind.playlist, oldName]);
      });

  /// Deletes playlist [name] and its Keep offline rule: a rule without its
  /// playlist pins nothing, and would silently keep the next playlist given
  /// that name.
  void deletePlaylist(String server, String name) => transaction(() {
        _exec(
            'DELETE FROM remote_playlist_items WHERE server = ? AND playlist_id = ?',
            [server, name]);
        _exec('DELETE FROM remote_playlists WHERE server = ? AND id = ?',
            [server, name]);
        _exec(
            'DELETE FROM subscriptions WHERE server = ? AND kind = ? AND key = ?',
            [server, RuleKind.playlist, name]);
      });

  // ── outbox ────────────────────────────────────────────────────────────

  /// Queues a write for replay; returns its id. Entries replay in id order,
  /// so a later write to the same thing wins.
  int enqueue(String server, String op, Map<String, dynamic> payload,
      {required int created}) {
    _exec(
        'INSERT INTO outbox (server, op, payload, created) VALUES (?, ?, ?, ?)',
        [server, op, jsonEncode(payload), created]);
    return _db.lastInsertRowId;
  }

  List<OutboxEntry> outbox(String server) => [
        for (final r in _db.select(
            'SELECT * FROM outbox WHERE server = ? ORDER BY id', [server]))
          OutboxEntry.fromRow(r)
      ];

  int outboxCount(String server) => _db.select(
      'SELECT COUNT(*) AS n FROM outbox WHERE server = ?',
      [server]).first['n'] as int;

  void outboxDone(int id) => _exec('DELETE FROM outbox WHERE id = ?', [id]);

  void outboxFailed(int id, String error) => _exec(
      'UPDATE outbox SET attempts = attempts + 1, last_error = ? WHERE id = ?',
      [error, id]);

  // ── server removal ────────────────────────────────────────────────────

  /// Drops everything the index knows about [server]. Files on disk are the
  /// caller's business (Manage Server already asks about them).
  void removeServer(String server) => transaction(() {
        _bulk('removeServer');
        for (final t in const [
          'subscription_files', 'subscriptions', 'sync_runs', 'local_files',
          'remote_rated', 'remote_playlist_items', 'remote_playlists',
          'remote_genres', 'remote_artists', 'remote_albums', 'remote_tracks',
          'outbox', 'meta',
        ]) {
          _exec('DELETE FROM $t WHERE server = ?', [server]);
        }
      });
}
