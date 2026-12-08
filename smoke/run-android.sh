#!/usr/bin/env bash
# Runs the Android suite in order and prints one summary. Skip the long soak
# with SMOKE_SOAK_MIN=10; the cast test is opt-in (SMOKE_CAST=1) because it
# plays audio on a TV.
#
# The phone stays awake for the whole run. Each script lets go of the screen
# as it ends, and by then the inactivity timeout has usually passed: the
# screen goes off at once, a phone with a secure lock is locked seconds later,
# and the next script taps the lock screen (Galaxy S25, 2026-12-07 — its
# screenshots were black and it failed for a build that was fine). So this
# holds the screen for every script and lets go once at the end, Ctrl-C
# included — back to the stay-awake setting the phone had before. Leave
# SMOKE_KEEP_SCREEN_ON=1 set yourself and it is not released at all. The
# phone has to be unlocked to start with: only you can do that.
#
# The soak runs last: it turns the screen off itself, and the phone is locked
# from then on.
cd "$(dirname "$0")" || exit 2
mkdir -p out
ADB="${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}"
# One device for the whole run, the same one every script and the release use.
SERIAL="${SMOKE_ADB_SERIAL:-$("$ADB" devices | awk 'NR>1 && $2=="device"{print $1; exit}')}"
[ -n "$SERIAL" ] || { echo "no Android device attached"; exit 2; }
export SMOKE_ADB_SERIAL="$SERIAL"
adbx() { "$ADB" -s "$SERIAL" "$@"; }
[ "$(adbx get-state 2>/dev/null)" = device ] || { echo "Android device $SERIAL is not attached"; exit 2; }

# Unlocked? The same test as need_unlocked in lib.sh (keep the two alike): wake,
# let a swipe lock go, and stop at a secure one — before anything is run.
adbx shell input keyevent KEYCODE_WAKEUP; adbx shell wm dismiss-keyguard >/dev/null 2>&1
lock=""
for _ in 1 2 3 4 5; do
  sleep 1
  w=$(adbx shell dumpsys window 2>/dev/null); [ -n "$w" ] || continue   # no answer: look again
  if printf '%s\n' "$w" | grep -qE 'isKeyguardShowing=true|mKeyguardShowing=true|mShowingLockscreen=true'; then lock=locked; else lock=unlocked; break; fi
done
[ "$lock" != locked ] || { echo "the phone is locked — unlock it, then run this again"; exit 2; }

if [ "${SMOKE_KEEP_SCREEN_ON:-0}" != 1 ]; then
  export SMOKE_KEEP_SCREEN_ON=1
  # Let go at the end = the phone's stay-awake setting as it was before the
  # run (Developer options › Stay awake stays on if its owner had it on).
  stayon_was=$(adbx shell settings get global stay_on_while_plugged_in 2>/dev/null | tr -dc '0-9')
  trap 'adbx shell settings put global stay_on_while_plugged_in "${stayon_was:-0}" 2>/dev/null' EXIT
  trap 'exit 130' INT TERM
fi

scripts="android/session-actions.sh android/launch-matrix.sh android/switch-during-outage.sh android/media-resumption.sh android/bt-late-pause.sh android/dead-zone.sh"
[ "${SMOKE_CAST:-0}" = 1 ] && scripts="$scripts android/cast-through-rebuild.sh"
[ "${SMOKE_WIDGET:-0}" = 1 ] && scripts="$scripts android/home-widget.sh"
scripts="$scripts android/playback-soak.sh"
summary=""
for s in $scripts; do
  echo; echo "########## $s"
  if bash "$s"; then r=ok; else r=FAIL; fi
  summary="$summary
$(printf '%-36s %s' "$s" "$r")"
done
echo; echo "== suite$summary"
