import 'genre_source.dart';

class Server {
  String url;
  String localname; // name we use when mappings files to the fs

  // Where downloaded files are stored. One of:
  //   'appLocal'       — internal app-private storage (default; wiped on uninstall)
  //   'appExternal'    — app-scoped external storage (Android/data/<pkg>; more
  //                      room / SD-capable, NO permission; wiped on uninstall).
  //                      The Play-compliant alternative to permanent/sdCard.
  //   'permanent'      — a user-chosen folder in shared storage (survives
  //                      uninstall). Needs All-files-access — FULL flavor only.
  //   'sdCard'         — a user-chosen folder on a removable SD card. Needs
  //                      All-files-access — FULL flavor only.
  //   'legacyExternal' — migration-only: the pre-existing saveToSdCard==true
  //                      location (getExternalStorageDirectory). Not offered in
  //                      the UI; a server keeps it until the user re-picks a mode.
  // 'permanent'/'sdCard' keep their absolute base dir in [storageBasePath];
  // the app-scoped modes resolve their base at runtime (basePath null).
  String storageMode = 'appLocal';
  String? storageBasePath;

  // Optional folder that already holds a copy of this server's library in
  // `<vpath>/<relative path>` shape, kept current by something other than the
  // app (Syncthing, rclone, robocopy, a NAS mirror). Files found there count
  // as local copies for playback and the downloaded badge; the app never
  // writes to it. Offered on desktop and on the full Android flavor (needs
  // all-files access, like 'permanent'). null = not set.
  String? mirrorRoot;

  // Library sync capability from the /api/ features block (mStream 6.27+:
  // the server serves POST /api/v1/sync/manifest). Gated strictly on
  // `== true` like the discovery flags, and persisted like them so the
  // Library copy screen renders before the first ping.
  bool? syncAvailable;
  // Library copy settings: how long a file the mirror removed stays in its
  // trash (days, 0 = forever) and whether transfers wait for Wi-Fi (mobile
  // only; ignored on desktop).
  int mirrorRetentionDays = 30;
  bool mirrorWifiOnly = true;
  // Quality the entity rules — "Keep offline" on albums, artists and
  // playlists, and the rated rule — are kept at: 'original', or a transcode
  // tier such as 'opus-96' (A7). Whole-library copies always keep the
  // originals.
  String mirrorQuality = 'original';

  // Runtime-only (never persisted): the live loopback port of this server's iroh
  // tunnel while it is the active server. Set by ServerManager when the tunnel
  // starts; consumed by [effectiveBaseUrl].
  int? tunnelPort;

  // Runtime-only (never persisted): browse this server from the library
  // index on this device instead of the server (A4). Set by the user on the
  // Library copy screen, or automatically ([offlineAuto]) when the server's
  // capability ping fails while the index has rows for it — and cleared
  // again on the next successful ping only when it was automatic.
  bool browseOffline = false;
  bool offlineAuto = false;

  // Runtime-only (never persisted): the transcoded tiers the mirror holds
  // copies in for this server (A7), so playback and the downloaded badge can
  // fall back to one when there is no original — see localCopyCandidates.
  // Kept current by MirrorManager.
  Set<String> mirrorTiers = const {};

  // Runtime-only (never persisted): the iroh tunnel's loopback auth token while
  // this server is active. The local proxy requires it as `__lt=<token>` so other
  // apps on the device can't use it; appended to every loopback URL. Set alongside
  // [tunnelPort] by ServerManager.
  String? tunnelToken;

  // The server's transcoding capability from /api/v1/ping, refreshed on each
  // ping (getServerPaths) and PERSISTED so it's known at launch — before the
  // queue is restored, which would otherwise race the ping and bake in /media
  // URLs. null = unknown (not pinged yet) → treated optimistically as available
  // so a capable server isn't blocked during that window; false = no working
  // ffmpeg → stream the original; true = available. The defaults are the
  // codec/bitrate /transcode falls back to when the client omits those params.
  bool? transcodeAvailable;
  String? transcodeDefaultCodec;
  String? transcodeDefaultBitrate;

  // What /transcode takes beyond that, from the same block (mStream 6.33+),
  // refreshed and persisted with it:
  //   transcodeBitrates — per codec, the bitrates it takes ('mp3' goes up to
  //     '320k'). Null on a server that does not say: then every codec takes
  //     the four they always took ([transcodes]).
  //   transcodeBulk — how many bulk transcodes it runs at once
  //     (`?bulk=1`: one file of a long job, kept out of the cache listeners
  //     are served from). Null: it does not know the flag.
  Map<String, List<String>>? transcodeBitrates;
  int? transcodeBulk;

