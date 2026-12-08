#!/usr/bin/env bash
# Shared helpers for the Android smoke scripts. Source me; do not run.
#
#   ADB               path to adb (default: ~/Library/Android/sdk/platform-tools/adb)
#   SMOKE_ADB_SERIAL  device serial (default: the first attached device)
#   SMOKE_PKG         package id (default: mstream.music.plus.dev — the debug .plus.dev build)
#   SMOKE_OUT         artifact dir (default: smoke/out/<timestamp>-<script>)
#
# Every script writes screenshots + the filtered app log to $OUT and prints
# PASS / FAIL / SKIP lines followed by a summary; the exit code is non-zero on
# any FAIL. Scripts that touch the device's server config back it up first and
# restore it on exit (including Ctrl-C). Pairing codes / tokens are never
# printed — only localnames.
#
# A script that taps needs the phone unlocked and stops (exit 2) at a lock
# screen rather than tap at it — see need_unlocked.
set -u
SMOKE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ADB="${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}"
PKG="${SMOKE_PKG:-mstream.music.plus.dev}"
ACT="${SMOKE_ACTIVITY:-com.example.mstream_music.MainActivity}"
SERIAL="${SMOKE_ADB_SERIAL:-}"
SCRIPT_NAME="$(basename "${0:-smoke}" .sh)"
OUT="${SMOKE_OUT:-$SMOKE_ROOT/out/$(date +%Y%m%d-%H%M%S)-$SCRIPT_NAME}"
mkdir -p "$OUT"
PASS=0; FAIL=0; SKIP=0

adbx() { if [ -n "$SERIAL" ]; then "$ADB" -s "$SERIAL" "$@"; else "$ADB" "$@"; fi; }
STAYON_WAS=""   # the phone's stay-awake setting as pick_device found it
pick_device() {
  if [ -z "$SERIAL" ]; then SERIAL=$("$ADB" devices | awk 'NR>1 && $2=="device"{print $1; exit}'); fi
  [ -n "$SERIAL" ] || { echo "no Android device attached"; exit 2; }
  adbx shell pm list packages 2>/dev/null | grep -q "^package:$PKG$" || { echo "$PKG is not installed on $SERIAL"; exit 2; }
  # The app's UID, so applog reads THIS package's lines only: the production
  # build usually runs alongside the dev build with a tunnel of its own, and
  # its "[iroh] …" lines would otherwise satisfy (or confuse) the checks.
  APP_UID=$(adbx shell "run-as $PKG id -u" 2>/dev/null | tr -dc '0-9')
  # Keep the screen on for the run: the S25 locks 60s after its screen times
  # out and `wm dismiss-keyguard` does not clear that keyguard, so a script
  # whose first tap comes late (the rig's reconcile allowance) tapped the lock
  # screen. Only the inactivity timeout is affected — the soak's explicit
  # sleep key still turns the screen off. "On USB" (2) is ADDED to whatever
  # the phone is set to (what `svc power stayon usb` would replace), and
  # summary / cfg_restore (stayon_off) put the setting back as it was — so a
  # phone whose owner keeps Developer options › Stay awake on stays that way.
  [ -n "$STAYON_WAS" ] || { STAYON_WAS=$(adbx shell settings get global stay_on_while_plugged_in 2>/dev/null | tr -dc '0-9'); STAYON_WAS=${STAYON_WAS:-0}; }
  adbx shell settings put global stay_on_while_plugged_in $((STAYON_WAS | 2)) 2>/dev/null
  log "device: $SERIAL  package: $PKG${APP_UID:+ (uid $APP_UID)}"
}
# SMOKE_KEEP_SCREEN_ON=1 leaves the screen on between scripts; revert by hand
# with `adb shell svc power stayon false`. Without it the phone is locked
# again before the next script's first tap: letting go of the screen after
# the inactivity timeout has already passed turns it off at once, and the
# lock follows (5 s later on the S25 as it was set up in December 2026).
# run-android.sh sets it for the whole suite and lets go once, at the end.
# Letting go means the setting as pick_device found it — not "off": nothing is
# written before pick_device has run.
stayon_off() {
  [ "${SMOKE_KEEP_SCREEN_ON:-0}" = 1 ] && return 0
  [ -n "$STAYON_WAS" ] || return 0
  adbx shell settings put global stay_on_while_plugged_in "$STAYON_WAS" 2>/dev/null
}
log()  { echo "$(date '+%H:%M:%S') $*" | tee -a "$OUT/run.log"; }
pass() { PASS=$((PASS+1)); log "PASS  $*"; }
fail() { FAIL=$((FAIL+1)); log "FAIL  $*"; }
skip() { SKIP=$((SKIP+1)); log "SKIP  $*"; }
summary() { stayon_off; log "== $SCRIPT_NAME: $PASS pass, $FAIL fail, $SKIP skip — artifacts in $OUT"; [ "$FAIL" -eq 0 ]; }

