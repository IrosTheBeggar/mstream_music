// Editing a server playlist from its open page: remove one song, reorder
// the songs.
//
// What the server offers shapes all of it (mStream src/api/playlist.js):
//   • playlist/remove-song removes ONE row by its id — the only way to tell
//     two copies of the same file apart. It leaves every other row's id as
//     it was, so after a remove the page needs no reload.
//   • There is no move route. playlist/save rewrites the whole playlist in
//     one transaction, and every row comes back with a NEW id: after a save,
//     every id the page holds is stale (an old one answers 404 on 6.x —
//     AUTOINCREMENT ids are never reused).
//   • A save built from a list loaded earlier silently drops whatever
//     another device added since.
// So a reorder reads the playlist again first and saves only when the
// server still holds exactly the rows the user ordered; anything else
// reloads the page and says so. And edits of one playlist run one at a
// time, in the order they were made, so a remove never races a save that
// renumbers the rows under it.
//
// A removed row leaves the page at once. While removes are in flight the
// page is "the rows it held before them, minus the ones still pending": a
// remove that fails just stops being pending, so its row comes back in its
// own place whatever else was removed meanwhile, and the page reloads from
// the server once the last of them is done.
//
// Every page lookup names the server as well as the playlist: two servers
// can each have a playlist of the same name.
//
// Both edits are online only. While a server's library copy is being
// browsed (Server.browseOffline) the app's other playlist writes go to the
// outbox and are replayed later, by path — which cannot say which of two
// copies of a file to remove, and a replayed playlist/save of a list held
// on this phone is exactly the rewrite that drops what another device
// added. A page opened from the copy has no row ids, so nothing is offered
// on it; a page opened from the server and still showing when the copy
// takes over (the server stopped answering) stops offering both, and the
// editor refuses too rather than let a save reach the outbox. After a
// remove the server took, the copy is brought in step from the page's rows.

import 'package:material_ui/material_ui.dart';

import '../objects/display_item.dart';
import '../objects/server.dart';
import '../singletons/api.dart';
import '../singletons/browser_list.dart';
import '../singletons/log_manager.dart';
import '../widgets/player_panel.dart';
import 'server_version.dart';
import 'write_chain.dart';

/// How a reorder ended.
enum PlaylistReorderOutcome {
  /// Saved in the new order; the page shows it.
  saved,

  /// The server's playlist no longer holds exactly the rows that were
  /// ordered (another device added, removed or reordered, or it was renamed
  /// or deleted). Nothing was saved; the page shows what the server has.
  changed,

  /// Not saved: the server could not be reached, or refused. The Reorder
  /// page keeps the moves so Save can be tried again.
  failed,
}

/// Whether [row], on the open playlist page, can be removed: a song the
/// playlist load named by id, on the user's own server (a connected
/// server's library has no playlist routes), with the server itself being
/// browsed and not its library copy (a remove is never queued).
bool canRemoveFromPlaylist(DisplayItem row) =>
    row.type == 'file' &&
    row.playlistRowId != null &&
    row.server != null &&
    !row.server!.isFederated &&
    !row.server!.browseOffline;

/// Whether the open playlist page [rows] can be reordered: two songs or
/// more, every one named by id (a reorder is checked id by id against the
/// server before it saves), on a server whose load answers every row (see
/// [playlistReorderKnownUnsupported]) and that is itself being browsed, not
/// its library copy (a queued save would be replayed unchecked).
bool canReorderPlaylist(List<DisplayItem> rows) {
  if (rows.length < 2) return false;
  final server = rows.first.server;
  if (server == null || server.isFederated) return false;
  if (server.browseOffline) return false;
  if (playlistReorderKnownUnsupported(
      ServerVersion.tryParse(server.serverVersion))) {
    return false;
  }
  return rows.every((r) =>
      r.type == 'file' && r.playlistRowId != null && r.server == server);
}

/// A floating snackbar on [context]'s messenger, clear of the docked mini
/// player, replacing the one showing (quick edits each say something; only
/// the latest matters).
void playlistEditToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(message),
    behavior: SnackBarBehavior.floating,
    margin: EdgeInsets.only(
      left: 16,
      right: 16,
      bottom: PlayerPanel.kCollapsedHeight +
          MediaQuery.of(context).viewPadding.bottom +
          8,
    ),
  ));
}

