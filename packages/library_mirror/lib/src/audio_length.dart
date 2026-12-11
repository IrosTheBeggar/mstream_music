import 'dart:io';
import 'dart:typed_data';

/// How long a transcode is, read from its own bytes — and so whether all of
/// it arrived.
///
/// The server streams a transcode with no length, and a response that ends
/// early because its ffmpeg died looks like any other (mStream's
/// `transcode.js` pipes the encoder to the response and only logs its exit).
/// HTTP cannot tell a whole file from a cut one. The file can: it is held
/// to the length the manifest gives its source ([lengthProblem]).
///
/// Nothing is decoded. An Ogg Opus stream's length is its last page's
/// granule position less the pre-skip its `OpusHead` names (RFC 7845, 4);
/// an MP3's and an ADTS AAC's are their frames counted, each of a fixed
/// number of samples. The Opus and MP3 readers are ports of the SD card
/// transfer's (mstream-terminal-player, `src/device/card/source/length.rs`);
/// that transfer never asks for AAC, so the ADTS reader is this package's
/// own.
class Heard {
  /// The length in milliseconds: what a player plays of it.
  final int ms;

  /// It ends as a finished stream does — an Ogg stream's last page marks
  /// its end. MP3 and ADTS have no such mark: a cut one is only short.
  final bool ended;
  const Heard(this.ms, {required this.ended});

  @override
  String toString() => 'Heard($ms ms${ended ? '' : ', not ended'})';
}

/// The most a transcode may fall short of its source's length.
const int kLengthToleranceMs = 1000;

/// What [file] — a transcode in [codec] (`mp3`, `opus` or `aac`, the
/// server's three) — says of its own length. Throws a [FormatException]
/// when the bytes are not that kind of stream at all, or stop partway
/// through one (an Ogg page cut in two).
Future<Heard> transcodeLength(File file, String codec) async {
  final raf = await file.open();
  try {
    final at = _At(raf, await raf.length());
    switch (codec) {
      case 'opus':
        return await _opus(at);
      case 'mp3':
        return await _mp3(at);
      case 'aac':
        return await _adts(at);
      default:
        throw FormatException('no length reader for $codec');
    }
  } finally {
    await raf.close();
  }
}

/// Why a transcode that reads as [heard] is not all of a track
/// [expectedMs] long — or null when it is, as far as can be told.
///
/// Only a SHORT one is held against it: a cut cannot make a stream longer,
/// so one longer than the manifest says only shows the manifest's length to
/// be off, and refusing it would keep the track off the device for good.
/// With no length from the manifest there is nothing to hold an MP3 or an
/// AAC stream to; an Ogg stream still has to end with its end mark.
String? lengthProblem(Heard heard, int? expectedMs) {
  if (!heard.ended) return 'the stream stops before its end';
  if (expectedMs != null && heard.ms + kLengthToleranceMs < expectedMs) {
    return '${_clock(heard.ms)} long, where the track is ${_clock(expectedMs)}';
  }
  return null;
}

String _clock(int ms) {
  final s = ms ~/ 1000;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}'
      '.${((ms % 1000) ~/ 100)}';
}

/// Bytes read where they lie.
class _At {
  final RandomAccessFile _raf;
  final int size;
  _At(this._raf, this.size);

  /// [len] bytes from [offset]; fewer at the end.
  Future<Uint8List> read(int offset, int len) async {
    if (offset >= size || len <= 0) return Uint8List(0);
    await _raf.setPosition(offset);
    return _raf.read(len);
  }
}

// ── Ogg Opus ────────────────────────────────────────────────────────────────

/// The largest Ogg page: its header, 255 lacing values, 255 × 255 bytes.
const int _kMaxPage = 27 + 255 + 255 * 255;

/// Ogg's CRC-32: polynomial 0x04C11DB7, no reflection, from 0.
int oggCrc(List<int> bytes) {
  var crc = 0;
  for (final b in bytes) {
    crc ^= b << 24;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x80000000) != 0
          ? ((crc << 1) ^ 0x04C11DB7) & 0xFFFFFFFF
          : (crc << 1) & 0xFFFFFFFF;
    }
  }
  return crc;
}

/// One page's header, read at the start of some bytes.
class _Page {
  final int flags;
  final int granule;
  final int serial;

  /// The header and the body: the whole page.
  final int len;

  /// Where the body starts.
  final int body;
  const _Page(this.flags, this.granule, this.serial, this.len, this.body);
}

