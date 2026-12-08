// Small, real streams for the tests: a transcode is checked by reading its
// own bytes, so a fake one has to be the real container — the audio inside
// can be nothing at all.
import 'dart:convert';
import 'dart:typed_data';

import 'package:library_mirror/library_mirror.dart' show oggCrc;

Uint8List _oggPage(
    {required int flags,
    required int granule,
    required int serial,
    required int seq,
    required List<int> packet}) {
  // One packet a page, laced in segments of 255 with a short one to end it.
  final lacing = <int>[
    for (var left = packet.length; left >= 255; left -= 255) 255,
    packet.length % 255,
  ];
  final page = BytesBuilder()
    ..add(ascii.encode('OggS'))
    ..addByte(0)
    ..addByte(flags)
    ..add((ByteData(8)..setInt64(0, granule, Endian.little)).buffer.asUint8List())
    ..add((ByteData(4)..setUint32(0, serial, Endian.little)).buffer.asUint8List())
    ..add((ByteData(4)..setUint32(0, seq, Endian.little)).buffer.asUint8List())
    ..add(const [0, 0, 0, 0]) // the CRC, filled in below
    ..addByte(lacing.length)
    ..add(lacing)
    ..add(packet);
  final bytes = page.toBytes();
  ByteData.sublistView(bytes).setUint32(22, oggCrc(bytes), Endian.little);
  return bytes;
}

/// An Ogg Opus stream [ms] long whose audio pages carry [payload] (so a
/// test can tell one file from another): the head, the tags, then a page
/// every second up to the last, which is marked as the end unless [eos] is
/// off. [cut] drops that many bytes from the end.
Uint8List oggOpus(
    {required int ms,
    List<int> payload = const [],
    bool eos = true,
    int preSkip = 312,
    int serial = 0x4d535452,
    int cut = 0}) {
  final head = BytesBuilder()
    ..add(ascii.encode('OpusHead'))
    ..addByte(1) // version
    ..addByte(2) // channels
    ..add([preSkip & 0xFF, preSkip >> 8])
    ..add((ByteData(4)..setUint32(0, 48000, Endian.little)).buffer.asUint8List())
    ..add(const [0, 0]) // gain
    ..addByte(0); // mapping family
  final out = BytesBuilder()
    ..add(_oggPage(flags: 0x02, granule: 0, serial: serial, seq: 0, packet: head.toBytes()))
    ..add(_oggPage(
        flags: 0, granule: 0, serial: serial, seq: 1, packet: ascii.encode('OpusTags\u0000\u0000\u0000\u0000\u0000\u0000\u0000\u0000')));
  final pages = (ms / 1000).ceil().clamp(1, 1 << 20);
  for (var i = 1; i <= pages; i++) {
    final last = i == pages;
    final at = last ? ms : i * 1000;
    out.add(_oggPage(
        flags: last && eos ? 0x04 : 0,
        granule: preSkip + at * 48,
        serial: serial,
        seq: i + 1,
        packet: [...payload, i & 0xFF]));
  }
  final bytes = out.toBytes();
  return Uint8List.sublistView(bytes, 0, bytes.length - cut);
}

/// An MP3 about [ms] long (whole frames of 26 ms): MPEG-1 Layer III, 128k,
/// 44.1 kHz, every frame a header and [payload] repeated or zeros. With
/// [id3], a small ID3v2 tag in front; with [xing], a leading Info frame,
/// which is no audio.
Uint8List mp3({required int ms, List<int> payload = const [], bool id3 = false, bool xing = false}) {
  const frameLen = 144 * 128 * 1000 ~/ 44100; // 417
  Uint8List frame({bool info = false}) {
    final f = Uint8List(frameLen);
    f[0] = 0xFF;
    f[1] = 0xFB; // MPEG-1, Layer III, no CRC
    f[2] = 0x90; // 128k, 44.1 kHz, no padding
    f[3] = 0x00; // stereo
    if (info) {
      f.setAll(4 + 32, ascii.encode('Info'));
    } else {
      for (var i = 0; i < payload.length && 40 + i < frameLen; i++) {
        f[40 + i] = payload[i];
      }
    }
    return f;
  }

  final out = BytesBuilder();
  if (id3) {
    out
      ..add(ascii.encode('ID3'))
      ..add(const [4, 0, 0])
      ..add(const [0, 0, 0, 20]) // 20 bytes of tag, synchsafe
      ..add(Uint8List(20));
  }
  if (xing) out.add(frame(info: true));
  final frames = (ms * 44100 / 1152 / 1000).round().clamp(1, 1 << 24);
  for (var i = 0; i < frames; i++) {
    out.add(frame());
  }
  return out.toBytes();
}

/// An ADTS AAC stream about [ms] long (whole frames of 23 ms at 44.1 kHz,
/// 21 ms at 48 kHz), each frame a 7-byte header and [payload] or zeros.
Uint8List adts({required int ms, List<int> payload = const [], int rate = 44100}) {
  const rates = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350];
  final index = rates.indexOf(rate);
  const len = 64;
  final frame = Uint8List(len);
  frame[0] = 0xFF;
  frame[1] = 0xF1; // MPEG-4, layer 0, no CRC
  frame[2] = (1 << 6) | (index << 2); // AAC LC
  frame[3] = (2 << 6) | (len >> 11); // two channels
  frame[4] = (len >> 3) & 0xFF;
  frame[5] = ((len & 0x07) << 5) | 0x1F;
  frame[6] = 0xFC; // one raw data block
  for (var i = 0; i < payload.length && 7 + i < len; i++) {
    frame[7 + i] = payload[i];
  }
  final out = BytesBuilder();
  final frames = (ms * rate / 1024 / 1000).round().clamp(1, 1 << 24);
  for (var i = 0; i < frames; i++) {
    out.add(frame);
  }
  return out.toBytes();
}

/// A transcode of a track [ms] long as the server would make it for
/// [codec] (`mp3`, `opus`, `aac`), carrying [mark] so tests can tell whose
/// it is.
Uint8List transcodeOf(String codec, {required int ms, String mark = ''}) {
  final payload = utf8.encode(mark);
  return switch (codec) {
    'opus' => oggOpus(ms: ms, payload: payload),
    'aac' => adts(ms: ms, payload: payload),
    _ => mp3(ms: ms, payload: payload),
  };
}

/// Whether [bytes] — one of the streams above — carries [mark].
bool carries(List<int> bytes, String mark) {
  final needle = utf8.encode(mark);
  outer:
  for (var i = 0; i + needle.length <= bytes.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (bytes[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}
