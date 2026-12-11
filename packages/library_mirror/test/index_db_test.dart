import 'dart:io' show Directory, Platform, sleep;

import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

/// One manifest entry in the shape mStream #984 ships.
Map<String, dynamic> entry(int id, String filepath,
        {String? title, String? artist, String? album, int? track,
        int? disc, List<String> genres = const [], int? rating,
        int size = 1000, int modified = 1700000000000, String? hash,
        String? audioHash, String? art}) =>
    {
      'filepath': filepath,
      'metadata': {
        'title': title ?? 'T$id',
        'artist': artist,
        'album': album,
        'album-art': art,
        'year': 2001,
        'track': track,
        'disk': disc,
        'duration': 200.5,
        'rating': rating,
        'bpm': null,
        'musical-key': null,
        'genres': genres,
        'has-lyrics': false,
        'has-synced-lyrics': false,
        'replaygain-track': null,
      },
      'id': id,
      'file-size': size,
      'modified': modified,
      'hash': hash ?? 'f$id',
      'audio-hash': audioHash ?? 'a$id',
      'hash-v': 2,
      'format': 'flac',
      'album-id': 7,
      'artist-id': 3,
      'created-at': '2024-01-01 00:00:00',
    };

RemoteTrack rt(int id, String filepath, {String? title, String? artist,
        String? album, int? track, int? disc, List<String> genres = const []}) =>
    RemoteTrack.fromManifestEntry(entry(id, filepath,
        title: title, artist: artist, album: album, track: track, disc: disc,
        genres: genres));

LocalFile lf(String path, {String origin = LocalOrigin.manual,
        String state = LocalState.ok, String? localPath, int? verifiedAt}) =>
    LocalFile(
        server: 's', path: path, localPath: localPath ?? '/dl/media/s$path',
        state: state, origin: origin, verifiedAt: verifiedAt);