app_pid()      { adbx shell pidof "$PKG" 2>/dev/null | tr -d '\r '; }
app_start()    { adbx shell am start -n "$PKG/$ACT" >/dev/null; }
app_stop()     { adbx shell am force-stop "$PKG"; }
logcat_clear() { adbx logcat -c; }
# The app's own log lines (Flutter prints) since the last logcat_clear, as "HH:MM:SS.mmm [tag] …".
# Scoped to the package's UID (pick_device) so another mStream build's lines never leak in.
applog() {
  adbx logcat -d -v time ${APP_UID:+--uid="$APP_UID"} 2>/dev/null | grep "I/flutter" | sed 's/^[0-9-]* //; s/ I\/flutter ( *[0-9]*): / /'
}
wait_for_log() { # <regex> <timeout s> → 0 when the line appears
  local pat="$1" t="${2:-30}" i=0
  while [ "$i" -lt "$t" ]; do applog | grep -qE "$pat" && return 0; sleep 1; i=$((i+1)); done
  return 1
}
# Like wait_for_log, but only a line stamped at/after <HH:MM:SS> counts (an
# earlier match from launch or a previous outage must not satisfy a later check).
wait_for_log_after() { # <since, from now_ts> <regex> <timeout s>
  local since="$1" pat="$2" t="${3:-30}" i=0 ts
  while [ "$i" -lt "$t" ]; do
    ts=$(applog | grep -E "$pat" | awk -v s="$since" '{ if (substr($1,1,12) >= s) { print substr($1,1,12); exit } }')
    [ -n "$ts" ] && return 0
    sleep 1; i=$((i+1))
  done; return 1
}
ts_after() { applog | grep -E "$2" | awk -v s="$1" '{ if (substr($1,1,12) >= s) { print substr($1,1,12); exit } }'; }
first_ts() { applog | grep -E "$1" | head -1 | cut -c1-12; }
last_ts()  { applog | grep -E "$1" | tail -1 | cut -c1-12; }
count_log() { applog | grep -cE "$1"; }
secs_between() { # <ts a> <ts b> → seconds (b - a), empty if either is missing
  python3 - "$1" "$2" <<'PY'
import sys
def s(t):
    h,m,r=t.split(':'); return int(h)*3600+int(m)*60+float(r)
a,b=sys.argv[1],sys.argv[2]
print(round(s(b)-s(a),1) if a and b else '')
PY
}
lt() { python3 -c "import sys; sys.exit(0 if float(sys.argv[1]) < float(sys.argv[2]) else 1)" "$1" "$2"; }
# Anchor for wait_for_log_after / ts_after: the PHONE's clock (logcat stamps
# lines with it; the Mac's can differ by a second) to the millisecond, so a
# line logged in the same second as the anchor is never taken for a reaction
# to it (first dead-zone run: the outage-2 reconnect satisfied the Wi-Fi return).
now_ts()  { adbx shell date '+%H:%M:%S.%N' | tr -d '\r' | cut -c1-12; }
now_hms() { now_ts; }