/// The removes of one playlist in flight together: the page as it was
/// before them ([base], less the ones that went through) and the ids still
/// waiting for an answer.
class _Removes {
  final List<DisplayItem> base;
  final Set<int> pending = {};
  bool failed = false;
  _Removes(this.base);

  List<DisplayItem> get shown =>
      [for (final r in base) if (!pending.contains(r.playlistRowId)) r];
}

class PlaylistEditor {
  static final PlaylistEditor _instance = PlaylistEditor._();
  factory PlaylistEditor() => _instance;
  PlaylistEditor._();

  final Map<String, WriteChain> _chains = {};

  /// Bumped by every edit of a playlist: a reload applies only when no
  /// edit was made after the one that asked for it.
  final Map<String, int> _gen = {};

  final Map<String, _Removes> _removes = {};

  /// Keyed by the server object, not its name: the same server everywhere
  /// in the app, and two servers never share one.
  String _key(Server s, String playlist) =>
      '${identityHashCode(s)}\u0000$playlist';

  int _bump(String key) => _gen[key] = (_gen[key] ?? 0) + 1;

  WriteChain _chain(String key) => _chains[key] ??= WriteChain();

  /// Forgets every queue (a widget test's fake clock runs each test in a
  /// zone of its own, and a chain from an earlier one never runs on).
  @visibleForTesting
  void reset() {
    _chains.clear();
    _gen.clear();
    _removes.clear();
  }

  /// Removes [row] from [playlist] on [server]: off the page at once, then
  /// playlist/remove-song by the row's id. Nothing is reloaded after a
  /// success (no other row's id changed). False when the call failed: the
  /// row comes back in its place, and once no remove of this playlist is
  /// in flight the page reloads to what the server has (if it can be
  /// reached).
  Future<bool> remove(Server server, String playlist, DisplayItem row) async {
    final id = row.playlistRowId;
    if (id == null) return false;
    // The library copy took over after the sheet opened: a remove is never
    // queued, and the page is left as it is.
    if (server.browseOffline) return false;
    final key = _key(server, playlist);
    final gen = _bump(key);

    var batch = _removes[key];
    if (batch == null) {
      final frame = BrowserManager().playlistFrame(playlist, server);
      if (frame != null) batch = _removes[key] = _Removes(List.of(frame));
    }
    // By id: the sheet's row may be an older object for the same slot (the
    // page was reloaded under it — no save ran, or the id would be gone).
    final b = batch;
    if (b != null && b.base.any((r) => r.playlistRowId == id)) {
      b.pending.add(id);
      BrowserManager().replacePlaylistFrame(playlist, server, b.shown);
    }

    var ok = true;
    await _chain(key).run(() async {
      try {
        await ApiManager().removeSongFromPlaylist(server, id);
      } catch (err) {
        ok = false;
        appLog('[playlist] remove-song $id from "$playlist" failed: $err');
      }
    });

    var reload = !ok;
    if (b != null) {
      b.pending.remove(id);
      if (ok) {
        b.base.removeWhere((r) => r.playlistRowId == id);
        // The server now holds the base (a remove still pending is queued
        // behind this one, not yet made): the library copy follows.
        ApiManager().mirrorPlaylist(
            server, playlist, [for (final r in b.base) r.data ?? r.name]);
      } else {
        b.failed = true;
      }
      BrowserManager().replacePlaylistFrame(playlist, server, b.shown);
      // The batch's last answer: reload when any of it failed.
      reload = b.pending.isEmpty && b.failed;
      if (b.pending.isEmpty && identical(_removes[key], b)) {
        _removes.remove(key);
      }
    }
    if (reload) await _reloadIfLatest(server, playlist, key, gen);
    return ok;
  }

