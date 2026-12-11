import 'dart:io';
import 'dart:typed_data';

import 'package:library_mirror/library_mirror.dart';
import 'package:test/test.dart';

import 'audio_fixtures.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('audio_length_'));
  tearDown(() {
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  var n = 0;
  Future<Heard> heard(String codec, List<int> bytes) {
    final f = File('${tmp.path}/${n++}')..writeAsBytesSync(bytes);
    return transcodeLength(f, codec);
  }

  group('Ogg Opus', () {
    test('its length is its last page\'s granule less the pre-skip', () async {
      final h = await heard('opus', oggOpus(ms: 187500));
      expect(h.ms, 187500);
      expect(h.ended, isTrue);
      expect((await heard('opus', oggOpus(ms: 1, preSkip: 3840))).ms, 1);
      // Larger than the tail that is searched for the last page.
      final long = await heard('opus', oggOpus(ms: 400000, payload: List.filled(600, 7)));
      expect(long.ms, 400000);
    });

    test('cut at a page\'s edge it has no end mark; cut inside a page it is no stream', () async {
      final whole = oggOpus(ms: 5000);
      final lastPage = whole.length - oggOpus(ms: 4000, eos: false).length;
      final atEdge = await heard('opus', oggOpus(ms: 5000, cut: lastPage));
      expect(atEdge.ended, isFalse);
      expect(atEdge.ms, 4000);
      expect(lengthProblem(atEdge, 5000), 'the stream stops before its end');
      expect(lengthProblem(atEdge, null), isNotNull, reason: 'whatever the manifest says');

      await expectLater(heard('opus', oggOpus(ms: 5000, cut: 3)),
          throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('partway through a page'))));
    });

    test('a damaged last page is not taken for the end', () async {
      final bytes = oggOpus(ms: 5000);
      bytes[bytes.length - 1] ^= 0xFF; // its CRC no longer holds
      await expectLater(heard('opus', bytes), throwsFormatException);
    });

    test('other bytes are refused: no Ogg, another codec in Ogg, another stream\'s page at the end', () async {
      await expectLater(heard('opus', mp3(ms: 2000)), throwsFormatException);
      final vorbis = oggOpus(ms: 2000);
      vorbis.setAll(28, 'vorbis\u0000\u0000'.codeUnits); // the head's magic
      await expectLater(heard('opus', vorbis), throwsFormatException);
      final spliced = Uint8List.fromList(
          [...oggOpus(ms: 2000, cut: 0, eos: false), ...oggOpus(ms: 9000, serial: 99).skip(100)]);
      await expectLater(heard('opus', spliced), throwsFormatException);
    });
  });

  group('MP3', () {
    test('its length is its frames counted', () async {
      final h = await heard('mp3', mp3(ms: 187500));
      expect((h.ms - 187500).abs(), lessThan(27), reason: 'whole frames of 26 ms');
      expect(h.ended, isTrue);
    });

    test('a tag in front and an Info frame are no audio; a tag at the end ends the count', () async {
      final plain = (await heard('mp3', mp3(ms: 60000))).ms;
      expect((await heard('mp3', mp3(ms: 60000, id3: true))).ms, plain);
      expect((await heard('mp3', mp3(ms: 60000, xing: true))).ms, plain);
      final tagged = [...mp3(ms: 60000), ...'TAG'.codeUnits, ...List.filled(125, 0)];
      expect((await heard('mp3', tagged)).ms, plain);
    });

    test('a cut one is short by what was cut, to the frame', () async {
      final whole = mp3(ms: 200000);
      final half = await heard('mp3', whole.sublist(0, whole.length ~/ 2));
      expect((half.ms - 100000).abs(), lessThan(40));
      expect(lengthProblem(half, 200000), contains('1:39.9 long, where the track is 3:20.0'));
      // A frame cut in two is not counted.
      final ragged = await heard('mp3', whole.sublist(0, 417 * 100 + 200));
      expect(ragged.ms, (await heard('mp3', whole.sublist(0, 417 * 100))).ms);
    });

    test('what is no MP3 at all is refused', () async {
      await expectLater(heard('mp3', 'not audio'.codeUnits), throwsFormatException);
      await expectLater(heard('mp3', <int>[]), throwsFormatException);
      await expectLater(heard('mp3', oggOpus(ms: 3000)), throwsFormatException);
    });
  });

  group('AAC (ADTS)', () {
    test('its length is its frames counted, at the rate they name', () async {
      final h = await heard('aac', adts(ms: 187500));
      expect((h.ms - 187500).abs(), lessThan(24));
      expect((await heard('aac', adts(ms: 30000, rate: 48000))).ms, closeTo(30000, 22));
      final whole = adts(ms: 100000);
      final cut = await heard('aac', whole.sublist(0, whole.length ~/ 4 + 10));
      expect((cut.ms - 25000).abs(), lessThan(50));
      await expectLater(heard('aac', mp3(ms: 2000)), throwsFormatException);
    });
  });

  test('held to the manifest\'s length: only a short one is refused', () {
    expect(lengthProblem(const Heard(180000, ended: true), 180000), isNull);
    expect(lengthProblem(const Heard(179000, ended: true), 180000), isNull,
        reason: 'an encoder may end up to a second early');
    expect(lengthProblem(const Heard(178999, ended: true), 180000), isNotNull);
    expect(lengthProblem(const Heard(240000, ended: true), 180000), isNull,
        reason: 'a cut never lengthens: the manifest\'s length is what is off');
    expect(lengthProblem(const Heard(5, ended: true), null), isNull,
        reason: 'nothing to hold it to');
    expect(lengthProblem(const Heard(180000, ended: false), 180000), isNotNull);
  });

  test('an unknown codec has no reader', () async {
    await expectLater(heard('flac', mp3(ms: 1000)), throwsFormatException);
  });
}
