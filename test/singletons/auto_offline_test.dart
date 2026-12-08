import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;

import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/library_index.dart';
import 'package:mstream_music/singletons/outbox.dart';
import 'package:mstream_music/singletons/server_list.dart';
import 'package:mstream_music/util/connectivity_probe.dart';

/// A proxy configured on the host would answer for any address (an HTTP
/// error is still an answer): go direct, so a closed port refuses outright.
class _NoProxy extends HttpOverrides {
  @override
  String findProxyFromEnvironment(Uri url, Map<String, String>? environment) =>
      'DIRECT';
}

/// A port nothing listens on: bound once and released.
Future<int> _closedPort() async {
  final sock = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = sock.port;
  await sock.close();
  return port;
}

/// What mStream answers `GET /api/` with since #932: the layered body.
const _layered = {
  'server': '6.30.0',
  'features': <String, dynamic>{},
  'user': {'vpaths': <String>[]},
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;
  late int port;
  final listeners = <HttpServer>[];
  final hits = <String, int>{};

  /// A loopback server named [name] that answers every request through
  /// [answer], counting them.
  Future<Server> serverNamed(
      String name, void Function(HttpRequest req) answer) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    listeners.add(http);
    http.listen((req) {
      hits[name] = (hits[name] ?? 0) + 1;
      answer(req);
    });
    return Server('http://127.0.0.1:${http.port}', null, null, null, name);
  }

  void status(HttpRequest req, int code, [String body = '']) => req.response
    ..statusCode = code
    ..write(body)
    ..close();

  /// mStream itself: the layered `/api/`, an empty list for the rest.
  void mstream(HttpRequest req) {
    req.response.headers.contentType = ContentType.json;
    status(req, 200, jsonEncode(req.uri.path == '/api/' ? _layered : []));
  }

  /// A track the manifest lists with a copy on this device — what the
  /// offline lists have to show for [server].
  void keepCopy(String server) {
    final ix = LibraryIndexManager().index!;
    ix.upsertTracks(server, [const RemoteTrack(id: 1, path: '/m/a.mp3')], 'r1');
    ix.upsertLocal(LocalFile(
        server: server,
        path: '/m/a.mp3',
        localPath: '/dl/media/$server/m/a.mp3',
        state: LocalState.ok,
        origin: LocalOrigin.mirror));
  }

  setUp(() async {
    HttpOverrides.global = _NoProxy();
    port = await _closedPort();
    tmp = Directory.systemTemp.createTempSync('auto_offline_');
    // A ping that succeeds persists the capabilities it learned.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => tmp.path);
    await LibraryIndexManager().open(path: p.join(tmp.path, 'index.db'));
    ServerManager.autoOfflineRetry = const Duration(milliseconds: 600);
    ServerManager.hasNetwork = () async => true;
    hits.clear();
  });
  tearDown(() async {
    HttpOverrides.global = null;
    ServerManager.autoOfflineRetry = const Duration(seconds: 6);
    ServerManager.hasNetwork = hasConnectivity;
    OutboxManager().sender = OutboxManager.post;
    ServerManager().serverList.clear();
    for (final l in listeners) {
      await l.close(force: true);
    }
    listeners.clear();
    await ServerManager().writeServerFile().catchError((_) {});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    LibraryIndexManager().close();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('one failed ping only schedules a retry; the retry failing switches to the copy', () async {
    // A closed port refuses at once: every ping fails fast.
    final s = Server('http://127.0.0.1:$port', null, null, null, 'home');
    ServerManager().serverList.add(s);
    keepCopy('home');

    await ServerManager().getServerPaths(s);
    expect(s.browseOffline, isFalse, reason: 'a suspicion, not a verdict');
    expect(s.offlineAuto, isFalse);

    // A second failure while the retry is still due changes nothing.
    await ServerManager().getServerPaths(s);
    expect(s.browseOffline, isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(s.browseOffline, isTrue, reason: 'the retry failed too');
    expect(s.offlineAuto, isTrue);
  });

  test('with no network at all the copy stands in at once', () async {
    ServerManager.hasNetwork = () async => false;
    final s = Server('http://127.0.0.1:$port', null, null, null, 'home');
    ServerManager().serverList.add(s);
    keepCopy('home');
    await ServerManager().getServerPaths(s);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(s.browseOffline, isTrue, reason: 'nothing could answer the retry either');
    expect(s.offlineAuto, isTrue);
  });

  test('an index with nothing on this device never switches: empty lists are no copy', () async {
    // The manifest is indexed for every server that speaks it, kept or not.
    final s = Server('http://127.0.0.1:$port', null, null, null, 'streams');
    ServerManager().serverList.add(s);
    final ix = LibraryIndexManager().index!;
    ix.upsertTracks('streams', [const RemoteTrack(id: 1, path: '/m/a.mp3')], 'r1');
    // A copy that failed to land, and a download the manifest does not list,
    // are nothing the offline lists could show either.
    ix.upsertLocal(const LocalFile(server: 'streams', path: '/m/a.mp3',
        localPath: '/dl/a.mp3', state: LocalState.failed, origin: LocalOrigin.mirror));
    ix.upsertLocal(const LocalFile(server: 'streams', path: '/m/other.mp3',
        localPath: '/dl/other.mp3', state: LocalState.ok, origin: LocalOrigin.manual));
    expect(ix.hasOfflineTracks('streams'), isFalse);
    ServerManager.hasNetwork = () async => false;
    await ServerManager().getServerPaths(s);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(s.browseOffline, isFalse);
  });

  test('without index rows a failed ping never switches', () async {
    final s = Server('http://127.0.0.1:$port', null, null, null, 'empty');
    ServerManager().serverList.add(s);
    await ServerManager().getServerPaths(s);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(s.browseOffline, isFalse);
  });

  test('an answer that is not the server\'s — a proxy\'s 502 — is a failed ping, not a reason to stay online', () async {
    // nginx with the backend down: every route answers, none of them mStream.
    final s = await serverNamed('proxied', (req) => status(req, 502, '<html>Bad Gateway</html>'));
    ServerManager().serverList.add(s);
    keepCopy('proxied');
    var replays = 0;
    OutboxManager().enqueue(s, OutboxOp.rate, {'filepath': 'm/a.mp3', 'rating': 8});
    OutboxManager().sender = (_, _) async => replays++;

    await ServerManager().getServerPaths(s);
    expect(s.browseOffline, isFalse, reason: 'first strike');
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(s.browseOffline, isTrue, reason: 'the retry got the same non-answer');
    expect(s.offlineAuto, isTrue);
    final asked = hits['proxied']!;
    expect(asked, 4, reason: '/api/ and /api/v1/ping, twice');
    expect(replays, 0, reason: 'queued writes are for the server, not for what answers in its place');
    expect(OutboxManager().pending(s), 1);

    // ...and it does not keep asking every retry interval from here on.
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    expect(hits['proxied'], asked);
    expect(s.browseOffline, isTrue);
  });

  test('the same non-answer does not bring an automatic switch back online', () async {
    final s = (await serverNamed('proxied', (req) => status(req, 503)))
      ..browseOffline = true
      ..offlineAuto = true;
    ServerManager().serverList.add(s);
    keepCopy('proxied');
    ServerManager().recheckOffline();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(hits['proxied'], greaterThan(0));
    expect(s.browseOffline, isTrue);
    expect(s.offlineAuto, isTrue);
  });

  test('the network coming back asks again only the servers the copy stands in for', () async {
    final away = (await serverNamed('away', mstream))
      ..browseOffline = true
      ..offlineAuto = true;
    final chosen = (await serverNamed('chosen', mstream))..browseOffline = true;
    final online = await serverNamed('online', mstream);
    ServerManager().serverList.addAll([away, chosen, online]);
    OutboxManager().enqueue(away, OutboxOp.rate, {'filepath': 'm/a.mp3', 'rating': 8});
    final replayed = <String>[];
    OutboxManager().sender = (s, _) async => replayed.add(s.localname);

    ServerManager().recheckOffline();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    expect(hits['away'], greaterThan(0), reason: 'switched automatically: asked');
    expect(hits['chosen'], isNull, reason: 'browsed by choice: left alone');
    expect(hits['online'], isNull, reason: 'not on the copy at all');
    // The server itself answered: back online, and what was queued is sent.
    expect(away.offlineAuto, isFalse, reason: 'it answered: back online');
    expect(away.browseOffline, isFalse);
    expect(away.serverVersion, '6.30.0');
    expect(replayed, ['away']);
    expect(chosen.browseOffline, isTrue);
  });

  test('leaving the copy sends what was queued only once the server has answered', () async {
    // Still unreachable: nothing is sent, and the copy takes over again.
    final down = Server('http://127.0.0.1:$port', null, null, null, 'down')
      ..browseOffline = true;
    ServerManager().serverList.add(down);
    keepCopy('down');
    OutboxManager().enqueue(down, OutboxOp.rate, {'filepath': 'm/a.mp3', 'rating': 8});
    final replayed = <String>[];
    OutboxManager().sender = (s, _) async => replayed.add(s.localname);
    ServerManager().leaveOffline(down);
    expect(down.browseOffline, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(replayed, isEmpty);
    expect(OutboxManager().pending(down), 1);
    expect(down.browseOffline, isTrue, reason: 'two failed pings: the copy again');

    // Reachable: the ping answers, then the queue goes.
    final up = (await serverNamed('up', mstream))..browseOffline = true;
    ServerManager().serverList.add(up);
    OutboxManager().enqueue(up, OutboxOp.rate, {'filepath': 'm/a.mp3', 'rating': 6});
    ServerManager().leaveOffline(up);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(replayed, ['up']);
    expect(up.browseOffline, isFalse);
  });
}