_Page? _page(Uint8List b, [int at = 0]) {
  if (b.length - at < 27 ||
      b[at] != 0x4f || // O
      b[at + 1] != 0x67 || // g
      b[at + 2] != 0x67 || // g
      b[at + 3] != 0x53 || // S
      b[at + 4] != 0) {
    return null;
  }
  final segments = b[at + 26];
  if (b.length - at < 27 + segments) return null;
  var bodyLen = 0;
  for (var i = 0; i < segments; i++) {
    bodyLen += b[at + 27 + i];
  }
  final data = ByteData.sublistView(b, at, at + 27);
  return _Page(
    b[at + 5],
    data.getInt64(6, Endian.little),
    data.getUint32(14, Endian.little),
    27 + segments + bodyLen,
    27 + segments,
  );
}

/// The page is whole: its CRC is the one its bytes give.
bool _pageOk(Uint8List b, int at, _Page p) {
  if (b.length - at < p.len) return false;
  final copy = Uint8List.fromList(Uint8List.sublistView(b, at, at + p.len));
  final stored = ByteData.sublistView(copy).getUint32(22, Endian.little);
  copy.fillRange(22, 26, 0);
  return oggCrc(copy) == stored;
}

/// An Ogg Opus stream: its last page's granule less the pre-skip, at 48 kHz.
Future<Heard> _opus(_At at) async {
  final head = await at.read(0, _kMaxPage);
  final first = _page(head);
  if (first == null || !_pageOk(head, 0, first)) {
    throw const FormatException('no Ogg page at its start');
  }
  final packet = Uint8List.sublistView(head, first.body, first.len);
  if (first.flags & 0x02 == 0 ||
      packet.length < 19 ||
      String.fromCharCodes(packet, 0, 8) != 'OpusHead') {
    throw const FormatException('not an Ogg Opus stream');
  }
  final preSkip = packet[10] | (packet[11] << 8);

  // The last page ends where the file does: found from the end back.
  final from = at.size > _kMaxPage ? at.size - _kMaxPage : 0;
  final tail = await at.read(from, at.size - from);
  _Page? last;
  for (var k = tail.length - 27; k >= 0; k--) {
    if (tail[k] != 0x4f) continue;
    final p = _page(tail, k);
    if (p != null &&
        k + p.len == tail.length &&
        p.serial == first.serial &&
        _pageOk(tail, k, p)) {
      last = p;
      break;
    }
  }
  if (last == null) {
    throw const FormatException('the stream stops partway through a page');
  }
  if (last.granule < 0) {
    throw const FormatException('its last page ends no packet');
  }
  // 48 samples a millisecond.
  final samples = last.granule - preSkip;
  return Heard(samples > 0 ? samples ~/ 48 : 0, ended: last.flags & 0x04 != 0);
}

// ── MP3 ─────────────────────────────────────────────────────────────────────

/// What an MP3 or ADTS walk reads at a time.
const int _kBlock = 256 * 1024;

/// One MPEG audio frame's header.
class _Frame {
  /// Its length in bytes.
  final int len;
  final int samples;
  final int rate;

  /// Where a Xing or Info header would start, past the side information.
  final int sideEnd;
  const _Frame(this.len, this.samples, this.rate, this.sideEnd);
}

