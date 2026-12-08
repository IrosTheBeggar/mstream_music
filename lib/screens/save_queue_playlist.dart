// Save playlist — the queue ⋮ menu's counterpart to the webapp's Save
// Playlist button: the whole queue, in order, becomes a playlist on the
// server its songs come from.
//
// POST /api/v1/playlist/save creates the playlist or OVERWRITES one of the
// same name, so the picker lists the server's playlists (save back to the
// one you loaded) and New playlist, and an existing name is confirmed
// before its songs are replaced. The endpoint is per-server, so the queue
// has to be on one of the user's own servers, as for Share playlist.

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../objects/server.dart';
import '../singletons/api.dart';
import '../singletons/media.dart';
import '../theme/velvet_theme.dart';
import '../util/queue_server.dart';
import '../widgets/playlist_picker_sheet.dart';

/// Runs on [context], a context that outlives the menu the action came
/// from (the More sheet's parentContext).
Future<void> saveQueueAsPlaylist(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  // The queue as it is now: what the replace confirmation counts and what
  // gets saved.
  final check = checkQueueServer(MediaManager().audioHandler.queue.value);

  final Server server;
  final List<String> filepaths;
  switch (check) {
    case QueueIsEmpty():
      return _alert(context, l.shareEmptyTitle, l.queueSaveEmptyBody);
    case QueueHasDeviceSongs():
      return _alert(context, l.queueSaveBlockedTitle, l.queueSaveLocalOnlyBody);
    case QueueSpansServers(:final serverNames):
      return _alert(
        context,
        l.queueSaveBlockedTitle,
        l.queueSaveMultiServerBody(serverNames.length, serverNames.join(', ')),
      );
    case QueueServerGone(:final serverName):
      return _alert(
        context,
        l.queueSaveBlockedTitle,
        l.queueSaveServerGoneBody(serverName),
      );
    case QueueOnOneServer(server: final s, filepaths: final paths):
      server = s;
      filepaths = paths;
  }

  // Playlists live on the user's OWN server: a connected server's path
  // would be stored where the parent cannot resolve it (and the playlist
  // routes are off the federation allowlist besides).
  if (server.isFederated) {
    return _alert(context, l.queueSaveBlockedTitle, l.queueSaveFederatedBody);
  }

  final picked = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: VelvetColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) =>
        PlaylistPickerSheet(server: server, title: l.queueSavePlaylist),
  );
  final name = picked?.trim();
  if (name == null || name.isEmpty || !context.mounted) return;

  // Picked from the list, or typed as a "new" name the server already has:
  // either way saving replaces that playlist's songs.
  if (server.playlists.contains(name)) {
    final replace = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VelvetColors.surface,
        title: Text(l.queueSaveReplaceTitle(name)),
        content: Text(l.queueSaveReplaceBody(filepaths.length)),
        actions: [
          TextButton(
            key: const ValueKey('save-queue-replace-cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l.cancel,
              style: TextStyle(color: VelvetColors.textSecondary),
            ),
          ),
          TextButton(
            key: const ValueKey('save-queue-replace'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.queueSaveReplace),
          ),
        ],
      ),
    );
    if (replace != true) return;
  }

  try {
    await ApiManager().savePlaylist(server, name, filepaths);
    // Keep the pickers fresh before the next ping refreshes the list.
    if (!server.playlists.contains(name)) server.playlists.add(name);
    _say(messenger, l.queueSavedAs(name));
  } catch (_) {
    _say(messenger, l.queueSaveFailed);
  }
}

void _say(ScaffoldMessengerState messenger, String message) {
  messenger
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _alert(BuildContext context, String title, String body) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: VelvetColors.surface,
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(AppLocalizations.of(ctx).ok),
        ),
      ],
    ),
  );
}
