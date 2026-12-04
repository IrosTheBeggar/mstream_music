// Batch add ("Add all") onto an empty queue (PR #121 follow-up).
//
// The regression this pins: addQueueItems onto a fresh IDLE player let
// just_audio's idle stub land the current index on the LAST row, so the
// now-playing surfaces showed the final track and a later play() re-seeded
// there too ("added a folder, and it opened on the last song"). The batch
// add must park the queue on track 1, and playback must start there.

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:mstream_music/singletons/media.dart';

import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Not MediaManager().start() alone: these tests queue and play at once,
    // and must not race the handler's own start-up (see startMedia).
    await startMedia();
  });

  Future<void> waitFor(bool Function() cond, String what,
      {Duration timeout = const Duration(seconds: 20)}) async {
    final deadline = DateTime.now().add(timeout);
    while (!cond()) {
      if (DateTime.now().isAfter(deadline)) fail('timed out waiting for $what');
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  testWidgets('batch add onto an empty queue opens and plays from track 1',
      (WidgetTester tester) async {
    await resetAppState();
    final mock = await MockServer.start(
      const {},
      defaultHandler: (_) => buildSilentWav(seconds: 60),
    );
    addTearDown(mock.close);

    final handler = MediaManager().audioHandler;
    await handler.customAction('clearPlaylist');

    final items = [
      for (var i = 1; i <= 5; i++)
        MediaItem(
          id: '${mock.url}/media/demo/track_$i.wav',
          title: 'Track $i',
          extras: {'server': 'batch-test', 'path': 'demo/track_$i.wav'},
        ),
    ];
    await handler.addQueueItems(items);

    expect(handler.queue.value.length, 5);
    // The parked spot must present TRACK 1 as now-playing, not wherever the
    // idle stub's post-append emission landed (observed: the last row).
    await waitFor(() => handler.mediaItem.valueOrNull?.title == 'Track 1',
        'now-playing to settle on the first track');

    // And play must start there. NOT awaited: on iOS the batch add primes
    // the player (non-idle), so play() takes the bare backend.play() branch —
    // and just_audio's play() future resolves only when playback ENDS.
    // Awaiting it here serialized the test behind five full tracks of audio
    // while the poll below never got a turn (Android stays idle → the
    // re-seed branch returns immediately, which is why only the simulator
    // hit this). Production callers fire play() from taps without awaiting.
    unawaited(handler.play());
    await waitFor(
        () =>
            handler.playbackState.value.playing &&
            handler.mediaItem.valueOrNull?.title == 'Track 1',
        'playback to start on track 1',
        timeout: const Duration(seconds: 45));
    expect(handler.mediaItem.valueOrNull?.title, 'Track 1');

    await handler.customAction('clearPlaylist');
  });
}
