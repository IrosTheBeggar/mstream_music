import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;

import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/library_index.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('library_index_'));
  tearDown(() {
    LibraryIndexManager().close();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {
      // Windows can hold the WAL briefly after close; the temp dir is disposable.
    }
  });

  File touch(String rel, [String body = 'x']) {
    final f = File(p.join(tmp.path, rel))..createSync(recursive: true);
    f.writeAsStringSync(body);
    return f;
  }

  group('walkDownloadTree', () {
    test('yields the data path off the tree layout and skips mirror temp/trash',
        () {
      final root = p.join(tmp.path, 'media', 'home');
      touch('media/home/vpath/A/x.mp3', 'abc');
      touch('media/home/vpath/.mstream-trash/2026-01-01/y.mp3');
      touch('media/home/.mstream-tmp-123');
      final found = walkDownloadTree(root);
      expect(found.length, 1);
      final (path, abs, size, mtime) = found.single;
      expect(path, '/vpath/A/x.mp3');
      expect(File(abs).existsSync(), isTrue);
      expect(size, 3);
      expect(mtime, greaterThan(0));
    });

    test('a missing root is just empty', () {
      expect(walkDownloadTree(p.join(tmp.path, 'nope')), isEmpty);
    });
  });

  group('LibraryIndexManager', () {
    test('records downloads that have no row at every launch, then stays in step', () async {
      final m = LibraryIndexManager();
      await m.open(path: p.join(tmp.path, 'index.db'));
      expect(m.available, isTrue);
      final home = Server('http://h', null, null, null, 'home');
      touch('dl/media/home/vpath/A/x.mp3');
      touch('dl/media/home/vpath/B/y.flac');

      Future<Directory?> dirFor(Server s) async => Directory(p.join(tmp.path, 'dl'));
      await m.importExistingDownloads(servers: [home], dirFor: dirFor);
      final ix = m.index!;
      expect(ix.localCount('home'), 2);
      final x = ix.localFile('home', '/vpath/A/x.mp3')!;
      expect(x.origin, LocalOrigin.manual);
      expect(x.state, LocalState.ok);
      expect(ix.meta('home', 'imported'), '2');

      // A download that finished while the app was closed — nothing was
      // listening, so nothing recorded it — is picked up by the next launch.
      // What is recorded already keeps its label.
      ix.setOrigin('home', '/vpath/A/x.mp3', LocalOrigin.auto);
      touch('dl/media/home/vpath/C/z.mp3');
      await m.importExistingDownloads(servers: [home], dirFor: dirFor);
      expect(ix.localCount('home'), 3);
      expect(ix.localFile('home', '/vpath/C/z.mp3')!.origin, LocalOrigin.manual);
      expect(ix.localFile('home', '/vpath/A/x.mp3')!.origin, LocalOrigin.auto);
      expect(ix.meta('home', 'imported'), '2', reason: 'the first import\'s count stays');
      ix.setOrigin('home', '/vpath/A/x.mp3', LocalOrigin.manual);
      ix.removeLocal('home', '/vpath/C/z.mp3');

      // The mirror's own temp and trash trees are never downloads.
      touch('dl/media/home/.mstream-tmp/x.part');
      await m.importExistingDownloads(servers: [home], dirFor: dirFor);
      expect(ix.localCount('home'), 3, reason: 'z again, the partial never');
      ix.removeLocal('home', '/vpath/C/z.mp3');

      // Downloads and deletions keep the rows current.
      final z = File(p.join(tmp.path, 'dl', 'media', 'home', 'vpath', 'C', 'z.mp3'));
      m.recordDownloaded('home', '/vpath/C/z.mp3', z.path, auto: true);
      expect(ix.localFile('home', '/vpath/C/z.mp3')!.origin, LocalOrigin.auto);
      m.promoteToManual('home', '/vpath/C/z.mp3');
      expect(ix.localFile('home', '/vpath/C/z.mp3')!.origin, LocalOrigin.manual);
      m.forgetLocalPath('home', z.path);
      expect(ix.localFile('home', '/vpath/C/z.mp3'), isNull);
      m.forgetLocalUnder(null, p.join(tmp.path, 'dl', 'media', 'home', 'vpath', 'A'));
      expect(ix.localFile('home', '/vpath/A/x.mp3'), isNull);
      expect(ix.localCount('home'), 1);

      m.removeServer('home');
      expect(ix.localCount('home'), 0);
      expect(ix.meta('home', 'imported'), isNull);
    });

    test('rows follow their files when the whole tree is somewhere else', () async {
      // iOS hands the app a new container on every update: same files, new
      // absolute paths. A recorded path that no longer exists could never be
      // deleted or evicted by it.
      final m = LibraryIndexManager();
      await m.open(path: p.join(tmp.path, 'index.db'));
      final home = Server('http://h', null, null, null, 'home');
      final f = touch('new/media/home/vpath/A/x.mp3');
      m.recordDownloaded('home', '/vpath/A/x.mp3',
          p.join(tmp.path, 'old', 'media', 'home', 'vpath', 'A', 'x.mp3'), auto: true);
      await m.importExistingDownloads(
          servers: [home], dirFor: (_) async => Directory(p.join(tmp.path, 'new')));
      final row = m.index!.localFile('home', '/vpath/A/x.mp3')!;
      expect(p.equals(row.localPath, f.path), isTrue);
      expect(row.origin, LocalOrigin.auto, reason: 'moved, not re-labelled');
      expect(m.index!.localCount('home'), 1);
      m.forgetLocalPath('home', f.path);
      expect(m.index!.localCount('home'), 0, reason: 'and now it can be forgotten by its path');
    });

    test('a write the index cannot take is logged, never thrown at the caller', () async {
      final m = LibraryIndexManager();
      await m.open(path: p.join(tmp.path, 'index.db'));
      final f = touch('dl/media/home/vpath/A/x.mp3');
      // The database goes away under the manager: a full disk, a locked file.
      m.index!.close();
      expect(() => m.recordDownloaded('home', '/vpath/A/x.mp3', f.path, auto: false),
          returnsNormally);
      expect(() => m.promoteToManual('home', '/vpath/A/x.mp3'), returnsNormally);
      expect(() => m.forgetLocalPath('home', f.path), returnsNormally);
      expect(() => m.forgetLocalUnder(null, p.dirname(f.path)), returnsNormally);
      expect(() => m.removeServer('home'), returnsNormally);
    });

    test('a track the library copy holds becomes the user\'s when they download it', () async {
      final m = LibraryIndexManager();
      await m.open(path: p.join(tmp.path, 'index.db'));
      final ix = m.index!;
      ix.upsertLocal(const LocalFile(server: 'home', path: '/v/kept.mp3',
          localPath: '/dl/media/home/v/kept.mp3', state: LocalState.ok, origin: LocalOrigin.mirror));
      ix.upsertLocal(const LocalFile(server: 'home', path: '/v/other.mp3',
          localPath: '/dl/media/home/v/other.mp3', state: LocalState.ok, origin: LocalOrigin.external));
      m.promoteToManual('home', '/v/kept.mp3');
      m.promoteToManual('home', '/v/other.mp3');
      expect(ix.localFile('home', '/v/kept.mp3')!.origin, LocalOrigin.manual,
          reason: 'switching Keep offline off must not take it away');
      expect(ix.localFile('home', '/v/other.mp3')!.origin, LocalOrigin.external);
    });

    test('an unavailable download location is skipped and retried later', () async {
      final m = LibraryIndexManager();
      await m.open(path: p.join(tmp.path, 'index.db'));
      final s = Server('http://h', null, null, null, 'sd');
      await m.importExistingDownloads(servers: [s], dirFor: (_) async => null);
      expect(m.index!.meta('sd', 'imported'), isNull, reason: 'not marked done');
    });
  });
}
