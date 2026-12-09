import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../objects/display_item.dart';
import '../objects/server.dart';
import '../theme/velvet_theme.dart';
import '../util/playlist_edit.dart';

/// Reorder playlist: the open playlist's songs with a drag handle each, and
/// Save. Opened from a playlist song's options sheet.
///
/// A page of its own rather than handles on the playlist page: the server
/// has no move route, so a new order is saved by rewriting the playlist
/// whole (util/playlist_edit.dart) — one save for however many moves, made
/// when the user says so, and checked against the server first. Nothing is
/// sent while dragging; Back with moves made asks before dropping them.
///
/// The drag is the queue's (widgets/queue_list.dart): a handle per row, a
/// haptic tick on pickup and drop, the lifted row scaled up a little.
class PlaylistReorderScreen extends StatefulWidget {
  final Server server;
  final String playlist;

  /// The open page's rows, in the server's order.
  final List<DisplayItem> rows;

  /// Where the outcome is said once this page has closed (a context below
  /// the browser's messenger).
  final BuildContext parentContext;

  const PlaylistReorderScreen({
    super.key,
    required this.server,
    required this.playlist,
    required this.rows,
    required this.parentContext,
  });

  static Future<void> open(BuildContext context,
          {required Server server,
          required String playlist,
          required List<DisplayItem> rows}) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PlaylistReorderScreen(
          server: server,
          playlist: playlist,
          rows: List.of(rows),
          parentContext: context,
        ),
      ));

  @override
  State<PlaylistReorderScreen> createState() => _PlaylistReorderScreenState();
}

class _PlaylistReorderScreenState extends State<PlaylistReorderScreen> {
  late final List<DisplayItem> _rows = List.of(widget.rows);
  bool _saving = false;

  /// The last Save failed: said under the hint until the next one.
  bool _failed = false;

  bool get _moved {
    for (var i = 0; i < _rows.length; i++) {
      if (!identical(_rows[i], widget.rows[i])) return true;
    }
    return false;
  }

  void _move(int from, int to) {
    if (from == to || to < 0 || to >= _rows.length) return;
    setState(() => _rows.insert(to, _rows.removeAt(from)));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _failed = false;
    });
    final outcome = await PlaylistEditor()
        .reorder(widget.server, widget.playlist, List.of(_rows));
    if (!mounted) return;
    // Not saved (most often: the server could not be reached). The moves
    // stay, and so does the page, for Save to be tried again — on a flaky
    // connection closing it would throw the arrangement away.
    if (outcome == PlaylistReorderOutcome.failed) {
      setState(() {
        _saving = false;
        _failed = true;
      });
      return;
    }
    Navigator.of(context).pop();
    final parent = widget.parentContext;
    if (!parent.mounted) return;
    playlistEditToast(
        parent,
        outcome == PlaylistReorderOutcome.saved
            ? l.playlistReorderSaved
            : l.playlistReorderChanged);
  }

  Future<bool> _confirmDiscard() async {
    final l = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VelvetColors.surface,
        title: Text(l.playlistReorderDiscard),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.playlistReorderKeepEditing,
                style: TextStyle(color: VelvetColors.textSecondary)),
          ),
          TextButton(
            key: const ValueKey('playlist-reorder-discard'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.playlistReorderDiscardAction,
                style: TextStyle(color: VelvetColors.error)),
          ),
        ],
      ),
    );
    return discard == true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final moved = _moved;
    return PopScope(
      canPop: !moved && !_saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _saving) return;
        if (await _confirmDiscard() && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.playlistReorder),
          actions: [
            TextButton(
              key: const ValueKey('playlist-reorder-save'),
              onPressed: moved && !_saving ? _save : null,
              child: Text(l.save),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The playlist's name in the strip the browser names it with.
              Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 12, 5),
                decoration: BoxDecoration(
                  color: VelvetColors.raised,
                  border:
                      Border(bottom: BorderSide(color: VelvetColors.border)),
                ),
                child: Row(children: [
                  Icon(Icons.queue_music,
                      size: 13, color: VelvetColors.textTertiary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(widget.playlist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11.5,
                            color: VelvetColors.textSecondary)),
                  ),
                ]),
              ),
              SizedBox(
                height: 3,
                child: _saving
                    ? LinearProgressIndicator(
                        minHeight: 3,
                        color: VelvetColors.primary,
                        backgroundColor: Colors.transparent)
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(l.playlistReorderHint,
                    style: TextStyle(
                        fontSize: 13, color: VelvetColors.textSecondary)),
              ),
              if (_failed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline,
                          size: 18, color: VelvetColors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        // A live region: the message appears in place, with
                        // no snackbar, so without this a screen reader would
                        // say nothing after a Save that failed.
                        child: Semantics(
                          liveRegion: true,
                          child: Text(l.playlistReorderFailed,
                              key: const ValueKey('playlist-reorder-failed'),
                              style: TextStyle(
                                  fontSize: 13, color: VelvetColors.error)),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: AbsorbPointer(
                  absorbing: _saving,
                  child: ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: _rows.length,
                    onReorderStart: (_) => HapticFeedback.mediumImpact(),
                    onReorderEnd: (_) => HapticFeedback.selectionClick(),
                    proxyDecorator: (child, index, animation) =>
                        AnimatedBuilder(
                      animation: animation,
                      child: child,
                      builder: (context, child) {
                        final t = Curves.easeInOut.transform(animation.value);
                        return Transform.scale(
                          scale: 1 + 0.03 * t,
                          child: Material(
                            color: VelvetColors.surface,
                            elevation: 8 * t,
                            shadowColor:
                                VelvetColors.primary.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                            child: child,
                          ),
                        );
                      },
                    ),
                    onReorderItem: _move,
                    itemBuilder: (context, i) => _row(context, l, i),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l, int i) {
    final item = _rows[i];
    final title = item.metadata?.title ?? (item.data ?? item.name).split('/').last;
    return Container(
      // Identity: the same file twice is two rows.
      key: ObjectKey(item),
      decoration: BoxDecoration(
        color: VelvetColors.bg,
        border: Border(bottom: BorderSide(color: VelvetColors.border)),
      ),
      child: Semantics(
        customSemanticsActions: {
          if (i > 0)
            CustomSemanticsAction(label: l.playlistReorderMoveUp): () =>
                _move(i, i - 1),
          if (i < _rows.length - 1)
            CustomSemanticsAction(label: l.playlistReorderMoveDown): () =>
                _move(i, i + 1),
        },
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 12, right: 0),
          leading: item.getAlbumThumb(size: 40),
          title: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: VelvetColors.textPrimary)),
          subtitle: item.getSubText(l: l),
          trailing: ReorderableDragStartListener(
            index: i,
            child: Semantics(
              label: l.playlistReorderGrip(title),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Icon(Icons.drag_handle,
                      color: VelvetColors.textTertiary, size: 22),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
