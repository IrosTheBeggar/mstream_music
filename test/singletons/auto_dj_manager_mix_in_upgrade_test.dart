// An auto_dj.json written before Mix in, read by the new app: both mix-ins
// come back off at the default weight, and every other key still reads.
//
// load() is memoized for the app's life, so this file holds the one load.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mstream_music/singletons/auto_dj_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;

  setUpAll(() {
    scratch = Directory.systemTemp.createTempSync('mstream-auto-dj-mix-up-');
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

  test('an older file: both mix-ins off, the rest as saved', () async {
    File('${scratch.path}/auto_dj.json').writeAsStringSync(jsonEncode({
      'learnFromSkips': true,
      'bpmContinuityEnabled': true,
      'bpmTolerance': 5,
      'sonicSimilarityEnabled': true,
      'playFromServer': 'home',
    }));
    final mgr = AutoDJManager()
      // As if something had set them before the load; the file has the say.
      ..mixFrequentlyPlayedEnabled = true
      ..mixRecentlyAddedEnabled = true;
    await mgr.load();
    expect(mgr.mixFrequentlyPlayedEnabled, isFalse);
    expect(mgr.mixRecentlyAddedEnabled, isFalse);
    expect(mgr.mixFrequentlyPlayedWeight, AutoDJManager.defaultMixInWeight);
    expect(mgr.mixRecentlyAddedWeight, AutoDJManager.defaultMixInWeight);
    expect(mgr.learnFromSkips, isTrue);
    expect(mgr.bpmTolerance, 5);
    expect(mgr.playFromServer, 'home');
  });
}