void main() {
  late LibraryIndex ix;
  setUp(() => ix = LibraryIndex.inMemory());
  tearDown(() => ix.close());

  group('schema', () {
    test('a fresh index is at kSchemaVersion with FTS5 available', () {
      final db = sqlite3.openInMemory();
      LibraryIndex.migrate(db);
      expect(db.select('PRAGMA user_version').first.columnAt(0), kSchemaVersion);
      expect(db.select("SELECT 1 FROM sqlite_master WHERE name = 'tracks_fts'"),
          isNotEmpty);
      db.close();
    });

    test('an index from a newer app is refused, not guessed at', () {
      final db = sqlite3.openInMemory();
      db.execute('PRAGMA user_version = ${kSchemaVersion + 1}');
      expect(() => LibraryIndex.migrate(db), throwsStateError);
      db.close();
    });
  });

  group('RemoteTrack.fromManifestEntry', () {
    test('reads the lite block and the kebab-cased sync fields', () {
      final t = RemoteTrack.fromManifestEntry(entry(4812, 'music/A/01.flac',
          title: 'One', artist: 'Alice', album: 'First', track: 1, disc: 2,
          genres: ['Rock'], rating: 8, art: 'aa.jpeg'));
      expect(t.id, 4812);
      expect(t.path, '/music/A/01.flac', reason: 'the app\'s leading-slash form');
      expect(t.size, 1000);
      expect(t.modified, 1700000000000);
      expect(t.hash, 'f4812');
      expect(t.audioHash, 'a4812');
      expect(t.hashV, 2);
      expect(t.albumId, 7);
      expect(t.artistId, 3);
      expect(t.art, 'aa.jpeg');
      expect(t.createdAt, '2024-01-01 00:00:00');
      expect(t.title, 'One');
      expect(t.artist, 'Alice');
      expect(t.album, 'First');
      expect(t.track, 1);
      expect(t.disc, 2);
      expect(t.year, 2001);
      expect(t.duration, 200.5);
      expect(t.format, 'flac');
      expect(t.genres, ['Rock']);
      expect(t.rating, 8);
    });

    test('a path that already has the slash is kept; nulls stay null', () {
      final t = RemoteTrack.fromManifestEntry({
        'filepath': '/x/y.mp3', 'id': 1, 'metadata': null,
      });
      expect(t.path, '/x/y.mp3');
      expect(t.title, isNull);
      expect(t.genres, isEmpty);
      expect(t.size, isNull);
    });
  });

  group('remote tracks', () {
    test('upsert is idempotent and round-trips every column', () {
      final rows = [rt(1, 'a/1.flac', genres: ['Rock', 'Pop']), rt(2, 'a/2.flac')];
      ix.upsertTracks('s', rows, 'r1');
      ix.upsertTracks('s', rows, 'r2');
      expect(ix.remoteCount('s'), 2);
      final back = ix.remoteTrack('s', '/a/1.flac')!;
      expect(back.genres, ['Rock', 'Pop']);
      expect(back.hash, 'f1');
      expect(back.duration, 200.5);
      expect(ix.remoteTracks('s').map((t) => t.id), [1, 2]);
    });

    test('the same path under a new id replaces the old row', () {
      ix.upsertTracks('s', [rt(1, 'a/1.flac')], 'r1');
      ix.upsertTracks('s', [rt(9, 'a/1.flac')], 'r2');
      expect(ix.remoteCount('s'), 1);
      expect(ix.remoteTrack('s', '/a/1.flac')!.id, 9);
    });

    test('a moved file (same id, new path) is updated in place', () {
      ix.upsertTracks('s', [rt(1, 'a/1.flac')], 'r1');
      ix.upsertTracks('s', [rt(1, 'b/1.flac')], 'r2');
      expect(ix.remoteTrack('s', '/a/1.flac'), isNull);
      expect(ix.remoteTrack('s', '/b/1.flac')!.id, 1);
    });

    test('pruneUnseen drops what the latest manifest did not list', () {
      ix.upsertTracks('s', [rt(1, 'a/1.flac'), rt(2, 'a/2.flac')], 'r1');
      ix.upsertTracks('s', [rt(1, 'a/1.flac')], 'r2');
      expect(ix.pruneUnseen('s', 'r2'), ['/a/2.flac']);
      expect(ix.remoteCount('s'), 1);
      expect(ix.pruneUnseen('s', 'r2'), isEmpty);
    });

    test('a page larger than one batch lands whole, read once', () {
      // Committed a few hundred rows at a time (kBatch), so another
      // connection never waits on a whole page; the rows are the same.
      var read = 0;
      Iterable<RemoteTrack> rows() sync* {
        for (var i = 1; i <= LibraryIndex.kBatch * 2 + 7; i++) {
          read++;
          yield rt(i, 'a/$i.flac');
        }
      }

      ix.upsertTracks('s', rows(), 'r1');
      expect(read, LibraryIndex.kBatch * 2 + 7);
      expect(ix.remoteCount('s'), LibraryIndex.kBatch * 2 + 7);
      expect(ix.pruneUnseen('s', 'r1'), isEmpty);
      ix.upsertTracks('s', const <RemoteTrack>[], 'r2');
      expect(ix.remoteCount('s'), LibraryIndex.kBatch * 2 + 7);
    });

    test('pruneUnseen drops a whole folder, more than one batch of it, and nothing else', () {
      final n = LibraryIndex.kBatch * 2 + 3;
      ix.upsertTracks('s', [for (var i = 1; i <= n; i++) rt(i, 'old/$i.flac')], 'r1');
      ix.upsertTracks('s', [rt(n + 1, 'new/1.flac'), rt(n + 2, 'new/2.flac')], 'r2');
      ix.upsertTracks('t', [rt(1, 'old/1.flac')], 'r1');
      final gone = ix.pruneUnseen('s', 'r2');
      expect(gone, hasLength(n));
      expect(gone.toSet(), {for (var i = 1; i <= n; i++) '/old/$i.flac'});
      expect(ix.remoteTracks('s').map((t) => t.path), ['/new/1.flac', '/new/2.flac']);
      expect(ix.remoteCount('t'), 1);
      expect(ix.search('s', 'old'), isEmpty, reason: 'the search index followed');
    });

    test('servers are isolated', () {
      ix.upsertTracks('s', [rt(1, 'a/1.flac')], 'r1');
      ix.upsertTracks('t', [rt(1, 'a/1.flac')], 'r1');
      expect(ix.remoteCount('s'), 1);
      expect(ix.pruneUnseen('t', 'zzz'), ['/a/1.flac']);
      expect(ix.remoteCount('s'), 1);
    });
  });

  group('local files', () {
    test('upsert / lookup / state / remove', () {
      ix.upsertLocal(lf('/a/1.flac'));
      expect(ix.localFile('s', '/a/1.flac')!.origin, LocalOrigin.manual);
      ix.markState('s', '/a/1.flac', LocalState.failed, error: 'boom');
      final f = ix.localFile('s', '/a/1.flac')!;
      expect(f.state, LocalState.failed);
      expect(f.error, 'boom');
      ix.removeLocal('s', '/a/1.flac');
      expect(ix.localFile('s', '/a/1.flac'), isNull);
    });

    test('batched lookups survive more paths than one IN() can hold', () {
      ix.upsertLocals([for (var i = 0; i < 1200; i++) lf('/p/$i.mp3')]);
      final all = ix.localFiles('s', [for (var i = 0; i < 1500; i++) '/p/$i.mp3']);
      expect(all.length, 1200);
      expect(all['/p/1199.mp3']!.localPath, p.normalize('/dl/media/s/p/1199.mp3'),
          reason: 'stored in the host\'s native form');
    });

    test('a deleted file or folder is forgotten by its on-disk path', () {
      ix.upsertLocals([
        lf('/a/1.flac', localPath: '/dl/media/s/a/1.flac'),
        lf('/a/2.flac', localPath: '/dl/media/s/a/2.flac'),
        lf('/ab/3.flac', localPath: '/dl/media/s/ab/3.flac'),
      ]);
      ix.removeLocalByLocalPath('s', '/dl/media/s/a/1.flac');
      expect(ix.localCount('s'), 2);
      ix.removeLocalUnder('s', '/dl/media/s/a');
      expect(ix.localCount('s'), 1, reason: '/ab is not under /a');
      expect(ix.localFile('s', '/ab/3.flac'), isNotNull);
      // Mixed separators (how the app builds download paths on Windows) and
      // server-agnostic removal both resolve through normalisation.
      ix.upsertLocal(lf('/w/4.flac', localPath: '/dl/media/s\\w/4.flac'));
      ix.removeLocalUnder(null, '/dl/media/s/w/');
      expect(ix.localFile('s', '/w/4.flac'), Platform.isWindows ? isNull : isNotNull,
          reason: 'a backslash is a separator only on Windows');
      ix.removeLocalByLocalPath(null, '/dl/media/s/ab/3.flac');
      expect(ix.localFile('s', '/ab/3.flac'), isNull);
    });

    test('a folder with an emoji in its name is matched like any other', () {
      // One character, two UTF-16 units: SQLite's substr counts the former.
      ix.upsertLocals([
        lf('/🎸 Rock/1.flac', localPath: '/dl/media/s/🎸 Rock/1.flac'),
        lf('/🎸 Rock/live/2.flac', localPath: '/dl/media/s/🎸 Rock/live/2.flac'),
        lf('/🎸 Rocks/3.flac', localPath: '/dl/media/s/🎸 Rocks/3.flac'),
      ]);
      ix.removeLocalUnder('s', '/dl/media/s/🎸 Rock');
      expect(ix.localFilesAll('s').map((f) => f.path), ['/🎸 Rocks/3.flac']);
    });

    test('relocateLocal points a row at where its file is now', () {
      ix.upsertLocal(lf('/a/1.flac', localPath: '/old/media/s/a/1.flac', origin: LocalOrigin.mirror));
      ix.relocateLocal('s', '/a/1.flac', '/new/media/s/a/1.flac');
      final row = ix.localFile('s', '/a/1.flac')!;
      expect(p.equals(row.localPath, '/new/media/s/a/1.flac'), isTrue);
      expect(row.origin, LocalOrigin.mirror);
      expect(row.state, LocalState.ok);
    });

    test('setOrigin promotes only the origin it is told to', () {
      ix.upsertLocals([lf('/a', origin: LocalOrigin.auto), lf('/m', origin: LocalOrigin.mirror)]);
      ix.setOrigin('s', '/a', LocalOrigin.manual, ifOrigin: LocalOrigin.auto);
      ix.setOrigin('s', '/m', LocalOrigin.manual, ifOrigin: LocalOrigin.auto);
      expect(ix.localFile('s', '/a')!.origin, LocalOrigin.manual);
      expect(ix.localFile('s', '/m')!.origin, LocalOrigin.mirror);
      ix.setOrigin('s', '/m', LocalOrigin.external);
      expect(ix.localFile('s', '/m')!.origin, LocalOrigin.external);
    });

    test('insertLocalsIfAbsent leaves existing rows alone', () {
      ix.upsertLocals([lf('/a', origin: LocalOrigin.auto)]);
      ix.insertLocalsIfAbsent([lf('/a', origin: LocalOrigin.manual), lf('/b', origin: LocalOrigin.manual)]);
      expect(ix.localFile('s', '/a')!.origin, LocalOrigin.auto);
      expect(ix.localFile('s', '/b')!.origin, LocalOrigin.manual);
    });

    test('counts and origin ordering', () {
      ix.upsertLocals([
        lf('/x', origin: LocalOrigin.auto, verifiedAt: 30),
        lf('/y', origin: LocalOrigin.auto, verifiedAt: 10),
        lf('/z', origin: LocalOrigin.mirror, verifiedAt: 20),
      ]);
      expect(ix.localCount('s'), 3);
      expect(ix.localCount('s', origin: LocalOrigin.auto), 2);
      expect(ix.localByOrigin('s', LocalOrigin.auto).map((f) => f.path), ['/y', '/x']);
      ix.upsertLocal(LocalFile(server: 't', path: '/w', localPath: '/dl/t/w', state: LocalState.ok,
          origin: LocalOrigin.auto, verifiedAt: 5));
      expect(ix.localByOrigin(null, LocalOrigin.auto).map((f) => f.path), ['/w', '/y', '/x'],
          reason: 'every server, oldest first');
      expect(ix.localByOrigin('s', LocalOrigin.auto), hasLength(2));
    });

    test('bytes, failed counts and the failed list for the status screen', () {
      ix.upsertLocals([
        LocalFile(server: 's', path: '/a', localPath: '/dl/a', state: LocalState.ok,
            origin: LocalOrigin.mirror, size: 100),
        LocalFile(server: 's', path: '/b', localPath: '/dl/b', state: LocalState.ok,
            origin: LocalOrigin.mirror, size: 250),
        LocalFile(server: 's', path: '/c', localPath: '/dl/c', state: LocalState.failed,
            origin: LocalOrigin.mirror, size: 999, error: 'boom'),
        LocalFile(server: 's', path: '/m', localPath: '/dl/m', state: LocalState.ok,
            origin: LocalOrigin.manual, size: 1000),
      ]);
      expect(ix.localBytes('s'), 1350, reason: 'ok rows only');
      expect(ix.localBytes('s', origin: LocalOrigin.mirror), 350);
      expect(ix.localCount('s', state: LocalState.failed), 1);
      expect(ix.localCount('s', origin: LocalOrigin.mirror, state: LocalState.ok), 2);
      final failed = ix.localFailed('s');
      expect(failed.single.path, '/c');
      expect(failed.single.error, 'boom');
      expect(ix.localFailed('nobody'), isEmpty);
    });
  });

  group('failures counted', () {
    test('one more for the same file, from one for another — or after it was given up on', () {
      ix.upsertLocal(lf('/a', state: LocalState.failed));
      ix.upsertLocal(lf('/b'));
      void miss(String path, String version) => ix.countFailures(
          's', [(path: path, quality: 'original', version: version)], giveUpAfter: 3);
      (int, String?) at(String path) {
        final f = ix.localFile('s', path)!;
        return (f.tries, f.failedAs);
      }

      expect(at('/a'), (0, null));
      miss('/a', '10:1');
      expect(at('/a'), (1, '10:1'));
      miss('/a', '10:1');
      miss('/a', '10:1');
      expect(at('/a'), (3, '10:1'));
      // Tried once more by hand, and failed again: its count starts over.
      miss('/a', '10:1');
      expect(at('/a'), (1, '10:1'));
      // The server's file changed.
      miss('/a', '10:1');
      miss('/a', '20:2');
      expect(at('/a'), (1, '20:2'));
      // A copy that is fine carries the count of the replace that failed.
      miss('/b', '5:5');
      expect(at('/b'), (1, '5:5'));
      expect(ix.localFile('s', '/b')!.state, LocalState.ok);
      // A copy that lands starts over.
      ix.upsertLocal(lf('/a'));
      expect(at('/a'), (0, null));
      // No row, nothing counted — and nothing made up.
      miss('/nowhere', '1:1');
      expect(ix.localFile('s', '/nowhere'), isNull);
    });

    test('a copy that is let off starts over, and is given up on again only after as many runs', () {
      ix.upsertLocal(lf('/a', state: LocalState.failed));
      ix.upsertLocal(lf('/b', state: LocalState.failed));
      void miss(String path) => ix.countFailures(
          's', [(path: path, quality: 'original', version: '10:1')], giveUpAfter: 3);
      for (var i = 0; i < 3; i++) {
        miss('/a');
        miss('/b');
      }
      ix.forgive('s', [(path: '/a', quality: 'original'), (path: '/gone', quality: 'original')]);
      final a = ix.localFile('s', '/a')!;
      expect((a.tries, a.failedAs, a.state), (0, '10:1', LocalState.failed),
          reason: 'still a failed copy of that file: only its count is gone');
      expect(ix.localFile('s', '/b')!.tries, 3, reason: 'not named, not let off');
      expect(ix.localFile('s', '/gone'), isNull);
      // Three more failed runs before it is given up on again.
      miss('/a');
      expect(ix.localFile('s', '/a')!.tries, 1);
      miss('/a');
      miss('/a');
      expect(ix.localFile('s', '/a')!.tries, 3);
    });
  });

  group('subscriptions', () {
    test('required-by edges count enabled rules and die with their rule', () {
      final album = ix.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'First'));
      final list = ix.addSubscription(
          const Subscription(server: 's', kind: 'playlist', key: 'p1'));
      ix.setSubscriptionFiles(album, 's', ['/a/1', '/a/2']);
      ix.setSubscriptionFiles(list, 's', ['/a/2', '/b/9']);
      expect(ix.requiredBy('s', '/a/2'), 2);
      expect(ix.requiredBy('s', '/b/9'), 1);
      expect(ix.wantedPaths('s'), {'/a/1', '/a/2', '/b/9'});
      ix.removeSubscription(list);
      expect(ix.requiredBy('s', '/a/2'), 1);
      expect(ix.wantedPaths('s'), {'/a/1', '/a/2'});
      expect(ix.subscriptionsFor('s').single.id, album);
    });

    test('edges are brought in line by their difference, and a rule that is gone is left alone', () {
      final id = ix.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'First'));
      ix.setSubscriptionFiles(id, 's', ['/a/1', '/a/2']);
      ix.setSubscriptionFiles(id, 's', {'/a/2', '/a/3'});
      expect(ix.wantedPaths('s'), {'/a/2', '/a/3'});
      ix.setSubscriptionFiles(id, 's', ['/a/2', '/a/3', '/a/3']);
      expect(ix.wantedPaths('s'), {'/a/2', '/a/3'});
      expect(ix.requiredBy('s', '/a/3'), 1);
      ix.setSubscriptionFiles(id, 's', const []);
      expect(ix.wantedPaths('s'), isEmpty);
      // More than one batch each way.
      final many = [for (var i = 0; i < LibraryIndex.kBatch * 2 + 5; i++) '/m/$i'];
      ix.setSubscriptionFiles(id, 's', many);
      expect(ix.wantedPaths('s'), many.toSet());
      ix.setSubscriptionFiles(id, 's', [many.first, '/a/1']);
      expect(ix.wantedPaths('s'), {many.first, '/a/1'});
      // Removed since the caller read it (another connection's doing, in
      // the app): nothing to write, and nothing thrown for the dangling id.
      ix.setSubscriptionFiles(id, 's', ['/a/1']);
      ix.removeSubscription(id);
      ix.setSubscriptionFiles(id, 's', ['/a/1', '/a/9']);
      ix.setSubscriptionFiles(id, 's', const []);
      expect(ix.wantedPaths('s'), isEmpty);
      expect(ix.requiredBy('s', '/a/9'), 0);
    });

    test('re-adding a rule re-enables it under the same id', () {
      final id = ix.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'First'));
      expect(ix.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'First', wifiOnly: true)),
          id);
      expect(ix.subscriptionsFor('s').single.wifiOnly, isTrue);
    });
  });

  group('runs', () {
    test('lastRun is the newest by start time', () {
      ix.recordRun(const SyncRun(server: 's', started: 10, downloaded: 1));
      ix.recordRun(const SyncRun(server: 's', started: 20, trashed: 2, error: 'x'));
      final last = ix.lastRun('s')!;
      expect(last.started, 20);
      expect(last.trashed, 2);
      expect(last.error, 'x');
      expect(ix.lastRun('nobody'), isNull);
    });
  });

  group('offline browse', () {
    setUp(() {
      ix.upsertTracks('s', [
        rt(1, 'A/First/02.flac', title: 'Second song', artist: 'Alice', album: 'First', track: 2, disc: 1),
        rt(2, 'A/First/01.flac', title: 'Opening', artist: 'Alice', album: 'First', track: 1, disc: 1),
        rt(3, 'A/First/d2.flac', title: 'Bonus', artist: 'Alice', album: 'First', track: 1, disc: 2),
        rt(4, 'B/Other/x.mp3', title: 'Élan vital', artist: 'Bob', album: 'Other', track: 1),
      ], 'r1');
      ix.replaceAlbums('s', const [
        AlbumRow(name: 'Other', albumArtist: 'Bob'),
        AlbumRow(name: 'First', albumArtist: 'Alice', year: 2001, art: 'aa.jpeg'),
      ]);
      ix.replaceArtists('s', ['bob', 'Alice']);
    });

    test('albums and artists come back sorted, case-insensitively', () {
      expect(ix.albums('s').map((a) => a.name), ['First', 'Other']);
      expect(ix.albums('s').first.art, 'aa.jpeg');
      expect(ix.artists('s'), ['Alice', 'bob']);
    });

    test('artist albums: credited as album artist or by a track, year order', () {
      expect(ix.artistAlbums('s', 'Alice').map((a) => a.name), ['First']);
      expect(ix.artistAlbums('s', 'Bob').map((a) => a.name), ['Other']);
      ix.replaceAlbums('s', const [
        AlbumRow(name: 'Other', albumArtist: 'Bob', year: 2005),
        AlbumRow(name: 'First', albumArtist: 'Alice', year: 2001),
        AlbumRow(name: 'Guest Spot', albumArtist: 'Bob', year: 1999),
      ]);
      expect(ix.artistAlbums('s', 'Bob').map((a) => a.name), ['Guest Spot', 'Other']);
      expect(ix.artistAlbums('s', 'Nobody'), isEmpty);
    });

    test('directory listing and recursive tracks come off the paths', () {
      final root = ix.directoryListing('s', '/');
      expect(root.dirs, ['A', 'B']);
      expect(root.files, isEmpty);
      final a = ix.directoryListing('s', '/A');
      expect(a.dirs, ['First']);
      expect(a.files, isEmpty);
      final first = ix.directoryListing('s', '/A/First/');
      expect(first.dirs, isEmpty);
      expect(first.files.map((t) => t.path),
          ['/A/First/01.flac', '/A/First/02.flac', '/A/First/d2.flac']);
      expect(ix.directoryListing('s', '/nope').dirs, isEmpty);
      expect(ix.tracksUnder('s', '/A').map((t) => t.path),
          ['/A/First/01.flac', '/A/First/02.flac', '/A/First/d2.flac']);
      expect(ix.tracksUnder('s', '/').length, 4);

      // '%' and '_' in a folder name must not act as wildcards.
      ix.upsertTracks('s', [rt(9, '100%_hits/x.mp3', title: 'X')], 'r9');
      expect(ix.directoryListing('s', '/100%_hits').files.single.id, 9);
      expect(ix.directoryListing('s', '/100_hits').files, isEmpty);
    });

    test('folders with characters outside the basic plane open like any other', () {
      ix.upsertTracks('s', [
        rt(20, 'music/🎸 Rock 🤘/Live 🎤/a.mp3', title: 'A'),
        rt(21, 'music/🎸 Rock 🤘/b.mp3', title: 'B'),
        rt(22, 'music/𝄞 Scores/c.mp3', title: 'C'),
      ], 'r20');
      final top = ix.directoryListing('s', '/music');
      expect(top.dirs, unorderedEquals(['🎸 Rock 🤘', '𝄞 Scores']));
      final rock = ix.directoryListing('s', '/music/🎸 Rock 🤘');
      expect(rock.dirs, ['Live 🎤']);
      expect(rock.files.single.id, 21);
      expect(ix.directoryListing('s', '/music/🎸 Rock 🤘/Live 🎤/').files.single.id, 20);
      expect(ix.tracksUnder('s', '/music/🎸 Rock 🤘').map((t) => t.id), unorderedEquals([20, 21]));
      expect(ix.tracksUnder('s', '/music/𝄞 Scores').single.id, 22);
    });

    test('album songs are in disc / track order', () {
      expect(ix.albumSongs('s', 'First').map((t) => t.title),
          ['Opening', 'Second song', 'Bonus']);
      expect(ix.albumSongs('s', 'nope'), isEmpty);
    });

    test('search is a quoted prefix match per term, diacritic-folded', () {
      expect(ix.search('s', 'sec').map((t) => t.id), [1]);
      expect(ix.search('s', 'alice fir').map((t) => t.id), unorderedEquals([1, 2, 3]));
      expect(ix.search('s', 'elan').map((t) => t.id), [4]);
      expect(ix.search('s', 'x.mp3').map((t) => t.id), [4]);
      expect(ix.search('s', '"AND" OR (bad'), isEmpty, reason: 'FTS syntax is inert');
      expect(ix.search('s', '   '), isEmpty);
      expect(ix.search('other-server', 'sec'), isEmpty);
    });

    test('search follows updates and deletes (the FTS triggers)', () {
      ix.upsertTracks('s', [rt(1, 'A/First/02.flac', title: 'Renamed', album: 'First')], 'r2');
      expect(ix.search('s', 'second'), isEmpty);
      expect(ix.search('s', 'renam').map((t) => t.id), [1]);
      ix.pruneUnseen('s', 'r2');
      expect(ix.search('s', 'opening'), isEmpty);
    });
  });

  test('localOnly narrows every browse list to the tracks with a copy on this device', () {
    final ix = LibraryIndex.inMemory();
    addTearDown(ix.close);
    ix.upsertTracks('s', [
      RemoteTrack.fromManifestEntry(entry(1, 'm/a/1.flac', title: 'One', artist: 'X', album: 'A', track: 1)),
      RemoteTrack.fromManifestEntry(entry(2, 'm/a/2.flac', title: 'Two', artist: 'Y', album: 'A', track: 2)),
      RemoteTrack.fromManifestEntry(entry(3, 'm/b/3.flac', title: 'Three', artist: 'Z', album: 'B')),
    ], 'r1');
    ix.replaceAlbums('s', const [AlbumRow(name: 'A', albumArtist: 'X'), AlbumRow(name: 'B', albumArtist: 'Z')]);
    ix.replaceArtists('s', ['X', 'Y', 'Z']);
    ix.replacePlaylists('s', const [
      PlaylistRow(id: 'p1', name: 'P1', paths: ['/m/a/1.flac', '/m/b/3.flac']),
      PlaylistRow(id: 'p2', name: 'P2', paths: ['/m/b/3.flac']),
    ]);
    ix.replaceRated('s', {'/m/a/1.flac': 8, '/m/b/3.flac': 10});
    ix.upsertLocals([
      LocalFile(server: 's', path: '/m/a/1.flac', localPath: '/dl/1', state: LocalState.ok, origin: LocalOrigin.mirror),
      LocalFile(server: 's', path: '/m/a/2.flac', localPath: '/dl/2.ogg', state: LocalState.ok, origin: LocalOrigin.mirror, quality: 'opus-64'),
      LocalFile(server: 's', path: '/m/b/3.flac', localPath: '/dl/3', state: LocalState.failed, origin: LocalOrigin.mirror),
    ]);
    expect(ix.albums('s').map((a) => a.name), ['A', 'B']);
    expect(ix.albums('s', localOnly: true).map((a) => (a.name, a.albumArtist)), [('A', 'X')]);
    expect(ix.artists('s', localOnly: true), ['X', 'Y'], reason: 'a transcoded copy counts; a failed one does not');
    expect(ix.artistAlbums('s', 'Z', localOnly: true), isEmpty);
    expect(ix.artistAlbums('s', 'Y', localOnly: true).single.name, 'A');
    expect(ix.directoryListing('s', '/m', localOnly: true).dirs, ['a']);
    expect(ix.tracksUnder('s', '/m', localOnly: true).map((t) => t.path), ['/m/a/1.flac', '/m/a/2.flac']);
    expect(ix.albumSongs('s', 'A', localOnly: true), hasLength(2));
    expect(ix.albumSongs('s', 'B', localOnly: true), isEmpty);
    expect(ix.search('s', 'thr', localOnly: true), isEmpty);
    expect(ix.search('s', 'one', localOnly: true).single.path, '/m/a/1.flac');
    expect(ix.playlists('s', localOnly: true).map((p) => p.id), ['p1']);
    // A playlist with no slots at all — one just created offline — shows:
    // there is nothing in it that could fail to play.
    ix.createPlaylist('s', 'Empty');
    expect(ix.playlists('s', localOnly: true).map((p) => p.id), ['Empty', 'p1']);
    expect(ix.playlistItems('s', 'Empty', localOnly: true), isEmpty);
    expect(ix.playlistItems('s', 'p1', localOnly: true).map((i) => i.path), ['/m/a/1.flac']);
    expect(ix.rated('s', localOnly: true).map((t) => t.path), ['/m/a/1.flac']);
    expect(ix.recent('s', localOnly: true).map((t) => t.path), ['/m/a/2.flac', '/m/a/1.flac']);
    expect(ix.artistsMatching('s', '', localOnly: true), ['X', 'Y']);
    expect(ix.albumsMatching('s', 'a', localOnly: true).single.name, 'A');
    expect(ix.albumsMatching('s', 'b', localOnly: true), isEmpty);
  });

  test('removeServer drops everything, including what search can see', () {
    ix.upsertTracks('s', [rt(1, 'a/1.flac', title: 'Keep me')], 'r1');
    ix.upsertTracks('t', [rt(1, 'a/1.flac', title: 'Keep me')], 'r1');
    ix.upsertLocal(lf('/a/1.flac'));
    ix.setMeta('s', 'revision', 'r1');
    final sub = ix.addSubscription(const Subscription(server: 's', kind: 'library', key: 'a'));
    ix.setSubscriptionFiles(sub, 's', ['/a/1.flac']);
    ix.recordRun(const SyncRun(server: 's', started: 1));
    ix.removeServer('s');
    expect(ix.remoteCount('s'), 0);
    expect(ix.localCount('s'), 0);
    expect(ix.meta('s', 'revision'), isNull);
    expect(ix.subscriptionsFor('s'), isEmpty);
    expect(ix.lastRun('s'), isNull);
    expect(ix.search('s', 'keep'), isEmpty);
    expect(ix.search('t', 'keep').single.id, 1, reason: 'the other server is untouched');
  });

  test('meta is per server and overwrites', () {
    ix.setMeta('s', 'revision', 'r1');
    ix.setMeta('s', 'revision', 'r2');
    expect(ix.meta('s', 'revision'), 'r2');
    expect(ix.meta('t', 'revision'), isNull);
  });

  group('two connections on one file', () {
    late Directory dir;
    late String path;
    late LibraryIndex a;
    late LibraryIndex b;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('index_two_');
      path = p.join(dir.path, 'index.db');
      a = LibraryIndex.open(path);
      b = LibraryIndex.open(path);
    });
    tearDown(() {
      a.close();
      b.close();
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('a bulk write commits batch by batch: the other connection sees it land', () {
      // Read by the other connection from inside the write, once two full
      // batches are behind it.
      int? seenByOther;
      Iterable<RemoteTrack> rows() sync* {
        for (var i = 1; i <= LibraryIndex.kBatch * 2 + 10; i++) {
          // (Asked for one ahead: row 2n+2 is fetched in the third batch.)
          if (i == LibraryIndex.kBatch * 2 + 2) seenByOther = b.remoteCount('s');
          yield rt(i, 'a/$i.flac');
        }
      }

      a.upsertTracks('s', rows(), 'r1');
      expect(seenByOther, LibraryIndex.kBatch * 2,
          reason: 'one transaction for the whole write: the other connection '
              'would wait for all of it');
      expect(b.remoteCount('s'), LibraryIndex.kBatch * 2 + 10);

      // The same for a prune: gone a batch at a time.
      a.upsertTracks('s', [rt(1, 'a/1.flac')], 'r2');
      expect(a.pruneUnseen('s', 'r2'), hasLength(LibraryIndex.kBatch * 2 + 9));
      expect(b.remoteCount('s'), 1);
    });

    test('a batch ends by the clock when its rows are slow to write', () {
      // Four rows that take 30 ms each: far from a full batch, but the
      // first two already hold the lock longer than a batch may.
      final seenByOther = <int>[];
      a.inBatches([1, 2, 3, 4], (i) {
        seenByOther.add(b.subscriptionsFor('s').length);
        sleep(const Duration(milliseconds: 30));
        a.addSubscription(
            Subscription(server: 's', kind: 'album', key: 'Album $i'));
      });
      expect(seenByOther, [0, 0, 2, 2],
          reason: 'what the other connection saw before each row');
      expect(b.subscriptionsFor('s'), hasLength(4));
    });

    test('a write waits for the other connection\'s transaction instead of failing', () {
      // The other connection is inside a write transaction when this one
      // wants to write: it can only fail (after waiting) — and it says so
      // with SQLite's own "busy", not with something else.
      final wait0 = LibraryIndex.busyWait;
      LibraryIndex.busyWait = const Duration(milliseconds: 150);
      addTearDown(() => LibraryIndex.busyWait = wait0);
      b.transaction(() {
        b.setMeta('s', 'held', '1');
        final waited = Stopwatch()..start();
        try {
          a.setMeta('s', 'k', 'v');
          fail('wrote through the other connection\'s transaction');
        } on SqliteException catch (e) {
          expect(e.resultCode, 5);
          expect(waited.elapsed, greaterThanOrEqualTo(LibraryIndex.busyWait));
          expect(waited.elapsed, lessThan(const Duration(seconds: 2)));
        }
      });
      // Free again: the write goes through at once.
      a.setMeta('s', 'k', 'v');
      expect(b.meta('s', 'k'), 'v');
      expect(b.meta('s', 'held'), '1');
    });

    test('a snapshot reads one state, whatever the other connection commits meanwhile', () {
      a.savePlaylist('s', 'Mix', ['/m/1.mp3']);
      a.addSubscription(
          const Subscription(server: 's', kind: RuleKind.playlist, key: 'Mix'));
      final seen = a.snapshot(() {
        final rule = a.subscriptionsFor('s').single;
        // Renamed — the playlist and its rule, together — by the other
        // connection, in the middle of this one's reading.
        b.renamePlaylist('s', 'Mix', 'Mix2');
        return (
          rule.key,
          a.playlistItems('s', rule.key).length,
          a.playlists('s').single.name,
        );
      });
      expect(seen, ('Mix', 1, 'Mix'));
      // After it, the new state — and nothing is left open.
      expect(a.subscriptionsFor('s').single.key, 'Mix2');
      expect(a.playlistItems('s', 'Mix2'), hasLength(1));
      a.setMeta('s', 'k', 'v');
      expect(b.meta('s', 'k'), 'v');
    });

    test('rule edges: nothing is written when nothing changed, and what stays is not rewritten', () {
      final id = a.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'First'));
      a.setSubscriptionFiles(id, 's', ['/a/1', '/a/2', '/a/3']);
      // A raw second connection: its data_version moves whenever another
      // connection commits a change, and only then.
      final watch = sqlite3.open(path);
      addTearDown(watch.close);
      int version() => watch.select('PRAGMA data_version').first.columnAt(0) as int;
      int rowOf(String edge) => watch
          .select('SELECT rowid FROM subscription_files WHERE path = ?', [edge])
          .first
          .columnAt(0) as int;

      final before = version();
      a.setSubscriptionFiles(id, 's', ['/a/3', '/a/2', '/a/1']);
      a.setSubscriptionFiles(id, 's', {'/a/1', '/a/2', '/a/3'});
      expect(version(), before, reason: 'the same edges were written again');

      final kept = rowOf('/a/2');
      a.setSubscriptionFiles(id, 's', ['/a/2', '/a/9']);
      expect(version(), isNot(before));
      expect(a.wantedPaths('s'), {'/a/2', '/a/9'});
      expect(rowOf('/a/2'), kept, reason: 'an edge that stays was rewritten');
    });

    test('rule edges are not written for a rule that is another one by now', () {
      a.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'First'));
      final old = a.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'Second'));
      final rule = a.subscriptionsFor('s').last;
      a.setSubscriptionFiles(old, 's', ['/second/1'], rule: rule);
      expect(a.requiredBy('s', '/second/1'), 1);
      // Removed and another added, through the other connection, since the
      // rule was read: the new one is given the id the old one had.
      b.removeSubscription(old);
      final other = b.addSubscription(
          const Subscription(server: 's', kind: 'album', key: 'Third'));
      expect(other, old, reason: 'the premise: SQLite hands the id out again');

      a.setSubscriptionFiles(old, 's', ['/second/1', '/second/2'], rule: rule);
      expect(a.wantedPaths('s'), isEmpty,
          reason: 'the old rule\'s files were recorded under the new rule');
      // Cleared for a rule that is gone: also only if it is still that rule.
      b.setSubscriptionFiles(other, 's', ['/third/1']);
      a.setSubscriptionFiles(old, 's', const [], rule: rule);
      expect(a.wantedPaths('s'), {'/third/1'});
    });
  });
}
