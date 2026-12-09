// A fake mStream 6.x keeping real playlists, shared by the playlist
// editing tests (test/singletons/playlist_edit_test.dart,
// test/widgets/playlist_edit_ui_test.dart).

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A fake mStream 6.x holding playlists the way its SQLite does: each row an
/// AUTOINCREMENT id (never reused), a filepath (no leading slash), a slot.
class PlaylistFakeServer {
  final Map<String, List<({int id, String path})>> playlists = {};
  int _nextId = 1;

  /// Answers with this status instead (per route), when set.
  final Map<String, int> failWith = {};

  /// The next N answers of a route fail with 500 (per route).
  final Map<String, int> failTimes = {};

  /// Routes that do their work, then answer 500 (the answer "lost").
  final Set<String> loseAnswer = {};

  /// Hosts that ask, in order (which server a call went to).
  final List<String> hosts = [];

  /// Holds a route's answer until completed (per route).
  final Map<String, Completer<void>> hold = {};

  /// Called before a route answers (to change the playlist "from another
  /// device" in between).
  final Map<String, void Function()> before = {};

  final requests = <({String path, Map<String, dynamic> body})>[];

  /// Files the library knows; any other path answers `metadata: {}`.
  final Set<String> known = {};

  void seed(String name, List<String> paths) {
    playlists[name] = [for (final p in paths) (id: _nextId++, path: p)];
    known.addAll(paths);
  }

  void addFromElsewhere(String name, String path) {
    playlists[name]!.add((id: _nextId++, path: path));
    known.add(path);
  }

  List<String> paths(String name) => [for (final r in playlists[name]!) r.path];
  List<int> ids(String name) => [for (final r in playlists[name]!) r.id];

  List<Map<String, dynamic>> bodiesFor(String path) =>
      [for (final r in requests) if (r.path == path) r.body];

  http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body), status,
      headers: {'content-type': 'application/json'});

  MockClient get client => MockClient((req) async {
        final body = req.body.isEmpty
            ? <String, dynamic>{}
            : (jsonDecode(req.body) as Map).cast<String, dynamic>();
        final route = req.url.path;
        requests.add((path: route, body: body));
        before[route]?.call();
        final h = hold[route];
        if (h != null) await h.future;
        hosts.add(req.url.host);
        final fail = failWith[route];
        if (fail != null) return _json({'error': 'nope'}, fail);
        final times = failTimes[route] ?? 0;
        if (times > 0) {
          failTimes[route] = times - 1;
          return _json({'error': 'nope'}, 500);
        }
        switch (route) {
          case '/api/v1/playlist/load':
            final rows = playlists[body['playlistname']] ?? const [];
            return _json([
              for (final r in rows)
                {
                  'id': r.id,
                  'lokiId': r.id,
                  'filepath': r.path,
                  'metadata': known.contains(r.path)
                      ? {'title': r.path.split('/').last, 'artist': 'A'}
                      : <String, dynamic>{},
                }
            ]);
          case '/api/v1/playlist/remove-song':
            if (body.containsKey('id') && body.containsKey('lokiid')) {
              return _json({'error': 'both'}, 400);
            }
            final id = body['lokiid'] ?? body['id'];
            for (final rows in playlists.values) {
              final at = rows.indexWhere((r) => r.id == id);
              if (at >= 0) {
                rows.removeAt(at);
                return _json({});
              }
            }
            return _json({'error': 'Access denied or track not found'}, 404);
          case '/api/v1/playlist/save':
            playlists[body['title'] as String] = [
              for (final p in (body['songs'] as List).cast<String>())
                (id: _nextId++, path: p)
            ];
            if (loseAnswer.contains(route)) return _json({'error': 'lost'}, 500);
            return _json({});
        }
        return http.Response('not found', 404);
      });

  Future<T> run<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => client);
}
