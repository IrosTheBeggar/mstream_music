# Smoke tests

Device-level checks for the things unit tests cannot see: the Quick Connect
tunnel under real network churn, Bluetooth in the car, launch and server
switching, CarPlay, background playback. Two kinds:

- **Scripts** (`android/`, `ios/`, `run-android.sh`): repeatable, assert on the
  app's own log lines, drop screenshots and the filtered log in `out/`.
- **Recipes** (`recipes/`): the tests that need a car, a commute, a head unit
  or an hour of pocket time. Each says what to do, what pass looks like, and
  what evidence to capture.

## Prerequisites

- Android: a device or emulator over USB with the debug `.plus.dev` build
  (`sed -i '' 's/applicationIdSuffix ".plus"$/applicationIdSuffix ".plus.dev"/' android/app/build.gradle`,
  `flutter build apk --debug --flavor full --target-platform android-arm64`, then revert
  build.gradle), the personal server paired **both** ways (standard + Quick Connect),
  and for the Bluetooth test a paired headset. Wireless debugging dies with the radios —
  use USB. A debuggable build is what lets the scripts read and restore the app's config
  (`run-as`); on a release build they stop before changing anything.
- The phone **unlocked**. A script that taps checks for a lock screen first and stops
  ("the phone is locked") rather than tap at it: behind a secure lock the taps land on
  the PIN pad and every screenshot is black with a lone back arrow, which reads like an
  app failure and is not one.
- iOS: a booted simulator with `flutter build ios --simulator --debug`; the CarPlay
  round needs the Simulator GUI (I/O › External Displays › CarPlay) and one click.
  On a physical iOS 16 device (2026-09-18, iPhone X): a `flutter run` app halts for
  good once it is backgrounded and resumed — ios-deploy's lldb loop treats a later
  stop with no reason like a launch stop and never continues — and an Xcode 26
  debug-dylib build crashes at a cold home-screen launch in the background-downloader
  plugin's registration (nil messenger; fine under the debugger). For a hand-driven
  round on the phone, install a release build (`flutter build ios --release`, then
  the bundled ios-deploy with `--bundle`) and read Diagnostics › Share afterwards.
- Screen coordinates default to a Galaxy S25 (1080×2340); override with the
  `SMOKE_*_XY` variables named at the top of each script for other phones. A control
  whose place depends on the data is found by its label instead (`ui_xy` / `ui_row_xy`
  in `lib.sh`): the server picker's rows move when a server gains or loses a peer, which
  the app's launch-time reconcile can do after a script has read the saved list. The
  labels come from an accessibility dump (`uiautomator`), which a plain build answered
  on the Galaxy S25 and on the emulator (2026-12-07); a `--dart-define=SMOKE_SEMANTICS=true`
  build publishes them whatever the OS asks for. A row that cannot be read is tapped
  where the saved list puts it, and the script says so.

## Running

```bash
smoke/run-android.sh                      # whole Android suite (soak: 120 min)
SMOKE_SOAK_MIN=10 smoke/run-android.sh    # quick version
smoke/android/dead-zone.sh                # one scenario
smoke/ios/carplay-round.sh                # simulator CarPlay, prompts for the click
```

Every script prints `PASS`/`FAIL`/`SKIP` lines and a summary, exits non-zero on
a FAIL, and restores any device config it changed (server order, Auto DJ
target) on exit, including on Ctrl-C. A config file that did not exist before
the run (a fresh install has no `auto_dj.json` or `queue.json`) is removed
again rather than left behind. Nothing prints pairing codes or tokens.

`run-android.sh` keeps the screen on for the whole suite and lets go once at
the end. A script run on its own lets go as it ends, and the phone may lock
within seconds; to chain scripts by hand, set `SMOKE_KEEP_SCREEN_ON=1` and
finish with `adb shell svc power stayon false`. Letting go puts the phone's
stay-awake setting back to what it was before the run, so Developer options ›
Stay awake stays on if you keep it on. The soak runs last in the suite: it
turns the screen off, and a phone with a secure lock stays locked after it.

`dead-zone.sh` and `switch-during-outage.sh` wait up to 30 s for the network to
be back (Wi-Fi itself, when Wi-Fi is switched on) before they launch the app, so
that one can follow a script that ended by leaving airplane mode. That takes
away one reason for a slow first dial. It is not shown to be the reason
`dead-zone.sh` failed "no tunnel at launch" 20 s after another script on
2026-12-07 — the app had Wi-Fi at that launch — so a repeat of that failure is
worth a look at the dial itself (`wait_online` in `lib.sh` has the detail).

