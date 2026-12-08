import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'audio_fixtures.dart';

/// A tiny mStream: one library with two files, no art, empty lists.
class FakeMStream {
  final Map<String, List<int>> files = {
    '/music/a.mp3': utf8.encode('abc'),
    '/music/b.mp3': utf8.encode('defg'),
  };
  String revision = 'r1';
  int manifestCalls = 0;
  int mediaCalls = 0;
  final List<Map<String, String>> transcodeCalls = [];

  /// The bulk transcodes this server runs at once; null for one from before
  /// it knew of them (no `/api/` block for it).
  int? bulk;

  /// The server has no working ffmpeg: its `/api/` says so, and its
  /// /transcode answers 500.
  bool noFfmpeg = false;

  Future<http.Response> handle(http.Request r) async {
    final path = Uri.decodeComponent(r.url.path);
    if (path == '/api/' && noFfmpeg) {
      return http.Response(jsonEncode({'features': {'transcode': false}}), 200);
    }
    if (path == '/api/' && bulk != null) {
      return http.Response(
          jsonEncode({
            'features': {
              'transcode': {'bulk': {'concurrency': bulk}}
            }
          }),
          200);
    }
    if (path.endsWith('/sync/manifest')) {
      manifestCalls++;
      if (r.headers['If-None-Match'] == '"$revision"') {
        return http.Response('', 304);
      }
      var id = 0;
      return http.Response(
          jsonEncode({
            'revision': revision,
            'scanning': false,
            'next': null,
            'entries': [
              for (final e in files.entries)
                {
                  'filepath': e.key.substring(1),
                  'id': ++id,
                  'file-size': e.value.length,
                  'modified': 1700000000000,
                  'hash': md5.convert(e.value).toString(),
                  'hash-v': 2,
                  'metadata': {'title': p.basename(e.key)},
                }
            ],
          }),
          200);
    }
    if (path.startsWith('/transcode/')) {
      transcodeCalls.add(r.url.queryParameters);
      if (noFfmpeg) return http.Response('{"error":"transcoding disabled"}', 500);
      final bytes = files[path.substring('/transcode'.length)];
      return bytes == null
          ? http.Response('nope', 404)
          // A real MP3 stream, as /transcode makes: the copy is read to
          // see that all of it came.
          : http.Response.bytes(
              mp3(ms: 3000, payload: [...utf8.encode('t:'), ...bytes]), 200);
    }
    if (path.startsWith('/media/')) {
      mediaCalls++;
      final bytes = files[path.substring('/media'.length)];
      return bytes == null
          ? http.Response('nope', 404)
          : http.Response.bytes(bytes, 200);
    }
    if (path.endsWith('/db/albums')) return http.Response('{"albums":[]}', 200);
    if (path.endsWith('/db/artists')) return http.Response('{"artists":[]}', 200);
    if (path.endsWith('/db/genres')) return http.Response('{"genres":[]}', 200);
    if (path.endsWith('/playlist/getall')) return http.Response('[]', 200);
    if (path.endsWith('/db/rated')) return http.Response('[]', 200);
    return http.Response('unknown $path', 404);
  }
}