  /// Whether the server's /transcode takes [codec] at [kbps] — as far as it
  /// has said. Asking for a rate it does not take gets its default rate,
  /// silently.
  bool transcodes(String codec, int kbps) {
    final listed = transcodeBitrates;
    if (listed == null) return const {64, 96, 128, 192}.contains(kbps);
    return listed[codec]?.contains('${kbps}k') ?? false;
  }

  /// The two fields above as one value, to tell whether they changed.
  String get transcodeOptionsKey => '$transcodeBulk|'
      '${[for (final e in (transcodeBitrates ?? const {}).entries) '${e.key}:${e.value.join(',')}'].join(';')}';

  // Discovery (sonic-similarity) capability flags from /api/v1/ping, refreshed
  // on each ping and PERSISTED like [transcodeAvailable]. Unlike transcoding
  // these are gated STRICTLY on `== true` (no optimistic-null window): the
  // webapp never calls a /discovery endpoint unless the ping advertised it,
  // and the app follows the same rule. Older servers omit the keys → false.
  //   discoveryAvailable           — local similar tracks/artists
  //   discoveryP2pAvailable        — "From the network" (P2P snapshot leads)
  //   federationDiscoveryAvailable — "From your peers" (federation leads)
  bool? discoveryAvailable;
  bool? discoveryP2pAvailable;
  bool? federationDiscoveryAvailable;
  //   discoveryPathAvailable       — sonic path between two tracks; the
  //                                  flag's real payload is "this server
  //                                  VERSION has the route" (mStream #762)
  bool? discoveryPathAvailable;
  //   federationDirectAvailable    — this server hands its devices DIRECT
  //                                  access to its federated peers (the
  //                                  `access` route, mStream#943); read on
  //                                  the PARENT, decides whether a peer of
  //                                  it is worth dialing directly
  bool? federationDirectAvailable;
  //   federationAvailable          — this server BUILD has federation at
  //                                  all (the ping/`/api` payload carries
  //                                  the `federationBrowse` key, whatever
  //                                  its value): the home's Federation
  //                                  card is offered from this, since
  //                                  "on with no peers yet" and "off, and
  //                                  the admin could turn it on" both
  //                                  deserve the screen
  bool? federationAvailable;
  //   p2pAvailable                 — this server BUILD has the discovery
  //                                  network at all (the payload carries the
  //                                  `discoveryP2p` key, whatever its value);
  //                                  the home's P2P Network card is offered
  //                                  from this, so an admin can join from the
  //                                  phone and a member sees why it is off
  bool? p2pAvailable;
  //   federationInbox              — federation requests waiting on this
  //                                  operator (inbound, still `received`),
  //                                  as of the last ping; null until a
  //                                  server that carries the field has
  //                                  answered (an older build never does).
  //                                  Feeds the home banner and the alerts.
  int? federationInbox;
  //   discoveryTasteAvailable      — the history-seeded Discover page
  //                                  (POST /api/v1/discovery/taste + its
  //                                  prefs routes). The wire value is an
  //                                  integer generation like `stats`
  //                                  (`features.discoveryTaste`, ping
  //                                  `discoveryTaste`); any generation ≥ 1
  //                                  has the page, so the app keeps the
  //                                  answer, not the number. The home card
  //                                  wants it AND [discoveryAvailable] (the
  //                                  route 403s with discovery off).
  bool? discoveryTasteAvailable;
  //   discoveryPluginsAvailable    — at least one discovery plug-in is on,
  //                                  so a recommendation row has actions
  //                                  (`features.discoveryPlugins`, ping
  //                                  `discoveryPlugins`). Discover's Keep a
  //                                  copy and the Copies list gate on it
  //                                  first (DiscoveryJobsController): off,
  //                                  no plug-in route is asked at all.
  bool? discoveryPluginsAvailable;
  //   moodFiltersAvailable         — Discover can be filtered by mood: the
  //                                  server has mood scores to filter by
  //                                  (`features.moodFilters`, ping
  //                                  `moodFilters`) AND a taste route that
  //                                  takes the `moods` key (discoveryTaste
  //                                  generation ≥ 2 — its body refuses a key
  //                                  it does not know). Albums and Artists
  //                                  need no flag: their answers say so.
  bool? moodFiltersAvailable;
  //   peerRecsAvailable            — the Peer Recommendations page (mStream
  //                                  docs/peer-recommendations-plan.md §2
  //                                  item 2): discovery and discoveryP2p
  //                                  on, discoveryTaste ≥ 3 and
  //                                  discoveryP2pPeers ≥ 1, integers only
  //                                  (`features.*` on /api, flat on ping;
  //                                  ServerManager.hasPeerRecs). The app
  //                                  keeps the answer, not the numbers.
  //                                  Pinned false on a federated peer: the
  //                                  network page is the parent's.
  bool? peerRecsAvailable;
  //   noUpload                     — this ACCOUNT may not add files to the
  //                                  server (caller-scoped: `user.noUpload`
  //                                  on /api, `noUpload` on ping — the
  //                                  server switch or the user's
  //                                  allow_upload). Keep a copy reads it to
  //                                  word a null collection destination:
  //                                  "your account can't add files" against
  //                                  "no library takes new files". Null
  //                                  from a server too old to say, and on a
  //                                  federated peer (a copy lands on the
  //                                  PARENT, whose flag governs).
  bool? noUpload;
  //   noMkdir                      — this ACCOUNT may not make folders
  //                                  (caller-scoped: `user.noMkdir` on
  //                                  /api, `noMkdir` on ping — the server
  //                                  switch or the user's allow_mkdir).
  //                                  Add from YouTube never posts into a
  //                                  folder it could not make or check.
  //                                  Null from a server too old to say,
  //                                  and pinned null on a federated peer
  //                                  (the feature is hidden there).
  bool? noMkdir;
  //   supportedAudioFormats        — the formats the server converts to:
  //                                  the keys of `supportedAudioFiles`
  //                                  (under `features` on /api, flat on
  //                                  ping) whose value is true, sorted —
  //                                  the only `outputCodec`s POST /ytdl
  //                                  takes. Null when the server sent no
  //                                  map, and pinned null on a peer.
  List<String>? supportedAudioFormats;
  //   statsVersion                 — the Stats API generation the server
  //                                  advertises (`features.stats`; 2 = Stats
  //                                  API v2: plays post, history reads). Null
  //                                  from a build too old to say, and pinned
  //                                  null on a federated peer: a peer's plays
  //                                  are the user's plays on its PARENT, which
  //                                  is the server they post to.
  int? statsVersion;
  // The discovery engine as the server reports it, never pinned: whether it
  // is switched on at all, and — mStream #879 — whether the scan has
  // produced vectors yet (null from a server too old to say). The UI flags
  // above are pinned false on a federated peer because its similar-tracks
  // and sonic-path routes are off the federation allowlist; the DJ's sonic
  // seed and the cross-server fan-out use routes that ARE on it, so they
  // read these instead (see [sonicUsable]).
  bool? discoveryEnabled;
  bool? discoveryReady;
  // The random-songs picker generation the server advertises (mStream #1108:
  // `features.autoDj` on /api, flat `autoDj` on ping). Generation 1 takes the
  // DJ's "less like" negatives — `lessLike` paths, `lessLikeVectors` with a
  // `lessLikeModelId` — and echoes how it used them. Null from a build too
  // old to say. The number is kept, not a yes/no, so a later generation can
  // be gated with `>=`. Never pinned on a federated peer, unlike
  // [statsVersion]: random-songs is on the federation allowlist, so a peer
  // that hosts or joins the DJ takes negatives on its own answer, as it does
  // its sonic seed on [discoveryEnabled] and [discoveryReady].
  int? autoDjGeneration;

