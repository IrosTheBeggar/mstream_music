// Localized dropdown labels for the app's settings enums.
//
// These live in an extension (rather than a `String get label` on the
// enum itself) because a no-arg getter can't reach AppLocalizations,
// which needs a BuildContext. Keeping them here also spares
// settings.dart / velvet_theme.dart from depending on generated l10n.
//
// Call sites: `someEnum.label(AppLocalizations.of(context))`.

import '../singletons/auto_dj_manager.dart';
import '../singletons/settings.dart';
import '../theme/velvet_theme.dart';
import 'app_localizations.dart';

extension AppThemeLabel on AppTheme {
  String label(AppLocalizations l) {
    switch (this) {
      case AppTheme.velvet:
        return l.themeVelvet;
      case AppTheme.dark:
        return l.themeDark;
      case AppTheme.light:
        return l.themeLight;
    }
  }
}

extension TapBehaviorLabel on TapBehavior {
  String label(AppLocalizations l) {
    switch (this) {
      case TapBehavior.addToQueue:
        return l.tapAddToQueue;
      case TapBehavior.playFromHere:
        return l.tapPlayFromHere;
      case TapBehavior.appendAndJump:
        return l.tapAppendAndJump;
    }
  }
}

extension StartupViewLabel on StartupView {
  String label(AppLocalizations l) {
    switch (this) {
      case StartupView.browser:
        return l.tabBrowser;
      case StartupView.fileExplorer:
        return l.browserFileExplorer;
      case StartupView.playlists:
        return l.browserPlaylists;
      case StartupView.albums:
        return l.browserAlbums;
      case StartupView.artists:
        return l.browserArtists;
      case StartupView.rated:
        return l.browserRated;
      case StartupView.recent:
        return l.browserRecent;
      case StartupView.localFiles:
        return l.browserLocalFiles;
    }
  }
}

extension VisualizerAudioSourceLabel on VisualizerAudioSource {
  String label(AppLocalizations l) {
    switch (this) {
      case VisualizerAudioSource.synthesized:
        return l.visualizerSourceSynthesized;
      case VisualizerAudioSource.real:
        return l.visualizerSourceReal;
    }
  }
}

extension SearchCategoryLabel on SearchCategory {
  String label(AppLocalizations l) {
    switch (this) {
      case SearchCategory.artists:
        return l.searchCategoryArtists;
      case SearchCategory.albums:
        return l.searchCategoryAlbums;
      case SearchCategory.songs:
        return l.searchCategorySongs;
      case SearchCategory.files:
        return l.searchCategoryFiles;
      case SearchCategory.lyrics:
        return l.searchCategoryLyrics;
    }
  }
}

extension SonicAnchorModeLabel on SonicAnchorMode {
  String label(AppLocalizations l) {
    switch (this) {
      case SonicAnchorMode.rolling:
        return l.autoDjSonicAnchorRolling;
      case SonicAnchorMode.locked:
        return l.autoDjSonicAnchorLocked;
    }
  }

  /// The one-line explanation under the anchor selector.
  String hint(AppLocalizations l) {
    switch (this) {
      case SonicAnchorMode.rolling:
        return l.autoDjSonicAnchorRollingHint;
      case SonicAnchorMode.locked:
        return l.autoDjSonicAnchorLockedHint;
    }
  }
}

/// Localized label for a built-in browser node, breadcrumb, or tab.
///
/// The browser's section nodes (File Explorer, Albums, …) and the
/// `browserLabelStream` emit fixed English strings from context-less
/// singletons; this maps them to the active locale at render time.
/// Anything not in the known set — e.g. a server folder or album name —
/// is returned unchanged so real library data is never mistranslated.
/// null / empty / root collapse to the generic Browse tab label.
String browserChromeLabel(AppLocalizations l, String? english) {
  switch (english) {
    case null:
    case '':
    case 'Browser':
    case 'Welcome':
      return l.tabBrowser;
    case 'File Explorer':
      return l.browserFileExplorer;
    case 'Local Files':
      return l.browserLocalFiles;
    case 'Playlists':
      return l.browserPlaylists;
    case 'Albums':
      return l.browserAlbums;
    case 'Artists':
      return l.browserArtists;
    case 'Genres':
      return l.browserGenres;
    case 'Recent':
      return l.browserRecent;
    case 'Rated':
      return l.browserRated;
    case 'Library':
      return l.browserSectionLibrary;
    case 'Listen':
      return l.browserSectionListen;
    case 'Network':
      return l.browserSectionNetwork;
    case 'Server':
      return l.browserSectionServer;
    case 'Offline':
      return l.browserSectionOffline;
    case 'Library copy':
      return l.libraryCopyTitle;
    case 'Browse offline':
      return l.browserBrowseOffline;
    case 'Back online':
      return l.browserBackOnline;
    case 'Offline copy':
      return l.offlineChip;
    case 'Auto DJ':
      return l.autoDjTitle;
    case 'Sonic path':
      return l.pathScreenTitle;
    case 'Discover':
      return l.discoverPageTitle;
    case 'Peer Recommendations':
      return l.peerRecsTitle;
    case 'Federation':
      return l.browserFederation;
    case 'P2P Network':
      return l.browserP2pNetwork;
    case 'Add torrent':
      return l.torrentScreenTitle; // the screen's own title, as the drawer used
    case 'Add from YouTube':
      return l.ytdlTitle; // the screen's own title
    case 'Copies':
      return l.discoverCopiesTitle;
    case 'Search':
      return l.browserSearch;
    case 'Read-only server':
      return l.browserFederatedReadOnly;
    case 'Playlists and ratings stay on your own':
      return l.browserFederatedReadOnlyNote;
    case 'Welcome To mStream':
      return l.browserWelcomeTitle;
    case 'Click here to add server':
      return l.browserWelcomeSubtitle;
    default:
      return english;
  }
}

/// The two lines of a home banner (`type == 'banner'`): the headline comes
/// from the machine subtext (`federationInbox:<n>` — the count is the
/// news), the small line from the chrome name.
(String, String?) homeBannerText(
    AppLocalizations l, String name, String? subtext) {
  final inbox = subtext == null
      ? null
      : RegExp(r'^federationInbox:(\d+)$').firstMatch(subtext);
  if (inbox != null) {
    return (
      l.federationInboxBanner(int.parse(inbox.group(1)!)),
      l.federationInboxBannerSub
    );
  }
  return (
    browserChromeLabel(l, name),
    subtext == null ? null : homeCardSubtext(l, subtext)
  );
}

/// The subtext a home card carries, from the machine form the home list
/// stores (`sharedLibraries:<n>`) or a plain English chrome string.
String homeCardSubtext(AppLocalizations l, String subtext) {
  if (subtext == 'p2p:on') return l.browserP2pOn;
  if (subtext == 'p2p:off') return l.browserP2pOff;
  if (subtext == 'offline:ready') return l.browserOfflineReady;
  if (subtext == 'offline:none') return l.browserOfflineNone;
  if (subtext == 'offline:on') return l.browserOfflineOn;
  if (subtext == 'offline:auto') return l.browserOfflineAuto;
  final shared = RegExp(r'^sharedLibraries:(\d+)$').firstMatch(subtext);
  if (shared != null) {
    return l.browserSharedLibraries(int.parse(shared.group(1)!));
  }
  return browserChromeLabel(l, subtext);
}
