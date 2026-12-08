import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_mirror/library_mirror.dart';
import 'package:path/path.dart' as p;

import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/library_index.dart';
import 'package:mstream_music/singletons/outbox.dart';

void main() {
  late Directory tmp;
  final server = Server('http://h', null, null, null, 'home');
  final ob = OutboxManager();

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('outbox_');
    LibraryIndexManager().close();
    await LibraryIndexManager().open(path: p.join(tmp.path, 'index.db'));
    LibraryIndexManager().index!.upsertTracks('home', const [
      RemoteTrack(id: 1, path: '/music/a.mp3', title: 'A', artist: 'Ann'),
      RemoteTrack(id: 2, path: '/music/b.mp3', title: 'B', artist: 'Bob'),
    ], 'r1');
    ob.now = () => DateTime.fromMillisecondsSinceEpoch(1000);
  });
  tearDown(() {
    LibraryIndexManager().close();
    ob.sender = OutboxManager.post;
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('enqueue mirrors the write into the index and counts as pending', () {
    expect(ob.enqueue(server, OutboxOp.rate, {'filepath': 'music/a.mp3', 'rating': 8}),
        isTrue);
    expect(ob.enqueue(server, OutboxOp.playlistAdd, {'playlist': 'Mix', 'song': 'music/b.mp3'}),
        isTrue);
    final ix = LibraryIndexManager().index!;
    expect(ix.rated('home').single.path, '/music/a.mp3');
    expect(ix.rated('home').single.rating, 8);
    expect(ix.playlistItems('home', 'Mix').single.path, '/music/b.mp3');
    expect(ob.pending(server), 2);
    expect(ix.outbox('home').first.created, 1000);
    expect(ix.outbox('home').first.payload, {'filepath': 'music/a.mp3', 'rating': 8});
  });

  test('replay: in order, a rejected write is dropped, a network failure stops it',
      () async {
    ob.enqueue(server, OutboxOp.rate, {'filepath': 'music/a.mp3', 'rating': 8});
    ob.enqueue(server, OutboxOp.playlistNew, {'title': 'Bad'});
    ob.enqueue(server, OutboxOp.playlistRename, {'oldName': 'Bad', 'newName': 'Good'});
    ob.enqueue(server, OutboxOp.playlistDelete, {'playlistname': 'Good'});
    final sent = <String>[];
    ob.sender = (s, e) async {
      sent.add(e.op);
      if (e.op == OutboxOp.playlistNew) throw const OutboxRejected(400);
      if (e.op == OutboxOp.playlistRename) throw const SocketException('down');
    };
    await ob.replay(server);
    expect(sent, [OutboxOp.rate, OutboxOp.playlistNew, OutboxOp.playlistRename]);
    final left = LibraryIndexManager().index!.outbox('home');
    expect(left.map((e) => e.op), [OutboxOp.playlistRename, OutboxOp.playlistDelete]);
    expect(left.first.attempts, 1);
    expect(left.first.lastError, contains('down'));

    // The next ping resumes from the failed one.
    sent.clear();
    ob.sender = (s, e) async => sent.add(e.op);
    await ob.replay(server);
    expect(sent, [OutboxOp.playlistRename, OutboxOp.playlistDelete]);
    expect(ob.pending(server), 0);
  });

  test('only mStream\'s own refusal drops a write; a stand-in\'s error keeps it', () async {
    // The server's refusals all carry {"error": …}.
    expect(OutboxManager.isServerRejection(400, '{"error":"Playlist Already Exists"}'), isTrue);
    expect(OutboxManager.isServerRejection(403, '{"error":"Access Denied"}'), isTrue);
    expect(OutboxManager.isServerRejection(404, '{"error":"Not Found"}'), isTrue);
    // A reverse proxy with the backend down, a firewall, a captive portal.
    expect(OutboxManager.isServerRejection(404, '404 page not found'), isFalse);
    expect(OutboxManager.isServerRejection(403, '<html><body>Forbidden</body></html>'), isFalse);
    expect(OutboxManager.isServerRejection(404, ''), isFalse);
    expect(OutboxManager.isServerRejection(404, '{"message":"no route"}'), isFalse);
    expect(OutboxManager.isServerRejection(400, '["error"]'), isFalse);
    // Hiccups are retried whoever sends them; 5xx was never a refusal.
    for (final code in [401, 408, 429, 500, 502, 503]) {
      expect(OutboxManager.isServerRejection(code, '{"error":"x"}'), isFalse, reason: '$code');
    }

    Future<void> post(int code, String body) => http.runWithClient(
        () => OutboxManager.post(
            server,
            const OutboxEntry(id: 1, server: 'home', op: OutboxOp.rate,
                payload: {'filepath': 'music/a.mp3', 'rating': 8}, created: 0)),
        () => MockClient((_) async => http.Response(body, code)));
    await post(200, '{}');
    await expectLater(post(400, jsonEncode({'error': 'bad rating'})),
        throwsA(isA<OutboxRejected>()));
    await expectLater(post(404, '404 page not found'), throwsA(isA<HttpException>()));
    await expectLater(post(403, '<html>blocked</html>'), throwsA(isA<HttpException>()));

    // End to end: Traefik answers 404 for everything while the container is
    // down. Nothing is dropped; the write goes once the server is back.
    ob.enqueue(server, OutboxOp.rate, {'filepath': 'music/a.mp3', 'rating': 8});
    ob.enqueue(server, OutboxOp.playlistNew, {'title': 'Mix'});
    await http.runWithClient(() => ob.replay(server),
        () => MockClient((_) async => http.Response('404 page not found', 404)));
    expect(ob.pending(server), 2);
    expect(LibraryIndexManager().index!.outbox('home').first.attempts, 1);
    await http.runWithClient(() => ob.replay(server),
        () => MockClient((_) async => http.Response('{}', 200)));
    expect(ob.pending(server), 0);
  });

  test('applyLocally mirrors an online write without queueing it', () {
    ob.applyLocally(server, OutboxOp.playlistSave, {'title': 'S', 'songs': ['music/a.mp3', 'music/b.mp3']});
    final ix = LibraryIndexManager().index!;
    expect(ix.playlistItems('home', 'S').map((i) => i.path), ['/music/a.mp3', '/music/b.mp3']);
    expect(ob.pending(server), 0);
  });

  test('a playlist\'s Keep offline rule follows a rename, online or queued, and ends with a delete', () {
    final ix = LibraryIndexManager().index!;
    ob.applyLocally(server, OutboxOp.playlistSave, {'title': 'Road trip', 'songs': ['music/a.mp3']});
    ix.addSubscription(const Subscription(server: 'home', kind: RuleKind.playlist, key: 'Road trip'));
    // Renamed while reachable: the write is mirrored.
    ob.applyLocally(server, OutboxOp.playlistRename, {'oldName': 'Road trip', 'newName': 'Road trip 2026'});
    expect(ix.subscriptionsFor('home').single.key, 'Road trip 2026');
    // Renamed again offline: queued, and mirrored the same way.
    ob.enqueue(server, OutboxOp.playlistRename, {'oldName': 'Road trip 2026', 'newName': 'Summer'});
    expect(ix.subscriptionsFor('home').single.key, 'Summer');
    expect(ix.playlistItems('home', 'Summer').single.path, '/music/a.mp3');
    ob.enqueue(server, OutboxOp.playlistDelete, {'playlistname': 'Summer'});
    expect(ix.subscriptionsFor('home'), isEmpty);
  });

  test('no index: nothing is queued and the caller hears about it', () {
    LibraryIndexManager().close();
    expect(ob.enqueue(server, OutboxOp.rate, {'filepath': 'x', 'rating': 1}), isFalse);
    expect(ob.pending(server), 0);
  });
}