  /// Whether discovery is switched on: the raw flag, else — for a record
  /// written before the app kept the raw flag — the UI flag, which a peer
  /// never carries (pinned), so a peer answers null until its next refresh.
  bool? get discoveryOn =>
      discoveryEnabled ?? (isFederated ? null : discoveryAvailable);

  /// Whether this server can serve the DJ's sonic seed right now: discovery
  /// on AND the scan has produced vectors. A server with discovery on and an
  /// unfinished scan looks fully capable on the ping flag and then 400s every
  /// sonic pick (mStream #879) — this is the gate that keeps sonic mode off
  /// until it can actually answer. Readiness a server cannot report (older
  /// builds) does not hold it back.
  bool get sonicUsable => discoveryOn == true && discoveryReady != false;

  /// Whether this server takes the DJ's "less like" negatives: a picker
  /// generation of 1 or more ([autoDjGeneration]), and discovery on with its
  /// scan done. Stricter than [sonicUsable] on readiness, because that is the
  /// server's own rule (its openapi: send negatives on `autoDj >= 1 &&
  /// discoveryReady`). A server that cannot report readiness, which includes
  /// every one folded from ping, gets none.
  bool get lessLikeUsable =>
      (autoDjGeneration ?? 0) >= 1 &&
      discoveryOn == true &&
      discoveryReady == true;

