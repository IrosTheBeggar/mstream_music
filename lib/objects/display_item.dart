import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'server.dart';
import 'metadata.dart';
import '../theme/velvet_theme.dart';
import '../util/stream_url.dart';
import '../util/image_cache.dart';
import '../util/local_copy.dart';
import '../singletons/art_cache.dart';
import '../l10n/app_localizations.dart';
import '../l10n/enum_labels.dart';
import '../util/format_bytes.dart';

/// What an album item knows of its album's credit — the album artist a
/// copy of the whole album is keyed on (Keep a copy's Album choice):
///   known     [DisplayItem.albumArtist] is it (a compilation's is "Various
///             Artists")
///   disagree  the album's songs name different album artists: no album copy,
///             its songs go one by one
///   unknown   nothing has said yet (an older server's listing, a search hit,
///             a card built from tracks) — the album page's resolver
///             (util/browse_keep_leads.dart AlbumCreditResolver) asks on
/// The albums listing says known or disagree by itself, since 6.28: its
/// `album_artist` key is there, null when the group's rows disagree.
enum AlbumCredit { known, disagree, unknown }

/// Whose page an artist frame is (getArtistAlbums): the artist the page
/// lists, the server it lists them from — a connected server's artist page
/// can sit on the user's own server's stack (Discover's "Open artist") — and
/// the page's own `artists-albums` answer as the server sent it, the singles
/// bucket (`name: null`) included. The artist header counts its albums from
/// that answer, and Keep a copy plans the artist copy from it
/// (util/plan_artist_albums.dart) without asking a second time.
class ArtistContext {
  final Server? server;
  final String name;

  /// The answer's `albums`, each entry as sent (the maps that were maps).
  final List<Map<String, dynamic>> albums;

  const ArtistContext({
    required this.server,
    required this.name,
    this.albums = const [],
  });

  static bool _named(Map a) => a['name'] is String && (a['name'] as String).trim().isNotEmpty;

  /// The albums the page lists by name ("4 albums on Stage Peer B"): the
  /// singles bucket is no album.
  int get albumCount => albums.where(_named).length;

  /// The server names its albums' credits (`album_artist` on a named album,
  /// mStream since 6.28): without it nothing on the page can tell the
  /// artist's own albums from the ones they only appear on.
  bool get namesCredits => albums.any((a) => _named(a) && a.containsKey('album_artist'));
}

class DisplayItem {
  final Server? server;
  final String type;
  final String? data;

  Icon? icon;
  String name;
  MusicMetadata? metadata;
  // When true, [metadata] is at most the lite subset the search endpoint returns
  // (PR #685) — enough for the row's card, but missing the heavier fidelity /
  // count fields. buildServerFileMediaItem refetches the full block before
  // enqueuing so the now-playing / Song Info screens stay complete.
  bool partialMetadata = false;
  String? altAlbumArt;
  String? subtext;
  // Album items only (type 'album'): the facts an album list carries that
  // identify the album beyond its name on servers since 6.28 — sent back to
  // album-songs so a tap opens exactly this album when two share a name.
  // `albumArtist` is the group's single credit and null when its collapsed
  // rows disagree (see albumSongsBody). Both null on older servers.
  String? albumArtist;
  int? year;
  // Album items only: a TRACK artist album-songs narrows the album to (its
  // `artist` filter) — set where the card came from tracks rather than an
  // album list, so no album credit is known (Discover's connected-server
  // albums, grouped by album + track artist). Null everywhere else.
  String? trackArtist;
  // Song rows of a mood-filtered Rated or Recent list only: how surely the
  // song fits the filter, 0 to 1 (the server's moodMatch — see
  // byMoodMatch). Null everywhere else.
  double? moodMatch;
  // Song rows of an open server playlist only: the row's own id on the
  // server (`playlist_tracks.id`; `lokiId` on 5.x), what playlist/remove-song
  // takes. A playlist may hold the same file twice, so the path cannot say
  // which slot to remove. Null everywhere else, and on a row whose id is not
  // known to be current (see util/playlist_edit.dart): the playlist's edit
  // actions are offered only on rows that carry one.
  int? playlistRowId;

  // Album items only: what the album listing says about the album beyond its
  // name (mStream since 6.28; each absent on an older server). [creditState]
  // says what [albumArtist] is worth: the listing sets it known or disagree
  // (its `album_artist` key present, non-null or null), and the album page's
  // resolver fills in the rest, storing the answer here so Back reuses it.
  AlbumCredit creditState = AlbumCredit.unknown;

  // The listing's `compilation` (its credit names none of its own track
  // artists: "Various Artists"), its distinct track `artists`, its song
  // count and length (`track_count`, `duration` in seconds), and the years
  // its collapsed rows span (`year_min` / `year_max`). The last four are
  // kept as the listing sends them (the phone spec's model); nothing on the
  // phone reads them yet — the album page's resolver matches years on the
  // artist list's own answer.
  bool? compilation;
  List<String> artists = const [];
  int? trackCount;
  Duration? duration;
  int? yearMin;
  int? yearMax;

