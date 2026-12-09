// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get mainRemove => 'Remove';

  @override
  String get playlistActionFailed =>
      'Couldn\'t save the playlist — the name may already be in use.';

  @override
  String get queueAddNext => 'Add next';

  @override
  String get queuePlayNow => 'Play now';

  @override
  String get queueAddToEnd => 'Add to end of queue';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get variousArtists => 'Various Artists';

  @override
  String get appTitle => 'mStream Music';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String couldNotOpen(String url) {
    return 'Could not open $url';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
      zero: 'No tracks',
    );
    return '$_temp0';
  }

  @override
  String get reset => 'Reset';

  @override
  String get themeVelvet => 'Velvet';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get tapAddToQueue => 'Add to queue';

  @override
  String get tapPlayFromHere => 'Play from here';

  @override
  String get tapAppendAndJump => 'Add and play';

  @override
  String get visualizerSourceSynthesized => 'Synthesized';

  @override
  String get visualizerSourceReal => 'Real audio';

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String downloadProgress(String progress) {
    return 'progress: $progress%';
  }

  @override
  String get songInfoTitle => 'Song Info';

  @override
  String get lyricsTitle => 'Lyrics';

  @override
  String get lyricsEmpty => 'No lyrics found for this song';

  @override
  String get lyricsError => 'Couldn\'t load lyrics';

  @override
  String get lyricsRetry => 'Retry';

  @override
  String get eqTitle => 'Equalizer';

  @override
  String get eqOnlyAndroid => 'Equalizer is only available on Android.';

  @override
  String get eqNeedsPlayback =>
      'This phone\'s equalizer reports its bands only once audio is playing. Your saved preset is applied the moment they appear.';

  @override
  String eqInitFailed(String error) {
    return 'Could not initialize equalizer:\n$error';
  }

  @override
  String get eqNoBands =>
      'No EQ bands reported by this device\'s audio driver.';

  @override
  String get eqPresetFlat => 'Flat';

  @override
  String get eqPresetNormal => 'Normal';

  @override
  String get eqPresetClassical => 'Classical';

  @override
  String get eqPresetDance => 'Dance';

  @override
  String get eqPresetFolk => 'Folk';

  @override
  String get eqPresetHeavyMetal => 'Heavy Metal';

  @override
  String get eqPresetHipHop => 'Hip Hop';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetCustom => 'Custom';

  @override
  String get eqSaveAsPreset => 'Save as preset';

  @override
  String get eqSavePresetTitle => 'Save preset';

  @override
  String get eqRenamePresetTitle => 'Rename preset';

  @override
  String get eqPresetNameLabel => 'Name';

  @override
  String get eqSavePresetHint =>
      'Saved on this phone, after the built-in presets. Long-press its chip later to rename or delete it.';

  @override
  String get eqReplacePreset => 'Replace';

  @override
  String get eqPresetNameTaken => 'Another saved preset already has this name.';

  @override
  String eqDeletePresetConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get eqHoldToCompare => 'Hold to compare';

  @override
  String get eqHoldToCompareHint =>
      'Hold to hear the sound without the equalizer.';

  @override
  String get eqOptionsTitle => 'Equalizer options';

  @override
  String get eqPreventClipping => 'Prevent clipping';

  @override
  String get eqPreventClippingHint => 'Limits peaks when bands are boosted.';

  @override
  String get eqShowValues => 'Always show band values';

  @override
  String get eqShowValuesHint =>
      'A number over every band, not only while dragging.';

  @override
  String get eqOutputsTitle => 'Outputs';

  @override
  String get eqOutputsRowOff => 'Off — one curve for every output';

  @override
  String eqOutputsNow(String name) {
    return '$name now';
  }

  @override
  String get eqOutputsSwitch => 'Switch automatically';

  @override
  String get eqOutputsSwitchHint =>
      'When the output changes, its curve is applied. Dragging on the Equalizer page edits the output playing now.';

  @override
  String get eqOutputsRemembered => 'Remembered outputs';

  @override
  String get eqOutputSpeaker => 'Phone speaker';

  @override
  String get eqOutputWired => 'Wired headphones';

  @override
  String get eqOutputUsb => 'USB audio';

  @override
  String get eqOutputHdmi => 'HDMI';

  @override
  String get eqOutputBluetooth => 'Bluetooth';

  @override
  String get eqOutputOther => 'Other output';

  @override
  String get eqOutputPlayingNow => 'playing now';

  @override
  String eqOutputLastUsed(String date) {
    return 'last used $date';
  }

  @override
  String get eqOutputsEmpty => 'Outputs appear here as you listen on them.';

  @override
  String eqOutputForgetConfirm(String name) {
    return 'Forget “$name”? It comes back as a new output the next time it connects.';
  }

  @override
  String get eqOutputForget => 'Forget';

  @override
  String eqOutputPickPreset(String name) {
    return 'Preset for $name';
  }

  @override
  String get eqOutputsHint =>
      'Tap an output to pick its preset. Swipe one away to forget it.';

  @override
  String eqEnabledOnOutput(String name) {
    return 'On — $name';
  }

  @override
  String get eqOutputNowPill => 'Now';

  @override
  String get eqNeedsPlaybackTitle => 'Start a song to set up the bands';

  @override
  String get eqPlayQueue => 'Play the queue';

  @override
  String eqPlayQueueHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return 'Resumes where you left off · $_temp0';
  }

  @override
  String get eqDisabledHint => 'Turn on the equalizer to adjust the bands.';

  @override
  String get eqEnabledOn => 'On — gains applied to playback';

  @override
  String get eqEnabledOff => 'Off — bypass mode';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueLabel => 'Continue';

  @override
  String get openSettings => 'Open settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionPlayback => 'Playback';

  @override
  String get settingsSectionBrowse => 'Library';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsTranscode => 'Transcode audio';

  @override
  String get settingsTranscodeSubtitle =>
      'Stream a transcoded copy from the server (smaller files, slightly slower start). Off plays original files.';

  @override
  String get transcodeTitle => 'Transcoding';

  @override
  String get transcodeCodec => 'Codec';

  @override
  String get transcodeBitrate => 'Bitrate';

  @override
  String get transcodeAuto => 'Server default';

  @override
  String get transcodeUnavailable =>
      'This server doesn\'t have transcoding enabled — its tracks stream in original quality.';

  @override
  String get transcodeReloadQueue => 'Apply to current queue';

  @override
  String get transcodeReloadQueueSubtitle =>
      'When you change transcoding settings — checked: reload the whole queue now (the playing track briefly re-buffers); unchecked: only upcoming tracks change, the current one finishes as-is.';

  @override
  String get settingsTapBehavior => 'When you tap a song';

  @override
  String get settingsStartupPage => 'Startup page';

  @override
  String get tapSubtitleAddToQueue => 'Adds it to the end of the queue';

  @override
  String get tapSubtitlePlayFromHere =>
      'Replaces the queue and plays from that song';

  @override
  String get tapSubtitleAppendAndJump =>
      'Adds it to the end of the queue and plays it now';

  @override
  String get settingsVisualizerSource => 'Audio source';

  @override
  String get visualizerSourceSubtitleSynthesized => 'No permission needed';

  @override
  String get visualizerSourceSubtitleReal =>
      'Needs the microphone permission, but never uses the mic';

  @override
  String get settingsAlbumGrid => 'Album grid';

  @override
  String get settingsFileMetadata => 'Song info in File Explorer';

  @override
  String get settingsLetterStrip => 'A–Z scrubber';

  @override
  String get settingsLetterStripSide => 'Side';

  @override
  String get settingsLetterStripLeft => 'Left';

  @override
  String get settingsLetterStripRight => 'Right';

  @override
  String get settingsReset => 'Reset settings';

  @override
  String get settingsResetDone => 'Settings reset';

  @override
  String get realAudioDialogTitle => 'Use real audio?';

  @override
  String get realAudioDialogBody =>
      'To react to the song that\'s playing, the visualizer reads mStream\'s own audio output, and Android only allows that with the microphone permission.';

  @override
  String get realAudioPermPermanentlyDenied =>
      'Permission permanently denied. Enable it in system settings to use real audio.';

  @override
  String get realAudioPermDenied =>
      'Permission denied. Staying on synthesized audio.';

  @override
  String get visualizerTapHint =>
      'Tap = next preset · back arrow (top-left) or long-press to exit';

  @override
  String get visualizerFailed => 'Visualizer failed to start';

  @override
  String get visualizerBringingUp => 'Bringing up renderer…';

  @override
  String get visualizerReady => 'Visualizer ready';

  @override
  String get visualizerBridgeFailed => 'Bridge failed to start';

  @override
  String visualizerAudioSourceLine(String source) {
    return 'Audio source: $source';
  }

  @override
  String get visualizerTapToClose => 'Tap anywhere to close';

  @override
  String get visualizerClose => 'Close visualizer';

  @override
  String get visualizerPreviousPreset => 'Previous preset';

  @override
  String get visualizerNextPreset => 'Next preset';

  @override
  String get visualizerUnsupported =>
      'Visualizer is currently only supported on Android.';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutBuiltBy(String name) {
    return 'Built by $name';
  }

  @override
  String get linkDiscordSubtitle => 'Community chat';

  @override
  String get linkGithubSubtitle => 'mStream server source';

  @override
  String get linkHomepageSubtitle => 'Project homepage';

  @override
  String get aboutAttributions => 'Attributions';

  @override
  String get aboutAttributionsSubtitle =>
      'License, shader credits, and open-source notices.';

  @override
  String get aboutSponsor => 'Sponsor mStream';

  @override
  String get ok => 'OK';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get info => 'Info';

  @override
  String get makeDefault => 'Make Default';

  @override
  String get goBack => 'Go Back';

  @override
  String get play => 'Play';

  @override
  String get playAll => 'Play all';

  @override
  String get rename => 'Rename';

  @override
  String get create => 'Create';

  @override
  String get copy => 'Copy';

  @override
  String get done => 'Done';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get attributionsTitle => 'Attributions';

  @override
  String get attributionsSectionLicense => 'License';

  @override
  String get attributionsSectionShaders => 'Visualizer shaders';

  @override
  String get attributionsSectionLibraries => 'Native libraries';

  @override
  String get attributionsSectionEverythingElse => 'Everything else';

  @override
  String get attributionsLicenseBody =>
      'Free software under the GNU General Public License v3.0. You may use, study, share, and modify it under those terms.';

  @override
  String get attributionsPackages => 'Open-source package licenses';

  @override
  String get attributionsPackagesSubtitle =>
      'Full license texts for all bundled Flutter/Dart packages.';

  @override
  String get manageServersTitle => 'Manage Servers';

  @override
  String get manageServerInfo => 'Server Info';

  @override
  String get manageServerDownloadFolder => 'Download Folder:';

  @override
  String get manageServerCopyPath => 'Copy Download Path';

  @override
  String get manageServerPathCopied => 'Path Copied to Clipboard';

  @override
  String get confirmRemoveServerTitle => 'Confirm Remove Server';

  @override
  String get removeSyncedFiles => 'Remove synced files from device?';

  @override
  String get playlistsTitle => 'Playlists';

  @override
  String get playlistsNew => 'New playlist';

  @override
  String get playlistsEmptyTitle => 'No playlists yet';

  @override
  String get playlistsEmptyBody =>
      'Create one with the New playlist button, then hold a song in the queue and choose Add to playlist.';

  @override
  String get playlistNameHint => 'Name';

  @override
  String get playlistsRename => 'Rename playlist';

  @override
  String get playlistFallbackTitle => 'Playlist';

  @override
  String get playlistEmptyDetail =>
      'Playlist is empty.\nAdd tracks via the queue.';

  @override
  String get shareEmptyTitle => 'Empty queue';

  @override
  String get shareEmptyBody => 'Add songs to the queue before sharing.';

  @override
  String get shareBlockedTitle => 'Can\'t share this queue';

  @override
  String get shareLocalOnlyBody =>
      'The queue contains songs that are only on this device (not on any server). Sharing only works when every song in the queue comes from a single server.';

  @override
  String shareMultiServerBody(int count, String names) {
    return 'The queue mixes songs from $count servers ($names). Sharing only works when every song comes from a single server.';
  }

  @override
  String shareServerGoneBody(String name) {
    return 'The server \"$name\" is no longer in your server list. Re-add it to share its queue.';
  }

  @override
  String get shareTitle => 'Share Playlist';

  @override
  String shareSongCount(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0 from $url';
  }

  @override
  String get shareLinkExpires => 'Link expires';

  @override
  String get shareExpireNever => 'Never';

  @override
  String get shareExpire1Day => 'After 1 day';

  @override
  String get shareExpire7Days => 'After 7 days';

  @override
  String get shareExpire30Days => 'After 30 days';

  @override
  String get shareAction => 'Share';

  @override
  String get shareDoneTitle => 'Playlist shared';

  @override
  String get shareDoneBody => 'Anyone with this link can play the queue:';

  @override
  String get save => 'Save';

  @override
  String get start => 'Start';

  @override
  String get addServerTitle => 'Add Server';

  @override
  String get editServerTitle => 'Edit Server';

  @override
  String get fieldServerUrl => 'Server URL';

  @override
  String get fieldPublicAccess => 'Public access';

  @override
  String get publicAccessSubtitle =>
      'Server is publicly accessible — no username or password needed.';

  @override
  String get fieldUsername => 'Username';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldPasswordShow => 'Show password';

  @override
  String get fieldPasswordHide => 'Hide password';

  @override
  String get fieldSdCard => 'Download to SD Card';

  @override
  String get sdCardSubtitle =>
      'Save downloaded music to the removable SD card instead of internal storage.';

  @override
  String get testConnectionButton => 'Test Connection';

  @override
  String get testing => 'Testing…';

  @override
  String get connecting => 'Connecting…';

  @override
  String get validatorUrlNeeded => 'Server URL is needed';

  @override
  String get validatorUrlParse => 'Cannot parse URL';

  @override
  String get testEnterUrl => 'Enter a server URL first.';

  @override
  String get testParseUrl => 'Could not parse URL.';

  @override
  String get testTimedOut => 'Connection timed out.';

  @override
  String get connectionSuccessful => 'Connection Successful!';

  @override
  String get couldNotReachServer =>
      'Could not reach server. If it requires login, turn off \"Public access\" and add credentials.';

  @override
  String get failedToLogin => 'Failed to Login';

  @override
  String testConnected(String version) {
    return 'Connected — mStream v$version';
  }

  @override
  String testConnectFailed(String error) {
    return 'Could not connect: $error';
  }

  @override
  String get sleepTimerTitle => 'Sleep timer';

  @override
  String get sleepTimerHint => 'Pick a duration to pause playback after.';

  @override
  String get sleepTimerCustom => 'Custom';

  @override
  String get sleepTimerCustomHint => 'minutes (1–600)';

  @override
  String get sleepTimerCancel => 'Cancel timer';

  @override
  String get sleepTimerInvalid => 'Enter a number between 1 and 600 minutes';

  @override
  String sleepTimerPausesIn(String time) {
    return 'Pauses in $time';
  }

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String sleepTimerSet(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sleep timer set for $minutes minutes',
      one: 'Sleep timer set for 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Add';

  @override
  String get autoDjTitle => 'Auto DJ';

  @override
  String autoDjSongsPerFetchValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String autoDjBpmTolerance(int bpm) {
    return '± $bpm BPM';
  }

  @override
  String get autoDjHarmonicTitle => 'Harmonic mixing';

  @override
  String get autoDjHarmonicHint => 'Next song in a key that mixes well';

  @override
  String get autoDjDurationRange => 'Length';

  @override
  String get autoDjMoodTitle => 'Smart filters';

  @override
  String get autoDjGenreLoadError => 'Could not load genres';

  @override
  String get download => 'Download';

  @override
  String get addAll => 'Add All';

  @override
  String get browserMoreActions => 'More actions';

  @override
  String get browserConfirmDeletePlaylist => 'Confirm Delete Playlist';

  @override
  String get browserDeleteFromPhone => 'Delete from this phone';

  @override
  String browserDeleteConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get browserDeleteFileBody => 'It\'s removed from this phone.';

  @override
  String get browserDeleteFolderBody =>
      'It\'s removed from this phone, with everything in it.';

  @override
  String get browserSearchHint => 'Search Database';

  @override
  String get searchCategoriesTooltip => 'What to search';

  @override
  String get searchCategoriesHeader => 'Search in';

  @override
  String get searchCategoryArtists => 'Artists';

  @override
  String get searchCategoryAlbums => 'Albums';

  @override
  String get searchCategorySongs => 'Songs';

  @override
  String get searchCategoryFiles => 'Files';

  @override
  String get searchCategoryLyrics => 'Lyrics';

  @override
  String searchSubheaderResults(String term) {
    return 'Results for “$term”';
  }

  @override
  String searchSubheaderCategories(String categories) {
    return 'Searching: $categories';
  }

  @override
  String browserDownloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads started',
      one: '1 download started',
    );
    return '$_temp0';
  }

  @override
  String browserSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs added to queue',
      one: '1 song added to queue',
    );
    return '$_temp0';
  }

  @override
  String get tabBrowser => 'Browser';

  @override
  String get tabQueue => 'Queue';

  @override
  String get drawerTagline => 'Personal music streaming';

  @override
  String get mainFailedToConnect => 'Failed To Connect To Server';

  @override
  String get mainQueueEmpty => 'Queue is empty';

  @override
  String get queueEmptyDjHint => 'Auto DJ is on and needs an opening song.';

  @override
  String get queueEmptyDjRandom => 'Pick a random song';

  @override
  String get queueEmptyDjChoose => 'Choose a song';

  @override
  String get mainClearQueue => 'Clear queue';

  @override
  String get mainSync => 'Sync';

  @override
  String mainQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get autoDjEnabled => 'Auto DJ Enabled';

  @override
  String get autoDjDisabled => 'Auto DJ Disabled';

  @override
  String autoDjEnabledFor(String url) {
    return 'Auto DJ Enabled For $url';
  }

  @override
  String get addToPlaylistTitle => 'Add to playlist';

  @override
  String get addToPlaylistEmpty => 'No playlists yet — tap + to create one.';

  @override
  String addedToPlaylist(String name) {
    return 'Added to $name';
  }

  @override
  String get testConnectedSignedIn => 'Connected — signed in successfully.';

  @override
  String get testSignInFailed =>
      'Server reached, but sign-in failed — check your username and password.';

  @override
  String get browserFileExplorer => 'File Explorer';

  @override
  String get browserLocalFiles => 'Local Files';

  @override
  String get browserPlaylists => 'Playlists';

  @override
  String get browserAlbums => 'Albums';

  @override
  String get browserArtists => 'Artists';

  @override
  String get browserGenres => 'Genres';

  @override
  String get genreSourceTags => 'Tags';

  @override
  String get genreSourceGenerated => 'Generated';

  @override
  String get genreSourceBoth => 'Both';

  @override
  String get genreSourceMixed => 'Mixed';

  @override
  String get genreSourceLabel => 'Genre source';

  @override
  String get moodFilters => 'Filters';

  @override
  String get moodValenceGroup => 'Happy, neutral or sad';

  @override
  String get moodEnergyGroup => 'Relaxed, neutral or aggressive';

  @override
  String get moodVoiceGroup => 'Instrumental or vocals';

  @override
  String get moodTagsGroup => 'Tags';

  @override
  String get moodHappy => 'Happy';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodSad => 'Sad';

  @override
  String get moodRelaxed => 'Relaxed';

  @override
  String get moodAggressive => 'Aggressive';

  @override
  String get moodInstrumental => 'Instrumental';

  @override
  String get moodVocals => 'Vocals';

  @override
  String get moodAcoustic => 'Acoustic';

  @override
  String get moodParty => 'Party';

  @override
  String get moodDanceable => 'Danceable';

  @override
  String get moodStrict => 'Strict';

  @override
  String get moodStandard => 'Standard';

  @override
  String get moodLoose => 'Loose';

  @override
  String get moodStrictnessGroup => 'Strict, standard or loose';

  @override
  String get moodSort => 'Sort';

  @override
  String get moodSortRating => 'Rating';

  @override
  String get moodSortNewest => 'Newest';

  @override
  String get moodSortMatch => 'Match';

  @override
  String get browserRecent => 'Recent';

  @override
  String get browserRated => 'Rated';

  @override
  String get browserSectionLibrary => 'Library';

  @override
  String get browserSectionListen => 'Listen';

  @override
  String get browserSectionNetwork => 'Network';

  @override
  String get browserSectionServer => 'Server';

  @override
  String get browserFederation => 'Federation';

  @override
  String get browserAutoDjOn => 'On';

  @override
  String get browserAutoDjOff => 'Off';

  @override
  String browserSharedLibraries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared libraries',
      one: '1 shared library',
    );
    return '$_temp0';
  }

  @override
  String get browserSearch => 'Search';

  @override
  String get browserWelcomeTitle => 'Welcome to mStream';

  @override
  String get browserWelcomeSubtitle => 'Tap here to add a server';

  @override
  String get settingsVisualizerKnobs => 'Tuning sliders';

  @override
  String get settingsVisualizerKnobsSubtitle => 'ShaderToy only';

  @override
  String get visualizerTuningTitle => 'Tuning';

  @override
  String get close => 'Close';

  @override
  String get migMoveStopped =>
      'Move stopped — not enough space, or the location is unavailable.';

  @override
  String get migMoveComplete => 'Move complete';

  @override
  String migMoveCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Move complete — $count files skipped (unsupported on the destination)',
      one: 'Move complete — 1 file skipped (unsupported on the destination)',
    );
    return '$_temp0';
  }

  @override
  String migMoving(String progress) {
    return 'Moving downloads… $progress — keep the app open';
  }

  @override
  String get migRetry => 'Retry';

  @override
  String get queueDownloadAll => 'Download all';

  @override
  String queueDownloadAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks will be downloaded for offline playback.',
      one: '1 track will be downloaded for offline playback.',
    );
    return '$_temp0';
  }

  @override
  String get mainMore => 'More';

  @override
  String get commonOn => 'On';

  @override
  String get commonOff => 'Off';

  @override
  String get settingsCastQualitySubtitle4k =>
      'Needs a 4K Chromecast; heaviest on the phone';

  @override
  String get eqCasting =>
      'The equalizer adjusts audio on this device, so it’s unavailable while casting. Disconnect to use it.';

  @override
  String get browserNothingToDownload => 'Nothing to download in this list';

  @override
  String get browserDownloadAllTitle => 'Download all';

  @override
  String browserDownloadAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files will be downloaded.',
      one: '1 file will be downloaded.',
    );
    return '$_temp0';
  }

  @override
  String get browserCloseSearch => 'Close search';

  @override
  String get browserSearchThisList => 'Search this list';

  @override
  String get browserSearchList => 'Search list';

  @override
  String browserNoMatches(String query) {
    return 'No matches for \"$query\"';
  }

  @override
  String get clear => 'Clear';

  @override
  String get dlLocationUnavailable => 'Download location unavailable';

  @override
  String get dlLocationUnavailableServer =>
      'Download location unavailable for this server.';

  @override
  String get dlFailed => 'A download failed — check your connection.';

  @override
  String get dlFatSkip =>
      'Some tracks can\'t be saved on this card — their names aren\'t supported. They stream instead.';

  @override
  String get dlServerGone => 'That server is no longer configured.';

  @override
  String get dlStorageUnavailable =>
      'Storage location unavailable — reconnect the SD card or change this server\'s storage location in Edit Server.';

  @override
  String get dlCouldNotStart =>
      'Could not start download — storage unavailable.';

  @override
  String get storageLocationLabel => 'Storage location';

  @override
  String get storageAppLocal => 'App local';

  @override
  String get storagePermanent => 'Permanent';

  @override
  String get storageSdCard => 'SD card';

  @override
  String get storageSdSwitchTitle => 'Save to SD card';

  @override
  String get storageSdSwitchSubtitle =>
      'Stored in the SD card\'s app folder — no permission needed, but removed if you uninstall the app.';

  @override
  String get storageHelpAppLocal =>
      'Saved inside the app. Deleted when you uninstall or clear the app.';

  @override
  String get storageHelpPermanent =>
      'Saved to a folder you choose. Survives uninstalling the app. Requires \"All files access\".';

  @override
  String get storageHelpSdCard =>
      'Saved to a folder on the SD card you choose. May become unavailable if the card is removed. Some devices don\'t let apps write to SD cards — if folder selection keeps failing, use Permanent or App local.';

  @override
  String get mirrorRootLabel => 'Local copy folder (optional)';

  @override
  String get mirrorRootHelp =>
      'A folder that already holds a copy of this library, kept in sync by another tool (Syncthing, rclone, a NAS). Files found there play from disk. The app never writes to it.';

  @override
  String get libraryCopyTitle => 'Library copy';

  @override
  String get libraryCopyKeepSection => 'Keep a full copy on this device';

  @override
  String get libraryCopyKeepHelp =>
      'Every track is downloaded in original quality and kept in sync: new files arrive, changed files are replaced, and files deleted on the server move to a trash folder for a while.';

  @override
  String get libraryCopyUnsupported =>
      'This server does not offer library sync. It needs mStream 6.27 or newer.';

  @override
  String get libraryCopyNoLibraries =>
      'No libraries reported yet — open the server once, then come back.';

  @override
  String get libraryCopyNeverSynced => 'Not synced yet';

  @override
  String libraryCopyStatus(String when, int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return 'Last synced $when · $_temp0 · $size';
  }

  @override
  String libraryCopySyncing(int done, int total) {
    return 'Syncing… $done of $total';
  }

  @override
  String get libraryCopyPreparing => 'Checking the server…';

  @override
  String get libraryCopyWaitingServer =>
      'Waiting for the server to convert some files';

  @override
  String get libraryCopySyncNow => 'Sync now';

  @override
  String libraryCopyFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files failed',
      one: '1 file failed',
    );
    return '$_temp0';
  }

  @override
  String get libraryCopyFailedTitle => 'Failed files';

  @override
  String libraryCopyLastRunError(String error) {
    return 'Last sync failed: $error';
  }

  @override
  String get libraryCopyRetention => 'Keep deleted files for';

  @override
  String libraryCopyRetentionDays(int n) {
    return '$n days';
  }

  @override
  String get libraryCopyRetentionForever => 'Forever';

  @override
  String get libraryCopyWifiOnly => 'Wi-Fi only';

  @override
  String get libraryCopyDesktopNote => 'Syncs while the app is open.';

  @override
  String get offlineBrowseUnavailable =>
      'No library index yet — sync once while the server is reachable.';

  @override
  String get offlineChip => 'Offline copy';

  @override
  String get storageChooseFolder => 'Choose folder';

  @override
  String get storageNoFolderChosen => 'No folder chosen yet';

  @override
  String get storageDownloadFolderLabel => 'Download folder';

  @override
  String get storageDownloadFolderHint => 'folder name';

  @override
  String get storageBrowse => 'Browse';

  @override
  String get storageDownloadFolderHelp =>
      'Files download to a \'media/<folder>\' directory on this device. Re-using a previous server\'s folder keeps its downloaded songs when you re-add a lost server.';

  @override
  String get storageNoStorageAvailable => 'No storage available';

  @override
  String get storageNoDownloadFolders => 'No existing download folders found';

  @override
  String get storageExistingFolders => 'Existing download folders';

  @override
  String storageItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get storageAllFilesAccess =>
      'Grant \"All files access\" to store downloads permanently, then pick the mode again.';

  @override
  String get storageSettings => 'Settings';

  @override
  String get storageNoVolume => 'Could not locate a storage volume';

  @override
  String get storageNotWritable =>
      'That folder isn\'t writable — pick another.';

  @override
  String get storageNewFolder => 'New folder';

  @override
  String get storageFolderNameHint => 'Folder name';

  @override
  String get storageCouldNotCreateFolder => 'Could not create folder';

  @override
  String get storageNoSubfolders => 'No subfolders here';

  @override
  String get storageUseThisFolder => 'Use this folder';

  @override
  String get storageMovedToNewFolder =>
      'Moved downloaded files to the new folder.';

  @override
  String get storageMoveAlreadyRunning =>
      'A move is already running — let it finish first.';

  @override
  String get storageMigrateTitle => 'Different storage volume';

  @override
  String storageMigrateBody(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This server’s $count downloaded files ($size) are on a different storage volume from the new location. Choose what to do:',
      one:
          'This server’s 1 downloaded file ($size) is on a different storage volume from the new location. Choose what to do:',
    );
    return '$_temp0';
  }

  @override
  String storageMigrateNoSpace(String free) {
    return 'Not enough free space at the destination ($free free). A move may fail partway — free up space first.';
  }

  @override
  String get storageMigrateMove => 'Move them';

  @override
  String get storageMigrateMoveBody =>
      'Copy to the new location in the background, deleting each old copy as it goes. Keep the app open until it finishes.';

  @override
  String get storageMigrateLeave => 'Leave them';

  @override
  String get storageMigrateLeaveBody =>
      'Switch now; the old downloads stay where they are and re-download at the new location.';

  @override
  String get storageMigrateDelete => 'Delete old downloads';

  @override
  String get storageMigrateDeleteBody =>
      'Switch now and remove the old files; they\'ll re-download at the new location.';

  @override
  String get storageMovingBackground =>
      'Moving your downloads in the background — keep the app open.';

  @override
  String get storageChooseFolderFirst => 'Choose a download folder first.';

  @override
  String get storageChooseSdFolderFirst =>
      'Choose a folder on the SD card first. If every folder is rejected, your device may not let apps write to the card — use Permanent or App local instead.';

  @override
  String get castPlayOn => 'Play on';

  @override
  String get castPlayOnTooltip => 'Play on…';

  @override
  String get castSearching => 'Searching for cast devices…';

  @override
  String get castNotSeeing =>
      'Don\'t see your device? Make sure it\'s on the same Wi-Fi.';

  @override
  String get castVisualizer => 'Cast visualizer';

  @override
  String get castVisualizerSubtitle => 'Chromecast only';

  @override
  String get castThisDevice => 'This device';

  @override
  String get visualizerNoKnobs => 'This shader has no sliders.';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get settingsPlayerLayout => 'Now Playing layout';

  @override
  String get playerLayoutSmall => 'Small';

  @override
  String get playerLayoutMedium => 'Medium';

  @override
  String get playerLayoutLarge => 'Large';

  @override
  String get playerLayoutXl => 'XL';

  @override
  String get queueNothingToDownloadEmpty =>
      'Queue is empty — nothing to download';

  @override
  String get queueNothingToDownloadSaved =>
      'Nothing to download — tracks are already saved';

  @override
  String get settingsAccentColor => 'Accent color';

  @override
  String get accentThemeDefault => 'Theme default';

  @override
  String get accentCustom => 'Custom';

  @override
  String get lanOnYourNetwork => 'Servers on your local network';

  @override
  String get lanSearching => 'Searching for servers…';

  @override
  String get lanRefresh => 'Refresh';

  @override
  String lanServerVersion(String version) {
    return 'mStream v$version';
  }

  @override
  String lanLoginTitle(String name) {
    return 'Sign in to $name';
  }

  @override
  String get lanUnreachable => 'Couldn\'t reach this server on the network.';

  @override
  String get lanNoCode =>
      'Quick Connect is on for this server, but it didn\'t share a pairing code. Sign in as an admin, or ask the operator to enable code sharing.';

  @override
  String get settingsResumeQueue => 'Resume queue on launch';

  @override
  String get settingsOfflineQueue => 'Download the queue';

  @override
  String get settingsOfflineQueueSubtitle =>
      'Playback keeps going when the connection drops.';

  @override
  String get settingsOfflineQueueWifiOnly => 'Wi-Fi only';

  @override
  String get settingsAutoDownloadCap => 'Download limit';

  @override
  String get settingsAutoDownloadCapUnlimited => 'Unlimited';

  @override
  String get settingsAutoDownloadCapField => 'Songs';

  @override
  String get settingsAutoDownloadCapDialogBody =>
      'How many songs to keep downloaded, counting from the one playing. Older ones outside that are deleted as new ones arrive.';

  @override
  String get downloadWaitingWifi => 'Waiting for Wi-Fi';

  @override
  String get settingsRatingHalf => 'Half-star ratings';

  @override
  String get settingsRatingHalfSubtitle => 'Long-press a star';

  @override
  String get ratingTitle => 'Rate';

  @override
  String get ratingFailed => 'Could not save rating';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsEnable => 'Enable logging';

  @override
  String get diagnosticsHint =>
      'Logs stay on your device. Tokens are hidden before copying or sharing.';

  @override
  String get diagnosticsVerbose => 'Verbose logging';

  @override
  String get diagnosticsVerboseHint =>
      'Also logs high-frequency events like app focus changes. Only needed when diagnosing a playback issue.';

  @override
  String get diagnosticsCopy => 'Copy';

  @override
  String get diagnosticsShare => 'Share';

  @override
  String get diagnosticsClear => 'Clear';

  @override
  String get diagnosticsCopied => 'Logs copied to clipboard';

  @override
  String get diagnosticsEmpty => 'No logs yet';

  @override
  String get storageAppExternal => 'App external';

  @override
  String get storageAppSdCard => 'App SD card';

  @override
  String get selfSignedTitle => 'Allow self-signed certificate';

  @override
  String get selfSignedSubtitle =>
      'Skip TLS validation for this server. Only enable on a network you trust.';

  @override
  String get importedShadersTitle => 'Imported shaders';

  @override
  String get importedShadersRescan => 'Rescan folder';

  @override
  String get importedShadersDropHint =>
      'Drop .glsl files in this folder, then Rescan:';

  @override
  String get importedShadersCopyPath => 'Copy path';

  @override
  String get importedShadersReachableHint =>
      'Reach it over USB. Uninstalling mStream deletes it.';

  @override
  String get importedShadersRemove => 'Delete';

  @override
  String get importedShadersEmptyTitle => 'No shaders yet';

  @override
  String get importedShadersEmptyBody =>
      'Copy Shadertoy-style .glsl files into the folder above, then tap Rescan.';

  @override
  String get importedShadersInvalid => 'May not run: no mainImage or main';

  @override
  String get importedShadersImportDownloads => 'Import .glsl from Downloads';

  @override
  String importedShadersDownloadsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count shaders',
      one: 'Imported $count shader',
    );
    return '$_temp0';
  }

  @override
  String get importedShadersDownloadsNone => 'No new .glsl files in Downloads';

  @override
  String get importedShadersDownloadsNoPermission =>
      'Storage permission is needed to read Downloads';

  @override
  String get addServerTabUrl => 'Server URL';

  @override
  String get addServerTabQuickConnect => 'Quick Connect';

  @override
  String get irohPairingHeader => 'Connect with a pairing code';

  @override
  String get irohPairingBody =>
      'Enable Remote Access on the server, then paste its pairing code or scan the QR.';

  @override
  String get irohPairingCodeLabel => 'Pairing code';

  @override
  String get irohPairingCodeHint =>
      'Paste the code from the server Remote Access panel';

  @override
  String get irohShowPairingCode => 'Show pairing code';

  @override
  String get irohQrBody =>
      'Scan with the mStream app on another device to connect it to this server, or copy the code and paste it there.';

  @override
  String get irohQrCaution =>
      'Anyone with this code can connect to your server.';

  @override
  String get irohScanQr => 'Scan QR';

  @override
  String get irohPaste => 'Paste';

  @override
  String get irohTestConnection => 'Test connection';

  @override
  String get irohTesting => 'Testing…';

  @override
  String get irohScannerTitle => 'Scan pairing QR';

  @override
  String get irohQrAndroidOnly =>
      'QR scanning isn\'t available on this device.';

  @override
  String get irohAndroidOnly =>
      'Quick Connect isn\'t available on this device.';

  @override
  String get irohCameraPermission =>
      'Camera permission is needed to scan a code.';

  @override
  String get irohPasteFirst => 'Paste or scan a pairing code first.';

  @override
  String get irohTestFirst => 'Test the connection first.';

  @override
  String get irohTestConnected => 'Connected through the iroh tunnel';

  @override
  String irohTestConnectedVersion(String version) {
    return 'Connected through the iroh tunnel — mStream v$version';
  }

  @override
  String get irohPathSuffixDirect => ' · direct';

  @override
  String get irohPathSuffixRelay => ' · via relay';

  @override
  String get irohTunnelNoAnswer =>
      'The tunnel connected, but the server closed the request without answering. On the server, check the bind address and port mStream listens on (the tunnel reaches it at 127.0.0.1), then try again.';

  @override
  String get irohTunnelTimeout =>
      'Tunnel opened but the server did not respond in time.';

  @override
  String irohTunnelTestFailed(String error) {
    return 'Tunnel test failed: $error';
  }

  @override
  String get irohSignInHeader => 'Sign in';

  @override
  String get irohSigningIn => 'Signing in…';

  @override
  String get irohSignInSave => 'Sign in & save';

  @override
  String get irohSignInTimeout => 'Sign-in timed out.';

  @override
  String irohSignInFailed(String error) {
    return 'Sign-in failed: $error';
  }

  @override
  String irohSignInFailedHttp(int status) {
    return 'Sign-in failed (HTTP $status). Check your username and password.';
  }

  @override
  String get irohBannerConnecting => 'Connecting to server…';

  @override
  String get irohBannerReconnecting => 'Reconnecting to server…';

  @override
  String get irohBannerDisconnected => 'Disconnected from server.';

  @override
  String get irohBannerRelay => 'Connected via relay — slower path.';

  @override
  String get irohBannerRepair =>
      'Server pairing changed — re-pair to reconnect.';

  @override
  String get irohRepairAction => 'Re-pair';

  @override
  String get irohRetry => 'Retry';

  @override
  String get irohRepairTitle => 'Re-pair server';

  @override
  String get irohRepairBody =>
      'This server\'s pairing code changed (its secret was rotated). Paste or scan the new code from the server\'s Remote Access panel.';

  @override
  String get irohRepairFailed =>
      'Couldn\'t connect with that code — check it and try again.';

  @override
  String get irohPathDirect => 'Direct';

  @override
  String get irohPathRelay => 'Relay';

  @override
  String get irohCastUnavailable =>
      'Casting to external devices isn\'t available for peer-to-peer (iroh) servers — playback stays on this device.';

  @override
  String get irohShareUnavailable =>
      'Sharing isn\'t available for peer-to-peer (iroh) servers — they have no public URL to link to.';

  @override
  String get discoverTitle => 'More like this';

  @override
  String get discoverPageTitle => 'Discover';

  @override
  String discoverPageWindowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageWindowAll => 'All time';

  @override
  String discoverPageWidened(String window) {
    return 'Nothing in the last $window, so these come from further back.';
  }

  @override
  String get discoverPageBasedOn => 'Based on';

  @override
  String get discoverPageBasedOnLast => 'Based on the last';

  @override
  String get discoverPageBasedOnAllTime => 'Based on';

  @override
  String get discoverPageMoreOptions => 'More options';

  @override
  String get discoverPageNewSeeds => 'New seeds';

  @override
  String get discoverPageAlbumsLibrary => 'Albums from your library';

  @override
  String discoverPageAlbumsPeer(String name) {
    return 'Albums from $name';
  }

  @override
  String get discoverPageAlbumsPeers => 'Albums from connected servers';

  @override
  String get discoverPageSongsLibrary => 'Songs from your library';

  @override
  String discoverPageSongsPeer(String name) {
    return 'Songs from $name';
  }

  @override
  String get discoverPageSongsPeers => 'Songs from connected servers';

  @override
  String get discoverPageLibraryNothing =>
      'Nothing new in your library sounds like these songs.';

  @override
  String get discoverPagePeersQuiet =>
      'Nothing from your connected servers right now.';

  @override
  String get discoverPagePeersFailed =>
      'Couldn\'t reach your connected servers.';

  @override
  String get discoverPageSaveAsPlaylist => 'Save as playlist';

  @override
  String get discoverPageBrowseLibrary => 'Browse your library';

  @override
  String get discoverPageAgoToday => 'today';

  @override
  String get discoverPageAgoYesterday => 'yesterday';

  @override
  String discoverPageAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String discoverPageAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageRandomTitle =>
      'Finish a few songs and this page learns your taste';

  @override
  String get discoverPageRandomBody =>
      'Discover seeds itself from songs you play to the end. Skipped songs never count. Until there are some, here are suggestions around a random pick from your library.';

  @override
  String get discoverPageAnotherPick => 'Another pick';

  @override
  String get discoverPageChooseSong => 'Choose a song…';

  @override
  String get discoverPageError =>
      'Discover couldn\'t load. Check the connection and try again.';

  @override
  String get discoverPageRetry => 'Try again';

  @override
  String get discoverPagePickedHeader => 'Picked for this visit';

  @override
  String get discoverPageRandomHeader => 'Random pick';

  @override
  String get discoverPageDroppedHeader => 'Left out';

  @override
  String get discoverPageDroppedNote => 'switch one on to bring it back';

  @override
  String discoverPagePlayedTimes(int count) {
    return 'played $count×';
  }

  @override
  String get discoverPageListenedTo => 'listened to';

  @override
  String get discoverPageNotAnalyzed => 'not analyzed yet';

  @override
  String get discoverPageAddOwn => 'Add your own';

  @override
  String get discoverPageAddOwnSub => 'a song you want more of';

  @override
  String get discoverPagePickSong => 'Pick a song…';

  @override
  String get discoverPagePickSongSub =>
      'search your library, or take a random one';

  @override
  String discoverPageUseThese(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use these $count',
      one: 'Use this 1',
    );
    return '$_temp0';
  }

  @override
  String get discoverMatchedBySound => 'Matched by sound';

  @override
  String get discoverSimilarTracks => 'Similar tracks';

  @override
  String get discoverSimilarArtists => 'Similar artists';

  @override
  String get discoverFromNetwork => 'From the network';

  @override
  String get discoverFromPeers => 'From your peers';

  @override
  String get discoverQueueAll => 'Queue all';

  @override
  String get discoverNewArtistsOnly => 'New artists only';

  @override
  String get discoverNotAnalyzed =>
      'This song hasn\'t been analyzed yet — similar songs appear once the discovery scan reaches it.';

  @override
  String get discoverScanPendingTitle => 'Nothing analyzed yet';

  @override
  String get discoverScanPendingBody =>
      'This server has sonic discovery switched on, but hasn\'t analyzed any music yet. Similar songs appear once the discovery scan has run.';

  @override
  String get discoverCheckAgain => 'Check again';

  @override
  String get discoverTurnedOff =>
      'Sonic discovery has been switched off on this server.';

  @override
  String get pathScanPending =>
      'This server hasn\'t analyzed any music yet, so there\'s nothing to build a path through. It works once the discovery scan has run.';

  @override
  String get discoverNothingFound => 'No matches found.';

  @override
  String get discoverNoSeed => 'Play a song to discover similar music.';

  @override
  String get discoverLeadCopied => 'Copied — go find it!';

  @override
  String get discoverOpenMusicBrainz => 'Open on MusicBrainz';

  @override
  String get discoverNetworkWarmingUp =>
      'No network data yet — peer libraries download in the background once other servers are heard.';

  @override
  String get discoverNetworkNothingNew =>
      'Nothing new for this song — the network has no unfamiliar matches.';

  @override
  String get discoverPeersUnreachable =>
      'Your peers didn\'t answer — they may be offline right now.';

  @override
  String get discoverPeersNothingNew =>
      'Nothing new for this song on your peers\' servers.';

  @override
  String get autoDjSonicTitle => 'Sonic similarity';

  @override
  String get autoDjSonicSeedLabel => 'Seed song';

  @override
  String get autoDjSonicSeedNone =>
      'No seed — the playing song anchors the session.';

  @override
  String get autoDjSonicSeedBanner =>
      'Pick the seed song — tap a track anywhere in the library';

  @override
  String get autoDjSonicSeedSearchHint => 'Search for a song…';

  @override
  String get autoDjSonicSeedRandom => 'Random song';

  @override
  String get autoDjSonicSeedRemove => 'Remove seed song';

  @override
  String get autoDjSonicSeedFailed => 'Couldn\'t get a song';

  @override
  String get autoDjSeedNoMatch => 'No songs match your filters';

  @override
  String get discoverFindSimilar => 'Find similar';

  @override
  String get discoverStartSession => 'Start a sonic session';

  @override
  String get discoverStartSessionSubtitle =>
      'Endless music that sounds like this — replaces your queue.';

  @override
  String get discoverStartSessionSubtitleRandom =>
      'Endless music from a random starting song — replaces your queue.';

  @override
  String get discoverSessionStarted => 'Sonic session started — Auto DJ is on.';

  @override
  String get autoDjSonicAnchorRolling => 'Follow the vibe';

  @override
  String get autoDjSonicAnchorLocked => 'Stay on seed';

  @override
  String get autoDjSonicAnchorRollingHint =>
      'Each pick follows the session\'s recent sound — it can slowly evolve.';

  @override
  String get autoDjSonicAnchorLockedHint =>
      'Every pick stays close to the seed song for the whole session.';

  @override
  String get trackAddToPlaylist => 'Add to playlist';

  @override
  String get trackAddToPlaylistFailed => 'Couldn\'t add to the playlist.';

  @override
  String get discoverPlayPathTo => 'Play a path to…';

  @override
  String get pathScreenTitle => 'Sonic path';

  @override
  String get pathStartNotAnalyzed =>
      'The starting song hasn\'t been analyzed yet — wait for the discovery scan or pick another.';

  @override
  String get pathEndNotAnalyzed =>
      'The destination song hasn\'t been analyzed yet — wait for the discovery scan or pick another.';

  @override
  String get pathStartSong => 'Start song';

  @override
  String get pathEndSong => 'End song';

  @override
  String get pathLength => 'Length';

  @override
  String get pathRegenerate => 'Regenerate';

  @override
  String get pathSaveAsPlaylist => 'Save as playlist';

  @override
  String get pathSetupHint =>
      'Pick a start and an end song — the journey between them fills itself.';

  @override
  String get pathNotSet => 'Not set';

  @override
  String get pathUsePlaying => 'Use playing song';

  @override
  String get pathSearchSong => 'Search';

  @override
  String get pathBrowseLibrary => 'Browse library';

  @override
  String get pathBuild => 'Build the journey';

  @override
  String get pathStartOver => 'Start over';

  @override
  String get pathPickBannerStart =>
      'Pick the start song — tap a track anywhere in the library';

  @override
  String get pathPickBannerEnd =>
      'Pick the end song — tap a track anywhere in the library';

  @override
  String get pathNothingPlaying => 'Nothing is playing';

  @override
  String pathPickOnServer(String server) {
    return 'Pick a track on $server';
  }

  @override
  String get welcomeTranslationNote =>
      'This language was machine-translated and may read awkwardly.';

  @override
  String get welcomeTranslationCta => 'Help translate mStream';

  @override
  String get setupTitle => 'Quick setup';

  @override
  String get setupSkip => 'Skip';

  @override
  String get setupNext => 'Next';

  @override
  String get setupFinish => 'Finish';

  @override
  String get setupBack => 'Back';

  @override
  String get setupAccentTitle => 'Pick your color';

  @override
  String get setupAccentBody =>
      'The accent color highlights buttons, sliders and the player controls. Tap one to try it.';

  @override
  String get setupPlaybackTitle => 'When you tap a song';

  @override
  String get setupOfflineTitle => 'Keep your queue offline';

  @override
  String get realAudioNoMic => 'mStream never uses your microphone.';

  @override
  String get playlistEmpty => 'Playlist is empty';

  @override
  String get trackRating => 'Rating';

  @override
  String albumDiscNumber(int n) {
    return 'Disc $n';
  }

  @override
  String get autoDjStartPickBanner =>
      'Pick the opening song — tap a track anywhere in the library';

  @override
  String get autoDjStartAskShort => 'Ask';

  @override
  String serverVersionLabel(String version) {
    return 'Server v$version';
  }

  @override
  String get serverVersionUnknown => 'Server version unknown';

  @override
  String get serverUpdateUrgent => 'Update your server';

  @override
  String get serverUpdateAvailable => 'Server update available';

  @override
  String serverTooOldWarning(String version) {
    return 'This server is v$version. Some features need v5.5 or newer and will be unavailable.';
  }

  @override
  String get torrentScreenTitle => 'Add torrent';

  @override
  String get torrentNoServer => 'No server is configured.';

  @override
  String get torrentServerLabel => 'Server';

  @override
  String get torrentLibraryLabel => 'Library';

  @override
  String get torrentNoLibraries => 'No libraries on this server';

  @override
  String get torrentSourceLabel => 'Source';

  @override
  String get torrentChooseFile => 'Choose .torrent file';

  @override
  String get torrentOr => 'or';

  @override
  String get torrentMagnetLabel => 'Magnet link';

  @override
  String get torrentMagnetInvalid => 'Not a valid magnet link';

  @override
  String torrentNotATorrent(String name) {
    return '“$name” is not a .torrent file';
  }

  @override
  String get torrentOpenWith => 'Open in another app';

  @override
  String get torrentOpenWithNone =>
      'No app on this device can open a .torrent file';

  @override
  String get torrentOpenWithFailed =>
      'Could not hand the torrent to another app';

  @override
  String get torrentIntentTitle => 'Torrent received';

  @override
  String get torrentIntentBody =>
      'Add it to a library on your mStream server, or hand it to another app.';

  @override
  String get torrentIntentAdd => 'Add to mStream';

  @override
  String get torrentIntentDontAsk => 'Always add to mStream, don’t ask again';

  @override
  String get settingsTorrentAskTitle => 'Ask what to do with torrents';

  @override
  String get settingsTorrentDefaultTitle => 'Default app for torrents';

  @override
  String get settingsTorrentDefaultSub => 'Opens Android settings';

  @override
  String get settingsTorrentDefaultFailed => 'Could not open Android settings';

  @override
  String get torrentAutoDetect => 'Auto-detect metadata';

  @override
  String get torrentDetecting => 'Detecting…';

  @override
  String get torrentDetectNoMetadata =>
      'Not enough metadata — fill the fields in manually';

  @override
  String get torrentDetected => 'Metadata detected';

  @override
  String get torrentDetectGuess =>
      'Best-effort guess — please verify the fields';

  @override
  String get torrentMetadataLabel => 'Metadata';

  @override
  String get torrentArtistLabel => 'Artist';

  @override
  String get torrentAlbumLabel => 'Album';

  @override
  String get torrentYearLabel => 'Year';

  @override
  String get torrentDestinationLabel => 'Destination';

  @override
  String get torrentPathLabel => 'Path in library';

  @override
  String torrentPreviewNoLibrary(String path) {
    return '‹no library›/$path';
  }

  @override
  String get torrentPreviewContents => '‹torrent contents›';

  @override
  String get torrentRenameRoot => 'Rename the torrent\'s root folder';

  @override
  String get torrentRenameRootSub => 'Match the destination folder name';

  @override
  String get torrentForceFresh => 'Force fresh download';

  @override
  String get torrentForceFreshSub =>
      'Skip checking for files already on the server';

  @override
  String get torrentSubmit => 'Add torrent';

  @override
  String get torrentSubmitting => 'Adding…';

  @override
  String get torrentUnavailable => 'Torrents are unavailable on this server.';

  @override
  String get torrentPickLibrary => 'Pick a library';

  @override
  String get torrentOneSource => 'Add a magnet link or a .torrent file (one)';

  @override
  String get torrentPathEmpty => 'Destination path is empty';

  @override
  String get torrentSeeded => 'Already on disk — seeding it now';

  @override
  String get torrentAlreadyInClient => 'Already in the torrent client';

  @override
  String get torrentInvalidFile => 'Invalid torrent file';

  @override
  String get torrentSeedCheckFailed =>
      'Couldn\'t check for existing files — downloading fresh';

  @override
  String get torrentPartialTitle => 'Some files already exist';

  @override
  String get torrentPartialBody =>
      'Point the torrent at an existing copy to seed it and download only what is missing.';

  @override
  String torrentPartialCount(String matched, String total) {
    return '$matched/$total files here';
  }

  @override
  String torrentPartialMissing(String missing) {
    return ' · $missing to download';
  }

  @override
  String get torrentDownloadFresh => 'Download fresh anyway';

  @override
  String get torrentMatchNoFolder =>
      'That match has no folder name — use \'Download fresh\' instead';

  @override
  String torrentAdded(String name) {
    return 'Added \"$name\"';
  }

  @override
  String torrentDuplicate(String name) {
    return '\"$name\" is already in the client';
  }

  @override
  String serverPickerVia(String parent) {
    return 'via $parent';
  }

  @override
  String get browserFederatedReadOnly => 'Read-only server';

  @override
  String get browserFederatedReadOnlyNote =>
      'Playlists and ratings stay on your own';

  @override
  String get federatedShareUnavailable =>
      'Tracks on a shared server can\'t be shared from here — they live in someone else\'s library.';

  @override
  String get federatedForget => 'Forget';

  @override
  String get federatedHide => 'Hide from the picker';

  @override
  String get federatedShow => 'Show in the picker';

  @override
  String federatedNoLongerListed(String parent) {
    return 'No longer shared by $parent';
  }

  @override
  String get federationTitle => 'Federation';

  @override
  String get federationStatusOn => 'On · connected to relay';

  @override
  String get federationStatusConnecting => 'On · connecting…';

  @override
  String get federationStatusOff => 'Off';

  @override
  String get federationStatusUnavailable => 'Not available on this platform';

  @override
  String get federationSharedWithYou => 'Shared with you';

  @override
  String get federationRequestsSection => 'Requests';

  @override
  String get federationYourSharedLibraries => 'Your shared libraries';

  @override
  String get federationAddPeer => 'Add a peer';

  @override
  String get federationShareLibrary => 'Share a library';

  @override
  String get federationNoPeersYet => 'Nothing is shared with this server yet.';

  @override
  String get federationNoKeysYet =>
      'No tickets yet — share a library to mint one.';

  @override
  String get federationNoRequests =>
      'No requests yet — servers on the discovery network can find you here.';

  @override
  String get federationClipboardTicket => 'Ticket on your clipboard';

  @override
  String federationTicketPreview(String name, String libraries) {
    return '$name · shares $libraries';
  }

  @override
  String federationTicketPreviewNoLibraries(String name) {
    return '$name';
  }

  @override
  String get federationUnnamedServer => 'Unnamed server';

  @override
  String get federationAddPeerAction => 'Add peer';

  @override
  String get federationPeerLive => 'live';

  @override
  String get federationPeerConnecting => 'connecting…';

  @override
  String get federationPeerDirectTunnel => 'direct tunnel';

  @override
  String federationPeerViaParent(String parent) {
    return 'via $parent';
  }

  @override
  String federationPeerViaTunnel(String parent) {
    return 'via $parent\'s tunnel';
  }

  @override
  String get federationPeerMissing => 'no longer shared';

  @override
  String get federationPeerHidden => 'hidden from the picker';

  @override
  String federationMemberNote(String server) {
    return 'Sharing is an admin job. Minting tickets, adding peers and answering pairing requests need an admin sign-in on $server — the same one that opens the admin panel.';
  }

  @override
  String get federationRestrictedNote =>
      'This server only takes admin calls from its own network. Connect from home to manage sharing here.';

  @override
  String get federationDisabledNote =>
      'The admin API is switched off on this server.';

  @override
  String get federationUnsupportedNote =>
      'This server is too old to manage federation from the app. Update mStream.';

  @override
  String get federationLoadFailed => 'Couldn\'t reach the server.';

  @override
  String get federationRetry => 'Retry';

  @override
  String get federationOffTitle => 'Share libraries with friends\' servers';

  @override
  String get federationOffBody =>
      'Pair two mStream servers to read each other\'s music. Tickets are what you swap — text one, scan one, paste one.';

  @override
  String get federationOffPoint1Title => 'Read-only, end-to-end encrypted';

  @override
  String get federationOffPoint1Body =>
      'Playlists and ratings never leave your server';

  @override
  String get federationOffPoint2Title => 'No port forwarding or DNS';

  @override
  String get federationOffPoint2Body =>
      'iroh finds a path — direct when it can, relay when it must';

  @override
  String get federationOffPoint3Title => 'Tickets you can revoke';

  @override
  String get federationOffPoint3Body =>
      'Each one is claimed once and cut off any time';

  @override
  String get federationOffAdminOnly =>
      'Only the server admin can turn this on.';

  @override
  String federationOffMemberNote(String server) {
    return 'Federation is off on $server. Its admin can turn it on.';
  }

  @override
  String get federationTurnOn => 'Turn on federation';

  @override
  String get federationUnavailableNote =>
      'The iroh component has no build for this server\'s OS/CPU, so the federation endpoint can\'t run here.';

  @override
  String get federationTurnedOn => 'Federation is on';

  @override
  String get federationTurnedOff => 'Federation is off';

  @override
  String get federationToggleFailed =>
      'Couldn\'t update the federation setting.';

  @override
  String get federationSettingsTitle => 'Federation settings';

  @override
  String get federationSwitchSubtitle =>
      'Peer-to-peer, end-to-end encrypted. No port forwarding, no DNS.';

  @override
  String get federationStatusSection => 'Status';

  @override
  String get federationConnectedRelay => 'Connected to relay';

  @override
  String get federationNotRunning => 'Endpoint not running';

  @override
  String get federationEndpointId => 'Endpoint id';

  @override
  String get federationEndpointCopied => 'Endpoint id copied';

  @override
  String get federationPairingRequestsSection => 'Pairing requests';

  @override
  String get federationRequestsInboxTitle =>
      'Accept requests from the discovery network';

  @override
  String get federationRequestsInboxSubtitle =>
      'Off by default. When off, new requests are refused at the transport; answers to your own requests still arrive.';

  @override
  String get federationInboxFailed => 'Couldn\'t update the requests inbox.';

  @override
  String get federationDefaultsSection => 'Defaults for new tickets';

  @override
  String get federationDefaultsNote =>
      'From the server config — every ticket can change them';

  @override
  String get federationOffWarning =>
      'Turning federation off drops every peer bridge and hides your tickets until it is back on. Peers keep their tickets.';

  @override
  String federationRequestWantsToPair(String name) {
    return '$name wants to pair';
  }

  @override
  String federationRequestToName(String name) {
    return 'Request to $name';
  }

  @override
  String federationRequestOffers(String libraries) {
    return 'Offers $libraries';
  }

  @override
  String get federationRequestOffersNothing => 'Offers nothing';

  @override
  String federationRequestYouOffered(String libraries) {
    return 'You offered $libraries';
  }

  @override
  String get federationRequestYouOfferedNothing => 'You offered nothing';

  @override
  String get federationReqSending => 'sending…';

  @override
  String get federationReqWaiting => 'waiting on them';

  @override
  String get federationReqSharingBack => 'sharing back…';

  @override
  String get federationReqNeedsAnswer => 'needs your answer';

  @override
  String get federationReqSendingTicket => 'sending your ticket…';

  @override
  String get federationReqWaitingShare => 'waiting on their share';

  @override
  String get federationReqDeclined => 'declined';

  @override
  String get federationReqYouDeclined => 'you declined';

  @override
  String get federationReqInboxClosed => 'their inbox is closed';

  @override
  String get federationReqFederated => 'federated';

  @override
  String get federationReqWithdrawn => 'withdrawn';

  @override
  String get federationReqExpired => 'expired';

  @override
  String get federationAccept => 'Accept…';

  @override
  String get federationAcceptAndShare => 'Accept & share';

  @override
  String get federationDecline => 'Decline';

  @override
  String get federationCancelRequest => 'Cancel request';

  @override
  String get federationDismiss => 'Dismiss';

  @override
  String get federationRequestTitle => 'Pairing request';

  @override
  String federationRequestReceived(String ago) {
    return 'Received $ago over the discovery network';
  }

  @override
  String federationRequestSent(String ago) {
    return 'Sent $ago over the discovery network';
  }

  @override
  String get federationShareBack => 'Share back';

  @override
  String get federationShareBackNote =>
      'Nothing changes hands until you accept. They get read-only access to the libraries you tick — at least one.';

  @override
  String get federationTheirLimits => 'Their limits';

  @override
  String get federationChange => 'Change';

  @override
  String get federationRequestIgnored =>
      'Requests from this server are ignored for 7 days';

  @override
  String get federationRequestAccepted => 'Request accepted';

  @override
  String get federationRequestDeclined => 'Request declined';

  @override
  String get federationRequestCancelled => 'Request withdrawn';

  @override
  String get federationRequestActionFailed => 'Couldn\'t update the request.';

  @override
  String get federationTicketNameLabel => 'Who is this for?';

  @override
  String get federationTicketNameHint =>
      'Only you see this name — it labels the ticket in your list.';

  @override
  String get federationLibrariesTheyCanRead => 'Libraries they can read';

  @override
  String get federationLimitsSection => 'Limits';

  @override
  String get federationExactNumbers => 'Exact numbers';

  @override
  String get federationPresets => 'Presets';

  @override
  String get federationLimitStreamRate => 'Stream rate';

  @override
  String get federationLimitPerDay => 'Per day';

  @override
  String get federationLimitStreams => 'Streams at once';

  @override
  String get federationLimitExpires => 'Expires';

  @override
  String get federationUnlimited => 'Unlimited';

  @override
  String get federationNever => 'Never';

  @override
  String federationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get federationOneYear => '1 year';

  @override
  String federationKbps(int n) {
    return '$n kbps';
  }

  @override
  String federationMbps(int n) {
    return '$n Mbps';
  }

  @override
  String federationMbPerDay(int n) {
    return '$n MB a day';
  }

  @override
  String federationGbPerDay(int n) {
    return '$n GB a day';
  }

  @override
  String federationStreamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streams',
      one: '1 stream',
    );
    return '$_temp0';
  }

  @override
  String get federationNeverExpires => 'never expires';

  @override
  String federationExpiresIn(String when) {
    return 'expires $when';
  }

  @override
  String get federationExpired => 'expired';

  @override
  String federationInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String federationInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count hours',
      one: 'in 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get federationStreamRateField => 'Stream rate (kbps, 0 = unlimited)';

  @override
  String get federationPerDayField => 'Daily quota (MB, 0 = unlimited)';

  @override
  String get federationStreamsField => 'Max streams (0 = unlimited)';

  @override
  String get federationExpiresField => 'Expires in days (0 = never)';

  @override
  String get federationCreateTicket => 'Create ticket';

  @override
  String get federationMintFailed => 'Couldn\'t create the ticket.';

  @override
  String get federationNoLibraries => 'This server has no libraries to share.';

  @override
  String get federationTicketTitle => 'Your ticket';

  @override
  String federationTicketFor(String name) {
    return 'Ticket for $name';
  }

  @override
  String federationTicketReads(String libraries) {
    return 'Reads $libraries';
  }

  @override
  String get federationTicketQrHint => 'Same room? Let them scan this.';

  @override
  String get federationTicketWarning =>
      'Anyone holding this ticket can read those libraries until it is claimed or revoked. Send it over a private channel — the first server to use it claims it.';

  @override
  String get federationCopyTicket => 'Copy ticket';

  @override
  String get federationTicketCopied => 'Ticket copied';

  @override
  String get federationSendByText => 'Send by text…';

  @override
  String get federationTicketRevokeNote =>
      'Revoke it any time from Federation. If they reinstall, Reset claim lets the ticket be claimed again.';

  @override
  String get federationTicketNotRunning =>
      'The federation endpoint isn\'t running, so there is no ticket to send yet. Turn federation on and come back.';

  @override
  String federationShareMessage(String libraries, String ticket) {
    return 'I\'m sharing my mStream music library with you — $libraries, read-only. In the mStream app open Federation → Add a peer and paste this ticket:\n\n$ticket\n\nIt works once — I can revoke it any time.';
  }

  @override
  String get federationShareSubject => 'mStream federation ticket';

  @override
  String get federationKeyClaimed => 'claimed';

  @override
  String get federationKeyNotClaimed => 'not claimed yet';

  @override
  String federationKeyTodayUsage(String amount) {
    return '$amount today';
  }

  @override
  String federationKeyLastUsed(String ago) {
    return 'Last used $ago';
  }

  @override
  String get federationKeyNeverUsed => 'Never used';

  @override
  String federationKeyClaimedAgo(String ago) {
    return 'Claimed $ago';
  }

  @override
  String get federationResetBinding => 'Reset claim';

  @override
  String get federationResetBindingNote =>
      'Friend reinstalled? Let the ticket be claimed again.';

  @override
  String get federationBindingReset => 'The ticket can be claimed again';

  @override
  String get federationRevoke => 'Revoke';

  @override
  String federationRevokeConfirm(String name) {
    return 'Revoke this ticket? $name loses access right away.';
  }

  @override
  String get federationRevoked => 'Ticket revoked';

  @override
  String get federationSaveLimits => 'Save limits';

  @override
  String get federationLimitsSaved => 'Limits saved';

  @override
  String get federationLimitsFailed => 'Couldn\'t save the limits.';

  @override
  String get federationSend => 'Send';

  @override
  String get federationKeyTitle => 'Shared library';

  @override
  String federationActionFailed(String error) {
    return 'That didn\'t work: $error';
  }

  @override
  String get federationTheirTicket => 'Their ticket';

  @override
  String get federationScanQr => 'Scan a QR code';

  @override
  String get federationScannerTitle => 'Scan a federation ticket';

  @override
  String get federationPaste => 'Paste';

  @override
  String get federationTicketPasted => 'Pasted from your clipboard.';

  @override
  String get federationNotATicket =>
      'That doesn\'t look like a federation ticket.';

  @override
  String get federationTicketTooNew =>
      'This ticket comes from a newer mStream than this app understands.';

  @override
  String get federationTicketExpiredNote => 'This ticket has expired.';

  @override
  String get federationDisplayName => 'Display name';

  @override
  String get federationDisplayNameHint =>
      'Optional — how it shows in your server picker.';

  @override
  String federationSharesLibraries(String libraries) {
    return 'Shares $libraries';
  }

  @override
  String get federationSharesUnknown => 'Libraries not listed on the ticket';

  @override
  String federationValidUntil(String date) {
    return 'valid until $date';
  }

  @override
  String federationAddPeerShowsUnder(String server) {
    return 'Shows up under $server';
  }

  @override
  String federationAddPeerReadOnly(String branch, String name) {
    return 'Read-only · $branch $name in the picker';
  }

  @override
  String get federationAddPeerDials => 'Your server dials it over iroh';

  @override
  String get federationAddPeerEncrypted =>
      'End-to-end encrypted · no port forwarding';

  @override
  String get federationAddPeerNoTicket =>
      'No ticket yet? Ask them to text you one.';

  @override
  String federationPeerAdded(String name) {
    return '$name added';
  }

  @override
  String get federationAddPeerFailed => 'Couldn\'t add the peer.';

  @override
  String get federationPeerAlreadyAdded =>
      'This ticket is already added as a peer.';

  @override
  String get federationLibrariesYouCanRead => 'Libraries you can read';

  @override
  String get federationDiscoverySection => 'Discovery';

  @override
  String get federationAskPeerSimilar => 'Ask this peer for similar music';

  @override
  String get federationAskPeerSimilarNote =>
      'Sends what you\'re listening to — to this peer only.';

  @override
  String get federationAutoDjSection => 'Auto DJ';

  @override
  String get federationAutoDjParticipates =>
      'Takes part in multi-server Auto DJ';

  @override
  String get federationAutoDjParticipatesNote =>
      'Answers with its own library when the DJ is on';

  @override
  String get federationAutoDjNotCandidate => 'Not an Auto DJ candidate';

  @override
  String get federationAutoDjNotCandidateNote =>
      'Needs a server that can answer sonic picks';

  @override
  String get federationTest => 'Test';

  @override
  String get federationTesting => 'Testing…';

  @override
  String get federationTestOk => 'Reachable';

  @override
  String federationTestFailed(String error) {
    return 'Couldn\'t reach it: $error';
  }

  @override
  String federationCheckedAgo(String ago) {
    return 'Checked $ago';
  }

  @override
  String get federationNeverTested => 'Never tested';

  @override
  String federationLastSeen(String ago) {
    return 'Last seen $ago';
  }

  @override
  String get federationBrowseLibrary => 'Browse this library';

  @override
  String get federationRemovePeer => 'Remove peer';

  @override
  String federationRemovePeerConfirm(String name) {
    return 'Remove $name? Tracks queued from it stop playing.';
  }

  @override
  String federationPeerRemoved(String name) {
    return '$name removed';
  }

  @override
  String get federationShowInPicker => 'Show in server picker';

  @override
  String get federationShowInPickerNote =>
      'Hidden peers keep playing what you queued from them.';

  @override
  String get federationPeerReadOnlyNote =>
      'Read-only — playlists and ratings stay on your own server.';

  @override
  String get federationPeerLibrariesUnknown =>
      'Not listed yet — open it once to load its libraries.';

  @override
  String get federationTransportDirect => 'Direct tunnel from this phone';

  @override
  String get federationTransportRelay => 'Relay standing by';

  @override
  String federationTransportViaParent(String parent) {
    return 'Through $parent';
  }

  @override
  String federationTransportViaParentTunnel(String parent) {
    return 'Through $parent over its tunnel';
  }

  @override
  String get federationDiscoveryFailed =>
      'Couldn\'t update the discovery setting.';

  @override
  String get agoJustNow => 'just now';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get browserP2pNetwork => 'P2P Network';

  @override
  String get browserP2pOn => 'On';

  @override
  String get browserP2pOff => 'Off';

  @override
  String get p2pTitle => 'P2P Network';

  @override
  String get p2pStatusConnected => 'Connected';

  @override
  String p2pNeighborsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neighbors',
      one: '1 neighbor',
    );
    return '$_temp0';
  }

  @override
  String p2pAnnouncingAs(String name) {
    return 'announcing as $name';
  }

  @override
  String get p2pStatusSearching => 'Joined · waiting for neighbors';

  @override
  String p2pStatusReconnecting(int n) {
    return 'Reconnecting · attempt $n';
  }

  @override
  String get p2pStatusNotJoined => 'Not joined yet';

  @override
  String get p2pStatusOff => 'Off';

  @override
  String get p2pStatusUnavailable => 'Not available on this platform';

  @override
  String get p2pStatNeighbors => 'mesh neighbors';

  @override
  String get p2pStatNeighborsSub => 'live gossip links';

  @override
  String get p2pStatKnown => 'servers known';

  @override
  String p2pStatKnownSub(int hidden, int blocked) {
    return '$hidden hidden · $blocked blocked';
  }

  @override
  String get p2pStatHeld => 'snapshots held';

  @override
  String p2pStatHeldOf(int held, int max) {
    return '$held of $max';
  }

  @override
  String p2pStatStorage(String used, String cap) {
    return '$used of $cap';
  }

  @override
  String get p2pStatTracks => 'peer tracks';

  @override
  String p2pStatTracksSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'searchable, $count libraries',
      one: 'searchable, 1 library',
    );
    return '$_temp0';
  }

  @override
  String get p2pActivity => 'Activity';

  @override
  String get p2pActivitySubtitle => 'newest first · held in memory';

  @override
  String get p2pActivityEmpty =>
      'Nothing yet — mesh joins, snapshot fetches, rotation and recovery events land here as they happen.';

  @override
  String get p2pActivityNote => 'The full history lives in the server logs.';

  @override
  String get p2pFromNetwork => 'From the network';

  @override
  String get p2pFindSimilar => 'Find similar music on the network';

  @override
  String p2pFindSimilarSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Opens More like this for the track playing now · leads from $count downloaded libraries',
      one:
          'Opens More like this for the track playing now · leads from 1 downloaded library',
    );
    return '$_temp0';
  }

  @override
  String get p2pFindSimilarNothingPlaying =>
      'Play something first — More like this follows the current track';

  @override
  String get p2pNewArtistsOnlySub =>
      'Hide leads for artists already in this library';

  @override
  String get p2pServersYouFollow => 'Servers you follow';

  @override
  String get p2pServersOnNetwork => 'Servers on the network';

  @override
  String get p2pNoServersYet =>
      'No servers heard yet — befriend one with a friend\'s ticket, or give gossip a minute.';

  @override
  String p2pHiddenIncompatible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers hidden — incompatible model',
      one: '1 server hidden — incompatible model',
    );
    return '$_temp0';
  }

  @override
  String get p2pShow => 'Show';

  @override
  String get p2pHide => 'Hide';

  @override
  String get p2pBefriend => 'Befriend a server';

  @override
  String get p2pOnline => 'online';

  @override
  String p2pOfflineFor(String ago) {
    return 'offline $ago';
  }

  @override
  String p2pTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String p2pSeedersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seeders',
      one: '1 seeder',
    );
    return '$_temp0';
  }

  @override
  String get p2pChipDownloaded => 'downloaded';

  @override
  String get p2pChipUpdate => 'update available';

  @override
  String get p2pChipNotDownloaded => 'not downloaded';

  @override
  String get p2pChipPinned => 'pinned';

  @override
  String get p2pChipIncompatible => 'incompatible model';

  @override
  String get p2pChipFederated => 'federated';

  @override
  String get p2pChipTheyAsked => 'they asked you';

  @override
  String get p2pChipRequestSent => 'request sent';

  @override
  String get p2pSearchingTitle => 'Searching for peers';

  @override
  String get p2pSearchingBody =>
      'The mesh weaves in over a minute or so. This screen updates itself.';

  @override
  String get p2pReconnectingTitle => 'Reconnecting';

  @override
  String p2pReconnectingBody(int n) {
    return 'The sidecar died and is being replayed (attempt $n) — no action needed.';
  }

  @override
  String get p2pJoinTitle => 'Recommendations from other people\'s libraries';

  @override
  String get p2pWhatShared => 'What gets shared';

  @override
  String get p2pShared1 => 'A metadata-only snapshot';

  @override
  String get p2pShared1Sub =>
      'Artist, title, duration, sound fingerprints — never audio files';

  @override
  String get p2pShared2 => 'Your server\'s name and description';

  @override
  String get p2pShared2Sub =>
      'Visible to everyone on the network, by default the public community network';

  @override
  String get p2pHowYouAppear => 'How you appear';

  @override
  String get p2pServerName => 'Server name';

  @override
  String get p2pServerNameHint =>
      '“mStream” next to 18,000 other mStreams is the first thing to change.';

  @override
  String get p2pDescription => 'Description';

  @override
  String get p2pDescriptionHint => '180 characters, optional.';

  @override
  String get p2pAlsoAcceptRequests => 'Also accept federation requests';

  @override
  String get p2pAlsoAcceptRequestsSub =>
      'Invitations to share libraries — nothing is shared unless you approve each one. Turns federation on.';

  @override
  String get p2pJoin => 'Join the network';

  @override
  String get p2pJoining => 'Joining…';

  @override
  String get p2pJoined =>
      'Joined the discovery network — give the mesh a minute to weave in.';

  @override
  String p2pJoinFailed(String error) {
    return 'Couldn\'t join the network: $error';
  }

  @override
  String p2pInboxFailed(String error) {
    return 'Discovery is on, but the request inbox didn\'t start: $error';
  }

  @override
  String get p2pUnavailableNote =>
      'The p2p-sidecar binary was not found for this platform and no downloadable build is published — the network is unavailable.';

  @override
  String get p2pWillDownloadNote =>
      'The sidecar is not installed yet; joining downloads it first.';

  @override
  String get p2pAdminOnlyNote => 'Only the server admin can join.';

  @override
  String p2pMemberOffNote(String server) {
    return 'The discovery network is off on $server. Its admin can join it.';
  }

  @override
  String p2pMemberNote(String server) {
    return 'Joining, inviting and snapshots are admin jobs. Sign in to $server as an admin to manage the network here.';
  }

  @override
  String get p2pSnapshotSection => 'Snapshot';

  @override
  String p2pDownloadedSize(String size) {
    return 'Downloaded · $size';
  }

  @override
  String p2pSnapshotSeq(int seq) {
    return 'Snapshot $seq';
  }

  @override
  String p2pNewerAnnounced(int seq) {
    return 'a newer one ($seq) is announced';
  }

  @override
  String get p2pNotDownloaded => 'Not downloaded';

  @override
  String get p2pNotDownloadedSub => 'Download it to search it from Discover';

  @override
  String get p2pDownload => 'Download';

  @override
  String get p2pUpdate => 'Update';

  @override
  String get p2pDownloading => 'Downloading…';

  @override
  String get p2pDownloaded => 'Snapshot downloaded';

  @override
  String p2pDownloadFailed(String error) {
    return 'Couldn\'t download the snapshot: $error';
  }

  @override
  String get p2pPin => 'Pin this snapshot';

  @override
  String p2pPinSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rotation frees the least-used snapshots after $count days; a pinned one stays.',
      one:
          'Rotation frees the least-used snapshots after 1 day; a pinned one stays.',
    );
    return '$_temp0';
  }

  @override
  String get p2pPinSubNoRotation =>
      'Rotation is off; a pinned snapshot also survives a storage squeeze.';

  @override
  String get p2pRemoveSnapshot => 'Remove snapshot';

  @override
  String get p2pSnapshotRemoved => 'Snapshot removed';

  @override
  String get p2pHeldSince => 'held since';

  @override
  String get p2pTracksLabel => 'tracks';

  @override
  String get p2pSeedersLabel => 'seeders';

  @override
  String get p2pSeedersSub => 'serving the snapshot';

  @override
  String get p2pFederatedWithYou => 'Federated with you';

  @override
  String get p2pFederatedWithYouSub =>
      'Open Federation to see what you read from each other';

  @override
  String get p2pTheyAskedYou => 'They asked to federate';

  @override
  String get p2pTheyAskedYouSub => 'Review the request under Federation';

  @override
  String get p2pRequestSentTitle => 'Request sent';

  @override
  String get p2pRequestSentSub => 'Waiting on them · track it under Federation';

  @override
  String get p2pAskToFederate => 'Ask to share libraries';

  @override
  String get p2pAskToFederateSub =>
      'Sends a request over the network — nothing changes hands now';

  @override
  String get p2pOpen => 'Open';

  @override
  String get p2pReview => 'Review';

  @override
  String get p2pForget => 'Forget this server';

  @override
  String get p2pForgetSub =>
      'Offline with nothing downloaded; it comes back if heard again';

  @override
  String p2pForgotten(String name) {
    return '$name forgotten';
  }

  @override
  String get p2pBlockServer => 'Block server';

  @override
  String p2pBlockConfirm(String name) {
    return 'Block $name? Its announcements are ignored and its snapshot removed.';
  }

  @override
  String p2pBlocked(String name) {
    return '$name blocked';
  }

  @override
  String get p2pUnblock => 'Unblock';

  @override
  String get p2pUnblocked => 'Server unblocked';

  @override
  String get p2pIncompatibleNote =>
      'Incompatible embedding model — its library can\'t power this server\'s similar-search.';

  @override
  String get p2pCompatible => 'compatible model';

  @override
  String get p2pModelUnknown => 'model unknown';

  @override
  String get p2pNoDescription => 'No description.';

  @override
  String get p2pUnnamedServer => 'Unnamed server';

  @override
  String get p2pFederateTitle => 'Ask to federate';

  @override
  String get p2pFederateNote =>
      'Sends a request over the discovery network. No access is exchanged now — they see your name, message and offer; libraries are only shared if they accept.';

  @override
  String get p2pMessage => 'Message';

  @override
  String p2pMessageHint(int n) {
    return 'Optional · $n / 500';
  }

  @override
  String get p2pShareBackLibraries =>
      'Libraries you\'ll share back if they accept';

  @override
  String get p2pShareBackNote =>
      'Uncheck everything for a one-way ask — you would only read theirs.';

  @override
  String get p2pSendRequest => 'Send request';

  @override
  String get p2pRequestSent => 'Request sent — track it under Federation';

  @override
  String p2pRequestFailed(String error) {
    return 'Couldn\'t send the request: $error';
  }

  @override
  String get p2pTheirTicket => 'Their ticket';

  @override
  String get p2pTheirTicketHint =>
      'A friend finds theirs under Invite a friend on their P2P Network screen.';

  @override
  String get p2pTicketPasted => 'Pasted from your clipboard.';

  @override
  String get p2pRememberFriend => 'Remember this friend';

  @override
  String get p2pRememberFriendSub =>
      'Saved to the server config so the friendship survives restarts.';

  @override
  String get p2pJoinFriend => 'Join';

  @override
  String get p2pJoinedFriend => 'Joined — the mesh weaves in over a minute';

  @override
  String p2pJoinFriendFailed(String error) {
    return 'Couldn\'t join: $error';
  }

  @override
  String get p2pNotATicket => 'That doesn\'t look like an endpoint ticket.';

  @override
  String get p2pScanQr => 'Scan a QR code';

  @override
  String get p2pScannerTitle => 'Scan a network ticket';

  @override
  String get p2pInviteFriend => 'Invite a friend';

  @override
  String p2pYourTicketNote(String name) {
    return 'Your ticket — a friend pastes it here on their phone to befriend $name. It is an address, not a credential.';
  }

  @override
  String get p2pTicketCopied => 'Ticket copied';

  @override
  String p2pShareMessage(String ticket) {
    return 'Befriend my mStream server on the discovery network — in the mStream app open P2P Network → Befriend a server and paste this ticket:\n\n$ticket';
  }

  @override
  String get p2pShareSubject => 'mStream discovery-network ticket';

  @override
  String get p2pTicketNotReady =>
      'The sidecar isn\'t running yet, so there is no ticket to share.';

  @override
  String get p2pSettingsTitle => 'Network settings';

  @override
  String get p2pSwitchTitle => 'Discovery network';

  @override
  String get p2pSwitchSub =>
      'Announcing a metadata-only snapshot to the network. Switch off to leave — collected data stays local.';

  @override
  String get p2pLeaveConfirm =>
      'Leave the discovery network? Your server stops announcing and downloading snapshots. Local discovery keeps working.';

  @override
  String get p2pLeave => 'Leave';

  @override
  String get p2pLeft => 'Left the discovery network';

  @override
  String p2pLeaveFailed(String error) {
    return 'Couldn\'t leave the network: $error';
  }

  @override
  String get p2pEditIdentity => 'Name and description';

  @override
  String get p2pIdentitySaved => 'Saved — announced to the network';

  @override
  String p2pSaveFailed(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String get p2pSnapshotsSection => 'Snapshots';

  @override
  String get p2pAutoDownload => 'Auto-download up to';

  @override
  String p2pServersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers',
      one: '1 server',
    );
    return '$_temp0';
  }

  @override
  String get p2pStorageCap => 'Storage cap';

  @override
  String get p2pRotate => 'Rotate downloads';

  @override
  String get p2pForgetOffline => 'Forget offline servers';

  @override
  String get p2pMeshSection => 'Mesh';

  @override
  String get p2pCommunitySeeds => 'Community seeds';

  @override
  String get p2pCommunitySeedsOn =>
      'Bootstrapping through the public seed servers';

  @override
  String get p2pCommunitySeedsOff =>
      'Off — only befriended servers; set in the server config';

  @override
  String p2pBlockedServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocked servers',
      one: '1 blocked server',
      zero: 'No blocked servers',
    );
    return '$_temp0';
  }

  @override
  String get p2pBlockedSub => 'Announcements ignored, snapshots never fetched';

  @override
  String get p2pBlockedTitle => 'Blocked servers';

  @override
  String get p2pSaved => 'Saved';

  @override
  String get p2pOff => 'Off';

  @override
  String get p2pSave => 'Save';

  @override
  String get p2pSearchServers => 'Search servers — name or description';

  @override
  String federationInboxBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count federation requests waiting',
      one: '1 federation request waiting',
    );
    return '$_temp0';
  }

  @override
  String get federationInboxBannerSub => 'Tap to accept or reject';

  @override
  String federationInboxNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count federation requests are waiting',
      one: 'A federation request is waiting',
    );
    return '$_temp0';
  }

  @override
  String federationInboxNotificationBody(String server) {
    return 'On $server. Open to accept or reject.';
  }

  @override
  String get federationInboxChannelName => 'Federation requests';

  @override
  String get federationInboxChannelDescription =>
      'A request to share libraries arrived on one of your servers';

  @override
  String get federationNotifyTitle => 'Notify me about requests';

  @override
  String get federationNotifySubtitle =>
      'A phone notification when a request arrives while the app is open or playing';

  @override
  String get autoRecentlyPlayed => 'Recently Played';

  @override
  String get settingsHistoryEnabled => 'Record plays';

  @override
  String get settingsHistorySend => 'Send plays to servers';

  @override
  String get settingsHistoryClear => 'Clear history';

  @override
  String settingsHistoryClearConfirm(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This deletes this phone\'s listening history ($size), including $count plays not synced yet. Servers keep theirs.',
      one:
          'This deletes this phone\'s listening history ($size), including $count play not synced yet. Servers keep theirs.',
      zero:
          'This deletes this phone\'s listening history ($size). Servers keep theirs.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryCleared => 'Listening history cleared';

  @override
  String songInfoServerPlays(num count, Object server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays on $server',
      one: '1 play on $server',
    );
    return '$_temp0';
  }

  @override
  String songInfoDevicePlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays on this phone',
      one: '1 play on this phone',
    );
    return '$_temp0';
  }

  @override
  String songInfoLastPlayed(Object ago) {
    return 'last $ago';
  }

  @override
  String get listeningTitle => 'Listening Stats';

  @override
  String get listeningScopeThisPhone => 'This phone';

  @override
  String get listeningScopeSheetTitle => 'What to show';

  @override
  String get listeningScopeSheetDevice =>
      'What this phone played: every server, local files, offline. Kept on this device.';

  @override
  String get listeningScopeSheetServer =>
      'Your plays on this server from every app — the web player, other phones, this phone once synced.';

  @override
  String get listeningScopeSheetLegacy =>
      'No listening stats yet — needs mStream 6.27 or later.';

  @override
  String listeningScopeSheetPeer(Object server) {
    return 'Counted on $server: a peer\'s tracks count where your account lives.';
  }

  @override
  String get listeningProvenanceDevice =>
      'What this phone played, on every server and local files. Kept on this device.';

  @override
  String listeningProvenanceServer(Object server) {
    return 'Your plays on $server from every app, including tracks from its peers.';
  }

  @override
  String listeningProvenancePeer(Object peer, Object server) {
    return 'Your plays of $peer\'s tracks, counted on $server.';
  }

  @override
  String listeningProvenanceFallback(Object server) {
    return '$server did not answer — showing this phone\'s plays on it.';
  }

  @override
  String listeningProvenanceLegacy(Object server) {
    return '$server has no listening stats yet (mStream 6.27+) — showing this phone\'s plays on it.';
  }

  @override
  String listeningUnsynced(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays not synced yet',
      one: '1 play not synced yet',
    );
    return '$_temp0';
  }

  @override
  String get listeningPeriodWeek => 'This week';

  @override
  String get listeningPeriodMonth => 'This month';

  @override
  String get listeningPeriodQuarter => 'This quarter';

  @override
  String get listeningPeriodYear => 'This year';

  @override
  String get listeningPeriodAll => 'All time';

  @override
  String get listeningTilePlays => 'Plays';

  @override
  String get listeningTileTime => 'Listening time';

  @override
  String get listeningTileTracks => 'Tracks';

  @override
  String get listeningTileSkips => 'Skips';

  @override
  String get listeningTileStreak => 'Streak';

  @override
  String get listeningTileSessions => 'Sittings';

  @override
  String listeningDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get listeningTileSubCounted => 'counted plays';

  @override
  String get listeningTileSubTracks => 'different tracks';

  @override
  String listeningTileSubSkips(Object pct) {
    return '$pct% of starts';
  }

  @override
  String listeningTileSubStreak(Object count) {
    return 'longest $count';
  }

  @override
  String listeningTileSubSessions(Object duration) {
    return 'about $duration each';
  }

  @override
  String get listeningWhenYouListen => 'When you listen';

  @override
  String listeningMostAround(Object hour) {
    return 'Most around $hour';
  }

  @override
  String get listeningTop => 'Top';

  @override
  String get listeningTopTracks => 'Tracks';

  @override
  String get listeningTopArtists => 'Artists';

  @override
  String get listeningTopAlbums => 'Albums';

  @override
  String get listeningByPlays => 'Plays';

  @override
  String get listeningByTime => 'Time';

  @override
  String listeningPlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String listeningTracksCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get listeningRecent => 'Recent plays';

  @override
  String get listeningLoadMore => 'Load more';

  @override
  String get listeningEmptyTitle => 'No plays yet';

  @override
  String get listeningEmptyDevice =>
      'Plays land here as you listen. This phone keeps its own record; your server keeps yours across every app.';

  @override
  String listeningEmptyServer(Object server) {
    return 'Nothing reported to $server yet. Plays from this phone arrive once they sync.';
  }

  @override
  String get listeningEmptyPeriod => 'Nothing in this period.';

  @override
  String get listeningOutcomeCompleted => 'Completed';

  @override
  String get listeningOutcomeSkipped => 'Skipped';

  @override
  String get listeningOutcomeStopped => 'Stopped';

  @override
  String listeningOutcomeAt(Object outcome, Object position) {
    return '$outcome at $position';
  }

  @override
  String get listeningNotCounted => 'not counted';

  @override
  String listeningVia(Object peer) {
    return 'via $peer';
  }

  @override
  String listeningRepeats(Object count) {
    return '×$count';
  }

  @override
  String get listeningLocalFile => 'Local file';

  @override
  String get listeningHistoryOff =>
      'Listening history is off. Turn it on in Settings to record plays on this phone.';

  @override
  String listeningError(Object message) {
    return 'Could not load: $message';
  }

  @override
  String get listeningRetry => 'Retry';

  @override
  String get listeningToday => 'Today';

  @override
  String get listeningYesterday => 'Yesterday';

  @override
  String get listeningPlaysPerDay => 'Plays per day';

  @override
  String get listeningPlaysPerMonth => 'Plays per month';

  @override
  String listeningMostOnDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Most on $date: $count plays',
      one: 'Most on $date: 1 play',
    );
    return '$_temp0';
  }

  @override
  String listeningMostInMonth(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Most in $month: $count plays',
      one: 'Most in $month: 1 play',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeWidget => 'Home screen widget';

  @override
  String get settingsHomeWidgetSubtitleIos =>
      'Long-press the home screen, add a widget, and pick mStream Music.';

  @override
  String get homeWidgetPickSize => 'Choose a size';

  @override
  String get homeWidgetPinUnsupported =>
      'This launcher can\'t add widgets from here. Use its own widget picker.';

  @override
  String discoverSheetPeerOnline(String name) {
    return '$name online';
  }

  @override
  String discoverSheetPeerNotAnswering(String name) {
    return '$name not answering';
  }

  @override
  String discoverSheetSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String discoverSheetAlbumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetNotInLibrary => 'not in your library';

  @override
  String get discoverSheetInLibrary => 'in your library';

  @override
  String discoverSheetYouHaveAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'you have $count albums',
      one: 'you have 1 album',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetOpenAlbum => 'Open album';

  @override
  String get discoverSheetQueueAlbum => 'Queue album';

  @override
  String get discoverSheetPlayAlbum => 'Play album';

  @override
  String get discoverSheetOpenArtist => 'Open artist';

  @override
  String get discoverSheetListen => 'Listen';

  @override
  String get discoverSheetKeepCopy => 'Keep a copy';

  @override
  String get discoverSheetOpenElsewhere => 'Open elsewhere';

  @override
  String discoverSheetBrowsePeer(String name) {
    return 'Browse $name';
  }

  @override
  String get discoverSheetDownloadToPhone => 'Download to this phone';

  @override
  String get discoverSheetDownloadToPhoneSub =>
      'For offline play on this device';

  @override
  String discoverSheetAlbumFailed(String name) {
    return 'Couldn\'t load this album from $name';
  }

  @override
  String discoverAlbumCardMore(String album) {
    return 'More for $album';
  }

  @override
  String get discoverKeepThisSong => 'This song';

  @override
  String get discoverKeepAlbum => 'Album';

  @override
  String get discoverKeepArtist => 'Artist';

  @override
  String get discoverKeepWhat => 'What to keep';

  @override
  String discoverKeepYouHave(int count) {
    return 'you have $count';
  }

  @override
  String discoverKeepOnlyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only the $count albums you don\'t have',
      one: 'Only the 1 album you don\'t have',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepFilesGoTo => 'Files go to';

  @override
  String discoverKeepPathTooLong(int max) {
    return 'This copy\'s path would pass $max characters, more than the server takes';
  }

  @override
  String get discoverKeepFolderPerAlbum => 'one folder per album';

  @override
  String get discoverKeepChange => 'Change';

  @override
  String get discoverKeepChangeHint => 'Change where copies go';

  @override
  String get discoverKeepAddSong => 'Add song';

  @override
  String get discoverKeepAddAlbum => 'Add album';

  @override
  String get discoverKeepAddEveryAlbum => 'Add every album';

  @override
  String discoverKeepAddAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count albums',
      one: 'Add 1 album',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepAddMissing => 'Add the albums you don\'t have';

  @override
  String get discoverKeepUploadsOff =>
      'Your account can\'t add files to this server';

  @override
  String get discoverKeepNoLibrary =>
      'No library on your server takes new files';

  @override
  String get discoverKeepStartFailed =>
      'Couldn\'t reach your server. Try again.';

  @override
  String get discoverKeepDestChanged =>
      'Where files land changed since this opened. Check the path above and add again.';

  @override
  String get discoverKeepDestChangedTryAgain =>
      'Where files land changed since this opened. Check the path above and try again.';

  @override
  String discoverKeepRetryAddsTo(String path) {
    return 'Retry adds to $path, your saved place now';
  }

  @override
  String discoverKeepAddAgainAddsTo(String path) {
    return 'Add again adds to $path, your saved place now';
  }

  @override
  String discoverKeepConfirmTitle(int count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count albums from $peer?',
      one: 'Copy 1 album from $peer?',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepConfirmEveryTitle(String artist, String peer) {
    return 'Copy every album by $artist from $peer?';
  }

  @override
  String discoverKeepConfirmBody(String path) {
    return 'They land on your server in $path, one folder per album. Songs you already have are skipped.';
  }

  @override
  String discoverKeepConfirmBodyFlat(String path) {
    return 'They land on your server in $path. Songs you already have are skipped.';
  }

  @override
  String discoverKeepConfirmAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count albums',
      one: 'Copy 1 album',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepConfirmEveryAction => 'Copy every album';

  @override
  String get discoverJobQueued => 'Waiting for a free slot';

  @override
  String get discoverJobQueuedSub => 'Starts on its own';

  @override
  String get discoverJobCopying => 'Copying';

  @override
  String get discoverJobStarting => 'Starting…';

  @override
  String get discoverJobStopping => 'Stopping…';

  @override
  String get discoverJobInCollection => 'In your collection';

  @override
  String get discoverJobOwned => 'Already yours';

  @override
  String get discoverJobOwnedSub => 'Your library has this song';

  @override
  String get discoverJobSkipped => 'Skipped · a file is already there';

  @override
  String discoverJobExistsSub(String path) {
    return 'A file is already at $path · nothing was overwritten';
  }

  @override
  String get discoverJobFailed => 'Copy failed';

  @override
  String get discoverJobFailedSub => 'The copy did not finish';

  @override
  String get discoverJobNothingCopiedLead => 'Nothing copied';

  @override
  String get discoverJobNothingCopied => 'nothing copied';

  @override
  String get discoverJobStopped => 'Stopped';

  @override
  String discoverJobStoppedQuota(String peer) {
    return '$peer\'s transfer limit stopped it';
  }

  @override
  String discoverJobStoppedBusy(String peer) {
    return '$peer is serving too many streams right now';
  }

  @override
  String discoverJobStoppedPeer(String peer) {
    return '$peer went away';
  }

  @override
  String discoverJobStoppedRefused(String peer) {
    return '$peer does not allow copies with your server\'s key';
  }

  @override
  String get discoverJobCancelledNothing => 'Stopped · nothing was copied';

  @override
  String discoverJobCancelledSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stopped · $count copied',
      one: 'Stopped · 1 copied',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobCancelledSub => 'You cancelled it';

  @override
  String get discoverJobNothingAll => 'You have it all';

  @override
  String discoverJobNothingFrom(String peer) {
    return 'Nothing to copy from $peer';
  }

  @override
  String get discoverJobOnlyGuest => 'Nothing of theirs to copy';

  @override
  String discoverJobOnlyGuestSub(String artist, String peer) {
    return '$artist only appears as a guest on $peer\'s albums';
  }

  @override
  String discoverJobFromOther(String peer) {
    return 'Copying from $peer';
  }

  @override
  String get discoverJobDone => 'Finished';

  @override
  String discoverJobCopiedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copied',
    );
    return '$_temp0';
  }

  @override
  String discoverJobOwnedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already yours',
    );
    return '$_temp0';
  }

  @override
  String discoverJobFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums failed',
      one: '1 album failed',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums left out',
      one: '1 album left out',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobRetry => 'Retry';

  @override
  String get discoverJobAddAgain => 'Add again';

  @override
  String get discoverJobAddToQueue => 'Add to queue';

  @override
  String get discoverMarkWaiting => 'waiting';

  @override
  String get discoverMarkCopying => 'copying…';

  @override
  String discoverMarkCopyingCount(int done, int total) {
    return 'copying $done of $total';
  }

  @override
  String get discoverMarkStopping => 'stopping…';

  @override
  String get discoverMarkInCollection => 'in your collection';

  @override
  String get discoverMarkAlreadyYours => 'already yours';

  @override
  String get discoverMarkStopped => 'stopped';

  @override
  String get discoverMarkRefused => 'refused';

  @override
  String get discoverMarkFailed => 'failed';

  @override
  String get discoverMarkSkipped => 'skipped';

  @override
  String discoverCopiesCopying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copying $count',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesLabel(String summary) {
    return 'Copies: $summary';
  }

  @override
  String get discoverCopiesTitle => 'Copies';

  @override
  String get discoverCopiesSectionCopying => 'Copying';

  @override
  String get discoverCopiesSectionAttention => 'Stopped or failed';

  @override
  String get discoverCopiesSectionFinished => 'Just finished';

  @override
  String get discoverCopiesClearFinished => 'Clear finished';

  @override
  String get discoverCopiesEmpty => 'Nothing copying';

  @override
  String get discoverCopiesOpenDiscover => 'Open Discover';

  @override
  String get discoverCopiesLoadFailed => 'Couldn\'t load your copies';

  @override
  String get discoverCopiesLoadFailedSub =>
      'Your server didn\'t answer. Copies keep running there.';

  @override
  String get discoverCopiesLoading => 'Loading your copies';

  @override
  String get discoverCopiesKindSong => 'Song';

  @override
  String get discoverCopiesKindAlbum => 'Album';

  @override
  String get discoverCopiesKindEvery => 'Every album';

  @override
  String get discoverCopiesKindMissing => 'What you\'re missing';

  @override
  String discoverCopiesFrom(String peer) {
    return 'from $peer';
  }

  @override
  String discoverCopiesEveryAlbumBy(String artist) {
    return 'Every album by $artist';
  }

  @override
  String discoverCopiesMissingOf(String artist) {
    return '$artist · albums you don\'t have';
  }

  @override
  String get discoverCopiesAlreadyFinished =>
      'Already finished · nothing to cancel';

  @override
  String get discoverCopiesCancelFailed => 'Couldn\'t cancel. Try again.';

  @override
  String get discoverCopiesDestChanged =>
      'Couldn\'t start: where files land changed — retry it from Keep a copy';

  @override
  String discoverToastCopying(String title, String peer) {
    return 'Copying $title from $peer';
  }

  @override
  String discoverToastCopyingEvery(String artist, String peer) {
    return 'Copying every album by $artist from $peer';
  }

  @override
  String discoverToastCopyingMissing(String artist, String peer) {
    return 'Copying the albums by $artist you don\'t have from $peer';
  }

  @override
  String get discoverToastAdded => 'Added to your collection';

  @override
  String get discoverToastAlreadyYours => 'Already in your library';

  @override
  String discoverToastFailed(String reason) {
    return 'Copy failed: $reason';
  }

  @override
  String discoverToastStopped(String reason) {
    return 'Stopped early: $reason';
  }

  @override
  String get discoverToastLinkFailed => 'Couldn\'t open that link';

  @override
  String discoverToastSaved(String path) {
    return 'Saved · copies land in $path';
  }

  @override
  String get discoverDestTitle => 'Where copies land';

  @override
  String get discoverDestTagDefault => 'library default';

  @override
  String get discoverDestTagYours => 'yours';

  @override
  String discoverDestLandsAt(String title) {
    return '$title lands at';
  }

  @override
  String get discoverDestFixLayout => 'Fix the layout to see where files land';

  @override
  String discoverDestPathTooLong(int max) {
    return 'This song\'s path would pass $max characters, more than the server takes';
  }

  @override
  String get discoverDestLibrary => 'Library';

  @override
  String get discoverDestLayout => 'Layout';

  @override
  String get discoverDestPresetArtistAlbum => 'Artist / Album';

  @override
  String get discoverDestPresetServer => 'Server / Artist / Album';

  @override
  String get discoverDestPresetServerFolders => 'Same folders as the server';

  @override
  String get discoverDestPresetLibrary => 'Library layout';

  @override
  String get discoverDestPresetCustom => 'Custom';

  @override
  String get discoverDestCustomSub => 'Type your own path';

  @override
  String get discoverDestCustomField => 'Custom layout';

  @override
  String discoverDestCustomHint(String example) {
    return 'e.g. From friends or $example';
  }

  @override
  String get discoverDestCustomHelp =>
      'Use / between folders. Variables sort copies by artist, album…; a plain name puts every copy in the same folder.';

  @override
  String get discoverDestCustomEmpty => 'Type a path to see where files land';

  @override
  String get discoverDestInsertArtist => 'Insert artist';

  @override
  String get discoverDestInsertAlbum => 'Insert album';

  @override
  String get discoverDestInsertYear => 'Insert year';

  @override
  String get discoverDestInsertGenre => 'Insert genre';

  @override
  String get discoverDestInsertAlbumArtist => 'Insert album artist';

  @override
  String get discoverDestInsertPeer => 'Insert server name';

  @override
  String get discoverDestInsertServerFolder => 'Insert server folder';

  @override
  String discoverDestErrUnknownVar(String name, String vars) {
    return 'Unknown variable $name. Use $vars.';
  }

  @override
  String discoverDestErrBraces(String example) {
    return 'A brace is out of place — variables are written like $example.';
  }

  @override
  String discoverDestErrBaseBraces(String folder) {
    return '“$folder” is a folder set on another device, but in a layout it reads as a variable. Rename it here, or choose a layout.';
  }

  @override
  String get discoverDestErrAbsolute =>
      'A layout can\'t start with / — it begins inside the library.';

  @override
  String get discoverDestErrTraversal => 'A path can\'t contain .. folders.';

  @override
  String get discoverDestErrEmpty =>
      'That makes no folder — add a name or a variable.';

  @override
  String get discoverDestErrHome => 'A path can\'t contain ~ or \$HOME.';

  @override
  String get discoverDestErrGeneric => 'That path can\'t be used.';

  @override
  String get discoverDestErrDrive =>
      'A path can\'t use a drive letter like C:.';

  @override
  String discoverDestErrTooLong(int max) {
    return 'A layout can be at most $max characters.';
  }

  @override
  String get discoverDestErrControl =>
      'A path can\'t contain tabs or other control characters.';

  @override
  String discoverDestMissing(String vars) {
    return 'No value for this song, so left out of the path: $vars';
  }

  @override
  String get discoverDestGenreSlot => 'genre';

  @override
  String get discoverDestArtistSlot => 'artist';

  @override
  String get discoverDestYearSlot => 'year';

  @override
  String get discoverDestServerFolderSlot => 'server folder';

  @override
  String get discoverDestAlbumArtistSlot => 'album artist';

  @override
  String discoverKeepSlotNote(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots come from each song\'s own tags, so these songs can land in more than one folder.',
      one:
          '$slots comes from each song\'s own tags, so these songs can land in more than one folder.',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteGenre(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots come from each song\'s own tags, so these songs can land in more than one folder (a song with none leaves that folder out).',
      one:
          '$slots comes from each song\'s own tags, so these songs can land in more than one folder (a song with none leaves that folder out).',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteSong(String slots) {
    return '$slots comes from the song\'s own tags (a song with none leaves that folder out).';
  }

  @override
  String discoverKeepSlotNoteServer(String server) {
    return '$server comes from where each song sits on the server, so these songs can land in more than one folder.';
  }

  @override
  String discoverKeepSlotNoteServerTags(
    int count,
    String slots,
    String server,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots come from each song\'s own tags and $server from where it sits on the server, so these songs can land in more than one folder.',
      one:
          '$slots comes from each song\'s own tags and $server from where it sits on the server, so these songs can land in more than one folder.',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteServerTagsGenre(
    int count,
    String slots,
    String server,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots come from each song\'s own tags and $server from where it sits on the server, so these songs can land in more than one folder (a song with none leaves that folder out).',
      one:
          '$slots comes from each song\'s own tags and $server from where it sits on the server, so these songs can land in more than one folder (a song with none leaves that folder out).',
    );
    return '$_temp0';
  }

  @override
  String get discoverDestUseDefault => 'Use the library default';

  @override
  String get discoverDestSaving => 'Saving…';

  @override
  String get discoverDestLoadFailed => 'Couldn\'t load where copies land';

  @override
  String get discoverDestLoading => 'Loading where copies land';

  @override
  String get discoverElsewhereExact => 'Exact pages';

  @override
  String get discoverElsewhereSearch => 'Search';

  @override
  String get discoverElsewhereMbRecording => 'MusicBrainz recording';

  @override
  String get discoverElsewhereMbReleaseGroup => 'MusicBrainz release group';

  @override
  String get discoverElsewhereMbIsrc => 'MusicBrainz ISRC';

  @override
  String get discoverElsewhereEmpty => 'No links for this song';

  @override
  String get discoverElsewhereEmptySub =>
      'It has no MusicBrainz ids, and no title or artist to search for.';

  @override
  String get discoverElsewhereFailed => 'Couldn\'t look up links right now';

  @override
  String get discoverElsewhereLoading => 'Looking up links';

  @override
  String get discoverElsewhereOpensOutside => 'Opens outside the app';

  @override
  String get visualizerMilkdropTitle => 'Milkdrop Visualizer';

  @override
  String get visualizerShadertoyTitle => 'ShaderToy Visualizer';

  @override
  String get realAudioSynthesizedNote =>
      'Without the permission, the visualizer runs on synthesized data instead.';

  @override
  String get realAudioDontAskAgain => 'Don\'t ask again';

  @override
  String get realAudioUseSynthesized => 'Use synthesized data';

  @override
  String get realAudioUseReal => 'Use real audio';

  @override
  String get queueSharePlaylist => 'Share playlist';

  @override
  String get autoDjStopShort => 'Stop';

  @override
  String get autoDjPlayFrom => 'Play from';

  @override
  String get autoDjAllServers => 'All servers';

  @override
  String autoDjServersTakingPart(int count, int total) {
    return '$count of $total';
  }

  @override
  String get autoDjQuickSettings => 'Auto DJ quick settings';

  @override
  String get autoDjAllSettings => 'All Auto DJ settings';

  @override
  String autoDjServerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers',
      one: '1 server',
    );
    return '$_temp0';
  }

  @override
  String get autoDjFirstSong => 'First song';

  @override
  String get autoDjFirstSongRandom => 'Random';

  @override
  String get autoDjFirstSongChoose => 'Choose';

  @override
  String autoDjPercent(int pct) {
    return '$pct%';
  }

  @override
  String get autoDjDrift => 'Drift';

  @override
  String get autoDjStayClose => 'Stay close';

  @override
  String get autoDjGenres => 'Genres';

  @override
  String get autoDjGenresOnly => 'Only';

  @override
  String get autoDjGenresSkip => 'Skip';

  @override
  String autoDjGenresSkipValue(String genres) {
    return 'Skip $genres';
  }

  @override
  String get autoDjRating => 'Rating';

  @override
  String autoDjRatingValue(String stars) {
    return '$stars★+';
  }

  @override
  String get autoDjAny => 'Any';

  @override
  String autoDjLengthOver(String min) {
    return '$min+';
  }

  @override
  String autoDjLengthUnder(String max) {
    return 'Under $max';
  }

  @override
  String autoDjLengthBetween(String min, String max) {
    return '$min–$max';
  }

  @override
  String get autoDjIncludeUnknown => 'Include unknown';

  @override
  String get autoDjLengthShortest => 'Shortest';

  @override
  String get autoDjLengthLongest => 'Longest';

  @override
  String get autoDjWheelHours => 'hr';

  @override
  String get autoDjTempo => 'Beat matching';

  @override
  String get autoDjSkipWords => 'Skip words';

  @override
  String get autoDjBatch => 'Batch';

  @override
  String get autoDjVaries => 'Varies';

  @override
  String autoDjMax(int count) {
    return '$count max';
  }

  @override
  String autoDjNeedsServer(String version) {
    return 'Needs server $version+';
  }

  @override
  String get autoDjDiscoveryOff => 'Discovery off';

  @override
  String get autoDjStillScanning => 'Still scanning';

  @override
  String get autoDjTooStrict => 'Too strict';

  @override
  String get autoDjNotOnPeers => 'Not on peers';

  @override
  String get autoDjNoMoodData => 'No mood data';

  @override
  String get autoDjOtherModel => 'Different audio model';

  @override
  String get autoDjUnreachable => 'Unreachable';

  @override
  String get autoDjRemember => 'Remember';

  @override
  String get autoDjGenresNone => 'No genres';

  @override
  String get autoDjNoMatches => 'No matches';

  @override
  String get autoDjRecentlyPlayed => 'Recently played';

  @override
  String get autoDjFirstSongRecent => 'Recently played';

  @override
  String get autoDjFilters => 'Filters';

  @override
  String get autoDjMatch => 'Match';

  @override
  String get autoDjLearnFromSkips => 'Learn from skips';

  @override
  String get autoDjLearnFromSkipsHint =>
      'Skipping a song will prevent similar songs from being selected';

  @override
  String get autoDjNeedsNewerServer => 'Needs a newer server';

  @override
  String get autoDjSeeds => 'Seeds';

  @override
  String get autoDjSeedsDriftHint =>
      'Songs are rotated out regularly. Pin a song to keep it from being removed.';

  @override
  String get autoDjSeedsStayCloseHint =>
      'All songs are now pinned. No new songs will be added.';

  @override
  String get autoDjMoreLike => 'More like';

  @override
  String get autoDjLessLike => 'Less like';

  @override
  String get autoDjAddSong => 'Add song';

  @override
  String get autoDjAddSongFromLibrary => 'Pick a song from the library';

  @override
  String get autoDjSeedPickBannerMore =>
      'Pick a song for More like — tap a track anywhere in the library';

  @override
  String get autoDjSeedPickBannerLess =>
      'Pick a song for Less like — tap a track anywhere in the library';

  @override
  String get autoDjUpNext => 'Up next';

  @override
  String get autoDjMoreLikeThis => 'More like this';

  @override
  String get autoDjLessLikeThis => 'Less like this';

  @override
  String autoDjSeedPin(String title) {
    return 'Pin $title';
  }

  @override
  String autoDjSeedMenu(String title) {
    return '$title options';
  }

  @override
  String get autoDjSonicMatch => 'Sonic similarity match';

  @override
  String get autoDjSearchSongs => 'Search songs';

  @override
  String get autoDjSeedMode => 'Drift or stay close';

  @override
  String get autoDjClearPinsOnQueueClear =>
      'Clear pins when the queue is cleared';

  @override
  String get autoDjSkipped => 'Skipped';

  @override
  String get browseLoadFailed =>
      'Couldn\'t load this from the server. Check the connection and try again.';

  @override
  String get settingsSectionVisualizer => 'Visualizer';

  @override
  String get settingsOfflineQueueFooter =>
      'Queue downloads only. Songs you download yourself always stay.';

  @override
  String settingsAutoDownloadCapValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '$count song',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoDownloadCapHint => '0 = no limit';

  @override
  String get settingsStartupRecentHint => 'Recently added';

  @override
  String settingsLetterStripValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count+ items',
      zero: 'Always',
    );
    return '$_temp0';
  }

  @override
  String get settingsLetterStripHint =>
      'On A–Z lists. Shorter lists wrap long names instead.';

  @override
  String get settingsHistoryFooter =>
      'Servers scrobble to Last.fm only if you linked an account there.';

  @override
  String get settingsHistoryEmpty => 'Empty';

  @override
  String get settingsHistoryOffTitle => 'Stop recording plays?';

  @override
  String settingsHistoryOffBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This deletes this phone\'s listening history, including $count plays not synced yet. Servers keep theirs.',
      one:
          'This deletes this phone\'s listening history, including $count play not synced yet. Servers keep theirs.',
      zero:
          'This deletes this phone\'s listening history. Servers keep theirs.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryOffConfirm => 'Turn off';

  @override
  String get settingsHistoryClearTitle => 'Clear history?';

  @override
  String get settingsResetTitle => 'Reset settings?';

  @override
  String get settingsResetBody =>
      'Also resets Equalizer, Transcoding and a few options outside Settings. Servers, downloads, listening history and saved presets stay.';

  @override
  String get settingsResetBodyIos =>
      'Also resets Transcoding and a few options outside Settings. Servers, downloads and listening history stay.';

  @override
  String get ytdlTitle => 'Add from YouTube';

  @override
  String ytdlHomeAdding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adding $count',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
    );
    return '$_temp0';
  }

  @override
  String get ytdlPasteHint => 'Paste a YouTube link';

  @override
  String get ytdlPasteFromClipboard => 'Paste from clipboard';

  @override
  String ytdlLandsIn(String path) {
    return 'Lands in $path';
  }

  @override
  String get ytdlLimits =>
      'One video per link · the server stops at 500 MB or after an hour · no live streams or playlists';

  @override
  String get ytdlEmptyTitle => 'Paste a link to add a song to your library.';

  @override
  String get ytdlEmptyWebApp =>
      'Songs added from the web app show up here too.';

  @override
  String ytdlLinkShortSent(String link) {
    return 'Short link: sent as $link';
  }

  @override
  String ytdlLinkSentAs(String link) {
    return 'Sent as $link';
  }

  @override
  String get ytdlLinkNotYoutube =>
      'That\'s not a YouTube link. Paste one from youtube.com or youtu.be.';

  @override
  String get ytdlLinkPlaylist =>
      'That\'s a playlist. Open one video in it and copy that link.';

  @override
  String get ytdlLinkInPlaylist => 'Just this video, not the playlist.';

  @override
  String get ytdlLinkLive =>
      'Live streams can\'t be saved. If this one has ended, it may still work.';

  @override
  String get ytdlLinkLiveOlder =>
      'This server doesn\'t stop live streams. Add this only if the stream has ended.';

  @override
  String get ytdlLookupReading => 'Reading the video…';

  @override
  String get ytdlLookupSlow => 'Still looking — YouTube can be slow.';

  @override
  String get ytdlLookupEnterYourself => 'Enter details yourself';

  @override
  String get ytdlLookupFailed =>
      'Couldn\'t read this video\'s details. It may be private, age-restricted or blocked for the server.';

  @override
  String get ytdlLookupTimedOut =>
      'The server took too long — it may still be setting up its downloader. Try again in a minute.';

  @override
  String get ytdlLookupEnterDetails => 'Enter details';

  @override
  String get ytdlLookupNoTags =>
      'No tags yet, so it goes into the library\'s top folder.';

  @override
  String get ytdlLookupFailedUsingYours =>
      'Couldn\'t read this video\'s details · Your details will be used.';

  @override
  String get ytdlLateFound => 'Details found for this video';

  @override
  String get ytdlLateUseThem => 'Use them';

  @override
  String get ytdlLateEditsStay => 'Your edits stay.';

  @override
  String get ytdlOffline =>
      'You\'re offline — the lookup runs when you\'re back.';

  @override
  String get ytdlYtdlpMissing =>
      'This server can\'t download from YouTube yet. Ask its admin to set up yt-dlp.';

  @override
  String get ytdlCardNoAlbum => 'No album';

  @override
  String get ytdlSourceMusic => 'Tags from YouTube Music';

  @override
  String get ytdlSourceSplit => 'Artist and title from the video title';

  @override
  String get ytdlSourceSplitAgrees =>
      'Artist and title from the video title · matches the artist YouTube lists';

  @override
  String get ytdlSourceChannel => 'Artist may be the channel name — check it';

  @override
  String ytdlCleanedFrom(String title) {
    return 'Cleaned from “$title”';
  }

  @override
  String get ytdlUndoAll => 'Undo all';

  @override
  String get ytdlEditTags => 'Edit tags';

  @override
  String get ytdlFieldTitle => 'Title';

  @override
  String get ytdlHelpMusic => 'From YouTube Music';

  @override
  String get ytdlHelpVideoTitle => 'From the video title';

  @override
  String get ytdlHelpVideoTitleCleaned => 'From the video title, cleaned';

  @override
  String get ytdlHelpYoutubeArtist => 'From YouTube\'s artist field';

  @override
  String get ytdlHelpYoutubeArtistCheck =>
      'From YouTube\'s artist field — check it';

  @override
  String ytdlHelpYoutubeArtistStripped(String removed) {
    return 'From YouTube\'s artist field, “$removed” removed — check it';
  }

  @override
  String get ytdlHelpEdited => 'Edited';

  @override
  String get ytdlBlankTitle => 'Blank: the file gets the video\'s own title.';

  @override
  String get ytdlBlankArtistMusic =>
      'Blank: the file keeps YouTube Music\'s artist.';

  @override
  String ytdlBlankArtistGuess(String name) {
    return 'Blank: the file gets YouTube\'s own artist guess, often the raw channel name (here “$name”).';
  }

  @override
  String get ytdlBlankArtistGuessUnnamed =>
      'Blank: the file gets YouTube\'s own artist guess, often the raw channel name.';

  @override
  String get ytdlBlankAlbumSingle => 'Leave blank for a single';

  @override
  String get ytdlBlankAlbumKeeps => 'Blank keeps YouTube\'s album tag';

  @override
  String get ytdlBlankYear => 'Blank: the file gets YouTube\'s upload year.';

  @override
  String get ytdlYearInvalid => 'A year is 4 digits, like 2001';

  @override
  String ytdlRestoreSplit(String separator) {
    return 'Split at $separator';
  }

  @override
  String ytdlOrYoutubeArtist(String name) {
    return 'Or YouTube\'s artist: $name';
  }

  @override
  String get ytdlSwap => 'Swap artist and title';

  @override
  String get ytdlSavesTo => 'Saves to';

  @override
  String get ytdlSavesHere => 'Saves here';

  @override
  String get ytdlNewTag => 'new';

  @override
  String get ytdlSampleFile => 'file';

  @override
  String get ytdlSampleFileStem => 'Video_title';

  @override
  String ytdlFileAbout(String name) {
    return 'about $name';
  }

  @override
  String ytdlFileAboutLettersDropped(String name) {
    return 'about $name · letters outside A–Z are dropped from file names';
  }

  @override
  String get ytdlCheckFailed => 'Couldn\'t check this folder';

  @override
  String get ytdlJustThisSong => 'Just this song';

  @override
  String get ytdlUndo => 'Undo';

  @override
  String ytdlClash(String name) {
    return 'Something like “$name” looks to be in this folder already. The server won\'t replace it, so this would likely fail.';
  }

  @override
  String get ytdlClashChangeFormat =>
      'Change format — a different format makes a different file';

  @override
  String ytdlClashOlder(String name) {
    return 'A file named “$name” is already in this folder. This server would re-tag that file instead of adding a new one.';
  }

  @override
  String get ytdlChangeFormat => 'Change format';

  @override
  String get ytdlAddToLibrary => 'Add to library';

  @override
  String get ytdlAddHere => 'Add here';

  @override
  String get ytdlAddAnyway => 'Add anyway';

  @override
  String get ytdlAlreadyAdding => 'Already adding to this folder';

  @override
  String get ytdlFormatMenuTitle => 'Best audio the video has, saved as';

  @override
  String ytdlFormatRemembered(String server) {
    return 'Remembered for $server';
  }

  @override
  String get ytdlFormatMp3Help => 'Plays everywhere';

  @override
  String get ytdlFormatM4aHelp => 'Good for Apple devices';

  @override
  String get ytdlFormatOpusHelp => 'Usually YouTube\'s own audio, no re-encode';

  @override
  String get ytdlFormatFlacHelp => 'Bigger, not better than the video\'s sound';

  @override
  String get ytdlFormatWavHelp => 'Biggest, no cover art';

  @override
  String get ytdlErrFfmpeg =>
      'The server can\'t convert audio right now. Try again later, or ask its admin.';

  @override
  String get ytdlErrUploadsOff =>
      'Your account can\'t add files to this server.';

  @override
  String ytdlErrLibraryGone(String library) {
    return 'You can\'t add files to “$library” any more. Pick another library.';
  }

  @override
  String ytdlErrLibraryGoneSheet(String library) {
    return 'You can\'t add files to “$library” any more.';
  }

  @override
  String get ytdlErrNoRoute => 'This server doesn\'t offer YouTube downloads.';

  @override
  String ytdlErrFormatOff(String format) {
    return 'This server doesn\'t save $format any more';
  }

  @override
  String get ytdlErrPickAnother => 'pick another';

  @override
  String get ytdlErrBadRequest =>
      'Something about this link didn\'t suit the server. Try again.';

  @override
  String get ytdlErrServer => 'Something went wrong on the server.';

  @override
  String ytdlErrOther(String message) {
    return 'The server said: “$message”';
  }

  @override
  String ytdlErrMkdir(String folder) {
    return 'Couldn\'t make the folder “$folder”.';
  }

  @override
  String get ytdlSectionAdding => 'Adding';

  @override
  String get ytdlSectionAddingNote =>
      'Runs on the server · can\'t be stopped from the app';

  @override
  String get ytdlSectionNeedsLook => 'Needs a look';

  @override
  String get ytdlSectionAdded => 'Added';

  @override
  String ytdlRowAdding(int minutes, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Adding · $minutes min · $format',
    );
    return '$_temp0';
  }

  @override
  String get ytdlRowStartUnsure => 'Starting… the server hasn\'t answered yet';

  @override
  String get ytdlRowNotSureStarted => 'Not sure it started';

  @override
  String get ytdlRowNotFound => 'Not found on the server';

  @override
  String get ytdlRowClash =>
      'Failed · a file with this name looks to be there already. Nothing was replaced.';

  @override
  String get ytdlRowFailed =>
      'Failed · the server didn\'t say why. Common causes: a live stream, YouTube refusing the server, 500 MB, or an hour.';

  @override
  String get ytdlRowFailedOlder =>
      'Failed · the server didn\'t say why. YouTube may have refused the server.';

  @override
  String get ytdlRowNotSureFinished =>
      'Not sure it finished · it ended while the app was away and the server has no record of it';

  @override
  String get ytdlRowWaiting => 'Waiting for connection';

  @override
  String get ytdlRowFileMissing => 'File missing';

  @override
  String get ytdlRowHide => 'Hide from this list';

  @override
  String get ytdlRowChangeFormatRetry => 'Change format and retry';

  @override
  String get ytdlRowShowFolder => 'Show folder';

  @override
  String get ytdlRowShowInFolder => 'Show in folder';

  @override
  String get ytdlShowEarlier => 'Show earlier';

  @override
  String get ytdlWhereTitle => 'Where new songs land';

  @override
  String ytdlWhereSub(String server) {
    return 'Kept on this phone for $server · Discover copies keep their own setting.';
  }

  @override
  String ytdlWhereLandsAt(String title) {
    return '“$title” lands at';
  }

  @override
  String get ytdlWhereLandsAtSample => 'A song lands at';

  @override
  String get ytdlWhereSampleNote =>
      'Shown with sample words until you paste a link.';

  @override
  String ytdlWhereFileNote(String title) {
    return 'The file name comes from the video title; your library shows “$title”.';
  }

  @override
  String ytdlWhereAlwaysEmpty(String vars) {
    return 'Always empty for YouTube songs, so left out: $vars';
  }

  @override
  String get ytdlWhereSetByDiscover => 'Set by Discover';

  @override
  String get ytdlLayoutTop => 'Top of the library';

  @override
  String get ytdlLayoutTopSub => 'No folders';

  @override
  String get ytdlLayoutDiscover => 'Same as Discover';

  @override
  String get ytdlWhereUseForSong => 'Use for this song';

  @override
  String get ytdlWhereNoMkdir =>
      'Your account can\'t make folders, so only folders that already exist work. Top of the library always does.';

  @override
  String get ytdlCustomHelp =>
      'Use / between folders. There\'s no TITLE — the file name always comes from the video title.';

  @override
  String ytdlErrNeverVar(String name, String vars) {
    return '$name is always empty for YouTube songs. Use $vars.';
  }

  @override
  String get ytdlErrBadChars =>
      'A folder name can\'t contain : * ? \" < > or |.';

  @override
  String ytdlTrapEmpty(String folder) {
    return 'Nothing to fill this folder, so it\'s named “$folder”. Add an album and year, or pick another layout.';
  }

  @override
  String ytdlTrapNoYear(String folder) {
    return 'No year for this song, so the folder reads “$folder”. The file still gets YouTube\'s upload year as its tag.';
  }

  @override
  String ytdlTrapOther(String folder) {
    return 'A tag is empty, so the folder reads “$folder”. Fill in the tags, or pick another layout.';
  }

  @override
  String get ytdlTrapAddYear => 'Add a year';

  @override
  String ytdlNoMkdirNew(String folder) {
    return '“$folder” doesn\'t exist yet and your account can\'t make folders.';
  }

  @override
  String get ytdlNoMkdirUnchecked =>
      'Your account can\'t make folders and this folder couldn\'t be checked.';

  @override
  String ytdlSaveToInstead(String path) {
    return 'Save to $path instead';
  }

  @override
  String get ytdlChooseFolderLink => 'Choose a folder…';

  @override
  String get ytdlChooseTitle => 'Choose a folder';

  @override
  String get ytdlChooseSub =>
      'Your account can\'t make folders, so pick one that already exists.';

  @override
  String get ytdlChooseEmpty => 'No folders here.';

  @override
  String get ytdlExplorerEntry => 'Add from YouTube here';

  @override
  String ytdlSheetInto(String path) {
    return 'Into $path';
  }

  @override
  String get ytdlSortSubfolders => 'Sort into subfolders…';

  @override
  String get ytdlSubfoldersTitle => 'Sort into subfolders';

  @override
  String get ytdlSubfoldersHere => 'The folder you\'re in';

  @override
  String get ytdlSubfoldersRightHere => 'Right here';

  @override
  String get ytdlSubfoldersNone => 'No subfolders';

  @override
  String ytdlSubfoldersNew(int count, String folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new folders will be made: $folders',
      one: '$count new folder will be made: $folders',
    );
    return '$_temp0';
  }

  @override
  String ytdlStripAdding(String title) {
    return 'Adding “$title”…';
  }

  @override
  String ytdlStripAddingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adding $count videos…',
      one: 'Adding $count video…',
    );
    return '$_temp0';
  }

  @override
  String get ytdlStripSeeAll => 'See all';

  @override
  String get ytdlStripDetails => 'Details';

  @override
  String ytdlToastAdded(String title, String path) {
    return 'Added “$title” to $path';
  }

  @override
  String ytdlCouldntAdd(String title) {
    return 'Couldn\'t add “$title”';
  }

  @override
  String ytdlToastSaved(String path) {
    return 'Saved · new songs land in $path';
  }

  @override
  String get ytdlToastHidden => 'Hidden. The server keeps going.';

  @override
  String get ytdlA11yLinkField => 'YouTube link';

  @override
  String get ytdlA11yClearLink => 'Clear link';

  @override
  String ytdlA11yFormat(String format) {
    return 'Format, $format';
  }

  @override
  String ytdlA11yPutBack(String fragment) {
    return 'Put back $fragment';
  }

  @override
  String get ytdlA11yUndoSplit => 'Undo the split at the dash';

  @override
  String get ytdlA11yUndoSplitColon => 'Undo the split at the colon';

  @override
  String ytdlA11yMoreFor(String title) {
    return 'More for $title';
  }

  @override
  String get ytdlA11yAdding => 'Adding';

  @override
  String get ytdlA11yNewFolder => 'a new folder';

  @override
  String ytdlCrumbThen(String previous, String next) {
    return '$previous, then $next';
  }

  @override
  String ytdlCrumbNew(String folder) {
    return '$folder, a new folder';
  }

  @override
  String ytdlCrumbFile(String path, String file) {
    return '$path, file $file';
  }

  @override
  String get ytdlCrumbEmptyBrackets => 'empty brackets';

  @override
  String ytdlCrumbWithEmptyBrackets(String folder) {
    return '$folder with empty brackets';
  }

  @override
  String ytdlA11yVarUsed(String name) {
    return '$name, used';
  }

  @override
  String get ytdlA11yInsertVariable => 'Insert a variable';

  @override
  String get ytdlA11yLocked => 'Locked';

  @override
  String get ytdlA11yFolderPath => 'Folder path';

  @override
  String ytdlA11yUpTo(String folder) {
    return 'Up to $folder';
  }

  @override
  String get ytdlA11yCover => 'Cover';

  @override
  String ytdlSummaryBy(String title, String artist) {
    return '$title, by $artist';
  }

  @override
  String ytdlSummaryAlbum(String album) {
    return 'album $album';
  }

  @override
  String get ytdlSummaryNoAlbum => 'no album';

  @override
  String ytdlSummary(String details, String source, String path) {
    return '$details. $source. Saves to $path.';
  }

  @override
  String get ytdlErrAddOffline =>
      'You\'re offline — try again when you\'re back.';

  @override
  String get ytdlHelpVideoRelease => 'From the video\'s release date';

  @override
  String get ytdlChooseLoading => 'Loading folders';

  @override
  String get ytdlRowNoConnection =>
      'Didn\'t start · the phone couldn\'t reach the server';

  @override
  String ytdlServerUnreachable(String server) {
    return 'Can\'t reach $server. Check that it\'s running, then try again.';
  }

  @override
  String ytdlErrAddUnreachable(String server) {
    return 'Can\'t reach $server — check that it\'s running, then try again.';
  }

  @override
  String get browseKeepButton => 'Keep a copy…';

  @override
  String browseKeepOfItem(String name) {
    return 'Keep a copy of $name…';
  }

  @override
  String browseKeepOfFolder(String name) {
    return 'Keep a copy of the folder $name…';
  }

  @override
  String browseKeepOfArtist(String artist) {
    return 'Keep a copy of albums by $artist…';
  }

  @override
  String browseKeepTakes(int count, String artist) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Takes the $count albums credited to $artist',
      one: 'Takes the $count album credited to $artist',
    );
    return '$_temp0';
  }

  @override
  String browseKeepStateAria(String name, String state) {
    return '$name: $state. Open the copy';
  }

  @override
  String browseKeepStateIntoAria(String name, String state, String path) {
    return '$name: $state, into $path. Open the copy';
  }

  @override
  String browseKeepStatePlainAria(String name, String state) {
    return '$name: $state';
  }

  @override
  String browseKeepCopyingOf(String name) {
    return 'Copying $name';
  }

  @override
  String browseKeepCopyingOfCount(String name, int done, int total) {
    return 'Copying $name · $done of $total';
  }

  @override
  String get browseKeepPillWaiting => 'Waiting';

  @override
  String browseKeepPillCopyingCount(int done, int total) {
    return 'Copying $done of $total';
  }

  @override
  String get browseKeepPillSkipped => 'Skipped';

  @override
  String get browseKeepPillRefused => 'Refused';

  @override
  String get browseKeepHoldHint => 'Long-press a song to keep a copy';

  @override
  String browserMoreActionsFor(String title) {
    return 'More actions for $title';
  }

  @override
  String browserMoreForFolder(String name) {
    return 'More for the folder $name';
  }

  @override
  String queueRowGripLabel(String title) {
    return 'Actions for $title, or hold to reorder';
  }

  @override
  String get queuePlayNext => 'Play next';

  @override
  String queuePlaysNext(String title) {
    return '$title plays next';
  }

  @override
  String get queueRemoveFromQueue => 'Remove from queue';

  @override
  String queueRemovedSong(String title) {
    return 'Removed $title';
  }

  @override
  String get queueUndo => 'Undo';

  @override
  String get queueHoldHint =>
      'Hold a song for its options. Swipe it away to remove it.';

  @override
  String get discoverToastView => 'View';

  @override
  String get discoverKeepFolder => 'Folder';

  @override
  String discoverKeepFolderAria(String name) {
    return 'Folder: $name and everything in it';
  }

  @override
  String discoverKeepFolderAriaCount(int count, String name) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Folder: $name, $countString songs',
      one: 'Folder: $name, $countString song',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepLanding => 'Where it lands';

  @override
  String discoverKeepLandingMirror(String peer) {
    return 'As on $peer';
  }

  @override
  String get discoverKeepLandingFolder => 'Into a folder…';

  @override
  String get discoverKeepLandingTags => 'By your layout';

  @override
  String discoverKeepMoreFiles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $countString more songs',
      one: 'and $countString more song',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepAddFolder(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add folder · $countString songs',
      one: 'Add folder · $countString song',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepAddFolderUncounted => 'Add folder';

  @override
  String discoverKeepFolderCap(int cap) {
    final intl.NumberFormat capNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String capString = capNumberFormat.format(cap);

    return 'More than $capString songs: keep its folders one at a time';
  }

  @override
  String discoverKeepFilesLeftOut(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files left out',
      one: '$countString file left out',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepLeftOutOne(String album) {
    return 'Leaves out $album';
  }

  @override
  String discoverKeepLeftOutMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leaves out $count albums',
      one: 'Leaves out $count album',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepNoArtistCopyHere(String artist) {
    return '$artist has no albums of their own here';
  }

  @override
  String discoverKeepFoldersIn(String name) {
    return 'Folders in $name';
  }

  @override
  String discoverKeepUpTo(String name) {
    return 'Up to $name';
  }

  @override
  String discoverKeepShowAllFolders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show all $countString folders',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepNewFolder => 'New folder…';

  @override
  String get discoverKeepLookingUp => 'Looking up…';

  @override
  String get discoverKeepFolderBraces => 'Folder names can\'t contain braces';

  @override
  String discoverKeepInto(String path) {
    return 'Into $path';
  }

  @override
  String discoverKeepIn(String path) {
    return 'In $path';
  }

  @override
  String get discoverSheetPlayFolder => 'Play folder';

  @override
  String get discoverCopiesKindFolder => 'Folder';

  @override
  String get discoverCopiesShowInLibrary => 'Show in your library';

  @override
  String discoverCopiesShowFailed(String folder) {
    return 'Couldn\'t open $folder on your server';
  }

  @override
  String discoverSheetFolderSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString songs',
      one: '$countString song',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepFilesAria(int count, String files) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files: $files',
      one: '$countString file: $files',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadPinned => 'Staying on this song';

  @override
  String discoverLeadMatchTo(int percent, String seed) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% match to “$seed”';
  }

  @override
  String discoverLeadMatch(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% match';
  }

  @override
  String get discoverLeadCopyTitle => 'Copy title';

  @override
  String get discoverLeadPreviewLabel => '30-second preview';

  @override
  String get discoverLeadPreviewTap => 'Tap to hear 30 seconds';

  @override
  String get discoverLeadPreviewLookingUp => 'Looking up…';

  @override
  String get discoverLeadPreviewNone => 'No preview found';

  @override
  String get discoverLeadPreviewBusy => 'Busy — try again in a minute';

  @override
  String get discoverLeadPreviewUnavailable => 'Unavailable right now';

  @override
  String discoverLeadPreviewProgress(String position, String length) {
    return '$position of $length';
  }

  @override
  String discoverLeadPreviewPlayA11y(String provider) {
    return 'Play the $provider preview';
  }

  @override
  String discoverLeadPreviewStopA11y(String provider) {
    return 'Stop the $provider preview';
  }

  @override
  String discoverLeadPreviewOpenIn(String service) {
    return 'Open in $service';
  }

  @override
  String discoverLeadMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'match $percentString%';
  }

  @override
  String discoverLeadLooseMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'loose match $percentString%';
  }

  @override
  String discoverLeadYtIdle(String query) {
    return 'Finds the closest upload for “$query” · nothing is added yet';
  }

  @override
  String get discoverLeadYtSearch => 'Search YouTube';

  @override
  String get discoverLeadYtSearchingTag => 'Searching';

  @override
  String discoverLeadYtAsking(String query) {
    return 'Asking YouTube for “$query”…';
  }

  @override
  String get discoverLeadYtStopWaiting => 'Stop waiting';

  @override
  String get discoverLeadYtSlowHint =>
      'YouTube can take a minute. You can close this — the server keeps searching and remembers the answer for a few hours.';

  @override
  String discoverLeadYtFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString uploads found · pick one',
      one: '$countString upload found',
    );
    return '$_temp0';
  }

  @override
  String discoverLeadYtMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString more',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtFewer => 'Fewer';

  @override
  String get discoverLeadYtUploadsA11y => 'YouTube uploads';

  @override
  String get discoverLeadYtOpenOnYoutube => 'Open on YouTube';

  @override
  String get discoverLeadYtAddThis => 'Add this one';

  @override
  String get discoverLeadYtOnlyPick => 'Only the upload you pick is added.';

  @override
  String discoverLeadYtNothing(String query) {
    return 'YouTube has nothing close to “$query”';
  }

  @override
  String get discoverLeadYtSearchAgain => 'Search again';

  @override
  String get discoverLeadYtBusy =>
      'YouTube is busy on this server — try again in a minute.';

  @override
  String get discoverLeadYtCouldnt => 'Couldn\'t search YouTube right now.';

  @override
  String get discoverLeadYtTimedOut =>
      'YouTube didn\'t answer in time. The server may still finish — search again in a minute.';

  @override
  String get discoverLeadYtSomeoneElse =>
      'Someone else on this server is adding this right now — try again in a moment.';

  @override
  String discoverLeadYtQueueFull(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You have $countString waiting or running — let some finish first.',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtQueueFullNoCount =>
      'Too many waiting — let some finish first.';

  @override
  String get discoverLeadYtStartFailed => 'Couldn\'t start this. Try again.';

  @override
  String get discoverLeadYtAlreadyAdding =>
      'Already adding another upload of this song.';

  @override
  String get discoverLeadAddOff =>
      'Adding songs was just turned off for your account.';

  @override
  String get discoverLeadOptionOff =>
      'That option was just switched off on this server.';

  @override
  String get discoverJobYtChecking => 'Checking the upload';

  @override
  String get discoverJobYtSearching => 'Searching YouTube';

  @override
  String get discoverJobYtFetching => 'Fetching from YouTube';

  @override
  String discoverJobYtFetchingPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Fetching from YouTube · $percentString%';
  }

  @override
  String get discoverJobYtTagging => 'Tagging';

  @override
  String get discoverJobYtFiling => 'Putting it in your library';

  @override
  String discoverJobYtFromChannel(String channel) {
    return 'from $channel';
  }

  @override
  String get discoverJobAddFailed => 'Couldn\'t add';

  @override
  String get discoverJobYtCancelled => 'Stopped · nothing was added';

  @override
  String get discoverJobYtChooseAnother => 'Choose another';

  @override
  String get discoverJobYtErrBroken =>
      'YouTube isn\'t working on this server right now.';

  @override
  String discoverJobYtErrNotClose(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Nothing on YouTube was close enough (best match $percentString%).';
  }

  @override
  String discoverJobYtErrNoResults(String query) {
    return 'YouTube found nothing for “$query”.';
  }

  @override
  String get discoverJobYtErrLive =>
      'That upload is a live stream — pick another.';

  @override
  String discoverJobYtErrTooBig(int size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return 'That upload is bigger than this server allows ($sizeString MB).';
  }

  @override
  String get discoverJobYtErrTooBigNoSize =>
      'That upload is bigger than this server allows.';

  @override
  String get discoverJobYtErrUnreadable =>
      'That upload couldn\'t be read — pick another.';

  @override
  String get discoverJobYtErrTooLong =>
      'It took longer than 30 minutes and was stopped.';

  @override
  String get discoverJobYtErrRefused =>
      'YouTube wouldn\'t hand it over — try again later.';

  @override
  String get discoverJobYtErrNoTitle =>
      'This song has no artist or title to search for.';

  @override
  String get discoverJobYtErrNoLibrary =>
      'There\'s no library you can add files to.';

  @override
  String get discoverJobYtErrLayout =>
      'Your folder layout can\'t place this song.';

  @override
  String get discoverJobYtErrAccountGone =>
      'The account that asked for this no longer exists.';

  @override
  String get discoverJobYtErrOther => 'Something went wrong.';

  @override
  String discoverToastAddingYt(String title) {
    return 'Adding $title from YouTube';
  }

  @override
  String discoverToastAddFailedYt(String reason) {
    return 'Couldn\'t add from YouTube: $reason';
  }

  @override
  String get discoverCopiesDestChangedYt =>
      'Couldn\'t start: where files land changed — open the song and add again';

  @override
  String get discoverLeadYtChangeHint => 'Change where added songs go';

  @override
  String get discoverCopiesDestChangedYtMoved =>
      'Couldn\'t start: where files land changed';

  @override
  String get discoverCopiesAddThere => 'Add there';

  @override
  String get peerRecsTitle => 'Peer Recommendations';

  @override
  String get peerRecsAll => 'All';

  @override
  String get peerRecsAdding => 'Adding…';

  @override
  String get peerRecsNoRoom => 'No room';

  @override
  String get peerRecsNoPeers => 'No peers yet';

  @override
  String get peerRecsNothingNew => 'Nothing new';

  @override
  String get peerRecsPreviewAll => 'Preview all';

  @override
  String get peerRecsCopyList => 'Copy list';

  @override
  String get peerRecsCopied => 'Copied';

  @override
  String get peerRecsNoPreview => 'No preview';

  @override
  String get peerRecsPeers => 'Peers';

  @override
  String get peerRecsOffline => 'offline';

  @override
  String peerRecsAddPeer(String name) {
    return 'Add $name';
  }

  @override
  String peerRecsPreviewTrack(String title) {
    return 'Preview $title';
  }

  @override
  String peerRecsPauseTrack(String title) {
    return 'Pause preview of $title';
  }

  @override
  String get peerRecsNextPreview => 'Next preview';

  @override
  String get queueSavePlaylist => 'Save playlist';

  @override
  String get queueSaveEmptyBody => 'Add songs to the queue before saving it.';

  @override
  String get queueSaveBlockedTitle => 'Can\'t save this queue';

  @override
  String get queueSaveLocalOnlyBody =>
      'The queue contains songs that are only on this device (not on any server). A playlist is saved on a server, so every song in the queue has to come from a single server.';

  @override
  String queueSaveMultiServerBody(int count, String names) {
    return 'The queue mixes songs from $count servers ($names). A playlist is saved on one server, so every song has to come from a single server.';
  }

  @override
  String queueSaveServerGoneBody(String name) {
    return 'The server \"$name\" is no longer in your server list. Re-add it to save its queue.';
  }

  @override
  String get queueSaveFederatedBody =>
      'Songs from a connected server can\'t go in a playlist — playlists stay on your own server.';

  @override
  String queueSaveReplaceTitle(String name) {
    return 'Replace \"$name\"?';
  }

  @override
  String queueSaveReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its songs will be replaced with the $count songs in the queue.',
      one: 'Its songs will be replaced with the 1 song in the queue.',
    );
    return '$_temp0';
  }

  @override
  String get queueSaveReplace => 'Replace';

  @override
  String queueSavedAs(String name) {
    return 'Saved the queue as $name';
  }

  @override
  String get queueSaveFailed => 'Couldn\'t save the playlist.';

  @override
  String get playlistRemoveSong => 'Remove from playlist';

  @override
  String playlistRemoved(String playlist) {
    return 'Removed from \"$playlist\"';
  }

  @override
  String get playlistRemoveFailed =>
      'The song couldn\'t be removed. Try again.';

  @override
  String get playlistReorder => 'Reorder playlist';

  @override
  String get playlistReorderHint =>
      'Drag a song by its handle to move it. Nothing changes on the server until you save.';

  @override
  String get playlistReorderSaved => 'New order saved';

  @override
  String get playlistReorderChanged =>
      'The playlist changed on the server, so the new order wasn\'t saved. It now shows what the server has — try again.';

  @override
  String get playlistReorderFailed =>
      'Couldn\'t save the new order. Your moves are still here; tap Save to try again.';

  @override
  String get playlistReorderDiscard => 'Discard the new order?';

  @override
  String get playlistReorderDiscardAction => 'Discard';

  @override
  String get playlistReorderKeepEditing => 'Keep editing';

  @override
  String get playlistReorderMoveUp => 'Move up';

  @override
  String get playlistReorderMoveDown => 'Move down';

  @override
  String playlistReorderGrip(String title) {
    return 'Drag to move $title';
  }

  @override
  String get keepOffline => 'Keep offline';

  @override
  String get keepOfflineOn => 'Kept offline';

  @override
  String get keepOfflineHelp => 'Downloaded and kept in sync on this device.';

  @override
  String get keepRatedTitle => 'Keep rated songs offline';

  @override
  String keepRatedStars(int n) {
    return '$n stars and up';
  }

  @override
  String get keepRatedFiveStars => '5 stars';

  @override
  String get keptOfflineSection => 'Also kept offline';

  @override
  String get keptOfflineNone =>
      'Nothing yet. \"Keep offline\" lives on albums, artists, playlists and folders.';

  @override
  String get keepQualityTitle => 'Quality of kept items';

  @override
  String get keepQualityHelp =>
      'Albums, artists, playlists, folders and rated songs kept offline are stored at this quality. Whole-library copies always keep the original files.';

  @override
  String get keepQualityOriginal => 'Original files';

  @override
  String keepQualityTier(String codec, int kbps) {
    return '$codec · $kbps kbps';
  }

  @override
  String get browserSectionOffline => 'Offline';

  @override
  String get browserBrowseOffline => 'Browse offline';

  @override
  String get browserBackOnline => 'Back online';

  @override
  String get browserOfflineReady => 'Local copy';

  @override
  String get browserOfflineNone => 'No copy yet';

  @override
  String get browserOfflineOn => 'Using the local copy';

  @override
  String get browserOfflineAuto => 'Server unreachable';

  @override
  String offlineHeaderStatus(int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return '$_temp0 · $size';
  }

  @override
  String get keepFolderHelp =>
      'This folder and everything in it, kept in sync on this device.';
}