  // authentication is optional (mstream servers can be public OR private)
  String? username;
  String? password;
  String? jwt;

  // Transport for this server: 'http' (default) or 'iroh' (peer-to-peer tunnel).
  // For an iroh server [url] is only a placeholder/identity — the real base URL
  // is the live local proxy, resolved at runtime via [effectiveBaseUrl].
  String connectionType = 'http';
  // The iroh composite pairing code (durable identity + credential for an iroh
  // server, the role [url] plays for an HTTP server). Null for HTTP servers.
  String? irohPairingCode;

  // ─── Federation ────────────────────────────────────────────────────────
  // A federated server is another server's PEER, reached through that
  // parent's browse proxy (mStream #927) instead of by a URL of its own. It
  // has no credentials, no transport and no version of its own — every one
  // of those is the parent's, which is why the accessors below delegate
  // rather than storing copies.
  //
  // [federationParent] is the parent's localname: the durable link, resolved
  // to a live object by ServerManager. [federationPeerId] is the peer's row
  // id ON THAT PARENT, which is what every proxy route keys on.
  String? federationParent;
  int? federationPeerId;

  // The peer's name as the parent reports it. A federated server has no URL to
  // show — [url] holds a synthetic `federated://…` identity — so this is what
  // the UI displays. Refreshed on every reconcile; a rename on the parent is
  // just a new label, and never moves [localname].
  String? federationPeerName;

  // The peer's federation endpoint id (a public key, not a credential) as the
  // parent's peer listing reports it — how a client can tell that two parents
  // list the same server. Recorded on every reconcile; null from a parent too
  // old to say. Groundwork only: nothing dedupes on it yet (FEDERATION_PLAN
  // 8c).
  String? federationEndpointId;

  // The parent stopped listing this peer. Flagged rather than deleted: a
  // queued track and a downloaded file both point at this localname, and
  // dropping the record would strand them. Hidden from the picker; removed
  // only when the user says so, or with the parent.
  bool federationMissing = false;

  // The user hid this peer from the picker (and the car). Peers are the
  // parent admin's data, so "remove" would only last until the next
  // reconcile mirrored the list again — hiding is the durable choice, and it
  // keeps queued and downloaded tracks resolving. Cleared with "Show".
  bool federationHidden = false;

  /// Whether the picker (and the car UI) may offer this server: not a peer
  /// its parent no longer lists, and not one the user hid.
  bool get isSelectable => !federationMissing && !federationHidden;

  // Runtime-only (never persisted): the live parent, linked by ServerManager
  // after the list loads and on every peer reconcile. Same contract as
  // [tunnelPort] — null means "not resolvable yet", and every accessor below
  // fails closed onto an unroutable origin rather than guessing.
  Server? parentServer;

  bool get isFederated => federationParent != null;

  /// Stats API v2 answered: plays can be posted and the listening pages
  /// read. For a peer this is its parent's answer (see [statsServer]).
  bool get statsCapable => (statsServer?.statsVersion ?? 0) >= 2;

  /// The server a play of one of this server's tracks lands on: itself, or
  /// the parent for a federated peer.
  Server? get statsServer => isFederated ? parentServer : this;

  // ─── Direct access (issue #143) ─────────────────────────────────────
  // Runtime-only, never persisted. The parent hands out a guest ticket for
  // the peer's federation endpoint (`GET /api/v1/federation/peers/:id/access`);
  // with it the peer gets a tunnel of its OWN and stops riding the parent's
  // proxies — its bytes no longer cross the parent's home link twice, and it
  // stays usable while the parent is down. The proxy path stays the
  // fallback: an older peer, a refused mint, a failed dial.
  //
  // What decides the mode is [tunnelPort] on the peer ITSELF ([isDirect]):
  // ServerManager binds it when the peer's own tunnel is up and clears it
  // when that tunnel goes, and every accessor below reads through it — so a
  // peer flips between the two URL shapes exactly when its tunnel does.
  String? directTicket; // the `mstrfedg1:` envelope — what the native dial takes
  String? directGuestToken; // the JWT inside it — what URLs carry as ?token=
  String? directEndpointId;
  DateTime? directExpiresAt;
  DateTime? directFetchedAt;
  // When the parent last answered `direct: false` (an older peer, or
  // federation switched off there): the proxy is all there is — until the
  // denial has aged past [TunnelTiming.directDeniedRetry], the parent's flag
  // rises, or the user refreshes the Federation screen, when the manager
  // asks again. Null when never denied, or denied and since granted.
  DateTime? directDeniedAt;
  // What the parent's peer listing last said about reaching this peer
  // directly (`direct`, mStream #1003): true — the parent holds a guest
  // token, the peer mints; false — the peer refused the parent's last mint;
  // null — never asked, or a parent too old to say. Runtime-only; folded
  // into [directDeniedAt] on change by the reconcile
  // (ServerManager.applyDirectHint), so a steady `false` does not keep
  // re-arming the denial and the hourly re-ask still reaches the parent.
  bool? federationDirectHint;