  // Album items from a search hit only: the server's `album_artist` and
  // `year` for the hit, as HINTS. Before mStream #1076 a hit's credit is the
  // album's primary artist, not the listing's credit (search.js
  // likeAlbumsRows), so nothing keys on it alone; the album page's resolver
  // may use a non-null one beside the songs' own. Kept apart from
  // [albumArtist] / [year] so the album page asks album-songs by name as it
  // always did.
  String? creditHint;
  int? yearHint;

  int downloadProgress = 0;

  Widget? getImage() {
    String? aaFile = altAlbumArt ?? metadata?.albumArt;

    if (server != null && aaFile != null) {
      // Art the mirror cached serves offline and saves a round-trip online.
      final cached = ArtCache().pathFor(server!.localname, aaFile);
      if (cached != null) {
        // The cache holds the medium size; a list row shows it at 56 logical
        // pixels at most, so that is what it is decoded at.
        return Image.file(File(cached),
            cacheWidth: artCacheSize(56),
            errorBuilder: (_, _, _) => icon ?? const SizedBox.shrink());
      }
      // A cover the server cannot serve (a cache that was cleared, a stale
      // file name) falls back to the row's own icon, as a row with no art
      // draws — never the framework's error box.
      return Image.network(
        buildAlbumArtUrl(server!, aaFile),
        errorBuilder: (_, _, _) => icon ?? const SizedBox.shrink(),
      );
    }

    return icon;
  }

  // A fixed-size album thumbnail for list rows. Returns the cover art
  // when present, otherwise a SAME-SIZE placeholder tile — so the row
  // title/subtitle line up whether or not an album has art. (A bare
  // Icon is far narrower than a loaded image, which knocks the text out
  // of alignment between art / no-art rows.) Mirrors getImage's
  // art-URL building (compress=s for a small thumbnail).
  Widget getAlbumThumb({double size = 48}) {
    final String? aaFile = altAlbumArt ?? metadata?.albumArt;
    final BorderRadius radius =
        BorderRadius.circular(VelvetColors.radiusSmall);
    if (server != null && aaFile != null) {
      final String? cached = ArtCache().pathFor(server!.localname, aaFile);
      return ClipRRect(
        borderRadius: radius,
        child: cached != null
            ? Image.file(
                File(cached),
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: artCacheSize(size),
                errorBuilder: (_, _, _) => _albumThumbPlaceholder(size, radius),
              )
            : Image.network(
                buildAlbumArtUrl(server!, aaFile),
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: artCacheSize(size),
                errorBuilder: (_, _, _) => _albumThumbPlaceholder(size, radius),
              ),
      );
    }
    return _albumThumbPlaceholder(size, radius);
  }