  /// Saves [ordered] — the open page's rows in the user's new order — as
  /// [playlist] on [server], if the server still holds exactly those rows.
  /// Runs after every edit of the playlist queued before it. On [saved] and
  /// [changed] the page shows the server's rows (with their new ids) before
  /// it returns; on [failed] it is left as it was, unless what the server
  /// holds is unknown.
  Future<PlaylistReorderOutcome> reorder(
      Server server, String playlist, List<DisplayItem> ordered) async {
    // The library copy is being browsed: nothing is read, saved or queued.
    if (server.browseOffline) return PlaylistReorderOutcome.failed;
    final key = _key(server, playlist);
    final gen = _bump(key);
    var outcome = PlaylistReorderOutcome.failed;
    List<DisplayItem>? shown;

    await _chain(key).run(() async {
      final List<DisplayItem> fresh;
      try {
        fresh = await ApiManager().loadPlaylistRows(server, playlist);
      } catch (err) {
        appLog('[playlist] reorder "$playlist": load failed: $err');
        return; // nothing was saved; the page is as it was
      }
      if (!_sameRows(ordered, fresh)) {
        appLog('[playlist] reorder "$playlist": the server\'s rows changed '
            '(${ordered.length} ordered, ${fresh.length} now); not saved');
        outcome = PlaylistReorderOutcome.changed;
        shown = fresh;
        return;
      }
      final byId = {for (final r in fresh) r.playlistRowId!: r};
      final paths = [
        for (final r in ordered) byId[r.playlistRowId]!.data!,
      ];
      // The copy took over while the playlist was being read: savePlaylist
      // would queue the save for later instead of making it, unchecked by
      // then. Not saved; the Reorder page keeps the moves.
      if (server.browseOffline) {
        appLog('[playlist] reorder "$playlist": offline now; not saved');
        return;
      }
      try {
        await ApiManager().savePlaylist(server, playlist, paths);
      } catch (err) {
        appLog('[playlist] reorder "$playlist": save failed: $err');
        // The save ran in one transaction: the server has the old order
        // or, if only its answer was lost, the new one. The reload says.
        try {
          final after = await ApiManager().loadPlaylistRows(server, playlist);
          if (_samePaths(after, paths)) {
            appLog('[playlist] reorder "$playlist": saved after all');
            outcome = PlaylistReorderOutcome.saved;
            shown = after;
          } else if (!_sameRows(ordered, after)) {
            // Not saved, and not what the page holds either.
            shown = after;
          }
        } catch (_) {
          // Unknown. The ids the page holds may be gone: show the old
          // order without them, so nothing is offered on them until the
          // playlist is opened again (a Save tried again still checks).
          shown = [for (final r in fresh) _stale(r)];
        }
        return;
      }
      outcome = PlaylistReorderOutcome.saved;
      try {
        shown = await ApiManager().loadPlaylistRows(server, playlist);
      } catch (err) {
        appLog('[playlist] reorder "$playlist": reload failed: $err');
        // Saved, but the new ids are unknown: the new order, offering no
        // edits until the playlist is opened again.
        shown = [for (final r in ordered) _stale(byId[r.playlistRowId]!)];
      }
    });

    final rows = shown;
    if (rows != null && _gen[key] == gen) {
      BrowserManager().replacePlaylistFrame(playlist, server, rows);
    }
    return outcome;
  }

  /// [r] without its row id — one that may no longer be current.
  static DisplayItem _stale(DisplayItem r) => r..playlistRowId = null;

  /// Whether [rows] hold exactly [paths], in that order.
  static bool _samePaths(List<DisplayItem> rows, List<String> paths) {
    if (rows.length != paths.length) return false;
    for (var i = 0; i < rows.length; i++) {
      if (rows[i].data != paths[i]) return false;
    }
    return true;
  }

  /// Whether [fresh] holds exactly the rows of [ordered] (by row id, each
  /// once, the same file), in any order.
  static bool _sameRows(List<DisplayItem> ordered, List<DisplayItem> fresh) {
    if (ordered.length != fresh.length) return false;
    final want = <int, String?>{};
    for (final r in ordered) {
      final id = r.playlistRowId;
      if (id == null || want.containsKey(id)) return false;
      want[id] = r.data;
    }
    for (final r in fresh) {
      final id = r.playlistRowId;
      if (id == null || !want.containsKey(id) || want[id] != r.data) {
        return false;
      }
      want.remove(id);
    }
    return want.isEmpty;
  }

  /// Reloads the page from the server once every edit queued so far is
  /// done — unless an edit was made after [gen], which settles the page
  /// itself.
  Future<void> _reloadIfLatest(
      Server server, String playlist, String key, int gen) async {
    if (_gen[key] != gen) return;
    List<DisplayItem>? rows;
    await _chain(key).run(() async {
      try {
        rows = await ApiManager().loadPlaylistRows(server, playlist);
      } catch (err) {
        appLog('[playlist] reload "$playlist" failed: $err');
      }
    });
    final got = rows;
    if (got != null && _gen[key] == gen) {
      BrowserManager().replacePlaylistFrame(playlist, server, got);
    }
  }
}