const List<List<int>> _kV1 = [
  [0, 32, 64, 96, 128, 160, 192, 224, 256, 288, 320, 352, 384, 416, 448],
  [0, 32, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 384],
  [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
];
const List<List<int>> _kV2 = [
  [0, 32, 48, 56, 64, 80, 96, 112, 128, 144, 160, 176, 192, 224, 256],
  [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
];

_Frame? _frame(Uint8List b, int at) {
  if (b[at] != 0xFF || b[at + 1] & 0xE0 != 0xE0) return null;
  final version = (b[at + 1] >> 3) & 3; // 0: 2.5, 2: 2, 3: 1
  final layer = (b[at + 1] >> 1) & 3; // 1: III, 2: II, 3: I
  final bitrateIndex = b[at + 2] >> 4;
  final rateIndex = (b[at + 2] >> 2) & 3;
  if (version == 1 ||
      layer == 0 ||
      bitrateIndex == 0 ||
      bitrateIndex == 15 ||
      rateIndex == 3) {
    return null;
  }
  final mpeg1 = version == 3;
  final l = 3 - layer; // 0: I, 1: II, 2: III
  final kbps = mpeg1 ? _kV1[l][bitrateIndex] : _kV2[l < 1 ? l : 1][bitrateIndex];
  final rate = switch (version) {
    3 => const [44100, 48000, 32000],
    2 => const [22050, 24000, 16000],
    _ => const [11025, 12000, 8000],
  }[rateIndex];
  final padding = (b[at + 2] >> 1) & 1;
  final mono = b[at + 3] >> 6 == 3;
  final (len, samples) = switch (l) {
    0 => ((12 * kbps * 1000 ~/ rate) * 4 + padding * 4, 384),
    1 => (144 * kbps * 1000 ~/ rate + padding, 1152),
    _ when mpeg1 => (144 * kbps * 1000 ~/ rate + padding, 1152),
    _ => (72 * kbps * 1000 ~/ rate + padding, 576),
  };
  final side = mpeg1 ? (mono ? 17 : 32) : (mono ? 9 : 17);
  return _Frame(len, samples, rate, 4 + side);
}

/// Where the audio starts: past an ID3v2 tag at the front, if there is one.
Future<int> _pastId3(_At at) async {
  final id3 = await at.read(0, 10);
  if (id3.length < 10 || String.fromCharCodes(id3, 0, 3) != 'ID3') return 0;
  var synchsafe = 0;
  for (var i = 6; i < 10; i++) {
    synchsafe = (synchsafe << 7) | (id3[i] & 0x7F);
  }
  return 10 + synchsafe + (id3[5] & 0x10 != 0 ? 10 : 0);
}

/// An MP3's length: its frames counted from the first past an ID3v2 tag, a
/// leading Xing or Info frame (no audio) left out, up to the last whole
/// frame before the end or a tag at the end.
Future<Heard> _mp3(_At at) async {
  var pos = await _pastId3(at);
  var block = Uint8List(0);
  var blockAt = pos;
  var seconds = 0.0;
  var frames = 0;
  while (pos + 4 <= at.size) {
    if (pos < blockAt || pos + 4 > blockAt + block.length) {
      block = await at.read(pos, _kBlock);
      blockAt = pos;
      if (block.length < 4) break; // shorter than its size said
    }
    final i = pos - blockAt;
    final f = _frame(block, i);
    // A tag at the end (ID3v1, APE), or bytes that are no frame: the
    // frames counted so far are the length.
    if (f == null || f.len == 0 || pos + f.len > at.size) break;
    var tagged = false;
    if (frames == 0) {
      final start = i + f.sideEnd;
      final probe = block.length >= start + 4
          ? Uint8List.sublistView(block, start, start + 4)
          : await at.read(pos + f.sideEnd, 4);
      final name = String.fromCharCodes(probe);
      tagged = name == 'Xing' || name == 'Info';
    }
    if (!tagged) seconds += f.samples / f.rate;
    frames++;
    pos += f.len;
  }
  if (seconds == 0) throw const FormatException('no MPEG audio frame in it');
  return Heard((seconds * 1000).round(), ended: true);
}

// ── AAC (ADTS) ──────────────────────────────────────────────────────────────

const List<int> _kAdtsRates = [
  96000, 88200, 64000, 48000, 44100, 32000, 24000, //
  22050, 16000, 12000, 11025, 8000, 7350,
];

/// An ADTS stream's length — what the server's `aac` transcode is: its
/// frames counted, each 1,024 samples a raw data block, up to the last
/// whole frame before the end.
Future<Heard> _adts(_At at) async {
  var pos = await _pastId3(at);
  var block = Uint8List(0);
  var blockAt = pos;
  var seconds = 0.0;
  while (pos + 7 <= at.size) {
    if (pos < blockAt || pos + 7 > blockAt + block.length) {
      block = await at.read(pos, _kBlock);
      blockAt = pos;
      if (block.length < 7) break;
    }
    final i = pos - blockAt;
    // Syncword (12 bits of ones) and layer 0.
    if (block[i] != 0xFF || block[i + 1] & 0xF6 != 0xF0) break;
    final rateIndex = (block[i + 2] >> 2) & 0x0F;
    final len = ((block[i + 3] & 0x03) << 11) |
        (block[i + 4] << 3) |
        (block[i + 5] >> 5);
    final header = block[i + 1] & 0x01 == 0 ? 9 : 7; // with a CRC, or without
    if (rateIndex >= _kAdtsRates.length || len < header) break;
    if (pos + len > at.size) break;
    seconds += 1024 * ((block[i + 6] & 0x03) + 1) / _kAdtsRates[rateIndex];
    pos += len;
  }
  if (seconds == 0) throw const FormatException('no ADTS frame in it');
  return Heard((seconds * 1000).round(), ended: true);
}
