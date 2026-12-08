# library_mirror

The app's local library index: a SQLite cache of what a server's
`POST /api/v1/sync/manifest` (and the album / artist / playlist / rated
lists) returned, plus the on-disk state of every local copy the app knows
about. Pure Dart — no Flutter imports — so the mirror engine that builds on
it can also run headless.

Design: `BACKUP_SYNC_PLAN.md` §4.1, work packages A2–A4 in
`BACKUP_SYNC_IMPLEMENTATION.md`.

```
dart pub get
dart test
```

## Off the UI isolate (`runMirrorInIsolate`)

A sync run is index work whose cost grows with the library: a manifest page
is two thousand upserts, planning loads every track and every local-copy
row, the status line counts rows. `MirrorRunner.run` does all of it on the
isolate that calls it, which is right for the command line and wrong for an
app: on the UI isolate each stretch is frames not drawn. Measured with
`tool/sync_bench.dart` on a 50,000-track index (native build, an M-series
Mac — a phone is several times slower):

| one run                           | on the caller: longest block / total in blocks over a frame | on a worker |
| --------------------------------- | ----------------------------------------------------------: | ----------: |
| first index of the library        | 173 ms / 1,680 ms                                            | 7 ms / 0    |
| nothing changed (a 304)           | 153 ms / 153 ms                                              | 6 ms / 0    |
| whole library pinned, no Wi-Fi    | 486 ms / 924 ms                                              | 6 ms / 0    |
| whole library kept, nothing to do | 459 ms / 668 ms                                              | 7 ms / 0    |
| one more album pinned (a tap)     | 463 ms / 668 ms                                              | 9 ms / 0    |
| library changed (re-walk)         | 463 ms / 2,329 ms                                            | 8 ms / 0    |

`runMirrorInIsolate` is the same run on a worker isolate:

- **The run is not split.** The worker builds an ordinary `MirrorRunner`
  over its **own connection** to the index file (WAL: the caller's
  connection keeps reading meanwhile) and runs it start to end — the
  manifest walk and its JSON, the reconcile against the disk, the planning,
  the hashing of what landed, every row it writes.
- **What cannot leave the caller is asked for over a port**, one message
  per request: the manifest, the lists and the covers (the caller's
  sessions, tunnels and certificates), the downloader (the system's queue),
  the free-space probe and the name check (platform calls). Their errors
  cross as text, so a failed file's recorded reason reads the same.
- **Progress comes back as events; a stop is passed on.** `isCancelled` is
  read on the caller — with every request and answer, after every progress
  event and every 50 ms — and sent once it turns true. A transfer cannot
  start after a stop (it has to be asked for on the caller, which refuses
  it then); a step the worker does alone can begin for that moment longer.
- **The numbers a status line shows come from the worker too**: `report`
  is a top-level function run against the worker's connection during the
  transfers (at most once a second) and once at the end, before the run is
  handed back. `IsolateIndexWork` does the same for a one-off (app start).

Two connections bring two things a single one never had to think about:

- **A write on one waits for a write on the other** — and SQLite does not
  hand the lock to whoever waited longest. A connection that commits and
  begins again has it back within microseconds, while one that waits the
  way `busy_timeout` does (pauses growing to 100 ms) can find it taken for
  as long as that goes on: measured, a tap's write waited over a second
  behind 50,000 upserts that were already split into batches. So the
  index does its own waiting, a millisecond apart (`_patiently`), and
  every bulk write goes through `inBatches`: at most 500 rows and 40 ms
  to a transaction, and a 4 ms pause between two of them. The one waiting
  gets in at the first pause — after one batch: with the caller writing
  every 4 ms throughout a run (`--taps`), its slowest write waited 45 ms
  (a batch in which the search index merged), and under 2 ms outside the
  manifest walk. Most runs take the lock for hardly anything anyway: what the
  server dropped is found with a read, the reconcile writes only the rows
  that are off, and a rule's required-by edges are written by difference.
- **Reads are no longer one moment.** On one isolate nothing could change
  between reading a rule and reading the playlist it names; a worker's
  queries each see what is committed when they run. A playlist renamed in
  between (the rule is renamed with it) would expand to nothing and send
  its files to the trash. So everything a plan is made from — tracks,
  local copies, rules and what each rule names — is read in one
  `snapshot`, and a rule's edges are only written while its id still is
  that rule (an id is handed out again once its rule is removed).

`LibraryIndex.bulkTrace` records every call on a connection whose cost
grows with the library. The tests switch it on for the caller's connection
and expect it to stay empty through a run — the check that this work does
not drift back onto the UI isolate.

```
dart run tool/sync_bench.dart 50000            # the run on a worker; blocks are the caller's
dart run tool/sync_bench.dart --inline 50000   # the run on the caller
dart run tool/sync_bench.dart --taps 50000     # on a worker, the caller writing all along
```

Still on the caller's isolate, by design: the single reads and writes a tap
makes (a rule, a download recorded), the offline browser's list queries
(tens of milliseconds at this size), and `removeServer` (one transaction,
about 0.4 s here at 50,000 tracks).

## What a rule's wish comes to, file by file

Five things here are ports from the SD card transfer in the terminal player
(mstream-terminal-player, `src/device/card/`), which copies the same
libraries from the same manifest onto a card for a hardware player:

- **Only what the device cannot play is converted** (`resolveQuality`,
  from its `decide`). A rule for the original files keeps the original where
  the device's player decodes it and a stand-in transcode where it does not
  (`DeviceProfile`: the app passes what AVPlayer cannot decode on an
  iPhone — Ogg, Opus, WMA, APE… — and an MP3 tier to stand in). Only the
  stand-in is kept: a copy that cannot play has no use there. A rule for a
  tier converts — but not a file already in the tier's codec at no more
  than its bitrate, which would only come out larger and worse. Either way
  the answer is a quality, so a mixed rule is just two plans, and a copy
  is only let go once the one that replaces it has landed.
- **A transcode is held to its source's length** (`audio_length.dart`,
  from its `length.rs`). The server streams a transcode with no length and
  ends the response cleanly even when its encoder died, so the file's own
  length is read from its bytes — MP3 and ADTS frames counted, an Ogg Opus
  stream's last page (whole, of the same stream, at the end of the file,
  marked as the end) — and one more than a second short of the manifest's
  is not kept. Nothing is decoded. A stream LONGER than the manifest says
  is kept: a cut cannot lengthen it.