  /// True while this peer is reached over a tunnel of its own.
  bool get isDirect => isFederated && tunnelPort != null;

  /// Whether requests for this server ride a loopback tunnel of ITS OWN: a
  /// Quick Connect server always, a federated peer while it is direct.
  /// ([isIroh] stays the identity question — the pairing-code menu, the edit
  /// form, the repair sheet.)
  bool get ownsTunnel => isIroh || isDirect;

  /// The server whose transport carries this server's bytes: the parent for
  /// a federated server on the proxy path, itself for everything else — a
  /// direct peer included. Null only for a federated server whose parent is
  /// not linked yet (nothing can be addressed then).
  ///
  /// Two different questions hide behind "is this an iroh server?": identity
  /// ([isIroh]) and transport (does a request for it ride a loopback tunnel,
  /// and whose — [isIrohTransport]). A peer of an iroh parent answers no to
  /// the first and yes to the second; a direct peer answers no and yes too,
  /// on its own tunnel.
  Server? get transportServer => isFederated && !isDirect ? parentServer : this;

  /// True when requests for this server travel over an iroh loopback tunnel —
  /// its own, or its parent's for a federated server on the proxy path.
  bool get isIrohTransport => transportServer?.ownsTunnel == true;

  /// What to call this server in the UI: a peer's name, or the URL that
  /// identifies every other kind of server.
  String get displayName => isFederated
      ? (federationPeerName ?? 'Peer $federationPeerId')
      : url;

  /// The account this server is signed in as, for the UI's subtext. Null for
  /// a public server (saved without credentials) and for a federated peer,
  /// whose sign-in is its parent's — its row names the parent instead.
  String? get displayUsername {
    if (isFederated) return null;
    final name = username?.trim();
    return (name == null || name.isEmpty) ? null : name;
  }

  /// Raw `server` string from `GET /api/` — display as reported, compare via
  /// ServerVersion.tryParse. Null means the server has never answered that
  /// endpoint, which puts it before 5.4.2 (see util/server_version.dart).
  String? serverVersion;

  /// When [serverVersion] was last fetched, so the periodic re-check knows
  /// whether it is stale. Null = never checked.
  DateTime? versionCheckedAt;

  // Full-flavor only: accept a self-signed / untrusted TLS cert for this server
  // — API calls (via Dart HttpOverrides) and streaming (via the native
  // insecure-TLS bridge for ExoPlayer). Off by default; the Play build never
  // exposes the toggle and ignores the flag.
  bool allowSelfSigned = false;

  // Auto DJ
  int? autoDJminRating;
  Map<String, bool> autoDJPaths = {};
  // Genre filter — per-server for the same reason as the two above: genre
  // strings are the library's own vocabulary, so a whitelist built from one
  // server's tags means nothing against another's (the picker even fetches
  // its autocomplete list per-server). Sent server-side as `genres` +
  // `genreMode` on random-songs. Migrated out of auto_dj.json, where it used
  // to live globally — see AutoDJManager.migrateGenreFilterToServers.
  bool autoDJGenreEnabled = false;
  String autoDJGenreMode = 'whitelist'; // 'whitelist' | 'blacklist'
  List<String> autoDJGenres = [];
  // Which of the server's genre links the list matches: the files' tags, the
  // discovery model's (genre_source.dart), or both — sent as `genreSource`.
  GenreSource autoDJGenreSource = GenreSource.both;
  List<String> playlists = [];