  Widget _albumThumbPlaceholder(double size, BorderRadius radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: VelvetColors.raised,
        borderRadius: radius,
      ),
      child: Icon(
        Icons.album,
        color: VelvetColors.textSecondary,
        size: size * 0.56,
      ),
    );
  }

  // Title/subtitle text widgets cap at one line with ellipsis so long
  // directory or song names don't wrap and make their row taller than
  // the others. Keeps the letter-scrub offset math (cumulative sum of
  // fixed per-row heights in browser.dart) honest.
  //
  // Font sizes were 18 (title) / 16 (subtitle), noticeably larger
  // than Material's 16/14 defaults. Dropped to 15/13 to fit more
  // characters before truncation — typical dense file-browser sizing.
  // The leading icon, horizontalTitleGap and contentPadding are also
  // tightened in browser.dart's ListView Theme override for the same
  // reason.
  //
  // [truncate] defaults to true. The folder row builders pass false
  // when the list is below the letter-strip threshold (small lists
  // don't need uniform row heights since there's no strip math to
  // honor, so long folder names get to wrap and show in full).
  Widget getText({bool truncate = true, AppLocalizations? l}) {
    if (metadata?.title != null) {
      return Text(
        metadata!.title!,
        style: TextStyle(fontSize: 15, color: VelvetColors.textPrimary),
        maxLines: truncate ? 1 : null,
        overflow: truncate ? TextOverflow.ellipsis : TextOverflow.clip,
      );
    }

    if (type == 'file' || type == 'localFile') {
      return Text(
        data!.split('/').last,
        style: TextStyle(fontSize: 15, color: VelvetColors.textPrimary),
        maxLines: truncate ? 1 : null,
        overflow: truncate ? TextOverflow.ellipsis : TextOverflow.clip,
      );
    }

    return Text(
      // Built-in browser nodes (execAction) and the no-server welcome
      // item (addServer) carry fixed English names; localize them.
      // Server folder/file names pass through browserChromeLabel
      // unchanged (default case), so real data is never mistranslated.
      (l != null &&
              (type == 'execAction' ||
                  type == 'addServer' ||
                  type == 'note' ||
                  type == 'offlineHeader'))
          ? browserChromeLabel(l, name)
          : name,
      // Same style as the metadata and file branches above. This used to
      // carry fontFamily: 'Jura', which made folder rows — and the built-in
      // browser nodes — the only list text in the app in a different
      // typeface, next to file rows that were not.
      style: TextStyle(fontSize: 15, color: VelvetColors.textPrimary),
      maxLines: truncate ? 1 : null,
      overflow: truncate ? TextOverflow.ellipsis : TextOverflow.clip,
    );
  }

  Widget? getSubText({AppLocalizations? l}) {
    // The offline landing's status row carries its counts as a code.
    if (type == 'offlineHeader' && l != null && subtext != null) {
      final m = RegExp(r'^offlineFiles:(\d+):(\d+)$').firstMatch(subtext!);
      if (m != null) {
        return Text(
          l.offlineHeaderStatus(
              int.parse(m.group(1)!), formatBytes(int.parse(m.group(2)!))),
          style: TextStyle(fontSize: 13, color: VelvetColors.textSecondary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }
    }
    // An explicitly-set subtext wins over the derived artist line. Search rows
    // rely on this to keep their match context — a lyric snippet, a file's
    // folder — visible even though the full metadata block (which carries the
    // artist) is now attached so the queue can skip a /db/metadata fetch. Every
    // browse row that has metadata leaves subtext null (or sets it to the artist
    // itself), so those fall through to the artist exactly as before.
    if (subtext != null) {
      // A genre row carries its song count as a bare number.
      final genreTracks = type == 'genre' ? int.tryParse(subtext!) : null;
      return Text(
        (l != null && genreTracks != null)
            ? l.trackCount(genreTracks)
            : (l != null && (type == 'addServer' || type == 'note'))
                ? browserChromeLabel(l, subtext!)
                : subtext!,
        style: TextStyle(fontSize: 13, color: VelvetColors.textPrimary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    // The ARTIST tag as written ("A feat. B") when the server sends it
    // (`artist-display`, 6.28+), else the primary artist.
    final artistLine = metadata?.artistDisplay ?? metadata?.artist;
    if (artistLine != null) {
      return Text(
        artistLine,
        style: TextStyle(fontSize: 13, color: VelvetColors.textPrimary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return null;
  }

  // Case-insensitive substring match backing the browser's local
  // search filter. Tests the same fields getText()/getSubText() can
  // surface — title / filename / name plus artist / album / subtext —
  // so a match always corresponds to text the user can actually see.
  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    bool hit(String? s) => s != null && s.toLowerCase().contains(q);
    return hit(name) ||
        hit(metadata?.title) ||
        hit(metadata?.artist) ||
        hit(metadata?.artistDisplay) ||
        hit(metadata?.album) ||
        hit(subtext) ||
        hit(data?.split('/').last);
  }

  // Plain data constructor. The on-device "downloaded" badge is no longer
  // resolved here: this used to fire a per-item getDownloadDir() + File.exists()
  // straight from the constructor, so building a folder of N file rows kicked
  // off N disk probes AND up to N full browser re-emits (each present file
  // called BrowserManager().updateStream()). BrowserManager now resolves the
  // badge for a whole list in one batched pass — see [recheckDownloadedIn] and
  // BrowserManager._resolveDownloadBadges.
  DisplayItem(
      this.server, this.name, this.type, this.data, this.icon, this.subtext);

  // Re-evaluates whether a local copy of this file exists — under [dir], the
  // server's already-resolved download base (<dir>/media/<localname>/...), or
  // in the server's mirror root — and updates [downloadProgress] (100 =
  // present, 0 = not). [dir] null means the download location is currently
  // unavailable (SD card out / folder deleted); only the mirror root is
  // checked then. Also CLEARS a stale badge, so after a server's
  // download location changes a row that no longer has a copy stops claiming
  // one. A row that's mid-download (1–99%) is left alone.
  //
  // Takes a pre-resolved [dir] so a caller can resolve getDownloadDir() ONCE
  // for a whole list (it's a platform-channel / stat call) and refresh the
  // browser stream once after the batch, instead of paying that cost per row.
  // See BrowserManager._resolveDownloadBadges.
  Future<void> recheckDownloadedIn(Directory? dir) async {
    if (type != 'file' || server == null || data == null) return;
    if (downloadProgress > 0 && downloadProgress < 100) return;
    bool present = false;
    for (final c in localCopyCandidates(server!, dir, data!)) {
      if (await File(c).exists()) {
        present = true;
        break;
      }
    }
    downloadProgress = present ? 100 : 0;
  }

  // DisplayItem.fromJson(Map<String, dynamic> json)
  //     : name = json['name'],
  //       type = json['type'],
  //       server = json['server'],
  //       subtext = json['subtext'],
  //       data = json['data'];

  // Map<String, dynamic> toJson() => {
  //       'name': name,
  //       'server': server,
  //       'type': type,
  //       'subtext': subtext,
  //       'data': data
  //     };
}