- **A file that keeps failing is given up on** (`PlanOptions.giveUpAfter`,
  from its `GIVE_UP_RUNS`). Three failed runs in a row for the same file
  of the server (its modified time and size) and it is passed over until
  that changes, or a run asks for everything again (`retryGivenUp`: the
  app's "Sync now", the tool's `--retry-failed`). Such a run lets those
  copies start over in the index as it plans (`LibraryIndex.forgive`), so
  the try is theirs even when it does not get to their transfers. A row
  that is given up on stays, with why.
  A run in which two or more fetches were made and none came counts
  against no file — once: the server's fault, not theirs. Only a run that
  went its course says anything: one that was stopped counts nothing, and
  one that was held from what it had to fetch (its listing failed, its
  transfers did not fit, were held back, or were left for a busy server)
  leaves that "once" as it found it.
- **Dot-folders are not asked for** (`isHiddenPath`, from its `hidden`).
  The scanner lists `Rock/.38 Special/…` and a Mac's `._01 Song.mp3`, and
  `/media` answers 404 for both. An original under such a name is recorded
  as failed, with that reason, and never fetched; kept at a tier it is the
  server's conversion, which reads the file itself, and comes — also where
  the tier would otherwise have kept the file as it is.
- **Transcodes for a copy are bulk work** (mStream 6.33: `?bulk=1`). The
  server keeps them out of the cache its listeners are served from and
  runs a few at once, so no more are asked for than that
  (`transcodeConcurrency`), and a queue that is full there (`ServerBusy`)
  fails no file: the run leaves the transcodes for a later one
  (`SyncRun.deferred`), as it does on a server with no ffmpeg at all
  (`MirrorConfig.transcodes`).

## Headless copy (`mstream_mirror`)

The same engine from the command line, for a NAS, a desktop without the app
open, or a scheduled task (A11):

```
dart run library_mirror:mstream_mirror --server http://nas:3000 --dest D:\Music --keep library:music
dart run library_mirror:mstream_mirror --server http://nas:3000 --dest D:\Music        # later runs
dart compile exe bin/mstream_mirror.dart -o mstream_mirror.exe                            # one binary
```

`--keep kind:key` adds a rule (`library:music`, `folder:/music/Live`,
`album:Name`, `artist:Name`, `playlist:Name`, `rated:8`), `--drop` removes
one, `--list-rules` shows them; rules live in the index next to the copy
(`<dest>/.mstream-index.db`), so a bare run repeats the last set. Sign in
with `--user` and the password in the `MSTREAM_PASSWORD` environment
variable, or put a token in `MSTREAM_TOKEN`; `--password` and `--token`
take them as arguments too, where every user of the machine can read them
in the process list. Public-mode servers need neither. Exit codes: 0 ok, 1
fatal, 2 some files failed or were left for later (retried next run).
The copy lands in `<dest>/media/<name>/`, deletions in
`<dest>/.mstream-trash/<name>/<date>/` for `--retention-days` (30).

Add `--quality opus-96` (a tier, `<codec>-<kbps>`: mp3, opus or aac at
64–192) to a `--keep` and that rule keeps the server's transcode instead of
the original — under `<dest>/media-transcoded/<tier>/<name>/`, with the
codec's extension, never checked against the original's size or hash.
`--list-rules` shows the tier after such a rule.

A file whose transfer fails three runs in a row is passed over until it
changes on the server; `--retry-failed` tries those again as well. On a
server that takes bulk transcodes (mStream 6.33), a tier's files are asked
for as bulk work, as many at a time as the server runs, and a full queue
there is waited out. A server with no working ffmpeg is not asked for
transcodes at all: the run says how many it left for later and exits 2.

An original that broke off mid-transfer keeps its partial under
`<dest>/.mstream-tmp/<name>/` and resumes next run (`Range`, guarded by
`If-Range` on the server's mtime); a transcode is always fetched whole. A
transfer that delivers nothing for a minute fails rather than hanging the
run.

