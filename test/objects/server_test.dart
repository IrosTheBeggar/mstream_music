import 'package:flutter_test/flutter_test.dart';
import 'package:mstream_music/objects/genre_source.dart';
import 'package:mstream_music/objects/server.dart';

void main() {
  group('Server.fromJson', () {
    test('parses minimal payload (only required fields)', () {
      final s = Server.fromJson({
        'url': 'https://music.example.com',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'home',
      });
      expect(s.url, 'https://music.example.com');
      expect(s.localname, 'home');
      expect(s.username, isNull);
      expect(s.password, isNull);
      expect(s.jwt, isNull);
      expect(s.autoDJPaths, isEmpty);
      expect(s.autoDJminRating, isNull);
      expect(s.playlists, isEmpty);
      // No storage fields and no legacy flag -> default app-local.
      expect(s.storageMode, 'appLocal');
      expect(s.storageBasePath, isNull);
    });

    test('parses full payload with auto DJ + playlists', () {
      final s = Server.fromJson({
        'url': 'https://music.example.com',
        'username': 'alice',
        'password': 'secret',
        'jwt': 'eyJhbGciOi…',
        'localname': 'main',
        'autoDJPaths': {'rock': true, 'jazz': false},
        'autoDJminRating': 6,
        'playlists': ['favs', 'roadtrip'],
        'storageMode': 'permanent',
        'storageBasePath': '/storage/emulated/0/Music',
      });
      expect(s.username, 'alice');
      expect(s.password, 'secret');
      expect(s.jwt, 'eyJhbGciOi…');
      expect(s.autoDJPaths, {'rock': true, 'jazz': false});
      expect(s.autoDJminRating, 6);
      expect(s.playlists, ['favs', 'roadtrip']);
      expect(s.storageMode, 'permanent');
      expect(s.storageBasePath, '/storage/emulated/0/Music');
    });

    test('treats missing autoDJPaths/playlists/storage as defaults', () {
      final s = Server.fromJson({
        'url': 'u',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'l',
      });
      expect(s.autoDJPaths, isEmpty);
      expect(s.playlists, isEmpty);
      expect(s.storageMode, 'appLocal');
      expect(s.storageBasePath, isNull);
    });
  });

  group('Server.fromJson storage migration', () {
    test('legacy saveToSdCard:true migrates to legacyExternal', () {
      final s = Server.fromJson({
        'url': 'u',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'l',
        'saveToSdCard': true,
      });
      // Preserved losslessly: the resolver maps legacyExternal to the old
      // getExternalStorageDirectory() so existing downloads still resolve.
      expect(s.storageMode, 'legacyExternal');
      expect(s.storageBasePath, isNull);
    });

    test('legacy saveToSdCard:false migrates to appLocal', () {
      final s = Server.fromJson({
        'url': 'u',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'l',
        'saveToSdCard': false,
      });
      expect(s.storageMode, 'appLocal');
    });

    test('explicit storageMode wins over a legacy flag', () {
      final s = Server.fromJson({
        'url': 'u',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'l',
        'saveToSdCard': true,
        'storageMode': 'appLocal',
      });
      expect(s.storageMode, 'appLocal');
    });
  });

  group('Server.toJson', () {
    test('round-trips through fromJson without data loss', () {
      final original = Server(
        'https://music.example.com',
        'alice',
        'secret',
        'jwt-token',
        'main',
      );
      original.autoDJPaths = {'rock': true, 'jazz': false};
      original.autoDJminRating = 7;
      original.playlists = ['p1'];
      original.storageMode = 'permanent';
      original.storageBasePath = '/storage/emulated/0/Music';

      final reparsed = Server.fromJson(original.toJson());

      expect(reparsed.url, original.url);
      expect(reparsed.username, original.username);
      expect(reparsed.password, original.password);
      expect(reparsed.jwt, original.jwt);
      expect(reparsed.localname, original.localname);
      expect(reparsed.autoDJPaths, original.autoDJPaths);
      expect(reparsed.autoDJminRating, original.autoDJminRating);
      expect(reparsed.playlists, original.playlists);
      expect(reparsed.storageMode, original.storageMode);
      expect(reparsed.storageBasePath, original.storageBasePath);
    });

    test("the Auto DJ genre kind round-trips; an older or junk file reads "
        "Mixed", () {
      final s = Server('u', null, null, null, 'l')
        ..autoDJGenreSource = GenreSource.model;
      expect(Server.fromJson(s.toJson()).autoDJGenreSource, GenreSource.model);
      expect(Server.fromJson(s.toJson()..remove('autoDJGenreSource'))
          .autoDJGenreSource, GenreSource.both);
      expect(Server.fromJson(s.toJson()..['autoDJGenreSource'] = 'guess')
          .autoDJGenreSource, GenreSource.both);
    });

    test('does not emit the obsolete saveToSdCard key', () {
      final json = Server('u', null, null, null, 'l').toJson();
      expect(json.containsKey('saveToSdCard'), isFalse);
      expect(json['storageMode'], 'appLocal');
    });
  });

  group('discovery capability flags', () {
    test('absent keys parse as null (unknown, not false)', () {
      final s = Server.fromJson({
        'url': 'https://music.example.com',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'home',
      });
      expect(s.discoveryAvailable, isNull);
      expect(s.discoveryP2pAvailable, isNull);
      expect(s.federationDiscoveryAvailable, isNull);
    });

    test('non-bool values are ignored (defensive against corrupt files)', () {
      final s = Server.fromJson({
        'url': 'u',
        'username': null,
        'password': null,
        'jwt': null,
        'localname': 'l',
        'discoveryAvailable': 'yes',
        'discoveryP2pAvailable': 1,
        'federationDiscoveryAvailable': {},
      });
      expect(s.discoveryAvailable, isNull);
      expect(s.discoveryP2pAvailable, isNull);
      expect(s.federationDiscoveryAvailable, isNull);
    });

    test('the raw engine flags parse, ignore junk, and round-trip', () {
      final s = Server.fromJson({
        'url': 'u', 'username': null, 'password': null, 'jwt': null,
        'localname': 'l', 'discoveryEnabled': true, 'discoveryReady': false,
      });
      expect(s.discoveryEnabled, isTrue);
      expect(s.discoveryReady, isFalse);
      final back = Server.fromJson(s.toJson());
      expect(back.discoveryEnabled, isTrue);
      expect(back.discoveryReady, isFalse);
      final junk = Server.fromJson({
        'url': 'u', 'username': null, 'password': null, 'jwt': null,
        'localname': 'l', 'discoveryEnabled': 'yes', 'discoveryReady': 1,
      });
      expect(junk.discoveryEnabled, isNull);
      expect(junk.discoveryReady, isNull);
    });

    test('discoveryOn reads the raw flag, else the UI flag — never for a peer',
        () {
      final s = Server('u', null, null, null, 'l');
      expect(s.discoveryOn, isNull);
      s.discoveryAvailable = true; // a record from before the raw flag
      expect(s.discoveryOn, isTrue);
      s.discoveryEnabled = false; // the raw flag wins once known
      expect(s.discoveryOn, isFalse);
      final peer = Server('federated://home/3', null, null, null, 'peer')
        ..federationParent = 'home'
        ..federationPeerId = 3
        ..discoveryAvailable = false; // pinned by the app, says nothing
      expect(peer.discoveryOn, isNull);
      peer.discoveryEnabled = true;
      expect(peer.discoveryOn, isTrue);
    });

    test('sonicUsable: on and ready, or on with readiness unreported', () {
      final s = Server('u', null, null, null, 'l');
      expect(s.sonicUsable, isFalse, reason: 'never reported');
      s.discoveryEnabled = true;
      expect(s.sonicUsable, isTrue, reason: 'readiness unknown (older server)');
      s.discoveryReady = false;
      expect(s.sonicUsable, isFalse, reason: 'on, nothing analysed yet');
      s.discoveryReady = true;
      expect(s.sonicUsable, isTrue);
      s.discoveryEnabled = false;
      expect(s.sonicUsable, isFalse, reason: 'switched off');
    });

    test('round-trips through toJson/fromJson', () {
      final original = Server('u', null, null, null, 'l');
      original.discoveryAvailable = true;
      original.discoveryP2pAvailable = false;
      original.federationDiscoveryAvailable = true;

      final reparsed = Server.fromJson(original.toJson());

      expect(reparsed.discoveryAvailable, isTrue);
      expect(reparsed.discoveryP2pAvailable, isFalse);
      expect(reparsed.federationDiscoveryAvailable, isTrue);
    });

    // The Peer Recommendations page (mStream
    // docs/peer-recommendations-plan.md §2 item 2): the app keeps the
    // answer so the home card is right before the first refresh lands.
    test('peerRecsAvailable absent → null, junk → null, round trip', () {
      Map<String, dynamic> record(Map<String, dynamic> extra) => {
            'url': 'u',
            'username': null,
            'password': null,
            'jwt': null,
            'localname': 'l',
            ...extra,
          };
      expect(Server.fromJson(record({})).peerRecsAvailable, isNull,
          reason: 'a record from before the flag: unknown, not off');
      expect(Server('u', null, null, null, 'l').peerRecsAvailable, isNull);
      for (final junk in <Object?>['yes', 1, 0, 3, {}, <Object?>[], null]) {
        expect(
            Server.fromJson(record({'peerRecsAvailable': junk}))
                .peerRecsAvailable,
            isNull,
            reason: 'junk $junk');
      }
      for (final value in [true, false]) {
        final original = Server('u', null, null, null, 'l')
          ..peerRecsAvailable = value;
        final json = original.toJson();
        expect(json['peerRecsAvailable'], value);
        expect(Server.fromJson(json).peerRecsAvailable, value);
      }
      expect(
          Server.fromJson(Server('u', null, null, null, 'l').toJson())
              .peerRecsAvailable,
          isNull,
          reason: 'unknown stays unknown through servers.json');
    });
  });

  // Add from YouTube: the account's folder right, the formats the server
  // converts to, the remembered destination and format, and the hub's jobs.
  group('Add from YouTube fields', () {
    test('a new server, or a record from before them: unknown / first use',
        () {
      for (final s in [
        Server('u', null, null, null, 'l'),
        Server.fromJson({
          'url': 'u',
          'username': null,
          'password': null,
          'jwt': null,
          'localname': 'l',
        }),
      ]) {
        expect(s.noMkdir, isNull);
        expect(s.supportedAudioFormats, isNull);
        expect([s.ytdlLibrary, s.ytdlLayout, s.ytdlLayoutKind, s.ytdlFormat],
            everyElement(isNull));
        expect(s.ytdlJobs, isEmpty);
      }
    });

    test('round-trip through toJson/fromJson', () {
      final original = Server('u', null, null, null, 'l')
        ..noMkdir = true
        ..supportedAudioFormats = ['flac', 'mp3', 'opus']
        ..ytdlLibrary = 'Music'
        ..ytdlLayout = '{{ALBUMARTIST}}/{{ALBUM}}'
        ..ytdlLayoutKind = 'artistAlbum'
        ..ytdlFormat = 'opus'
        ..ytdlJobs = [
          {
            'id': 'j-1',
            'url': 'https://www.youtube.com/watch?v=FGBhQbmPwH8',
            'directory': '/Music/Daft Punk/Discovery/',
            'state': 'adding',
            'pid': 4711,
            'tags': {'title': 'One More Time'},
          }
        ];
      final reparsed = Server.fromJson(original.toJson());
      expect(reparsed.noMkdir, isTrue);
      expect(reparsed.supportedAudioFormats, ['flac', 'mp3', 'opus']);
      expect(reparsed.ytdlLibrary, 'Music');
      expect(reparsed.ytdlLayout, '{{ALBUMARTIST}}/{{ALBUM}}');
      expect(reparsed.ytdlLayoutKind, 'artistAlbum');
      expect(reparsed.ytdlFormat, 'opus');
      expect(reparsed.ytdlJobs, original.ytdlJobs);
      expect(identical(reparsed.ytdlJobs.single, original.ytdlJobs.single),
          isFalse, reason: 'a copy, not the same map');
    });

    test("'' is a layout (the library's top folder), not first use", () {
      final s = Server('u', null, null, null, 'l')..ytdlLayout = '';
      expect(Server.fromJson(s.toJson()).ytdlLayout, '');
    });

    test('an empty format list (a server with every format off) stays empty',
        () {
      final s = Server('u', null, null, null, 'l')..supportedAudioFormats = [];
      expect(Server.fromJson(s.toJson()).supportedAudioFormats, isEmpty);
    });

    test('junk values load as unknown; junk entries are skipped', () {
      final j = Server('u', null, null, null, 'l').toJson()
        ..['noMkdir'] = 'no'
        ..['supportedAudioFormats'] = ['mp3', 7, null, 'flac']
        ..['ytdlLibrary'] = 3
        ..['ytdlLayout'] = false
        ..['ytdlLayoutKind'] = 7
        ..['ytdlFormat'] = ['mp3']
        ..['ytdlJobs'] = [
          'junk',
          {'id': 'j-2', 4: 'x'},
          null,
        ];
      final s = Server.fromJson(j);
      expect(s.noMkdir, isNull);
      expect(s.supportedAudioFormats, ['mp3', 'flac']);
      expect([s.ytdlLibrary, s.ytdlLayout, s.ytdlLayoutKind, s.ytdlFormat],
          everyElement(isNull));
      expect(s.ytdlJobs, [
        {'id': 'j-2'}
      ]);
      final k = Server('u', null, null, null, 'l').toJson()
        ..['supportedAudioFormats'] = {'mp3': true}
        ..['ytdlJobs'] = {'id': 'j-3'};
      expect(Server.fromJson(k).supportedAudioFormats, isNull);
      expect(Server.fromJson(k).ytdlJobs, isEmpty);
    });
  });

  group('displayUsername', () {
    test('is the saved username', () {
      expect(
          Server('https://m.example.com', 'alice', 'pw', 'jwt', 'm')
              .displayUsername,
          'alice');
    });

    test('is null for a public server (no or blank username)', () {
      for (final name in [null, '', '  ']) {
        expect(
            Server('https://m.example.com', name, null, null, 'm')
                .displayUsername,
            isNull,
            reason: 'username ${name == null ? 'null' : "'$name'"}');
      }
    });

    test("is null for a federated peer, whose sign-in is its parent's", () {
      final peer = Server('federated://home/3', 'alice', null, null, 'p')
        ..federationParent = 'home'
        ..federationPeerId = 3;
      expect(peer.isFederated, isTrue);
      expect(peer.displayUsername, isNull);
    });
  });
}
