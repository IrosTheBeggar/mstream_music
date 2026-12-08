// queue_server.dart — which server the queue is on, for the actions that
// take the whole queue to one server: Share playlist (a share link) and
// Save playlist (a playlist). Both endpoints are per-server, so a queue
// that mixes servers, or holds songs that are only on this device, can't
// be expressed as one call; the caller says why instead of silently
// dropping songs.

import 'package:audio_service/audio_service.dart';

import '../objects/server.dart';
import '../singletons/server_list.dart';

sealed class QueueServerCheck {}

/// Nothing in the queue.
class QueueIsEmpty extends QueueServerCheck {}

/// At least one song added from the device's own files: it has no server.
class QueueHasDeviceSongs extends QueueServerCheck {}

/// Songs from more than one server ([serverNames], sorted).
class QueueSpansServers extends QueueServerCheck {
  final List<String> serverNames;
  QueueSpansServers(this.serverNames);
}

/// Every song is from one server, but it is no longer in the server list.
class QueueServerGone extends QueueServerCheck {
  final String serverName;
  QueueServerGone(this.serverName);
}

/// Every song is on [server]; [filepaths] in queue order.
class QueueOnOneServer extends QueueServerCheck {
  final Server server;
  final List<String> filepaths;
  QueueOnOneServer(this.server, this.filepaths);
}

QueueServerCheck checkQueueServer(List<MediaItem> queue) {
  if (queue.isEmpty) return QueueIsEmpty();

  final serverNames = <String>{};
  final filepaths = <String>[];
  for (final item in queue) {
    final serverName = item.extras?['server'] as String?;
    final filepath = item.extras?['path'] as String?;
    // Items added from the on-device File Explorer carry no server
    // reference and aren't reachable by anyone but this device.
    if (serverName == null || filepath == null) return QueueHasDeviceSongs();
    serverNames.add(serverName);
    filepaths.add(filepath);
  }

  if (serverNames.length > 1) {
    return QueueSpansServers(serverNames.toList()..sort());
  }

  final wanted = serverNames.first;
  final server = ServerManager().byLocalname(wanted);
  return server == null
      ? QueueServerGone(wanted)
      : QueueOnOneServer(server, filepaths);
}
