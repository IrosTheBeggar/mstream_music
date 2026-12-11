import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/util/local_copy.dart';

void main() {
  Server server({String? mirrorRoot}) =>
      Server('http://x', null, null, null, 'home')..mirrorRoot = mirrorRoot;

  group('localCopyCandidates', () {
    test('download tree first, then the mirror root', () {
      final c = localCopyCandidates(
          server(mirrorRoot: '/mirror'), Directory('/dl'), '/music/A/x.flac');
      expect(c, [
        '/dl/media/home/music/A/x.flac',
        p.normalize('/mirror/music/A/x.flac'),
      ]);
    });

    test('no download dir (location unavailable) still offers the mirror root',
        () {
      expect(localCopyCandidates(server(mirrorRoot: '/mirror'), null, '/a.mp3'),
          [p.normalize('/mirror/a.mp3')]);
    });

    test('unset or empty mirror root adds nothing', () {
      expect(localCopyCandidates(server(), Directory('/dl'), '/a.mp3'),
          ['/dl/media/home/a.mp3']);
      expect(localCopyCandidates(server(mirrorRoot: ''), null, '/a.mp3'),
          isEmpty);
    });

    test('transcoded tiers come last, with the tier\'s extension; never for a download', () {
      final s = server(mirrorRoot: '/mirror')
        ..mirrorTiers = {'opus-96', 'bogus', 'mp3-128'};
      expect(localCopyCandidates(s, Directory('/dl'), '/music/A/x.flac'), [
        '/dl/media/home/music/A/x.flac',
        p.normalize('/mirror/music/A/x.flac'),
        '/dl/media-transcoded/opus-96/home/music/A/x.ogg',
        '/dl/media-transcoded/mp3-128/home/music/A/x.mp3',
      ]);
      expect(
          localCopyCandidates(s, Directory('/dl'), '/music/A/x.flac',
              transcoded: false),
          hasLength(2));
      expect(localCopyCandidates(s, null, '/music/A/x.flac'),
          [p.normalize('/mirror/music/A/x.flac')],
          reason: 'no download location, no tiers');
    });

    test('a path without its leading slash (an Auto DJ pick) names the same files', () {
      final s = server(mirrorRoot: '/mirror')..mirrorTiers = {'mp3-128'};
      expect(localCopyCandidates(s, Directory('/dl'), 'music/A/x.flac'),
          localCopyCandidates(s, Directory('/dl'), '/music/A/x.flac'));
      expect(localCopyCandidates(s, Directory('/dl'), 'music/A/x.flac').first,
          '/dl/media/home/music/A/x.flac');
    });

    test('a tier iOS cannot play is never offered there; elsewhere it is', () {
      final s = server()..mirrorTiers = {'opus-96', 'mp3-128', 'aac-128'};
      expect(localCopyCandidates(s, Directory('/dl'), '/m/x.flac', isIOS: true), [
        '/dl/media/home/m/x.flac',
        '/dl/media-transcoded/mp3-128/home/m/x.mp3',
        '/dl/media-transcoded/aac-128/home/m/x.aac',
      ]);
      expect(localCopyCandidates(s, Directory('/dl'), '/m/x.flac', isIOS: false),
          hasLength(4));
      expect(tierPlayable('opus-64', isIOS: true), isFalse);
      expect(tierPlayable('opus-64', isIOS: false), isTrue);
      expect(tierPlayable('mp3-192', isIOS: true), isTrue);
      expect(tierPlayable('aac-128', isIOS: true), isTrue);
      expect(tierPlayable('original', isIOS: true), isTrue);
    });

    test('a Windows root and the server\'s slashes normalise to one native path',
        () {
      final c = localCopyCandidates(
          server(mirrorRoot: r'C:\Music\'), null, '/music/A/x.flac');
      expect(c.single, r'C:\Music\music\A\x.flac');
    }, skip: !Platform.isWindows);
  });

  group('playableLocalCopy', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('playable_copy_'));
    tearDown(() => tmp.deleteSync(recursive: true));
    String put(String rel) {
      final f = File(p.join(tmp.path, rel))..createSync(recursive: true);
      return f.path;
    }

    test('the first copy on disk that the platform can decode', () {
      final s = server()..mirrorTiers = {'mp3-128'};
      final original = put('media/home/m/x.flac');
      put('media-transcoded/mp3-128/home/m/x.mp3');
      expect(playableLocalCopy(s, tmp, '/m/x.flac', isIOS: false), original);
      expect(playableLocalCopy(s, tmp, '/m/x.flac', isIOS: true), original,
          reason: 'AVPlayer plays FLAC');
      expect(playableLocalCopy(s, tmp, '/m/none.flac', isIOS: false), isNull);
    });

    test('on iOS a downloaded Ogg or Opus file is not what plays: the stream is, or a tier that can', () {
      final s = server();
      final ogg = put('media/home/m/x.ogg');
      put('media/home/m/y.opus');
      expect(playableLocalCopy(s, tmp, '/m/x.ogg', isIOS: false), ogg);
      expect(playableLocalCopy(s, tmp, '/m/x.ogg', isIOS: true), isNull,
          reason: 'null = stream, which the server transcodes for AVPlayer');
      expect(playableLocalCopy(s, tmp, '/m/y.opus', isIOS: true), isNull);
      // The file is still on the device: the badge and the download check say so.
      expect(firstExistingSync(localCopyCandidates(s, tmp, '/m/x.ogg', isIOS: true)), ogg);
      // A kept MP3 stand-in of the same track does play.
      s.mirrorTiers = {'mp3-128', 'opus-96'};
      final mp3 = put('media-transcoded/mp3-128/home/m/x.mp3');
      put('media-transcoded/opus-96/home/m/x.ogg');
      expect(playableLocalCopy(s, tmp, '/m/x.ogg', isIOS: true), mp3);
    });
  });

  group('firstExistingSync', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('local_copy_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('returns the first candidate that exists, in order', () {
      final a = File(p.join(tmp.path, 'a'));
      final b = File(p.join(tmp.path, 'b'))..writeAsStringSync('');
      expect(firstExistingSync([a.path, b.path]), b.path);
      a.writeAsStringSync('');
      expect(firstExistingSync([a.path, b.path]), a.path);
    });

    test('null when nothing exists or there are no candidates', () {
      expect(firstExistingSync([p.join(tmp.path, 'nope')]), isNull);
      expect(firstExistingSync(const []), isNull);
    });
  });
}