  // Add from YouTube, remembered per server. The destination the screen
  // last saved to — a library (vpath) and a layout under it ('' = the
  // library's top folder) — and the format; null = never chosen (first
  // use). [ytdlLayoutKind] is which choice of "Where new songs land" made
  // the layout ('artistAlbum', 'top', 'discover', 'library', 'custom' …):
  // "Same as Discover" and "Library layout" follow their preset while it
  // is known, and the layout is the copy kept for when it is not. The
  // hub's jobs ride along as raw json (objects/ytdl_job.dart is the typed
  // copy the hub keeps), so a row survives the app closing while the
  // server works.
  String? ytdlLibrary;
  String? ytdlLayout;
  String? ytdlLayoutKind;
  String? ytdlFormat;
  List<Map<String, dynamic>> ytdlJobs = [];

  Server(this.url, this.username, this.password, this.jwt, this.localname);

  bool get isIroh => connectionType == 'iroh';

  /// Origin a request falls back to when this server can't be addressed yet —
  /// a dialing iroh tunnel, or a federated server whose parent isn't linked.
  /// Unroutable on purpose: a stray request fails fast instead of reaching
  /// something that isn't this server.
  static const String _unroutable = 'http://127.0.0.1:0';

  /// Prefix shared by every route the parent proxies on a peer's behalf
  /// (`/api/…`, `/art/…`, `/stream/…`). Meaningless unless [isFederated].
  String get federationPrefix => '/api/v1/federation/peers/$federationPeerId';

  /// The token that authenticates requests for this server. A federated
  /// server on the proxy path has none of its own: the proxy runs normal
  /// local-user auth on the PARENT, and the peer beyond it is reached with
  /// the parent's federation key, which never leaves the parent. A direct
  /// peer carries the guest token the peer minted — a JWT the peer's wall
  /// reads from the ordinary slots. Read this — not [jwt] — for anything
  /// that ends up on the wire.
  String? get authToken {
    if (!isFederated) return jwt;
    return isDirect ? directGuestToken : parentServer?.jwt;
  }

  /// The base origin to use for requests/streams right now. A federated server
  /// borrows its parent's, which is what makes an iroh parent work for free —
  /// the request rides the parent's loopback tunnel and the proxy dials the
  /// peer from there. For an iroh server it's the live local tunnel
  /// (`http://127.0.0.1:<tunnelPort>`, set by ServerManager when the server is
  /// active); for HTTP it's [url]. Before an iroh tunnel is up, or before a
  /// federated server's parent is linked, this is [_unroutable].
  String get effectiveBaseUrl {
    if (isFederated && !isDirect) {
      return parentServer?.effectiveBaseUrl ?? _unroutable;
    }
    return ownsTunnel ? 'http://127.0.0.1:${tunnelPort ?? 0}' : url;
  }

  /// Query suffix authenticating a loopback request to the iroh tunnel
  /// (`&__lt=<token>`); empty for HTTP servers or before the token is known. For
  /// URLs built as strings that ALREADY carry a `?` (stream / art / download).
  /// A federated server inherits its parent's: the URL lands on the parent's
  /// loopback, and the browse proxy forwards no query params onward, so the
  /// loopback token can't ride through to the peer.
  String get localTokenQuery {
    if (isFederated && !isDirect) return parentServer?.localTokenQuery ?? '';
    return (ownsTunnel && tunnelToken != null) ? '&__lt=$tunnelToken' : '';
  }

  /// Resolve [location] against [effectiveBaseUrl], adding the loopback token for
  /// an iroh server so the shim accepts the request. Use for all API calls.
  ///
  /// A federated server rewrites [location] onto the parent's browse proxy and
  /// then defers to the parent — so an iroh parent's `__lt` is applied once, to
  /// the outer loopback URL, and the peer sees only the proxied path.
  Uri apiUri(String location) {
    if (isFederated && !isDirect) {
      final parent = parentServer;
      if (parent == null) return Uri.parse(_unroutable);
      return parent.apiUri('$federationPrefix/api$location');
    }
    final u = Uri.parse(effectiveBaseUrl).resolve(location);
    if (!ownsTunnel || tunnelToken == null) return u;
    return u.replace(queryParameters: {
      ...u.queryParameters,
      '__lt': tunnelToken!,
    });
  }

