import 'package:library_mirror/library_mirror.dart';
import 'package:test/test.dart';

const t0 = 1700000000000;

RemoteTrack rt(String path, {int? size = 1000, int? modified = t0, String? hash}) =>
    RemoteTrack(id: path.hashCode & 0xffffff, path: path, size: size, modified: modified,
        hash: hash ?? 'h$path');

LocalFile lf(String path,
        {String origin = LocalOrigin.mirror,
        String state = LocalState.ok,
        int? size = 1000,
        int? mtime = t0,
        String? hash,
        bool noHash = false,
        String quality = 'original'}) =>
    LocalFile(
        server: 's', path: path, localPath: '/dl/media/s$path', state: state,
        origin: origin, size: size, mtime: mtime,
        hash: noHash ? null : (hash ?? 'h$path'), quality: quality);

Plan run({List<RemoteTrack> remote = const [], List<LocalFile> local = const [],
        Set<String>? wanted, PlanOptions options = const PlanOptions(),
        String quality = Quality.original}) =>
    plan(remote: remote, local: local,
        wanted: wanted ?? {for (final t in remote) t.path}, options: options,
        quality: quality);

void main() {
  group('plan', () {
    test('missing → download, present and equal → unchanged', () {
      final p = run(remote: [rt('/m/a'), rt('/m/b')], local: [lf('/m/a')]);
      expect(p.downloads.map((t) => t.path), ['/m/b']);
      expect(p.unchanged, 1);
      expect(p.bytesNeeded, 1000);
      expect(p.replaces, isEmpty);
      expect(p.trashes, isEmpty);
      expect(p.hasWork, isTrue);
    });

    test('a size or mtime difference is a replace, sized as the new copy alone', () {
      final p = run(
          remote: [rt('/m/a', size: 1500), rt('/m/b', modified: t0 + 60 * 60 * 1000 * 5)],
          local: [lf('/m/a'), lf('/m/b')]);
      expect(p.replaces.map((t) => t.path), unorderedEquals(['/m/a', '/m/b']));
      // The old copies are already on the disk the free-space probe measures.
      expect(p.bytesNeeded, 1500 + 1000);
      expect(p.unchanged, 0);
    });

    test('mtime within 2 s, or exactly one hour off, still agrees (FAT / DST)', () {
      final p = run(remote: [
        rt('/m/a', modified: t0 + 1999),
        rt('/m/b', modified: t0 + 3600 * 1000 + 500),
        rt('/m/c', modified: t0 - 3600 * 1000),
        rt('/m/d', modified: t0 + 2001),
      ], local: [lf('/m/a'), lf('/m/b'), lf('/m/c'), lf('/m/d')]);
      expect(p.unchanged, 3);
      expect(p.replaces.single.path, '/m/d');
    });

    test('unknown sizes or mtimes on either side never force a replace', () {
      final p = run(remote: [rt('/m/a', size: null, modified: null)],
          local: [lf('/m/a', size: null, mtime: 5)]);
      expect(p.unchanged, 1);
    });

    test('a copy without a recorded hash is adopted when sizes agree, replaced when not', () {
      final p = run(remote: [rt('/m/a'), rt('/m/b', size: 2000), rt('/m/c', size: null)], local: [
        lf('/m/a', noHash: true, mtime: 5, origin: LocalOrigin.manual),
        lf('/m/b', noHash: true, origin: LocalOrigin.manual),
        lf('/m/c', noHash: true, size: null),
      ]);
      expect(p.adoptions.map((a) => a.remote.path), unorderedEquals(['/m/a', '/m/c']),
          reason: 'mtime is when it landed, not the server\'s — size decides');
      expect(p.adoptions.first.local.origin, LocalOrigin.manual);
      expect(p.replaces.single.path, '/m/b');
      expect(p.downloads, isEmpty);
      expect(p.hasWork, isTrue);
    });

    test('a failed or stale local row is fetched again', () {
      final p = run(remote: [rt('/m/a'), rt('/m/b')],
          local: [lf('/m/a', state: LocalState.failed), lf('/m/b', state: LocalState.stale)]);
      expect(p.downloads.map((t) => t.path), unorderedEquals(['/m/a', '/m/b']));
    });

    test('rename: a mirror orphan with the same hash is moved, not downloaded', () {
      final p = run(remote: [rt('/m/new', hash: 'X')], local: [lf('/m/old', hash: 'X')]);
      expect(p.downloads, isEmpty);
      expect(p.renames.single.from.path, '/m/old');
      expect(p.renames.single.to.path, '/m/new');
      expect(p.trashes, isEmpty, reason: 'the orphan was claimed by the rename');
      expect(p.bytesNeeded, 0);
    });

    test('an orphan is claimed once; a second identical file downloads', () {
      final p = run(remote: [rt('/m/n1', hash: 'X'), rt('/m/n2', hash: 'X')],
          local: [lf('/m/old', hash: 'X')]);
      expect(p.renames.length, 1);
      expect(p.downloads.length, 1);
    });

    test('only mirror-owned orphans are renamed; a manual copy stays and the new path downloads', () {
      final p = run(remote: [rt('/m/new', hash: 'X')],
          local: [lf('/m/old', hash: 'X', origin: LocalOrigin.manual)]);
      expect(p.renames, isEmpty);
      expect(p.downloads.single.path, '/m/new');
      expect(p.trashes, isEmpty);
    });

    test('server-dropped mirror rows are trashed; manual, auto and external never', () {
      final p = run(remote: [rt('/m/keep')], local: [
        lf('/m/keep'),
        lf('/m/gone-mirror'),
        lf('/m/gone-manual', origin: LocalOrigin.manual),
        lf('/m/gone-auto', origin: LocalOrigin.auto),
        lf('/m/gone-ext', origin: LocalOrigin.external),
      ]);
      expect(p.trashes.map((f) => f.path), ['/m/gone-mirror']);
      expect(p.unchanged, 1);
    });

    test('mirror rows no rule wants are trashed, unless trashUnwanted is off', () {
      final remote = [rt('/m/a'), rt('/m/b')];
      final local = [lf('/m/a'), lf('/m/b')];
      expect(run(remote: remote, local: local, wanted: {'/m/a'}).trashes.single.path, '/m/b');
      expect(run(remote: remote, local: local, wanted: {'/m/a'},
          options: const PlanOptions(trashUnwanted: false)).trashes, isEmpty);
    });

    test('scanning suppresses trashing but not transfers', () {
      final p = run(remote: [rt('/m/a')], local: [lf('/m/gone')],
          options: const PlanOptions(scanning: true));
      expect(p.trashes, isEmpty);
      expect(p.downloads.single.path, '/m/a');
    });

    test('case-folded duplicates are conflicts and skipped, both of them', () {
      final p = run(remote: [rt('/m/Live.flac'), rt('/m/live.flac'), rt('/m/other')]);
      expect(p.conflicts, ['/m/Live.flac', '/m/live.flac']);
      expect(p.downloads.single.path, '/m/other');
    });

    test('a wanted path the server does not list is ignored', () {
      final p = run(remote: [rt('/m/a')], wanted: {'/m/a', '/m/zzz'});
      expect(p.downloads.single.path, '/m/a');
    });

    test('rows of another quality tier are invisible to the mirror', () {
      final p = run(remote: [rt('/m/a')], local: [lf('/m/a', quality: 'mp3-192')]);
      expect(p.downloads.single.path, '/m/a');
      expect(p.trashes, isEmpty);
      expect(p.quality, Quality.original);
    });

    test('empty inputs plan nothing', () {
      final p = run();
      expect(p.hasWork, isFalse);
      expect(p.unchanged, 0);
    });
  });

  group('tiers', () {
    const q = 'opus-96';
    final tier = Tier.parse(q)!;
    // A 100 s track at 96 kbps: 100 × 96 × 125 bytes.
    RemoteTrack src(String path,
            {String? hash, bool noHash = false, double? duration = 100,
            int? modified = t0, int? size = 1000}) =>
        RemoteTrack(id: path.hashCode & 0xffffff, path: path, size: size,
            modified: modified, hash: noHash ? null : (hash ?? 'h$path'),
            duration: duration);
    LocalFile copy(String path,
            {String? hash, bool noHash = false, int? mtime = t0, int size = 777,
            String origin = LocalOrigin.mirror}) =>
        lf(path, quality: q, hash: hash, noHash: noHash, mtime: mtime, size: size,
            origin: origin);

    test('Tier: parse, id, bitrate, extension, path and size estimate', () {
      expect(tier, const Tier('opus', 96));
      expect((tier.id, tier.bitrate, tier.extension), ('opus-96', '96k', 'ogg'));
      expect(Tier.parse('mp3-192')!.extension, 'mp3');
      expect(Tier.parse('aac-128')!.extension, 'aac');
      expect(Tier.parse(Quality.original), isNull);
      expect(Tier.parse('flac-1000'), isNull);
      expect(Tier.parse('mp3'), isNull);
      expect(tier.pathFor('/m/A/x.flac'), '/m/A/x.ogg');
      expect(tier.pathFor('m/no-extension'), 'm/no-extension.ogg');
      expect(tier.pathFor('/m/.hidden'), '/m/.hidden.ogg');
      expect(tier.pathFor('/m/v1.2/x.Mp3'), '/m/v1.2/x.ogg');
      expect(tier.estimateBytes(src('/m/a')), 1200000);
      expect(tier.estimateBytes(src('/m/a', duration: null, size: 42)), 42);
    });

    test('a missing copy is a download sized by the duration; a present one is unchanged whatever its size', () {
      final p = run(remote: [src('/m/a'), src('/m/b')], local: [copy('/m/a')], quality: q);
      expect(p.quality, q);
      expect(p.downloads.single.path, '/m/b');
      expect(p.bytesNeeded, 1200000);
      expect(p.unchanged, 1);
    });

    test('the copy follows its source: a new hash or mtime replaces it, sizes never do', () {
      final p = run(remote: [
        src('/m/a', hash: 'changed'),
        src('/m/b', modified: t0 + 5 * 3600 * 1000),
        src('/m/c', size: 5),
      ], local: [copy('/m/a'), copy('/m/b'), copy('/m/c', size: 999)], quality: q);
      expect(p.replaces.map((t) => t.path), unorderedEquals(['/m/a', '/m/b']));
      expect(p.bytesNeeded, 2 * 1200000);
      expect(p.unchanged, 1);
    });

    test('no hash on either side is not a change; nothing is ever adopted', () {
      final p = run(remote: [src('/m/a', noHash: true), src('/m/b')],
          local: [copy('/m/a', noHash: true), copy('/m/b', noHash: true)], quality: q);
      expect(p.unchanged, 2);
      expect(p.adoptions, isEmpty);
    });

    test('the original and a transcoded tier never see each other', () {
      final p = run(remote: [src('/m/a')], local: [lf('/m/a')], quality: q);
      expect(p.downloads.single.path, '/m/a', reason: 'the original copy is not this tier');
      expect(p.trashes, isEmpty);
      final o = run(remote: [src('/m/a')], local: [copy('/m/a')]);
      expect(o.downloads.single.path, '/m/a');
      expect(o.trashes, isEmpty);
    });

    test('unwanted or server-dropped tier copies are trashed; a rename by source hash is a move', () {
      final p = run(remote: [src('/m/a'), src('/m/new', hash: 'hx')],
          local: [copy('/m/a'), copy('/m/gone'), copy('/m/old', hash: 'hx')],
          wanted: {'/m/new'}, quality: q);
      expect(p.renames.single.from.path, '/m/old');
      expect(p.renames.single.to.path, '/m/new');
      expect(p.trashes.map((f) => f.path), unorderedEquals(['/m/a', '/m/gone']));
      expect(p.downloads, isEmpty);
    });

    test('two sources that meet at one transcoded file name are conflicts', () {
      final p = run(remote: [src('/m/x.flac'), src('/m/x.mp3'), src('/m/y.flac')], quality: q);
      expect(p.conflicts, ['/m/x.flac', '/m/x.mp3']);
      expect(p.downloads.single.path, '/m/y.flac');
      expect(run(remote: [src('/m/x.flac'), src('/m/x.mp3')]).conflicts, isEmpty,
          reason: 'as originals they are two files');
    });
  });

  test('mtimesAgree', () {
    const o = PlanOptions();
    expect(mtimesAgree(0, o), isTrue);
    expect(mtimesAgree(1999, o), isTrue);
    expect(mtimesAgree(-1999, o), isTrue);
    expect(mtimesAgree(2000, o), isFalse);
    expect(mtimesAgree(3600 * 1000, o), isTrue);
    expect(mtimesAgree(-3600 * 1000 + 1500, o), isTrue);
    expect(mtimesAgree(3600 * 1000 + 2000, o), isFalse);
  });

  group('giving up', () {
    LocalFile failedRow(String path, {required int tries, String? as, String state = LocalState.failed}) => LocalFile(
        server: 's', path: path, localPath: '/dl/media/s$path', state: state,
        origin: LocalOrigin.mirror, size: 1000, mtime: t0, hash: 'h$path', tries: tries, failedAs: as);

    test('a fetch that failed three runs as the file the server still has is passed over', () {
      final a = rt('/m/a');
      expect(a.version, '$t0:1000');
      Plan p(LocalFile row, {PlanOptions o = const PlanOptions(), RemoteTrack? r}) =>
          run(remote: [r ?? a], local: [row], options: o);
      expect(p(failedRow('/m/a', tries: 2, as: a.version)).downloads.single.path, '/m/a');
      final given = p(failedRow('/m/a', tries: 3, as: a.version));
      expect(given.downloads, isEmpty);
      expect(given.givenUp, ['/m/a']);
      expect(given.unchanged, 0);
      expect(given.trashes, isEmpty, reason: 'still wanted: its row stays, and says why');
      // Another file under its name by now.
      expect(p(failedRow('/m/a', tries: 3, as: '1:1')).downloads, hasLength(1));
      expect(p(failedRow('/m/a', tries: 9, as: a.version), r: rt('/m/a', size: 1001)).downloads, hasLength(1));
      // Asked for by hand: planned, and named as one that had been given
      // up on — the run lets it start over.
      final byHand = p(failedRow('/m/a', tries: 3, as: a.version), o: const PlanOptions(retryGivenUp: true));
      expect(byHand.downloads, hasLength(1));
      expect(byHand.retried, ['/m/a']);
      expect(byHand.givenUp, isEmpty);
      // One that was not given up on is nobody's second try.
      expect(p(failedRow('/m/a', tries: 2, as: a.version), o: const PlanOptions(retryGivenUp: true)).retried,
          isEmpty);
      expect(given.retried, isEmpty);
      // Never given up on at all.
      final never = p(failedRow('/m/a', tries: 99, as: a.version), o: const PlanOptions(giveUpAfter: 0));
      expect(never.downloads, hasLength(1));
      expect(never.retried, isEmpty);
    });

    test('a replace that keeps failing is passed over too; the copy there is not touched', () {
      final newer = rt('/m/a', modified: t0 + 60000);
      final copy = failedRow('/m/a', tries: 3, as: newer.version, state: LocalState.ok);
      final p = run(remote: [newer], local: [copy]);
      expect(p.replaces, isEmpty);
      expect(p.givenUp, ['/m/a']);
      expect(p.trashes, isEmpty);
      expect(run(remote: [newer], local: [failedRow('/m/a', tries: 1, as: newer.version, state: LocalState.ok)])
          .replaces, hasLength(1));
      // By hand it is a replace again, and named.
      final byHand = run(remote: [newer], local: [copy], options: const PlanOptions(retryGivenUp: true));
      expect(byHand.replaces, hasLength(1));
      expect(byHand.retried, ['/m/a']);
    });
  });

  group('what a device makes of a rule', () {
    // An iPhone, say: no Ogg, no Opus; MP3 192 stands in.
    const phone = DeviceProfile(unplayable: {'ogg', 'opus', 'wma'}, standIn: 'mp3-192');
    RemoteTrack track(String path, {int? kbps, double seconds = 200}) => RemoteTrack(
        id: 1,
        path: path,
        size: kbps == null ? null : (kbps * 1000 / 8 * seconds).round(),
        duration: kbps == null ? null : seconds);

    test('a rule for the originals keeps what the player plays, and a stand-in for what it cannot', () {
      expect(resolveQuality(track('/m/a.flac'), Quality.original, phone), Quality.original);
      expect(resolveQuality(track('/m/a.mp3'), Quality.original, phone), Quality.original);
      expect(resolveQuality(track('/m/a.opus'), Quality.original, phone), 'mp3-192');
      expect(resolveQuality(track('/m/a.OGG'), Quality.original, phone), 'mp3-192');
      expect(resolveQuality(track('/m/no extension'), Quality.original, phone), Quality.original);
      // Nothing to stand in (the server cannot transcode): as it is.
      expect(resolveQuality(track('/m/a.opus'), Quality.original,
          const DeviceProfile(unplayable: {'opus'})), Quality.original);
      // No player to convert for.
      expect(resolveQuality(track('/m/a.opus'), Quality.original, DeviceProfile.any),
          Quality.original);
    });

    test('a rule for a tier converts — but not what is already in its codec at no more than its bitrate', () {
      const tier = 'mp3-192';
      expect(resolveQuality(track('/m/a.flac', kbps: 900), tier, phone), tier);
      expect(resolveQuality(track('/m/a.mp3', kbps: 128), tier, phone), Quality.original);
      expect(resolveQuality(track('/m/a.mp3', kbps: 192), tier, phone), Quality.original);
      expect(resolveQuality(track('/m/a.mp3', kbps: 193), tier, phone), tier);
      expect(resolveQuality(track('/m/a.mp3', kbps: 320), tier, phone), tier);
      // Its bitrate is not known: converted, as everything was.
      expect(resolveQuality(track('/m/a.mp3'), tier, phone), tier);
      // Another codec at a low rate is still another codec.
      expect(resolveQuality(track('/m/a.m4a', kbps: 96), tier, phone), tier);
      expect(resolveQuality(track('/m/a.m4a', kbps: 96), 'aac-128', phone), Quality.original);
      expect(resolveQuality(track('/m/a.m4a', kbps: 800), 'aac-128', phone), 'aac-128',
          reason: 'a lossless .m4a is far over any tier');
      // In the tier's codec and small, but the player cannot play it: the
      // tier's conversion is asked for all the same.
      expect(resolveQuality(track('/m/a.opus', kbps: 64), 'opus-96', DeviceProfile.any),
          Quality.original);
      expect(resolveQuality(track('/m/a.opus', kbps: 64), 'opus-96', phone), 'opus-96');
      // Small and in the tier's codec, but under a name the server only
      // serves through its transcoder: the conversion is what can come.
      expect(resolveQuality(track('/m/.38 Special/a.mp3', kbps: 128), tier, phone), tier);
      expect(resolveQuality(track('/m/A/._a.mp3', kbps: 128), tier, DeviceProfile.any), tier);
      // A rule for the originals asks for it as it is all the same: the
      // run records why that one cannot come.
      expect(resolveQuality(track('/m/.38 Special/a.mp3', kbps: 128), Quality.original, phone),
          Quality.original);
    });

    test('a path\'s extension, and a track\'s average bitrate', () {
      expect(extensionOf('/m/A.B/01 Song.FLAC'), 'flac');
      expect(extensionOf('/m/A.B/README'), '');
      expect(extensionOf('/m/.hidden'), '');
      expect(const RemoteTrack(id: 1, path: '/m/a', size: 4800000, duration: 200).kbps, 192);
      expect(const RemoteTrack(id: 1, path: '/m/a', size: 4800000).kbps, isNull);
      expect(const RemoteTrack(id: 1, path: '/m/a', size: 1, duration: 0).kbps, isNull);
    });
  });
}