shot()      { adbx exec-out screencap -p > "$OUT/$1.png" 2>/dev/null; log "shot $1"; }
# Every tap goes through need_unlocked (below): the check runs once, before a
# script's first tap.
tap()       { need_unlocked; adbx shell input tap "$1" "$2"; }
key()       { adbx shell input keyevent "$1"; }
airplane()  { adbx shell cmd connectivity airplane-mode "$1" >/dev/null; log "airplane $1"; }
wifi()      { adbx shell svc wifi "$1"; log "wifi $1"; }
bluetooth() { adbx shell svc bluetooth "$1" >/dev/null; log "bluetooth $1"; }
# The phone has an internet network that Android has validated — over
# <transport> (WIFI, CELLULAR) when one is named. INTERNET is asked for by
# name: a phone on Wi-Fi keeps a validated mobile network that carries calls
# only (IMS), and that one is no sign the internet is back.
net_validated() { # [transport]
  adbx shell dumpsys connectivity 2>/dev/null \
    | grep -qE "NetworkAgentInfo.*Transports: [A-Z_|]*${1:-}[A-Z_|]* Capabilities:[^]]*INTERNET[^]]*VALIDATED"
}
# Before a launch that may follow a radio toggle by seconds (the script before
# this one ended by leaving airplane mode): wait for the network to be back,
# so the app is not started into one that is still arriving. With Wi-Fi
# switched on that means Wi-Fi itself — mobile data is usually validated a few
# seconds sooner, and a launch then has its network changed under its first
# dial. Says so and carries on when the wait runs out.
# (Galaxy S25, 2026-12-07: dead-zone, started 20 s after another script's
# airplane mode, failed "no tunnel at launch"; a minute later the same launch
# dialled in 3 s. The app's log had Wi-Fi connected at that launch, so a
# network still arriving is NOT shown to be the reason — this rules that one
# cause out and nothing more. If the launch check fails again in a chained
# run with this in place, look at the dial, not at the script.)
wait_online() { # <timeout s> → 0 once the network is back
  local t="${1:-30}" i=0 want=""
  case "$(adbx shell settings get global wifi_on 2>/dev/null | tr -d '\r ')" in 1|2) want=WIFI;; esac
  while [ "$i" -lt "$t" ]; do net_validated "$want" && return 0; sleep 1; i=$((i+1)); done
  log "(${want:+Wi-Fi is on but }no validated ${want:+Wi-Fi }network after ${t}s — carrying on)"; return 1
}
# Media keys go through the input pipeline (KEYCODE_MEDIA_*), which the
# session manager routes to the app's registered media button receiver even
# when the app is paused or dead. `cmd media_session dispatch` only reaches a
# session that is currently the media-button session (i.e. played recently).
media_key() { # play | pause | play-pause
  local code; case "$1" in play) code=126;; pause) code=127;; *) code=85;; esac
  adbx shell input keyevent "$code"; log "media key: $1"
}
# Wake AND dismiss a swipe keyguard: a script run after the soak (screen off,
# phone locked) otherwise taps the lock screen. A secure lock stays put.
wake()      { adbx shell input keyevent KEYCODE_WAKEUP; adbx shell wm dismiss-keyguard >/dev/null 2>&1; }
# A script that taps needs the phone UNLOCKED. Behind a secure lock the taps
# land on the PIN pad and nothing reaches the app, and every screenshot is
# black with a lone back arrow (the pad is hidden from screencap) — which
# reads like an app failure and is not one (Galaxy S25, 2026-12-07: "no '[srv]
# switched to …' line" from a build that was fine). Only the user can clear a
# secure lock, so the script stops instead of tapping at it. Checked once,
# before the first tap; a script whose first tap is timed, or which changes
# the phone's radios or config before it taps, calls this itself up front.
#
# keyguard_state: "locked", "unlocked", or nothing when the phone did not
# answer — an adb read can come back empty for an instant, and no answer is
# not "unlocked".
keyguard_state() {
  local w; w=$(adbx shell dumpsys window 2>/dev/null)
  [ -n "$w" ] || return 0
  if printf '%s\n' "$w" | grep -qE 'isKeyguardShowing=true|mKeyguardShowing=true|mShowingLockscreen=true'; then echo locked; else echo unlocked; fi
}
keyguard_showing() { [ "$(keyguard_state)" = locked ]; }
UNLOCKED=""
need_unlocked() {
  [ -n "$UNLOCKED" ] && return 0
  local i=0 st=""
  wake
  # A swipe lock takes a second or two to go after wake's dismiss (1.5 s on
  # the emulator); a secure lock never goes. So: a few looks, not one.
  while [ "$i" -lt 5 ]; do
    sleep 1; st=$(keyguard_state)
    [ "$st" = unlocked ] && break
    i=$((i+1))
  done
  if [ "$st" = locked ]; then
    fail "the phone is locked — unlock it and run this again (a lock screen swallows the taps)"
    summary; exit 2
  fi
  [ -n "$st" ] || log "(the phone did not report its lock state — carrying on)"
  UNLOCKED=1
}
# Centre of the first on-screen node whose label matches, as "x y"; empty when
# there is none. A node's label is its text or content-desc, and a Flutter row
# reports its texts joined by newlines. ui_xy matches a regex (case-
# insensitive) against the whole label. ui_row_xy wants the label's FIRST LINE
# to be exactly <text>: a server picker row by its name — never the "via …"
# line of that server's peers, nor the app bar, which carries the name under
# its title. Both read the screen as it is now, so a row is found wherever
# the list put it. A dump costs a second or two: keep it out of the window
# between a timed tap and its check.
_ui_find() { # <regex|line1> <pattern>
  # The last dump is removed first: a dump that fails has to read as "nothing
  # found", never as the screen before it. And it is not left on the phone.
  adbx shell 'rm -f /sdcard/smoke-ui.xml; uiautomator dump /sdcard/smoke-ui.xml >/dev/null 2>&1; cat /sdcard/smoke-ui.xml 2>/dev/null; rm -f /sdcard/smoke-ui.xml' 2>/dev/null | python3 -c '
import re, sys, xml.etree.ElementTree as ET
mode, want = sys.argv[1], sys.argv[2]
if not want: sys.exit(0)   # an empty pattern would match the first node there is
try: root = ET.fromstring(sys.stdin.buffer.read())
except Exception: sys.exit(0)
pat = re.compile(want, re.I) if mode == "regex" else None
for n in root.iter("node"):
    for label in (n.get("text") or "", n.get("content-desc") or ""):
        if not label: continue
        if not (pat.search(label) if pat else label.split("\n")[0].strip() == want): continue
        m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", n.get("bounds") or "")
        if not m: continue
        x1, y1, x2, y2 = map(int, m.groups())
        if x2 > x1 and y2 > y1: print((x1 + x2) // 2, (y1 + y2) // 2); sys.exit(0)
' "$1" "$2"
}
ui_xy()     { _ui_find regex "$1"; }
ui_row_xy() { _ui_find line1 "$1"; }
bt_connected() { adbx shell dumpsys bluetooth_manager 2>/dev/null | grep -m1 -E "ConnectionState:" | grep -q STATE_CONNECTED; }
a2dp_route()   { adbx shell dumpsys audio 2>/dev/null | grep -m1 -oE 'Devices: (bt_a2dp|speaker)[^ ]*'; }
session_state() { adbx shell dumpsys media_session 2>/dev/null | grep -A8 "$PKG" | grep -m1 -oE 'state=[A-Z_]+\([0-9]\)'; }
is_playing() { session_state | grep -q PLAYING; }
# Start playback if it is not running. A PLAY media key reaches the app as a
# play/pause TOGGLE (audio_service), so it must never be sent to a playing app.
ensure_playing() { # <timeout s> → 0 when PLAYING
  local t="${1:-15}" i=0
  is_playing && return 0
  media_key play
  while [ "$i" -lt "$t" ]; do is_playing && return 0; sleep 1; i=$((i+1)); done
  return 1
}
# Like ensure_playing, but never presses anything: for a moment the app is
# expected to resume on its own (a renewal's re-seed, a heal). A PLAY key sent
# while the app already considers itself playing is folded into the media
# toggle and PAUSES it (emulator, 2026-09-18: the reload was still in flight
# when the check looked, and the nudge undid the resume it was waiting for).
wait_playing() { # <timeout s> → 0 when PLAYING
  local t="${1:-15}" i=0
  while [ "$i" -lt "$t" ]; do is_playing && return 0; sleep 1; i=$((i+1)); done
  return 1
}

# ── device config (servers.json / auto_dj.json / queue.json), backed up + restored on exit ──
# queue.json too: a run that queues tracks from a server it then removes (the
# federation rig's peer) would otherwise leave the phone on a queue nothing
# can play — the next PLAY key does nothing and the next script's playback
# step fails for a reason that has nothing to do with the build.
CFG_BACKUP=""
CFG_FILES="servers.json auto_dj.json queue.json"
cfg_read()  { adbx shell "run-as $PKG cat app_flutter/$1"; }
# A config file's size on the phone in bytes, "absent" when there is no such
# file, or NOTHING when the phone did not answer. The three must stay apart:
# an adb read can come back empty for an instant, and "no answer" taken for
# "no file" would have the restore delete a file that was there all along.
cfg_size() {
  adbx shell "run-as $PKG sh -c 'if [ -f app_flutter/$1 ]; then wc -c < app_flutter/$1; else echo absent; fi'" 2>/dev/null \
    | tr -d '\r ' | grep -m1 -xE '[0-9]+|absent'
}
cfg_write() { # <file on the phone> <source on this machine>
  # Nothing to send is not "write an empty file": the redirect below would
  # still truncate the phone's copy (dead-zone left a zero-byte auto_dj.json
  # on a fresh install this way, 2026-12-07).
  [ -s "$2" ] || { log "cfg_write: no content for $1 — the phone's copy is left alone"; return 1; }
  adbx push "$2" /data/local/tmp/smoke-cfg >/dev/null
  adbx shell "run-as $PKG sh -c 'cat /data/local/tmp/smoke-cfg > app_flutter/$1'; rm /data/local/tmp/smoke-cfg"
}
# Each file is saved with what it WAS: its bytes, or a marker that it did not
# exist (a fresh install has no auto_dj.json or queue.json yet). A file that
# cannot be read back whole stops the script before anything is changed.
cfg_backup() {
  local dir="$OUT/cfg-backup" f sz try got
  mkdir -p "$dir"
  for f in $CFG_FILES; do
    got=""
    for try in 1 2 3; do
      sz=$(cfg_size "$f")
      # The empty $f beside the marker is for the scripts that open the backup
      # themselves: they find a file, as they always have.
      if [ "$sz" = absent ]; then : > "$dir/$f"; : > "$dir/$f.absent"; got=1; break; fi
      if [ -n "$sz" ]; then
        cfg_read "$f" > "$dir/$f" 2>/dev/null
        if [ "$(wc -c < "$dir/$f" | tr -d ' ')" = "$sz" ]; then got=1; break; fi
      fi
      sleep 1
    done
    if [ -z "$got" ]; then
      rm -rf "$dir"
      fail "could not read $f from $PKG (not a debuggable build, or the phone did not answer) — nothing was changed"
      summary; exit 2
    fi
  done
  CFG_BACKUP="$dir"
  trap cfg_restore EXIT
}
cfg_restore() {
  stayon_off
  [ -n "$CFG_BACKUP" ] || return 0
  app_stop
  local f
  for f in $CFG_FILES; do
    if [ -e "$CFG_BACKUP/$f.absent" ]; then
      # Not there before the run: what the run (or the app, during it) wrote goes again.
      adbx shell "run-as $PKG rm -f app_flutter/$f"
    elif [ -s "$CFG_BACKUP/$f" ]; then cfg_write "$f" "$CFG_BACKUP/$f"
    elif [ -e "$CFG_BACKUP/$f" ]; then adbx shell "run-as $PKG sh -c ': > app_flutter/$f'"   # was there, and empty
    fi
  done
  rm -rf "$CFG_BACKUP"; CFG_BACKUP=""
  log "device config restored"
}
# Put the Quick Connect server ("iroh") or the standard server ("standard") first; prints the order.
cfg_order() {
  python3 - "$CFG_BACKUP/servers.json" "$1" "$OUT/servers-ordered.json" <<'PY'
import json,sys
src,first,dst=sys.argv[1:]
L=json.load(open(src)); iroh=[s for s in L if s.get('connectionType')=='iroh']; rest=[s for s in L if s.get('connectionType')!='iroh']
out=(iroh+rest) if first=='iroh' else (rest+iroh)
json.dump(out,open(dst,'w')); print(' '.join(s['localname'] for s in out))
PY
  cfg_write servers.json "$OUT/servers-ordered.json"; rm -f "$OUT/servers-ordered.json"
}
cfg_dj() { # point Auto DJ at a localname
  python3 - "$CFG_BACKUP/auto_dj.json" "$1" "$OUT/auto_dj.json" <<'PY'
import json,sys
src,name,dst=sys.argv[1:]
# No file yet on a fresh install (or an empty one): start from nothing, the
# app reads every other key with its default.
try: d=json.load(open(src))
except Exception: d={}
if not isinstance(d,dict): d={}
d['enabledServer']=name; json.dump(d,open(dst,'w'))
PY
  cfg_write auto_dj.json "$OUT/auto_dj.json"; rm -f "$OUT/auto_dj.json"
}
# A federated peer is never "the standard server", though it is stored as an
# http entry too — and it can sit ABOVE the user's own standard server in the
# stored list (peers of a Quick Connect server that was added first).
localname_of() { # iroh|standard → localname from the backup; empty when there is none
  python3 -c "
import json,sys
try: L=json.load(open(sys.argv[1]))
except Exception: L=[]
kind=sys.argv[2]
m=[s for s in L if not s.get('federationParent') and (s.get('connectionType')=='iroh')==(kind=='iroh')]
print(m[0]['localname'] if m else '')" "$CFG_BACKUP/servers.json" "$1"
}
server_url_of() { # localname → the server's url (what its picker row shows as its name); empty when unknown
  python3 -c "
import json,sys
try: L=json.load(open(sys.argv[1]))
except Exception: L=[]
print(next((s.get('url') or '' for s in L if s.get('localname')==sys.argv[2]), ''))" "$CFG_BACKUP/servers.json" "$1"
}
save_applog() { applog > "$OUT/$1.log"; }