  Server.fromJson(Map<String, dynamic> json)
      : url = json['url'],
        jwt = json['jwt'],
        username = json['username'],
        password = json['password'],
        localname = json['localname'],
        autoDJPaths = json['autoDJPaths']?.cast<String, bool>() ?? {},
        autoDJminRating = json['autoDJminRating'],
        autoDJGenreEnabled = json['autoDJGenreEnabled'] == true,
        // Anything unrecognised falls back to whitelist rather than rippling
        // a junk value into the request body.
        autoDJGenreMode =
            json['autoDJGenreMode'] == 'blacklist' ? 'blacklist' : 'whitelist',
        autoDJGenres = List<String>.from(json['autoDJGenres'] ?? []),
        autoDJGenreSource = genreSourceFromName(json['autoDJGenreSource'],
            fallback: GenreSource.both),
        playlists = List<String>.from(json['playlists'] ?? []),
        allowSelfSigned = json['allowSelfSigned'] == true,
        // Migrate the old boolean: absent/false → appLocal; true → the
        // legacy external-app-private location (preserved losslessly so
        // existing SD-toggle downloads keep resolving).
        storageMode = json['storageMode'] is String
            ? json['storageMode'] as String
            : ((json['saveToSdCard'] == true) ? 'legacyExternal' : 'appLocal'),
        storageBasePath =
            json['storageBasePath'] is String ? json['storageBasePath'] : null,
        mirrorRoot = json['mirrorRoot'] is String ? json['mirrorRoot'] : null,
        syncAvailable =
            json['syncAvailable'] is bool ? json['syncAvailable'] : null,
        mirrorRetentionDays = json['mirrorRetentionDays'] is int
            ? json['mirrorRetentionDays'] as int
            : 30,
        mirrorWifiOnly =
            json['mirrorWifiOnly'] is bool ? json['mirrorWifiOnly'] : true,
        mirrorQuality = json['mirrorQuality'] is String
            ? json['mirrorQuality'] as String
            : 'original',
        transcodeAvailable =
            json['transcodeAvailable'] is bool ? json['transcodeAvailable'] : null,
        transcodeDefaultCodec = json['transcodeDefaultCodec'] as String?,
        transcodeDefaultBitrate = json['transcodeDefaultBitrate'] as String?,
        transcodeBitrates = json['transcodeBitrates'] is Map
            ? {
                for (final e in (json['transcodeBitrates'] as Map).entries)
                  if (e.key is String && e.value is List)
                    e.key as String: [
                      for (final b in e.value as List)
                        if (b is String) b
                    ]
              }
            : null,
        transcodeBulk =
            json['transcodeBulk'] is int ? json['transcodeBulk'] as int : null,
        discoveryAvailable =
            json['discoveryAvailable'] is bool ? json['discoveryAvailable'] : null,
        discoveryP2pAvailable = json['discoveryP2pAvailable'] is bool
            ? json['discoveryP2pAvailable']
            : null,
        federationDiscoveryAvailable =
            json['federationDiscoveryAvailable'] is bool
                ? json['federationDiscoveryAvailable']
                : null,
        discoveryPathAvailable = json['discoveryPathAvailable'] is bool
            ? json['discoveryPathAvailable']
            : null,
        federationDirectAvailable = json['federationDirectAvailable'] is bool
            ? json['federationDirectAvailable']
            : null,
        federationAvailable = json['federationAvailable'] is bool
            ? json['federationAvailable']
            : null,
        p2pAvailable = json['p2pAvailable'] is bool
            ? json['p2pAvailable']
            : null,
        federationInbox =
            json['federationInbox'] is int ? json['federationInbox'] : null,
        discoveryTasteAvailable = json['discoveryTasteAvailable'] is bool
            ? json['discoveryTasteAvailable']
            : null,
        discoveryPluginsAvailable = json['discoveryPluginsAvailable'] is bool
            ? json['discoveryPluginsAvailable']
            : null,
        moodFiltersAvailable = json['moodFiltersAvailable'] is bool
            ? json['moodFiltersAvailable']
            : null,
        peerRecsAvailable = json['peerRecsAvailable'] is bool
            ? json['peerRecsAvailable']
            : null,
        noUpload = json['noUpload'] is bool ? json['noUpload'] : null,
        noMkdir = json['noMkdir'] is bool ? json['noMkdir'] : null,
        supportedAudioFormats = json['supportedAudioFormats'] is List
            ? [
                for (final f in json['supportedAudioFormats'])
                  if (f is String) f
              ]
            : null,
        ytdlLibrary = json['ytdlLibrary'] is String ? json['ytdlLibrary'] : null,
        ytdlLayout = json['ytdlLayout'] is String ? json['ytdlLayout'] : null,
        ytdlLayoutKind =
            json['ytdlLayoutKind'] is String ? json['ytdlLayoutKind'] : null,
        ytdlFormat = json['ytdlFormat'] is String ? json['ytdlFormat'] : null,
        ytdlJobs = json['ytdlJobs'] is List
            ? [
                for (final j in json['ytdlJobs'])
                  if (j is Map)
                    {
                      for (final e in j.entries)
                        if (e.key is String) e.key as String: e.value
                    }
              ]
            : [],
        statsVersion =
            json['statsVersion'] is int ? json['statsVersion'] : null,
        discoveryEnabled =
            json['discoveryEnabled'] is bool ? json['discoveryEnabled'] : null,
        discoveryReady =
            json['discoveryReady'] is bool ? json['discoveryReady'] : null,
        autoDjGeneration =
            json['autoDjGeneration'] is int ? json['autoDjGeneration'] : null,
        connectionType = json['connectionType'] as String? ?? 'http',
        irohPairingCode = json['irohPairingCode'] as String?,
        federationParent = json['federationParent'] as String?,
        federationPeerId =
            json['federationPeerId'] is int ? json['federationPeerId'] : null,
        federationPeerName = json['federationPeerName'] as String?,
        federationEndpointId = json['federationEndpointId'] as String?,
        federationMissing = json['federationMissing'] == true,
        federationHidden = json['federationHidden'] == true,
        serverVersion = json['serverVersion'] as String?,
        versionCheckedAt = json['versionCheckedAt'] is int
            ? DateTime.fromMillisecondsSinceEpoch(json['versionCheckedAt'])
            : null;