void main() {
  test('parseRule accepts kind:key and rejects the rest', () {
    expect(parseRule('library:music'), (kind: 'library', key: 'music'));
    expect(parseRule('album:Be Somebody'), (kind: 'album', key: 'Be Somebody'));
    expect(parseRule('folder:/music/Live: 1999'),
        (kind: 'folder', key: '/music/Live: 1999'));
    expect(() => parseRule('music'), throwsFormatException);
    expect(() => parseRule('genre:Rock'), throwsFormatException);
    expect(() => parseRule('album:'), throwsFormatException);
  });

  test('--help and missing arguments', () async {
    final out = StringBuffer();
    final err = StringBuffer();
    expect(await runCli(['--help'], out: out, err: err), CliExit.ok);
    expect(out.toString(), contains('--server'));
    expect(await runCli(['--dest', 'x'], out: out, err: err), CliExit.fatal);
    expect(err.toString(), contains('--server and --dest are required'));
  });

  test('a copy from the command line: first run, 304 run, a dropped rule', () async {
    final tmp = Directory.systemTemp.createTempSync('cli_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final srv = FakeMStream();
    final client = MockClient(srv.handle);
    final base = ['--server', 'http://h:3000', '--dest', tmp.path, '--name', 's', '--quiet'];
    final out = StringBuffer();
    final err = StringBuffer();

    expect(await runCli([...base, '--keep', 'library:music'], client: client, out: out, err: err),
        CliExit.ok, reason: err.toString());
    expect(out.toString(), contains('2 new'));
    expect(File(p.join(tmp.path, 'media', 's', 'music', 'a.mp3')).readAsStringSync(), 'abc');
    expect(File(p.join(tmp.path, 'media', 's', 'music', 'b.mp3')).readAsStringSync(), 'defg');
    expect(File(p.join(tmp.path, '.mstream-index.db')).existsSync(), isTrue);
    expect(srv.mediaCalls, 2);

    // The rule lives in the index: a bare second run is one 304 and nothing else.
    out.clear();
    expect(await runCli(base, client: client, out: out, err: err), CliExit.ok);
    expect(out.toString(), contains('0 new'));
    expect(out.toString(), contains('2 unchanged'));
    expect(srv.mediaCalls, 2);

    out.clear();
    expect(await runCli([...base, '--list-rules'], client: client, out: out, err: err), CliExit.ok);
    expect(out.toString().trim(), 'library:music');

    // Dropping the rule trashes the copy, into the dated bucket.
    out.clear();
    expect(await runCli([...base, '--drop', 'library:music'], client: client, out: out, err: err), CliExit.ok);
    expect(out.toString(), contains('2 trashed'));
    expect(File(p.join(tmp.path, 'media', 's', 'music', 'a.mp3')).existsSync(), isFalse);
    expect(Directory(p.join(tmp.path, '.mstream-trash', 's')).listSync(), isNotEmpty);
  });

  test('--quality keeps a transcoded tier: its own tree, shown after the rule, dropped as one', () async {
    final tmp = Directory.systemTemp.createTempSync('cli_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final srv = FakeMStream();
    final client = MockClient(srv.handle);
    final base = ['--server', 'http://h:3000', '--dest', tmp.path, '--name', 's', '--quiet'];
    final out = StringBuffer();
    final err = StringBuffer();
    final ogg = p.join(tmp.path, 'media-transcoded', 'mp3-128', 's', 'music', 'a.mp3');

    expect(await runCli([...base, '--keep', 'library:music', '--quality', 'mp3-128'],
        client: client, out: out, err: err), CliExit.ok, reason: err.toString());
    expect(out.toString(), contains('2 new'));
    expect(srv.mediaCalls, 0);
    expect(srv.transcodeCalls, hasLength(2));
    expect(srv.transcodeCalls.first, {'codec': 'mp3', 'bitrate': '128k'});
    expect(carries(File(ogg).readAsBytesSync(), 't:abc'), isTrue);
    expect(Directory(p.join(tmp.path, 'media')).existsSync(), isFalse);

    out.clear();
    expect(await runCli([...base, '--list-rules'], client: client, out: out, err: err), CliExit.ok);
    expect(out.toString().trim(), 'library:music (mp3-128)');

    out.clear();
    expect(await runCli([...base, '--drop', 'library:music'], client: client, out: out, err: err), CliExit.ok);
    expect(out.toString(), contains('2 trashed'));
    expect(File(ogg).existsSync(), isFalse);

    // A server that takes bulk transcodes is asked for them as such. (At
    // another tier: the one just dropped would come back out of the trash.)
    srv
      ..bulk = 2
      ..transcodeCalls.clear();
    expect(await runCli([...base, '--keep', 'library:music', '--quality', 'mp3-192'],
        client: client, out: out, err: err), CliExit.ok, reason: err.toString());
    expect(srv.transcodeCalls, hasLength(2));
    expect(srv.transcodeCalls.first, {'codec': 'mp3', 'bitrate': '192k', 'bulk': '1'});

    // A quality that is not a tier is refused before anything runs.
    expect(await runCli([...base, '--keep', 'library:music', '--quality', 'flac'],
        client: client, out: out, err: err), CliExit.fatal);
    expect(err.toString(), contains('a quality is original or <codec>-<kbps>'));
  });

  test('a server with no ffmpeg is not asked for transcodes: they wait, and the run says so', () async {
    final tmp = Directory.systemTemp.createTempSync('cli_noffmpeg_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final srv = FakeMStream()..noFfmpeg = true;
    final client = MockClient(srv.handle);
    final base = ['--server', 'http://h:3000', '--dest', tmp.path, '--name', 's', '--quiet'];
    final out = StringBuffer();
    final err = StringBuffer();

    // Run after run: nothing is asked of a transcoder that is not there,
    // so nothing fails, and nothing is given up on before it is.
    for (var i = 0; i < 5; i++) {
      out.clear();
      expect(
          await runCli([...base, if (i == 0) ...['--keep', 'library:music', '--quality', 'mp3-128']],
              client: client, out: out, err: err),
          CliExit.partial,
          reason: 'the copy is not whole yet: ${err.toString()}');
      expect(out.toString(), contains('0 failed'));
      expect(out.toString(), contains('2 left for later'));
    }
    expect(srv.transcodeCalls, isEmpty);

    // ffmpeg is installed: the next plain run brings them.
    srv.noFfmpeg = false;
    out.clear();
    expect(await runCli(base, client: client, out: out, err: err), CliExit.ok, reason: err.toString());
    expect(out.toString(), contains('2 new'));
    expect(out.toString(), isNot(contains('left for later')));
    expect(srv.transcodeCalls, hasLength(2));
  });

  test('the password and the token can come from the environment instead of the arguments', () async {
    final tmp = Directory.systemTemp.createTempSync('cli_env_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final srv = FakeMStream();
    final logins = <Map<String, String>>[];
    final tokens = <String?>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/login')) {
        logins.add(r.bodyFields);
        return http.Response(jsonEncode({'token': 'jwt'}), 200);
      }
      if (r.url.path.endsWith('/sync/manifest')) tokens.add(r.headers['x-access-token']);
      return srv.handle(r);
    });
    Future<int> run(List<String> args, Map<String, String> env) => runCli(
        ['--server', 'http://h', '--dest', tmp.path, '--quiet', ...args],
        client: client, out: StringBuffer(), err: StringBuffer(), environment: env);

    expect(await run(['--user', 'paul'], {'MSTREAM_PASSWORD': 'from-env'}), CliExit.ok);
    expect(logins.single, {'username': 'paul', 'password': 'from-env'});
    expect(await run(['--user', 'paul', '--password', 'typed'], {'MSTREAM_PASSWORD': 'from-env'}),
        CliExit.ok);
    expect(logins.last['password'], 'typed', reason: 'an argument still wins');
    expect(await run([], {'MSTREAM_TOKEN': 'env-token'}), CliExit.ok);
    expect(tokens.last, 'env-token');
  });

  test('an unreachable server is a fatal exit with the reason on stderr', () async {
    final tmp = Directory.systemTemp.createTempSync('cli_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final client = MockClient((_) async => throw const SocketException('down'));
    final out = StringBuffer();
    final err = StringBuffer();
    expect(await runCli(['--server', 'http://h', '--dest', tmp.path, '--quiet'],
        client: client, out: out, err: err), CliExit.fatal);
    expect(out.toString(), contains('failed:'));
  });
}