| Script | What it proves | Time |
|---|---|---|
| `android/session-actions.sh` | shuffle/repeat advertised to the OS (lock screen, Auto, CarPlay) | 15 s |
| `android/launch-matrix.sh` | a standard default is usable at once; a Quick Connect default dials first; one dial, no teardown churn | 40 s |
| `android/switch-during-outage.sh` | switching to the standard server mid-outage resets the browser at once, no strip | 3 min |
| `android/media-resumption.sh` | headless boot on a PLAY key after a kill: the play holds the service in the foreground for the restore, the OS never freezes the new process, the queue plays. Reports whether the saved queue was on a standard or a Quick Connect server — queue from the latter to cover the slow case | 1 min |
| `android/queue-end-play.sh` | Play after the queue has run out: a fresh local mStream with four fifteen-second silent tracks the script writes itself, and one account; a restored queue plays to its end and stops, then PLAY starts the last track from the top and is still playing five seconds on, a STOP in the middle of that replay still resumes at its spot, with a track queued after the end PLAY goes on to it, and a relaunch onto a planted snapshot at the end of its last track (no lengths stored) opens at the track's start and plays on the first PLAY — also when the server is down at launch and back before the PLAY (the script stops and restarts its own server); last, the finished row is removed and the queue cleared, and neither leaves the old position behind. Needs a server checkout (header); the queued-after-the-end and remove/clear steps find their rows by label, so a `--dart-define=SMOKE_SEMANTICS=true` build | 5 min |
| `android/bt-late-pause.sh` | the car-off late PAUSE is ignored | 1 min |
| `android/dead-zone.sh` | hand-off, 75 s outage, Retry tap, Wi-Fi return — all in place | 5 min |
| `android/federation-rig.sh` | two local mStream servers paired over federation; the peer reconciles, browses, plays and downloads through the parent's proxies — over HTTP, or with `SMOKE_RIG_IROH=1` over the parent's Quick Connect tunnel, which must survive a switch to a standard server. Needs a server checkout (header) | 4 min |
| `android/playback-soak.sh` | screen-off playback survives (Samsung app-sleep) | 2 h |
| `android/autodj-multi-server.sh` | multi-server Auto DJ on two local servers scanned under the server's `test-fake` discovery model: a federated peer, the DJ hosted on that peer, then the same two as own servers, then a Quick Connect server that is only a fan-out candidate — its tunnel must dial when the session is armed and be released when the DJ is switched off; each phase expects a 2/2 fan-out pick that queues and plays. Needs a server checkout that reports ≥ 6.26.0 (header) | 5 min |
| `android/play-history.sh` | listening history end to end: a fresh local mStream 6.27+ and one account; three restored tracks played under adb — a counted skip, an uncounted skip, an airplane-mode play that drains on reconnect at its own start time, a force-kill recovered as `stopped` — on the phone's record and on the server, then the Listening page in both scopes. Needs a server checkout (header) | 4 min |
| `android/cast-through-rebuild.sh` | opt-in (`SMOKE_CAST=1`, plays on a TV): cast + tunnel disturbance | 2 min |
| `android/home-widget.sh` | opt-in (`SMOKE_WIDGET=1`, places a widget on the home screen): the Now Playing widget shows what Dart published, its Pause / Play / Next drive the handler, every size's layout renders with its controls, the large one's progress advances natively and its shuffle / repeat toggle, and a Play tap after a kill cold-boots the service headless. Debug build (the placement rides the `ext.mstream.widget` hook), English launcher | 2 min |
| `ios/sim-launch.sh` | app-owned engine boots, UI renders, resume reaches Dart | 1 min |
| `ios/carplay-round.sh` | the whole CarPlay template flow, buttons, artist, Siri dry-run, depth guard | 2 min |
| `ios/widget-sim.sh` | the home-screen widget: extension in the bundle, App Group snapshot without the art URL, the intent handshake, play / pause / next through the intent path (needs a restored queue; recipe seeds one) | 1 min |

## Reading a failure

The scripts assert on log markers the app writes for exactly this purpose:
`[app] default server ready`, `[srv] switched to`, `[iroh] tunnel up`,
`reconnected: attempt`, `kicking the tunnel in place`, `output disconnected —
pausing`, `media button toggle ignored`. On a real phone the same lines are in
Diagnostics › Share, which is how the drive recipes are read afterwards.
