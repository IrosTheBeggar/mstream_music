// Mix in on AutoDJManager: Frequently played and Recently added, each a
// switch and a weight (0.05 to 1 in steps of 0.05, default 0.25), both off
// by default. Each sheet's Done sets both in one call, saves auto_dj.json
// and notifies the screen once; a launch reads them back. mixInWire turns
// them into a pick's random-songs keys for one server, judged on that
// server's own Auto DJ generation, so a session across several sends them
// to the servers at 2 or more and leaves them off for the rest.
//
// load() is memoized for the app's life, so the round trip is this file's
// one load, run last.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mstream_music/objects/server.dart';
import 'package:mstream_music/singletons/auto_dj_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mgr = AutoDJManager();
  late Directory scratch;

  Map<String, dynamic> saved() => jsonDecode(
          File('${scratch.path}/auto_dj.json').readAsStringSync())
      as Map<String, dynamic>;

  Server server(String name, int? generation) =>
      Server('https://$name.example.com', null, null, 'JWT', name)
        ..autoDjGeneration = generation;

  setUpAll(() {
    scratch = Directory.systemTemp.createTempSync('mstream-auto-dj-mix-in-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => scratch.path);
  });
  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    try {
      scratch.deleteSync(recursive: true);
    } catch (_) {}
  });

  /// Runs [body] and counts the change ticks it caused.
  Future<int> ticks(Future<void> Function() body) async {
    var n = 0;
    // A BehaviorSubject replays its last value on listen: skip it.
    final sub = mgr.changeStream.skip(1).listen((_) => n++);
    await body();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    return n;
  }

  // First, before any test sets them: the field defaults.
  test('both off by default, at a quarter', () {
    expect(mgr.mixFrequentlyPlayedEnabled, isFalse);
    expect(mgr.mixRecentlyAddedEnabled, isFalse);
    expect(mgr.mixFrequentlyPlayedWeight, 0.25);
    expect(mgr.mixRecentlyAddedWeight, 0.25);
    expect(mgr.mixInWire(server('home', 2)), isEmpty,
        reason: 'off sends no key, not a 0');
  });

  group('the sheets\' setters', () {
    setUp(() {
      mgr
        ..mixFrequentlyPlayedEnabled = false
        ..mixFrequentlyPlayedWeight = AutoDJManager.defaultMixInWeight
        ..mixRecentlyAddedEnabled = false
        ..mixRecentlyAddedWeight = AutoDJManager.defaultMixInWeight;
    });

    test('Frequently played: set, saved, one tick', () async {
      expect(
          await ticks(() =>
              mgr.setMixFrequentlyPlayed(enabled: true, weight: 0.4)),
          1);
      expect(mgr.mixFrequentlyPlayedEnabled, isTrue);
      expect(mgr.mixFrequentlyPlayedWeight, 0.4);
      expect(mgr.mixRecentlyAddedEnabled, isFalse);
      final f = saved();
      expect(f['mixFrequentlyPlayedEnabled'], isTrue);
      expect(f['mixFrequentlyPlayedWeight'], 0.4);
      expect(f['mixRecentlyAddedEnabled'], isFalse);
      expect(f['mixRecentlyAddedWeight'], 0.25);
    });

    test('Recently added: set, saved, one tick', () async {
      expect(
          await ticks(
              () => mgr.setMixRecentlyAdded(enabled: true, weight: 1)),
          1);
      expect(mgr.mixRecentlyAddedEnabled, isTrue);
      expect(mgr.mixRecentlyAddedWeight, 1.0);
      expect(saved()['mixRecentlyAddedEnabled'], isTrue);
      expect(saved()['mixRecentlyAddedWeight'], 1.0);
    });

    test('off keeps the weight for next time', () async {
      await mgr.setMixRecentlyAdded(enabled: false, weight: 0.7);
      expect(mgr.mixRecentlyAddedEnabled, isFalse);
      expect(mgr.mixRecentlyAddedWeight, 0.7);
      expect(saved()['mixRecentlyAddedWeight'], 0.7);
    });

    test('a weight lands on the slider\'s steps, inside 0.05..1', () async {
      await mgr.setMixFrequentlyPlayed(enabled: true, weight: 0.33);
      expect(mgr.mixFrequentlyPlayedWeight, 0.35);
      await mgr.setMixFrequentlyPlayed(enabled: true, weight: 0);
      expect(mgr.mixFrequentlyPlayedWeight, 0.05);
      await mgr.setMixFrequentlyPlayed(enabled: true, weight: 3);
      expect(mgr.mixFrequentlyPlayedWeight, 1.0);
    });
  });

  group('snapMixInWeight', () {
    test('anything that is not a finite number is the default', () {
      for (final junk in [null, '0.5', true, double.nan, double.infinity]) {
        expect(AutoDJManager.snapMixInWeight(junk), 0.25, reason: '$junk');
      }
    });

    test('numbers snap to 0.05 steps and clamp', () {
      expect(AutoDJManager.snapMixInWeight(0.25), 0.25);
      expect(AutoDJManager.snapMixInWeight(1), 1.0);
      expect(AutoDJManager.snapMixInWeight(0.051), 0.05);
      expect(AutoDJManager.snapMixInWeight(-1), 0.05);
      expect(AutoDJManager.snapMixInWeight(0.62), 0.6);
    });
  });

  group('mixInWire', () {
    setUp(() {
      mgr
        ..mixFrequentlyPlayedEnabled = true
        ..mixFrequentlyPlayedWeight = 0.3
        ..mixRecentlyAddedEnabled = true
        ..mixRecentlyAddedWeight = 0.15;
    });

    test('both on, at generation 2 or later: both keys, at their weights',
        () {
      for (final g in [2, 3]) {
        expect(mgr.mixInWire(server('home', g)),
            {'mixFrequentlyPlayed': 0.3, 'mixRecentlyAdded': 0.15},
            reason: 'generation $g');
      }
    });

    test('one on: only its key', () {
      mgr.mixRecentlyAddedEnabled = false;
      expect(mgr.mixInWire(server('home', 2)), {'mixFrequentlyPlayed': 0.3});
      mgr
        ..mixFrequentlyPlayedEnabled = false
        ..mixRecentlyAddedEnabled = true;
      expect(mgr.mixInWire(server('home', 2)), {'mixRecentlyAdded': 0.15});
    });

    test('below generation 2, or a server that never said: no key', () {
      for (final g in [null, 0, 1]) {
        expect(mgr.mixInWire(server('home', g)), isEmpty,
            reason: 'generation $g');
      }
    });

    test('several servers: each judged on its own generation', () {
      // The fan-out builds one body per server it asks, so each gets the
      // keys or not by its own answer.
      final servers = [
        server('home', 2),
        server('nas', 1),
        server('laptop', null),
        server('cabin', 3),
      ];
      expect({for (final s in servers) s.localname: mgr.mixInWire(s)}, {
        'home': {'mixFrequentlyPlayed': 0.3, 'mixRecentlyAdded': 0.15},
        'nas': <String, dynamic>{},
        'laptop': <String, dynamic>{},
        'cabin': {'mixFrequentlyPlayed': 0.3, 'mixRecentlyAdded': 0.15},
      });
    });

    test('not one of the library filters the "Surprise me" opener shares',
        () {
      expect(mgr.libraryFilters(server('home', 2)).keys,
          isNot(anyOf(contains('mixFrequentlyPlayed'),
              contains('mixRecentlyAdded'))));
    });
  });

  // Last: the one load this process gets.
  test('saved, then read back at launch', () async {
    await mgr.setMixFrequentlyPlayed(enabled: true, weight: 0.45);
    await mgr.setMixRecentlyAdded(enabled: false, weight: 0.8);
    // As a fresh launch would hold them before reading the file.
    mgr
      ..mixFrequentlyPlayedEnabled = false
      ..mixFrequentlyPlayedWeight = AutoDJManager.defaultMixInWeight
      ..mixRecentlyAddedEnabled = true
      ..mixRecentlyAddedWeight = AutoDJManager.defaultMixInWeight;
    await mgr.load();
    expect(mgr.mixFrequentlyPlayedEnabled, isTrue);
    expect(mgr.mixFrequentlyPlayedWeight, 0.45);
    expect(mgr.mixRecentlyAddedEnabled, isFalse);
    expect(mgr.mixRecentlyAddedWeight, 0.8);
  });
}