  Map<String, dynamic> toJson() => {
        'url': url,
        'jwt': jwt,
        'username': username,
        'password': password,
        'localname': localname,
        'autoDJPaths': autoDJPaths,
        'autoDJminRating': autoDJminRating,
        'autoDJGenreEnabled': autoDJGenreEnabled,
        'autoDJGenreMode': autoDJGenreMode,
        'autoDJGenres': autoDJGenres,
        'autoDJGenreSource': autoDJGenreSource.name,
        'playlists': playlists,
        'allowSelfSigned': allowSelfSigned,
        'storageMode': storageMode,
        'storageBasePath': storageBasePath,
        'mirrorRoot': mirrorRoot,
        'syncAvailable': syncAvailable,
        'mirrorRetentionDays': mirrorRetentionDays,
        'mirrorWifiOnly': mirrorWifiOnly,
        'mirrorQuality': mirrorQuality,
        'transcodeAvailable': transcodeAvailable,
        'transcodeDefaultCodec': transcodeDefaultCodec,
        'transcodeDefaultBitrate': transcodeDefaultBitrate,
        'transcodeBitrates': transcodeBitrates,
        'transcodeBulk': transcodeBulk,
        'discoveryAvailable': discoveryAvailable,
        'discoveryP2pAvailable': discoveryP2pAvailable,
        'federationDiscoveryAvailable': federationDiscoveryAvailable,
        'discoveryPathAvailable': discoveryPathAvailable,
        'federationDirectAvailable': federationDirectAvailable,
        'federationAvailable': federationAvailable,
        'p2pAvailable': p2pAvailable,
        'federationInbox': federationInbox,
        'discoveryTasteAvailable': discoveryTasteAvailable,
        'discoveryPluginsAvailable': discoveryPluginsAvailable,
        'moodFiltersAvailable': moodFiltersAvailable,
        'peerRecsAvailable': peerRecsAvailable,
        'noUpload': noUpload,
        'noMkdir': noMkdir,
        'supportedAudioFormats': supportedAudioFormats,
        'ytdlLibrary': ytdlLibrary,
        'ytdlLayout': ytdlLayout,
        'ytdlLayoutKind': ytdlLayoutKind,
        'ytdlFormat': ytdlFormat,
        'ytdlJobs': ytdlJobs,
        'statsVersion': statsVersion,
        'discoveryEnabled': discoveryEnabled,
        'discoveryReady': discoveryReady,
        'autoDjGeneration': autoDjGeneration,
        'connectionType': connectionType,
        'irohPairingCode': irohPairingCode,
        'federationParent': federationParent,
        'federationPeerId': federationPeerId,
        'federationPeerName': federationPeerName,
        'federationEndpointId': federationEndpointId,
        'federationMissing': federationMissing,
        'federationHidden': federationHidden,
        'serverVersion': serverVersion,
        'versionCheckedAt': versionCheckedAt?.millisecondsSinceEpoch
      };
}
