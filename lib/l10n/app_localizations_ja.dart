// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get mainRemove => '削除';

  @override
  String get playlistActionFailed => 'プレイリストを保存できませんでした。その名前は既に使われている可能性があります。';

  @override
  String get queueAddNext => '次に追加';

  @override
  String get queuePlayNow => '今すぐ再生';

  @override
  String get queueAddToEnd => 'キューの最後に追加';

  @override
  String get shuffle => 'シャッフル';

  @override
  String get variousArtists => '様々なアーティスト';

  @override
  String get appTitle => 'mStream Music';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystemDefault => 'システムのデフォルト';

  @override
  String couldNotOpen(String url) {
    return '$url を開けませんでした';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
      zero: '曲なし',
    );
    return '$_temp0';
  }

  @override
  String get reset => 'リセット';

  @override
  String get themeVelvet => 'ベルベット';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeLight => 'ライト';

  @override
  String get tapAddToQueue => 'キューに追加';

  @override
  String get tapPlayFromHere => 'ここから再生';

  @override
  String get tapAppendAndJump => '追加して再生';

  @override
  String get visualizerSourceSynthesized => 'シンセサイズ';

  @override
  String get visualizerSourceReal => '実音声';

  @override
  String get downloadsTitle => 'ダウンロード';

  @override
  String downloadProgress(String progress) {
    return '進捗: $progress%';
  }

  @override
  String get songInfoTitle => '曲の情報';

  @override
  String get lyricsTitle => '歌詞';

  @override
  String get lyricsEmpty => 'この曲の歌詞が見つかりません';

  @override
  String get lyricsError => '歌詞を読み込めませんでした';

  @override
  String get lyricsRetry => '再試行';

  @override
  String get eqTitle => 'イコライザー';

  @override
  String get eqOnlyAndroid => 'イコライザーは Android でのみ利用できます。';

  @override
  String get eqNeedsPlayback =>
      'この端末のイコライザーは、音声の再生中にのみバンドを報告します。保存したプリセットは、バンドが表示され次第適用されます。';

  @override
  String eqInitFailed(String error) {
    return 'イコライザーを初期化できませんでした:\n$error';
  }

  @override
  String get eqNoBands => 'この端末のオーディオドライバーは EQ バンドを報告していません。';

  @override
  String get eqPresetFlat => 'フラット';

  @override
  String get eqPresetNormal => 'ノーマル';

  @override
  String get eqPresetClassical => 'クラシック';

  @override
  String get eqPresetDance => 'ダンス';

  @override
  String get eqPresetFolk => 'フォーク';

  @override
  String get eqPresetHeavyMetal => 'ヘビーメタル';

  @override
  String get eqPresetHipHop => 'ヒップホップ';

  @override
  String get eqPresetJazz => 'ジャズ';

  @override
  String get eqPresetPop => 'ポップ';

  @override
  String get eqPresetRock => 'ロック';

  @override
  String get eqPresetCustom => 'カスタム';

  @override
  String get eqSaveAsPreset => 'プリセットとして保存';

  @override
  String get eqSavePresetTitle => 'プリセットを保存';

  @override
  String get eqRenamePresetTitle => 'プリセット名を変更';

  @override
  String get eqPresetNameLabel => '名前';

  @override
  String get eqSavePresetHint =>
      'この端末に保存され、内蔵プリセットの後ろに並びます。あとでチップを長押しすると名前の変更や削除ができます。';

  @override
  String get eqReplacePreset => '置き換える';

  @override
  String get eqPresetNameTaken => '同じ名前の保存済みプリセットがすでにあります。';

  @override
  String eqDeletePresetConfirm(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get eqHoldToCompare => '長押しで比較';

  @override
  String get eqHoldToCompareHint => '長押しすると、イコライザーなしの音を聞けます。';

  @override
  String get eqOptionsTitle => 'イコライザーのオプション';

  @override
  String get eqPreventClipping => 'クリッピングを防ぐ';

  @override
  String get eqPreventClippingHint => 'バンドをブーストしたときのピークを抑えます。';

  @override
  String get eqShowValues => 'バンドの値を常に表示';

  @override
  String get eqShowValuesHint => 'ドラッグ中だけでなく、各バンドの上に数値を表示します。';

  @override
  String get eqOutputsTitle => '出力先';

  @override
  String get eqOutputsRowOff => 'オフ — すべての出力先で同じカーブ';

  @override
  String eqOutputsNow(String name) {
    return '現在: $name';
  }

  @override
  String get eqOutputsSwitch => '自動で切り替える';

  @override
  String get eqOutputsSwitchHint =>
      '出力先が変わると、そのカーブが適用されます。イコライザー画面でのドラッグは、再生中の出力先を編集します。';

  @override
  String get eqOutputsRemembered => '記憶した出力先';

  @override
  String get eqOutputSpeaker => '本体スピーカー';

  @override
  String get eqOutputWired => '有線ヘッドホン';

  @override
  String get eqOutputUsb => 'USBオーディオ';

  @override
  String get eqOutputHdmi => 'HDMI';

  @override
  String get eqOutputBluetooth => 'Bluetooth';

  @override
  String get eqOutputOther => 'その他の出力先';

  @override
  String get eqOutputPlayingNow => '再生中';

  @override
  String eqOutputLastUsed(String date) {
    return '最終使用 $date';
  }

  @override
  String get eqOutputsEmpty => '出力先は、それで聴くとここに表示されます。';

  @override
  String eqOutputForgetConfirm(String name) {
    return '「$name」を忘れますか？ 次に接続したときに新しい出力先として表示されます。';
  }

  @override
  String get eqOutputForget => '忘れる';

  @override
  String eqOutputPickPreset(String name) {
    return '$name のプリセット';
  }

  @override
  String get eqOutputsHint => '出力先をタップしてプリセットを選びます。スワイプすると忘れます。';

  @override
  String eqEnabledOnOutput(String name) {
    return 'オン — $name';
  }

  @override
  String get eqOutputNowPill => '現在';

  @override
  String get eqNeedsPlaybackTitle => '曲を再生するとバンドを設定できます';

  @override
  String get eqPlayQueue => 'キューを再生';

  @override
  String eqPlayQueueHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '前回の続きから再生 · $_temp0';
  }

  @override
  String get eqDisabledHint => 'バンドを調整するにはイコライザーをオンにしてください。';

  @override
  String get eqEnabledOn => 'オン — ゲインを再生に適用中';

  @override
  String get eqEnabledOff => 'オフ — バイパスモード';

  @override
  String get cancel => 'キャンセル';

  @override
  String get continueLabel => '続行';

  @override
  String get openSettings => '設定を開く';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionAppearance => '外観';

  @override
  String get settingsSectionPlayback => '再生';

  @override
  String get settingsSectionBrowse => 'ライブラリ';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsTranscode => '音声をトランスコード';

  @override
  String get settingsTranscodeSubtitle =>
      'サーバーからトランスコードしたコピーをストリーミングします（ファイルが小さくなり、開始がやや遅くなります）。オフのときは元のファイルを再生します。';

  @override
  String get transcodeTitle => 'トランスコード';

  @override
  String get transcodeCodec => 'コーデック';

  @override
  String get transcodeBitrate => 'ビットレート';

  @override
  String get transcodeAuto => 'サーバーのデフォルト';

  @override
  String get transcodeUnavailable =>
      'このサーバーではトランスコードが有効になっていません。曲は元の品質でストリーミングされます。';

  @override
  String get transcodeReloadQueue => '現在のキューに適用';

  @override
  String get transcodeReloadQueueSubtitle =>
      'トランスコード設定を変更したとき — オン: キュー全体を今すぐ再読み込み（再生中の曲は一瞬バッファリングします）。オフ: 次以降の曲のみ変更し、再生中の曲はそのまま再生します。';

  @override
  String get settingsTapBehavior => '曲をタップしたとき';

  @override
  String get settingsStartupPage => '起動画面';

  @override
  String get tapSubtitleAddToQueue => 'キューの最後に追加';

  @override
  String get tapSubtitlePlayFromHere => 'キューを置き換えて、その曲から再生';

  @override
  String get tapSubtitleAppendAndJump => 'キューの最後に追加して、すぐに再生';

  @override
  String get settingsVisualizerSource => '音声ソース';

  @override
  String get visualizerSourceSubtitleSynthesized => '権限は不要';

  @override
  String get visualizerSourceSubtitleReal => 'マイクの権限が必要ですが、マイクは使用しません';

  @override
  String get settingsAlbumGrid => 'アルバムをグリッド表示';

  @override
  String get settingsFileMetadata => 'ファイルエクスプローラーの曲情報';

  @override
  String get settingsLetterStrip => 'A–Z スクラバー';

  @override
  String get settingsLetterStripSide => '位置';

  @override
  String get settingsLetterStripLeft => '左';

  @override
  String get settingsLetterStripRight => '右';

  @override
  String get settingsReset => '設定をリセット';

  @override
  String get settingsResetDone => '設定をリセットしました';

  @override
  String get realAudioDialogTitle => '実音声を使用しますか？';

  @override
  String get realAudioDialogBody =>
      '再生中の曲に反応するため、ビジュアライザーは mStream 自身の音声出力を読み取ります。Android では、これにマイクの権限が必要です。';

  @override
  String get realAudioPermPermanentlyDenied =>
      '権限が恒久的に拒否されました。実音声を使用するにはシステム設定で有効にしてください。';

  @override
  String get realAudioPermDenied => '権限が拒否されました。シンセサイズ音声のままにします。';

  @override
  String get visualizerTapHint => 'タップ = 次のプリセット · 左上の戻る矢印または長押しで終了';

  @override
  String get visualizerFailed => 'ビジュアライザーを開始できませんでした';

  @override
  String get visualizerBringingUp => 'レンダラーを起動中…';

  @override
  String get visualizerReady => 'ビジュアライザーの準備ができました';

  @override
  String get visualizerBridgeFailed => 'ブリッジを開始できませんでした';

  @override
  String visualizerAudioSourceLine(String source) {
    return '音声ソース: $source';
  }

  @override
  String get visualizerTapToClose => 'どこかをタップして閉じる';

  @override
  String get visualizerClose => 'ビジュアライザーを閉じる';

  @override
  String get visualizerPreviousPreset => '前のプリセット';

  @override
  String get visualizerNextPreset => '次のプリセット';

  @override
  String get visualizerUnsupported => 'ビジュアライザーは現在 Android でのみ対応しています。';

  @override
  String get aboutTitle => '情報';

  @override
  String aboutBuiltBy(String name) {
    return '$name 制作';
  }

  @override
  String get linkDiscordSubtitle => 'コミュニティチャット';

  @override
  String get linkGithubSubtitle => 'mStream サーバーのソース';

  @override
  String get linkHomepageSubtitle => 'プロジェクトのホームページ';

  @override
  String get aboutAttributions => 'クレジット';

  @override
  String get aboutAttributionsSubtitle => 'ライセンス、シェーダーのクレジット、オープンソースのライセンス表示。';

  @override
  String get aboutSponsor => 'mStream を支援';

  @override
  String get ok => 'OK';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get info => '情報';

  @override
  String get makeDefault => 'デフォルトに設定';

  @override
  String get goBack => '戻る';

  @override
  String get play => '再生';

  @override
  String get playAll => 'すべて再生';

  @override
  String get rename => '名前を変更';

  @override
  String get create => '作成';

  @override
  String get copy => 'コピー';

  @override
  String get done => '完了';

  @override
  String get copiedToClipboard => 'クリップボードにコピーしました';

  @override
  String get attributionsTitle => 'クレジット';

  @override
  String get attributionsSectionLicense => 'ライセンス';

  @override
  String get attributionsSectionShaders => 'ビジュアライザーのシェーダー';

  @override
  String get attributionsSectionLibraries => 'ネイティブライブラリ';

  @override
  String get attributionsSectionEverythingElse => 'その他すべて';

  @override
  String get attributionsLicenseBody =>
      'GNU General Public License v3.0 に基づくフリーソフトウェアです。これらの条件のもとで使用・研究・共有・改変ができます。';

  @override
  String get attributionsPackages => 'オープンソースパッケージのライセンス';

  @override
  String get attributionsPackagesSubtitle =>
      '同梱されているすべての Flutter/Dart パッケージのライセンス全文。';

  @override
  String get manageServersTitle => 'サーバーの管理';

  @override
  String get manageServerInfo => 'サーバー情報';

  @override
  String get manageServerDownloadFolder => 'ダウンロードフォルダ:';

  @override
  String get manageServerCopyPath => 'ダウンロードパスをコピー';

  @override
  String get manageServerPathCopied => 'パスをクリップボードにコピーしました';

  @override
  String get confirmRemoveServerTitle => 'サーバー削除の確認';

  @override
  String get removeSyncedFiles => '同期したファイルを端末から削除しますか？';

  @override
  String get playlistsTitle => 'プレイリスト';

  @override
  String get playlistsNew => '新しいプレイリスト';

  @override
  String get playlistsEmptyTitle => 'プレイリストはまだありません';

  @override
  String get playlistsEmptyBody =>
      '「新しいプレイリスト」ボタンで作成し、キューの曲を長押しして「プレイリストに追加」を選んでください。';

  @override
  String get playlistNameHint => '名前';

  @override
  String get playlistsRename => 'プレイリスト名を変更';

  @override
  String get playlistFallbackTitle => 'プレイリスト';

  @override
  String get playlistEmptyDetail => 'プレイリストが空です。\nキューから曲を追加してください。';

  @override
  String get shareEmptyTitle => 'キューが空です';

  @override
  String get shareEmptyBody => '共有する前にキューに曲を追加してください。';

  @override
  String get shareBlockedTitle => 'このキューは共有できません';

  @override
  String get shareLocalOnlyBody =>
      'キューにこの端末にのみある曲（どのサーバーにもない曲）が含まれています。共有はキュー内のすべての曲が単一のサーバーのものである場合にのみ機能します。';

  @override
  String shareMultiServerBody(int count, String names) {
    return 'キューには $count 台のサーバー（$names）の曲が混在しています。共有はすべての曲が単一のサーバーのものである場合にのみ機能します。';
  }

  @override
  String shareServerGoneBody(String name) {
    return 'サーバー「$name」はサーバー一覧にありません。そのキューを共有するには再度追加してください。';
  }

  @override
  String get shareTitle => 'プレイリストを共有';

  @override
  String shareSongCount(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0（$url から）';
  }

  @override
  String get shareLinkExpires => 'リンクの有効期限';

  @override
  String get shareExpireNever => 'なし';

  @override
  String get shareExpire1Day => '1 日後';

  @override
  String get shareExpire7Days => '7 日後';

  @override
  String get shareExpire30Days => '30 日後';

  @override
  String get shareAction => '共有';

  @override
  String get shareDoneTitle => 'プレイリストを共有しました';

  @override
  String get shareDoneBody => 'このリンクを知っている人は誰でもキューを再生できます:';

  @override
  String get save => '保存';

  @override
  String get start => '開始';

  @override
  String get addServerTitle => 'サーバーを追加';

  @override
  String get editServerTitle => 'サーバーを編集';

  @override
  String get fieldServerUrl => 'サーバー URL';

  @override
  String get fieldPublicAccess => 'パブリックアクセス';

  @override
  String get publicAccessSubtitle => 'サーバーは公開アクセス可能です — ユーザー名やパスワードは不要です。';

  @override
  String get fieldUsername => 'ユーザー名';

  @override
  String get fieldPassword => 'パスワード';

  @override
  String get fieldPasswordShow => 'パスワードを表示';

  @override
  String get fieldPasswordHide => 'パスワードを隠す';

  @override
  String get fieldSdCard => 'SD カードにダウンロード';

  @override
  String get sdCardSubtitle => 'ダウンロードした音楽を内部ストレージではなく、取り外し可能な SD カードに保存します。';

  @override
  String get testConnectionButton => '接続をテスト';

  @override
  String get testing => 'テスト中…';

  @override
  String get connecting => '接続中…';

  @override
  String get validatorUrlNeeded => 'サーバー URL が必要です';

  @override
  String get validatorUrlParse => 'URL を解析できません';

  @override
  String get testEnterUrl => '先にサーバー URL を入力してください。';

  @override
  String get testParseUrl => 'URL を解析できませんでした。';

  @override
  String get testTimedOut => '接続がタイムアウトしました。';

  @override
  String get connectionSuccessful => '接続に成功しました！';

  @override
  String get couldNotReachServer =>
      'サーバーに到達できませんでした。サインインが必要な場合は「パブリックアクセス」をオフにして認証情報を追加してください。';

  @override
  String get failedToLogin => 'サインインに失敗しました';

  @override
  String testConnected(String version) {
    return '接続しました — mStream v$version';
  }

  @override
  String testConnectFailed(String error) {
    return '接続できませんでした: $error';
  }

  @override
  String get sleepTimerTitle => 'スリープタイマー';

  @override
  String get sleepTimerHint => '再生を一時停止するまでの時間を選んでください。';

  @override
  String get sleepTimerCustom => 'カスタム';

  @override
  String get sleepTimerCustomHint => '分（1〜600）';

  @override
  String get sleepTimerCancel => 'タイマーを解除';

  @override
  String get sleepTimerInvalid => '1〜600 分の数値を入力してください';

  @override
  String sleepTimerPausesIn(String time) {
    return '$time 後に一時停止します';
  }

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String sleepTimerSet(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分後にスリープタイマーを設定しました',
    );
    return '$_temp0';
  }

  @override
  String get add => '追加';

  @override
  String get autoDjTitle => 'Auto DJ';

  @override
  String autoDjSongsPerFetchValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
      one: '1 曲',
    );
    return '$_temp0';
  }

  @override
  String autoDjBpmTolerance(int bpm) {
    return '± $bpm BPM';
  }

  @override
  String get autoDjHarmonicTitle => 'ハーモニックミキシング';

  @override
  String get autoDjHarmonicHint => '次は相性の良いキーの曲';

  @override
  String get autoDjDurationRange => '長さ';

  @override
  String get autoDjMoodTitle => 'スマートフィルター';

  @override
  String get autoDjGenreLoadError => 'ジャンルを読み込めませんでした';

  @override
  String get download => 'ダウンロード';

  @override
  String get addAll => 'すべて追加';

  @override
  String get browserMoreActions => 'その他の操作';

  @override
  String get browserConfirmDeletePlaylist => 'プレイリスト削除の確認';

  @override
  String get browserDeleteFromPhone => 'この端末から削除';

  @override
  String browserDeleteConfirm(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get browserDeleteFileBody => 'このファイルはこの端末から削除されます。';

  @override
  String get browserDeleteFolderBody => 'フォルダとその中身がすべてこの端末から削除されます。';

  @override
  String get browserSearchHint => 'データベースを検索';

  @override
  String get searchCategoriesTooltip => '検索対象を選択';

  @override
  String get searchCategoriesHeader => '検索対象';

  @override
  String get searchCategoryArtists => 'アーティスト';

  @override
  String get searchCategoryAlbums => 'アルバム';

  @override
  String get searchCategorySongs => '曲';

  @override
  String get searchCategoryFiles => 'ファイル';

  @override
  String get searchCategoryLyrics => '歌詞';

  @override
  String searchSubheaderResults(String term) {
    return '「$term」の検索結果';
  }

  @override
  String searchSubheaderCategories(String categories) {
    return '検索対象: $categories';
  }

  @override
  String browserDownloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のダウンロードを開始しました',
    );
    return '$_temp0';
  }

  @override
  String browserSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲をキューに追加しました',
    );
    return '$_temp0';
  }

  @override
  String get tabBrowser => 'ブラウザー';

  @override
  String get tabQueue => 'キュー';

  @override
  String get drawerTagline => 'パーソナル音楽ストリーミング';

  @override
  String get mainFailedToConnect => 'サーバーへの接続に失敗しました';

  @override
  String get mainQueueEmpty => 'キューが空です';

  @override
  String get queueEmptyDjHint => 'Auto DJ はオンです。最初の曲が必要です。';

  @override
  String get queueEmptyDjRandom => 'ランダムに 1 曲選ぶ';

  @override
  String get queueEmptyDjChoose => '曲を選ぶ';

  @override
  String get mainClearQueue => 'キューをクリア';

  @override
  String get mainSync => '同期';

  @override
  String mainQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0';
  }

  @override
  String get autoDjEnabled => 'Auto DJ を有効にしました';

  @override
  String get autoDjDisabled => 'Auto DJ を無効にしました';

  @override
  String autoDjEnabledFor(String url) {
    return '$url で Auto DJ を有効にしました';
  }

  @override
  String get addToPlaylistTitle => 'プレイリストに追加';

  @override
  String get addToPlaylistEmpty => 'プレイリストはまだありません — + をタップして作成してください。';

  @override
  String addedToPlaylist(String name) {
    return '$name に追加しました';
  }

  @override
  String get testConnectedSignedIn => '接続しました — サインインに成功しました。';

  @override
  String get testSignInFailed =>
      'サーバーには到達しましたが、サインインに失敗しました — ユーザー名とパスワードを確認してください。';

  @override
  String get browserFileExplorer => 'ファイルエクスプローラー';

  @override
  String get browserLocalFiles => 'ローカルファイル';

  @override
  String get browserPlaylists => 'プレイリスト';

  @override
  String get browserAlbums => 'アルバム';

  @override
  String get browserArtists => 'アーティスト';

  @override
  String get browserGenres => 'ジャンル';

  @override
  String get genreSourceTags => 'タグ';

  @override
  String get genreSourceGenerated => '自動生成';

  @override
  String get genreSourceBoth => '両方';

  @override
  String get genreSourceMixed => 'ミックス';

  @override
  String get genreSourceLabel => 'ジャンルの取得元';

  @override
  String get moodFilters => 'フィルター';

  @override
  String get moodValenceGroup => '明るい・中間・悲しい';

  @override
  String get moodEnergyGroup => '落ち着いた・中間・激しい';

  @override
  String get moodVoiceGroup => 'インストまたはボーカル';

  @override
  String get moodTagsGroup => 'タグ';

  @override
  String get moodHappy => '明るい';

  @override
  String get moodNeutral => '中間';

  @override
  String get moodSad => '悲しい';

  @override
  String get moodRelaxed => '落ち着いた';

  @override
  String get moodAggressive => '激しい';

  @override
  String get moodInstrumental => 'インスト';

  @override
  String get moodVocals => 'ボーカル';

  @override
  String get moodAcoustic => 'アコースティック';

  @override
  String get moodParty => 'パーティー';

  @override
  String get moodDanceable => '踊れる';

  @override
  String get moodStrict => '厳密';

  @override
  String get moodStandard => '標準';

  @override
  String get moodLoose => '緩め';

  @override
  String get moodStrictnessGroup => '厳密・標準・緩め';

  @override
  String get moodSort => '並べ替え';

  @override
  String get moodSortRating => '評価';

  @override
  String get moodSortNewest => '新しい順';

  @override
  String get moodSortMatch => '一致度';

  @override
  String get browserRecent => '最近';

  @override
  String get browserRated => '評価済み';

  @override
  String get browserSectionLibrary => 'ライブラリ';

  @override
  String get browserSectionListen => '聴く';

  @override
  String get browserSectionNetwork => 'ネットワーク';

  @override
  String get browserSectionServer => 'サーバー';

  @override
  String get browserFederation => 'フェデレーション';

  @override
  String get browserAutoDjOn => 'オン';

  @override
  String get browserAutoDjOff => 'オフ';

  @override
  String browserSharedLibraries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共有ライブラリ $count 件',
    );
    return '$_temp0';
  }

  @override
  String get browserSearch => '検索';

  @override
  String get browserWelcomeTitle => 'mStream へようこそ';

  @override
  String get browserWelcomeSubtitle => 'ここをタップしてサーバーを追加';

  @override
  String get settingsVisualizerKnobs => '調整スライダー';

  @override
  String get settingsVisualizerKnobsSubtitle => 'ShaderToy のみ';

  @override
  String get visualizerTuningTitle => '調整';

  @override
  String get close => '閉じる';

  @override
  String get migMoveStopped => '移動を停止しました — 空き容量が不足しているか、保存先が利用できません。';

  @override
  String get migMoveComplete => '移動が完了しました';

  @override
  String migMoveCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '移動が完了しました — $count 件のファイルをスキップしました（移動先で非対応）',
    );
    return '$_temp0';
  }

  @override
  String migMoving(String progress) {
    return 'ダウンロードを移動中… $progress — アプリを開いたままにしてください';
  }

  @override
  String get migRetry => '再試行';

  @override
  String get queueDownloadAll => 'すべてダウンロード';

  @override
  String queueDownloadAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲をオフライン再生用にダウンロードします。',
    );
    return '$_temp0';
  }

  @override
  String get mainMore => 'その他';

  @override
  String get commonOn => 'オン';

  @override
  String get commonOff => 'オフ';

  @override
  String get settingsCastQualitySubtitle4k => '4K 対応の Chromecast が必要。端末の負荷が最大';

  @override
  String get eqCasting =>
      'イコライザーはこの端末で音声を調整するため、キャスト中は利用できません。使用するには接続を解除してください。';

  @override
  String get browserNothingToDownload => 'このリストにダウンロードできるものはありません';

  @override
  String get browserDownloadAllTitle => 'すべてダウンロード';

  @override
  String browserDownloadAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイルをダウンロードします。',
    );
    return '$_temp0';
  }

  @override
  String get browserCloseSearch => '検索を閉じる';

  @override
  String get browserSearchThisList => 'このリストを検索';

  @override
  String get browserSearchList => 'リストを検索';

  @override
  String browserNoMatches(String query) {
    return '「$query」に一致するものはありません';
  }

  @override
  String get clear => 'クリア';

  @override
  String get dlLocationUnavailable => 'ダウンロード先が利用できません';

  @override
  String get dlLocationUnavailableServer => 'このサーバーのダウンロード先が利用できません。';

  @override
  String get dlFailed => 'ダウンロードに失敗しました — 接続を確認してください。';

  @override
  String get dlFatSkip =>
      '一部の曲はこのカードに保存できません — ファイル名が対応していないためです。代わりにストリーミング再生されます。';

  @override
  String get dlServerGone => 'そのサーバーはもう設定されていません。';

  @override
  String get dlStorageUnavailable =>
      'ストレージの保存先が利用できません — SD カードを接続し直すか、「サーバーを編集」でこのサーバーのストレージ保存先を変更してください。';

  @override
  String get dlCouldNotStart => 'ダウンロードを開始できませんでした — ストレージが利用できません。';

  @override
  String get storageLocationLabel => 'ストレージの保存先';

  @override
  String get storageAppLocal => 'アプリ内';

  @override
  String get storagePermanent => '永続';

  @override
  String get storageSdCard => 'SD カード';

  @override
  String get storageSdSwitchTitle => 'SD カードに保存';

  @override
  String get storageSdSwitchSubtitle =>
      'SD カード内のアプリ用フォルダに保存されます — 権限は不要ですが、アプリをアンインストールすると削除されます。';

  @override
  String get storageHelpAppLocal => 'アプリ内に保存されます。アンインストールまたはアプリのデータ消去で削除されます。';

  @override
  String get storageHelpPermanent =>
      '選んだフォルダに保存されます。アプリをアンインストールしても残ります。「すべてのファイルへのアクセス」が必要です。';

  @override
  String get storageHelpSdCard =>
      'SD カード上の選んだフォルダに保存されます。カードを取り外すと利用できなくなることがあります。一部の端末ではアプリが SD カードに書き込めません — フォルダの選択が繰り返し失敗する場合は「永続」または「アプリ内」を使用してください。';

  @override
  String get mirrorRootLabel => 'ローカルコピーのフォルダー（任意）';

  @override
  String get mirrorRootHelp =>
      'このライブラリのコピーがすでにあるフォルダーです。別のツール（Syncthing、rclone、NAS など）で同期されます。そこにあるファイルはディスクから再生されます。アプリがこのフォルダーに書き込むことはありません。';

  @override
  String get libraryCopyTitle => 'ライブラリのコピー';

  @override
  String get libraryCopyKeepSection => 'この端末に完全なコピーを保持';

  @override
  String get libraryCopyKeepHelp =>
      'すべてのトラックをオリジナル品質でダウンロードし、同期を保ちます。新しいファイルは追加され、変更されたファイルは置き換えられ、サーバーで削除されたファイルはしばらくゴミ箱フォルダーに移されます。';

  @override
  String get libraryCopyUnsupported =>
      'このサーバーはライブラリ同期に対応していません。mStream 6.27 以降が必要です。';

  @override
  String get libraryCopyNoLibraries =>
      'まだライブラリが報告されていません。サーバーを一度開いてから戻ってきてください。';

  @override
  String get libraryCopyNeverSynced => 'まだ同期されていません';

  @override
  String libraryCopyStatus(String when, int files, String size) {
    return '最終同期 $when · $files ファイル · $size';
  }

  @override
  String libraryCopySyncing(int done, int total) {
    return '同期中… $done / $total';
  }

  @override
  String get libraryCopyPreparing => 'サーバーを確認しています…';

  @override
  String get libraryCopyWaitingServer => 'サーバーによる一部ファイルの変換を待機中';

  @override
  String get libraryCopySyncNow => '今すぐ同期';

  @override
  String libraryCopyFailed(int n) {
    return '$n 件のファイルが失敗';
  }

  @override
  String get libraryCopyFailedTitle => '失敗したファイル';

  @override
  String libraryCopyLastRunError(String error) {
    return '前回の同期に失敗しました: $error';
  }

  @override
  String get libraryCopyRetention => '削除されたファイルの保持期間';

  @override
  String libraryCopyRetentionDays(int n) {
    return '$n 日';
  }

  @override
  String get libraryCopyRetentionForever => '無期限';

  @override
  String get libraryCopyWifiOnly => 'Wi-Fi のみ';

  @override
  String get libraryCopyDesktopNote => 'アプリを開いている間に同期します。';

  @override
  String get offlineBrowseUnavailable =>
      'ライブラリインデックスがまだありません。サーバーに接続できるうちに一度同期してください。';

  @override
  String get offlineChip => 'オフラインコピー';

  @override
  String get storageChooseFolder => 'フォルダを選択';

  @override
  String get storageNoFolderChosen => 'フォルダがまだ選ばれていません';

  @override
  String get storageDownloadFolderLabel => 'ダウンロードフォルダ';

  @override
  String get storageDownloadFolderHint => 'フォルダ名';

  @override
  String get storageBrowse => '参照';

  @override
  String get storageDownloadFolderHelp =>
      'ファイルはこの端末の「media/<folder>」ディレクトリにダウンロードされます。以前のサーバーのフォルダを再利用すると、失われたサーバーを再追加したときにダウンロード済みの曲を保持できます。';

  @override
  String get storageNoStorageAvailable => '利用できるストレージがありません';

  @override
  String get storageNoDownloadFolders => '既存のダウンロードフォルダが見つかりません';

  @override
  String get storageExistingFolders => '既存のダウンロードフォルダ';

  @override
  String storageItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個の項目',
    );
    return '$_temp0';
  }

  @override
  String get storageAllFilesAccess =>
      'ダウンロードを永続的に保存するには「すべてのファイルへのアクセス」を許可し、もう一度モードを選んでください。';

  @override
  String get storageSettings => '設定';

  @override
  String get storageNoVolume => 'ストレージボリュームを特定できませんでした';

  @override
  String get storageNotWritable => 'そのフォルダは書き込めません — 別のフォルダを選んでください。';

  @override
  String get storageNewFolder => '新しいフォルダ';

  @override
  String get storageFolderNameHint => 'フォルダ名';

  @override
  String get storageCouldNotCreateFolder => 'フォルダを作成できませんでした';

  @override
  String get storageNoSubfolders => 'ここにサブフォルダはありません';

  @override
  String get storageUseThisFolder => 'このフォルダを使用';

  @override
  String get storageMovedToNewFolder => 'ダウンロードしたファイルを新しいフォルダに移動しました。';

  @override
  String get storageMoveAlreadyRunning => '既に移動が進行中です — まず完了させてください。';

  @override
  String get storageMigrateTitle => 'ストレージボリュームが異なります';

  @override
  String storageMigrateBody(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'このサーバーのダウンロード済みファイル $count 個（$size）は、新しい保存先とは別のストレージボリュームにあります。操作を選んでください:',
    );
    return '$_temp0';
  }

  @override
  String storageMigrateNoSpace(String free) {
    return '移動先の空き容量が不足しています（空き $free）。移動が途中で失敗することがあります — 先に空き容量を確保してください。';
  }

  @override
  String get storageMigrateMove => '移動する';

  @override
  String get storageMigrateMoveBody =>
      'バックグラウンドで新しい保存先にコピーし、コピーが済んだものから古いコピーを削除します。完了するまでアプリを開いたままにしてください。';

  @override
  String get storageMigrateLeave => 'そのままにする';

  @override
  String get storageMigrateLeaveBody =>
      '今すぐ切り替えます。古いダウンロードはそのまま残り、新しい保存先で再ダウンロードされます。';

  @override
  String get storageMigrateDelete => '古いダウンロードを削除';

  @override
  String get storageMigrateDeleteBody =>
      '今すぐ切り替えて古いファイルを削除します。新しい保存先で再ダウンロードされます。';

  @override
  String get storageMovingBackground =>
      'ダウンロードをバックグラウンドで移動中です — アプリを開いたままにしてください。';

  @override
  String get storageChooseFolderFirst => '先にダウンロードフォルダを選んでください。';

  @override
  String get storageChooseSdFolderFirst =>
      '先に SD カード上のフォルダを選んでください。すべてのフォルダが拒否される場合、端末がアプリによるカードへの書き込みを許可していない可能性があります — 代わりに「永続」または「アプリ内」を使用してください。';

  @override
  String get castPlayOn => '再生先';

  @override
  String get castPlayOnTooltip => '再生先…';

  @override
  String get castSearching => 'キャストデバイスを検索中…';

  @override
  String get castNotSeeing => 'デバイスが表示されませんか？同じ Wi-Fi に接続されているか確認してください。';

  @override
  String get castVisualizer => 'ビジュアライザーをキャスト';

  @override
  String get castVisualizerSubtitle => 'Chromecast のみ';

  @override
  String get castThisDevice => 'この端末';

  @override
  String get visualizerNoKnobs => 'このシェーダーにはスライダーがありません。';

  @override
  String get nowPlaying => '再生中';

  @override
  String get settingsPlayerLayout => '再生中画面のレイアウト';

  @override
  String get playerLayoutSmall => '小';

  @override
  String get playerLayoutMedium => '中';

  @override
  String get playerLayoutLarge => '大';

  @override
  String get playerLayoutXl => 'XL';

  @override
  String get queueNothingToDownloadEmpty => 'キューが空です — ダウンロードするものがありません';

  @override
  String get queueNothingToDownloadSaved => 'ダウンロードするものがありません — 曲は既に保存されています';

  @override
  String get settingsAccentColor => 'アクセントカラー';

  @override
  String get accentThemeDefault => 'テーマのデフォルト';

  @override
  String get accentCustom => 'カスタム';

  @override
  String get lanOnYourNetwork => 'ローカルネットワーク上のサーバー';

  @override
  String get lanSearching => 'サーバーを検索中…';

  @override
  String get lanRefresh => '更新';

  @override
  String lanServerVersion(String version) {
    return 'mStream v$version';
  }

  @override
  String lanLoginTitle(String name) {
    return '$name にサインイン';
  }

  @override
  String get lanUnreachable => 'ネットワーク上でこのサーバーに接続できませんでした。';

  @override
  String get lanNoCode =>
      'このサーバーではクイック接続がオンですが、ペアリングコードが共有されていません。管理者としてサインインするか、運営者にコード共有の有効化を依頼してください。';

  @override
  String get settingsResumeQueue => '起動時にキューを復元';

  @override
  String get settingsOfflineQueue => 'キューをダウンロード';

  @override
  String get settingsOfflineQueueSubtitle => '接続が切れても再生が続きます。';

  @override
  String get settingsOfflineQueueWifiOnly => 'Wi-Fi のみ';

  @override
  String get settingsAutoDownloadCap => 'ダウンロードの上限';

  @override
  String get settingsAutoDownloadCapUnlimited => '無制限';

  @override
  String get settingsAutoDownloadCapField => '曲数';

  @override
  String get settingsAutoDownloadCapDialogBody =>
      '再生中の曲から数えて、何曲をダウンロードしたまま保つか。範囲外の古い曲は、新しい曲が届くと削除されます。';

  @override
  String get downloadWaitingWifi => 'Wi-Fi 接続を待機中';

  @override
  String get settingsRatingHalf => '半星評価';

  @override
  String get settingsRatingHalfSubtitle => '星を長押し';

  @override
  String get ratingTitle => '評価';

  @override
  String get ratingFailed => '評価を保存できませんでした';

  @override
  String get diagnosticsTitle => '診断';

  @override
  String get diagnosticsEnable => 'ログ記録を有効にする';

  @override
  String get diagnosticsHint => 'ログは端末内にのみ保存されます。コピーや共有の前にトークンは隠されます。';

  @override
  String get diagnosticsVerbose => '詳細ログ';

  @override
  String get diagnosticsVerboseHint =>
      'アプリのフォーカス変更など、頻繁に発生するイベントも記録します。再生の問題を診断するときにのみ必要です。';

  @override
  String get diagnosticsCopy => 'コピー';

  @override
  String get diagnosticsShare => '共有';

  @override
  String get diagnosticsClear => 'クリア';

  @override
  String get diagnosticsCopied => 'ログをクリップボードにコピーしました';

  @override
  String get diagnosticsEmpty => 'まだログがありません';

  @override
  String get storageAppExternal => 'アプリ外部';

  @override
  String get storageAppSdCard => 'アプリの SD カード';

  @override
  String get selfSignedTitle => '自己署名証明書を許可';

  @override
  String get selfSignedSubtitle =>
      'このサーバーの TLS 検証をスキップします。信頼できるネットワークでのみ有効にしてください。';

  @override
  String get importedShadersTitle => 'インポートしたシェーダー';

  @override
  String get importedShadersRescan => 'フォルダを再スキャン';

  @override
  String get importedShadersDropHint => 'このフォルダに .glsl ファイルを置き、再スキャンしてください:';

  @override
  String get importedShadersCopyPath => 'パスをコピー';

  @override
  String get importedShadersReachableHint =>
      'USB からアクセスできます。mStream をアンインストールすると削除されます。';

  @override
  String get importedShadersRemove => '削除';

  @override
  String get importedShadersEmptyTitle => 'シェーダーはまだありません';

  @override
  String get importedShadersEmptyBody =>
      'Shadertoy スタイルの .glsl ファイルを上のフォルダにコピーし、再スキャンをタップしてください。';

  @override
  String get importedShadersInvalid => '動作しない可能性あり：mainImage も main もなし';

  @override
  String get importedShadersImportDownloads => 'ダウンロードから .glsl をインポート';

  @override
  String importedShadersDownloadsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'シェーダーを $count 個インポートしました',
    );
    return '$_temp0';
  }

  @override
  String get importedShadersDownloadsNone => 'ダウンロードに新しい .glsl ファイルはありません';

  @override
  String get importedShadersDownloadsNoPermission =>
      'ダウンロードフォルダを読み取るにはストレージの権限が必要です';

  @override
  String get addServerTabUrl => 'サーバー URL';

  @override
  String get addServerTabQuickConnect => 'クイック接続';

  @override
  String get irohPairingHeader => 'ペアリングコードで接続';

  @override
  String get irohPairingBody =>
      'サーバーで「Remote Access」（リモートアクセス）を有効にし、そのペアリングコードを貼り付けるか QR をスキャンしてください。';

  @override
  String get irohPairingCodeLabel => 'ペアリングコード';

  @override
  String get irohPairingCodeHint => 'サーバーの Remote Access パネルのコードを貼り付け';

  @override
  String get irohShowPairingCode => 'ペアリングコードを表示';

  @override
  String get irohQrBody =>
      '別の端末の mStream アプリでスキャンしてこのサーバーに接続するか、コードをコピーしてそちらに貼り付けてください。';

  @override
  String get irohQrCaution => 'このコードを知っている人は誰でもあなたのサーバーに接続できます。';

  @override
  String get irohScanQr => 'QR をスキャン';

  @override
  String get irohPaste => '貼り付け';

  @override
  String get irohTestConnection => '接続をテスト';

  @override
  String get irohTesting => 'テスト中…';

  @override
  String get irohScannerTitle => 'ペアリング QR をスキャン';

  @override
  String get irohQrAndroidOnly => 'この端末では QR スキャンを利用できません。';

  @override
  String get irohAndroidOnly => 'この端末ではクイック接続を利用できません。';

  @override
  String get irohCameraPermission => 'コードをスキャンするにはカメラの権限が必要です。';

  @override
  String get irohPasteFirst => '先にペアリングコードを貼り付けるかスキャンしてください。';

  @override
  String get irohTestFirst => '先に接続をテストしてください。';

  @override
  String get irohTestConnected => 'iroh トンネル経由で接続しました';

  @override
  String irohTestConnectedVersion(String version) {
    return 'iroh トンネル経由で接続しました — mStream v$version';
  }

  @override
  String get irohPathSuffixDirect => ' · 直接';

  @override
  String get irohPathSuffixRelay => ' · リレー経由';

  @override
  String get irohTunnelNoAnswer =>
      'The tunnel connected, but the server closed the request without answering. On the server, check the bind address and port mStream listens on (the tunnel reaches it at 127.0.0.1), then try again.';

  @override
  String get irohTunnelTimeout => 'トンネルは開きましたが、サーバーが時間内に応答しませんでした。';

  @override
  String irohTunnelTestFailed(String error) {
    return 'トンネルのテストに失敗しました: $error';
  }

  @override
  String get irohSignInHeader => 'サインイン';

  @override
  String get irohSigningIn => 'サインイン中…';

  @override
  String get irohSignInSave => 'サインインして保存';

  @override
  String get irohSignInTimeout => 'サインインがタイムアウトしました。';

  @override
  String irohSignInFailed(String error) {
    return 'サインインに失敗しました: $error';
  }

  @override
  String irohSignInFailedHttp(int status) {
    return 'サインインに失敗しました（HTTP $status）。ユーザー名とパスワードを確認してください。';
  }

  @override
  String get irohBannerConnecting => 'サーバーに接続中…';

  @override
  String get irohBannerReconnecting => 'サーバーに再接続中…';

  @override
  String get irohBannerDisconnected => 'サーバーから切断されました。';

  @override
  String get irohBannerRelay => 'リレー経由で接続中 — 経路が遅くなります。';

  @override
  String get irohBannerRepair => 'サーバーのペアリングが変更されました — 再接続するには再ペアリングしてください。';

  @override
  String get irohRepairAction => '再ペアリング';

  @override
  String get irohRetry => '再試行';

  @override
  String get irohRepairTitle => 'サーバーを再ペアリング';

  @override
  String get irohRepairBody =>
      'このサーバーのペアリングコードが変更されました（シークレットが更新されました）。サーバーの Remote Access パネルから新しいコードを貼り付けるかスキャンしてください。';

  @override
  String get irohRepairFailed => 'そのコードでは接続できませんでした — 確認してもう一度お試しください。';

  @override
  String get irohPathDirect => '直接';

  @override
  String get irohPathRelay => 'リレー';

  @override
  String get irohCastUnavailable =>
      'ピアツーピア（iroh）サーバーでは外部デバイスへのキャストを利用できません — 再生はこの端末で続きます。';

  @override
  String get irohShareUnavailable =>
      'ピアツーピア（iroh）サーバーでは共有を利用できません — リンクできる公開 URL がありません。';

  @override
  String get discoverTitle => '似た曲';

  @override
  String get discoverPageTitle => 'ディスカバー';

  @override
  String discoverPageWindowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageWindowAll => '全期間';

  @override
  String discoverPageWidened(String window) {
    return '直近 $window には何もないため、さらに前の曲を使っています。';
  }

  @override
  String get discoverPageBasedOn => 'もとにした曲';

  @override
  String get discoverPageBasedOnLast => '対象期間';

  @override
  String get discoverPageBasedOnAllTime => '対象期間';

  @override
  String get discoverPageMoreOptions => 'その他のオプション';

  @override
  String get discoverPageNewSeeds => 'もとにする曲を変える';

  @override
  String get discoverPageAlbumsLibrary => 'ライブラリのアルバム';

  @override
  String discoverPageAlbumsPeer(String name) {
    return '$nameのアルバム';
  }

  @override
  String get discoverPageAlbumsPeers => '接続中のサーバーのアルバム';

  @override
  String get discoverPageSongsLibrary => 'ライブラリの曲';

  @override
  String discoverPageSongsPeer(String name) {
    return '$nameの曲';
  }

  @override
  String get discoverPageSongsPeers => '接続中のサーバーの曲';

  @override
  String get discoverPageLibraryNothing => 'ライブラリに、これらの曲に似た新しい曲はありません。';

  @override
  String get discoverPagePeersQuiet => '接続中のサーバーからは今のところ何もありません。';

  @override
  String get discoverPagePeersFailed => '接続中のサーバーに接続できませんでした。';

  @override
  String get discoverPageSaveAsPlaylist => 'プレイリストとして保存';

  @override
  String get discoverPageBrowseLibrary => 'ライブラリを見る';

  @override
  String get discoverPageAgoToday => '今日';

  @override
  String get discoverPageAgoYesterday => '昨日';

  @override
  String discoverPageAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か月前',
    );
    return '$_temp0';
  }

  @override
  String discoverPageAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年前',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageRandomTitle => '何曲か最後まで聴くと、このページがあなたの好みを学びます';

  @override
  String get discoverPageRandomBody =>
      'ディスカバーは最後まで聴いた曲をもとにします。スキップした曲は数えません。それまでは、ライブラリからランダムに選んだ1曲をもとにおすすめします。';

  @override
  String get discoverPageAnotherPick => '別の曲';

  @override
  String get discoverPageChooseSong => '曲を選ぶ…';

  @override
  String get discoverPageError => 'ディスカバーを読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get discoverPageRetry => '再試行';

  @override
  String get discoverPagePickedHeader => '今回選んだ曲';

  @override
  String get discoverPageRandomHeader => 'ランダムに選んだ曲';

  @override
  String get discoverPageDroppedHeader => '除外した曲';

  @override
  String get discoverPageDroppedNote => 'オンにすると戻ります';

  @override
  String discoverPagePlayedTimes(int count) {
    return '$count 回再生';
  }

  @override
  String get discoverPageListenedTo => '途中まで聴いた';

  @override
  String get discoverPageNotAnalyzed => '未解析';

  @override
  String get discoverPageAddOwn => '自分で追加';

  @override
  String get discoverPageAddOwnSub => 'もっと聴きたい曲';

  @override
  String get discoverPagePickSong => '曲を選ぶ…';

  @override
  String get discoverPagePickSongSub => 'ライブラリを検索するか、ランダムに選ぶ';

  @override
  String discoverPageUseThese(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この $count 曲を使う',
    );
    return '$_temp0';
  }

  @override
  String get discoverMatchedBySound => 'サウンドでマッチ';

  @override
  String get discoverSimilarTracks => '似ている曲';

  @override
  String get discoverSimilarArtists => '似ているアーティスト';

  @override
  String get discoverFromNetwork => 'ネットワークから';

  @override
  String get discoverFromPeers => 'ピアから';

  @override
  String get discoverQueueAll => 'すべてキューに追加';

  @override
  String get discoverNewArtistsOnly => '新しいアーティストのみ';

  @override
  String get discoverNotAnalyzed =>
      'この曲はまだ解析されていません — ディスカバリースキャンが到達すると、似ている曲が表示されます。';

  @override
  String get discoverScanPendingTitle => 'まだ何も解析されていません';

  @override
  String get discoverScanPendingBody =>
      'このサーバーではディスカバリーがオンですが、まだ音楽が解析されていません。ディスカバリースキャンが実行されると、似ている曲が表示されます。';

  @override
  String get discoverCheckAgain => '再確認';

  @override
  String get discoverTurnedOff => 'このサーバーではディスカバリーがオフになっています。';

  @override
  String get pathScanPending =>
      'このサーバーはまだ音楽を解析していないため、パスを作るための曲がありません。ディスカバリースキャンが実行されると利用できます。';

  @override
  String get discoverNothingFound => '一致する曲が見つかりませんでした。';

  @override
  String get discoverNoSeed => '曲を再生すると、似ている音楽を発見できます。';

  @override
  String get discoverLeadCopied => 'コピーしました — 探してみましょう！';

  @override
  String get discoverOpenMusicBrainz => 'MusicBrainz で開く';

  @override
  String get discoverNetworkWarmingUp =>
      'ネットワークのデータはまだありません — 他のサーバーが見つかると、ピアのライブラリがバックグラウンドで取得されます。';

  @override
  String get discoverNetworkNothingNew =>
      'この曲に新しい発見はありません — ネットワークに未知の一致はありません。';

  @override
  String get discoverPeersUnreachable => 'ピアから応答がありません — 現在オフラインの可能性があります。';

  @override
  String get discoverPeersNothingNew => 'ピアのサーバーには、この曲の新しい一致はありません。';

  @override
  String get autoDjSonicTitle => 'サウンドの類似性';

  @override
  String get autoDjSonicSeedLabel => 'シード曲';

  @override
  String get autoDjSonicSeedNone => 'シードなし — 再生中の曲がセッションの基準になります。';

  @override
  String get autoDjSonicSeedBanner => 'シード曲を選択 — ライブラリ内の好きな曲をタップ';

  @override
  String get autoDjSonicSeedSearchHint => '曲を検索…';

  @override
  String get autoDjSonicSeedRandom => 'ランダムな曲';

  @override
  String get autoDjSonicSeedRemove => 'シード曲を削除';

  @override
  String get autoDjSonicSeedFailed => '曲を取得できませんでした';

  @override
  String get autoDjSeedNoMatch => 'フィルターに合う曲がありません';

  @override
  String get discoverFindSimilar => '似ている曲を探す';

  @override
  String get discoverStartSession => 'ソニックセッションを開始';

  @override
  String get discoverStartSessionSubtitle => 'この曲に似た音楽をエンドレス再生 — キューは置き換えられます。';

  @override
  String get discoverStartSessionSubtitleRandom =>
      'ランダムな曲から始まるエンドレス再生 — キューは置き換えられます。';

  @override
  String get discoverSessionStarted => 'ソニックセッションを開始しました — Auto DJ がオンです。';

  @override
  String get autoDjSonicAnchorRolling => '流れに任せる';

  @override
  String get autoDjSonicAnchorLocked => 'シード曲に固定';

  @override
  String get autoDjSonicAnchorRollingHint =>
      '各曲はセッションの最近のサウンドに従います — 徐々に変化することがあります。';

  @override
  String get autoDjSonicAnchorLockedHint => 'セッション中はすべての曲がシード曲に近いサウンドになります。';

  @override
  String get trackAddToPlaylist => 'プレイリストに追加';

  @override
  String get trackAddToPlaylistFailed => 'プレイリストに追加できませんでした。';

  @override
  String get discoverPlayPathTo => 'この曲からパスを再生…';

  @override
  String get pathScreenTitle => 'ソニックパス';

  @override
  String get pathStartNotAnalyzed =>
      '開始曲はまだ解析されていません — ディスカバリースキャンを待つか、別の曲を選んでください。';

  @override
  String get pathEndNotAnalyzed =>
      '目的曲はまだ解析されていません — ディスカバリースキャンを待つか、別の曲を選んでください。';

  @override
  String get pathStartSong => '開始曲';

  @override
  String get pathEndSong => '目的曲';

  @override
  String get pathLength => '長さ';

  @override
  String get pathRegenerate => '再生成';

  @override
  String get pathSaveAsPlaylist => 'プレイリストとして保存';

  @override
  String get pathSetupHint => '開始曲と目的曲を選ぶと、その間の旅路が自動で埋まります。';

  @override
  String get pathNotSet => '未設定';

  @override
  String get pathUsePlaying => '再生中の曲を使う';

  @override
  String get pathSearchSong => '検索';

  @override
  String get pathBrowseLibrary => 'ライブラリを見る';

  @override
  String get pathBuild => '旅路を作成';

  @override
  String get pathStartOver => '最初からやり直す';

  @override
  String get pathPickBannerStart => '開始曲を選択 — ライブラリ内の好きな曲をタップ';

  @override
  String get pathPickBannerEnd => '目的曲を選択 — ライブラリ内の好きな曲をタップ';

  @override
  String get pathNothingPlaying => '再生中の曲がありません';

  @override
  String pathPickOnServer(String server) {
    return '$server の曲を選んでください';
  }

  @override
  String get welcomeTranslationNote => 'この言語は機械翻訳されているため、不自然な表現が含まれることがあります。';

  @override
  String get welcomeTranslationCta => 'mStream の翻訳に協力する';

  @override
  String get setupTitle => 'かんたん設定';

  @override
  String get setupSkip => 'スキップ';

  @override
  String get setupNext => '次へ';

  @override
  String get setupFinish => '完了';

  @override
  String get setupBack => '戻る';

  @override
  String get setupAccentTitle => '色を選ぶ';

  @override
  String get setupAccentBody =>
      'アクセントカラーはボタン・スライダー・プレーヤーの操作部分に使われます。タップして試してみてください。';

  @override
  String get setupPlaybackTitle => '曲をタップしたときの動作';

  @override
  String get setupOfflineTitle => 'キューをオフラインで保持';

  @override
  String get realAudioNoMic => 'mStream がマイクを使用することはありません。';

  @override
  String get playlistEmpty => 'プレイリストは空です';

  @override
  String get trackRating => '評価';

  @override
  String albumDiscNumber(int n) {
    return 'ディスク $n';
  }

  @override
  String get autoDjStartPickBanner => '最初の曲を選択 — ライブラリ内の好きな曲をタップ';

  @override
  String get autoDjStartAskShort => '確認する';

  @override
  String serverVersionLabel(String version) {
    return 'サーバー v$version';
  }

  @override
  String get serverVersionUnknown => 'サーバーのバージョン不明';

  @override
  String get serverUpdateUrgent => 'サーバーを更新してください';

  @override
  String get serverUpdateAvailable => 'サーバーの更新があります';

  @override
  String serverTooOldWarning(String version) {
    return 'このサーバーは v$version です。v5.5 以降が必要な一部の機能は利用できません。';
  }

  @override
  String get torrentScreenTitle => 'トレント追加';

  @override
  String get torrentNoServer => 'サーバーが設定されていません。';

  @override
  String get torrentServerLabel => 'サーバー';

  @override
  String get torrentLibraryLabel => 'ライブラリ';

  @override
  String get torrentNoLibraries => 'このサーバーにはライブラリがありません';

  @override
  String get torrentSourceLabel => 'ソース';

  @override
  String get torrentChooseFile => '.torrent ファイルを選択';

  @override
  String get torrentOr => 'または';

  @override
  String get torrentMagnetLabel => 'マグネットリンク';

  @override
  String get torrentMagnetInvalid => '有効なマグネットリンクではありません';

  @override
  String torrentNotATorrent(String name) {
    return '「$name」は .torrent ファイルではありません';
  }

  @override
  String get torrentOpenWith => '別のアプリで開く';

  @override
  String get torrentOpenWithNone => 'この端末には .torrent ファイルを開けるアプリがありません';

  @override
  String get torrentOpenWithFailed => 'トレントを別のアプリに渡せませんでした';

  @override
  String get torrentIntentTitle => 'トレントを受信しました';

  @override
  String get torrentIntentBody => 'mStream サーバーのライブラリに追加するか、別のアプリに渡します。';

  @override
  String get torrentIntentAdd => 'mStream に追加';

  @override
  String get torrentIntentDontAsk => '常に mStream に追加し、今後確認しない';

  @override
  String get settingsTorrentAskTitle => 'トレントの処理方法を確認する';

  @override
  String get settingsTorrentDefaultTitle => 'トレントのデフォルトアプリ';

  @override
  String get settingsTorrentDefaultSub => 'Android の設定を開きます';

  @override
  String get settingsTorrentDefaultFailed => 'Android の設定を開けませんでした';

  @override
  String get torrentAutoDetect => 'メタデータを自動検出';

  @override
  String get torrentDetecting => '検出中…';

  @override
  String get torrentDetectNoMetadata => 'メタデータが不足しています — 手動で入力してください';

  @override
  String get torrentDetected => 'メタデータを検出しました';

  @override
  String get torrentDetectGuess => '推定結果です — 内容を確認してください';

  @override
  String get torrentMetadataLabel => 'メタデータ';

  @override
  String get torrentArtistLabel => 'アーティスト';

  @override
  String get torrentAlbumLabel => 'アルバム';

  @override
  String get torrentYearLabel => '年';

  @override
  String get torrentDestinationLabel => '保存先';

  @override
  String get torrentPathLabel => 'ライブラリ内のパス';

  @override
  String torrentPreviewNoLibrary(String path) {
    return '‹ライブラリ未選択›/$path';
  }

  @override
  String get torrentPreviewContents => '‹トレントの内容›';

  @override
  String get torrentRenameRoot => 'トレントのルートフォルダ名を変更';

  @override
  String get torrentRenameRootSub => '保存先フォルダ名に合わせる';

  @override
  String get torrentForceFresh => '強制的に新規ダウンロード';

  @override
  String get torrentForceFreshSub => 'サーバー上の既存ファイルを確認しない';

  @override
  String get torrentSubmit => 'トレントを追加';

  @override
  String get torrentSubmitting => '追加中…';

  @override
  String get torrentUnavailable => 'このサーバーではトレントを利用できません。';

  @override
  String get torrentPickLibrary => 'ライブラリを選択してください';

  @override
  String get torrentOneSource => 'マグネットリンクか .torrent ファイルのどちらか 1 つを指定してください';

  @override
  String get torrentPathEmpty => '保存先パスが空です';

  @override
  String get torrentSeeded => '既にディスク上にあります — シード中';

  @override
  String get torrentAlreadyInClient => '既にトレントクライアントにあります';

  @override
  String get torrentInvalidFile => '無効なトレントファイル';

  @override
  String get torrentSeedCheckFailed => '既存ファイルを確認できませんでした — 新規ダウンロードします';

  @override
  String get torrentPartialTitle => '一部のファイルは既に存在します';

  @override
  String get torrentPartialBody => '既存のコピーを指定してシードし、足りないファイルだけをダウンロードします。';

  @override
  String torrentPartialCount(String matched, String total) {
    return '$matched/$total ファイルがここにあります';
  }

  @override
  String torrentPartialMissing(String missing) {
    return ' · 残り $missing をダウンロード';
  }

  @override
  String get torrentDownloadFresh => 'そのまま新規ダウンロード';

  @override
  String get torrentMatchNoFolder =>
      'この候補にはフォルダ名がありません — 「そのまま新規ダウンロード」を使ってください';

  @override
  String torrentAdded(String name) {
    return '「$name」を追加しました';
  }

  @override
  String torrentDuplicate(String name) {
    return '「$name」は既にクライアントにあります';
  }

  @override
  String serverPickerVia(String parent) {
    return '$parent 経由';
  }

  @override
  String get browserFederatedReadOnly => '読み取り専用サーバー';

  @override
  String get browserFederatedReadOnlyNote => 'プレイリストと評価は自分のサーバーに残ります';

  @override
  String get federatedShareUnavailable =>
      '共有サーバー上の曲はここから共有できません — 他の人のライブラリにあるためです。';

  @override
  String get federatedForget => '忘れる';

  @override
  String get federatedHide => 'セレクターで非表示にする';

  @override
  String get federatedShow => 'セレクターに表示する';

  @override
  String federatedNoLongerListed(String parent) {
    return '$parent による共有は終了しました';
  }

  @override
  String get federationTitle => 'フェデレーション';

  @override
  String get federationStatusOn => 'オン · リレーに接続済み';

  @override
  String get federationStatusConnecting => 'オン · 接続中…';

  @override
  String get federationStatusOff => 'オフ';

  @override
  String get federationStatusUnavailable => 'このプラットフォームでは利用できません';

  @override
  String get federationSharedWithYou => '共有されているライブラリ';

  @override
  String get federationRequestsSection => 'リクエスト';

  @override
  String get federationYourSharedLibraries => '自分が共有しているライブラリ';

  @override
  String get federationAddPeer => 'ピアを追加';

  @override
  String get federationShareLibrary => 'ライブラリを共有';

  @override
  String get federationNoPeersYet => 'このサーバーにはまだ何も共有されていません。';

  @override
  String get federationNoKeysYet => 'チケットはまだありません — ライブラリを共有して発行しましょう。';

  @override
  String get federationNoRequests =>
      'リクエストはまだありません — ディスカバリーネットワーク上のサーバーがここであなたを見つけられます。';

  @override
  String get federationClipboardTicket => 'クリップボードにチケットがあります';

  @override
  String federationTicketPreview(String name, String libraries) {
    return '$name · 共有: $libraries';
  }

  @override
  String federationTicketPreviewNoLibraries(String name) {
    return '$name';
  }

  @override
  String get federationUnnamedServer => '名前のないサーバー';

  @override
  String get federationAddPeerAction => 'ピアを追加';

  @override
  String get federationPeerLive => '接続済み';

  @override
  String get federationPeerConnecting => '接続中…';

  @override
  String get federationPeerDirectTunnel => '直接トンネル';

  @override
  String federationPeerViaParent(String parent) {
    return '$parent 経由';
  }

  @override
  String federationPeerViaTunnel(String parent) {
    return '$parent のトンネル経由';
  }

  @override
  String get federationPeerMissing => '共有が終了しました';

  @override
  String get federationPeerHidden => 'セレクターで非表示';

  @override
  String federationMemberNote(String server) {
    return '共有の管理は管理者の役割です。チケットの発行、ピアの追加、ペアリングリクエストへの返答には $server への管理者サインインが必要です — 管理パネルを開くのと同じサインインです。';
  }

  @override
  String get federationRestrictedNote =>
      'このサーバーは自身のネットワーク内からの管理 API 呼び出ししか受け付けません。自宅のネットワークから接続して共有を管理してください。';

  @override
  String get federationDisabledNote => 'このサーバーでは管理 API が無効になっています。';

  @override
  String get federationUnsupportedNote =>
      'このサーバーは古すぎて、アプリからフェデレーションを管理できません。mStream を更新してください。';

  @override
  String get federationLoadFailed => 'サーバーに接続できませんでした。';

  @override
  String get federationRetry => '再試行';

  @override
  String get federationOffTitle => '友達のサーバーとライブラリを共有';

  @override
  String get federationOffBody =>
      '2 台の mStream サーバーをペアリングすると、お互いの音楽を聴けます。やり取りするのはチケット — メッセージで送る、スキャンする、貼り付ける。';

  @override
  String get federationOffPoint1Title => '読み取り専用、エンドツーエンド暗号化';

  @override
  String get federationOffPoint1Body => 'プレイリストと評価はサーバーの外に出ません';

  @override
  String get federationOffPoint2Title => 'ポート開放も DNS も不要';

  @override
  String get federationOffPoint2Body => 'iroh が経路を見つけます — 可能なら直接、必要ならリレー経由で';

  @override
  String get federationOffPoint3Title => '取り消せるチケット';

  @override
  String get federationOffPoint3Body => 'それぞれ一度だけ使え、いつでも無効にできます';

  @override
  String get federationOffAdminOnly => 'オンにできるのはサーバーの管理者だけです。';

  @override
  String federationOffMemberNote(String server) {
    return '$server ではフェデレーションがオフです。管理者がオンにできます。';
  }

  @override
  String get federationTurnOn => 'フェデレーションをオンにする';

  @override
  String get federationUnavailableNote =>
      'iroh コンポーネントにこのサーバーの OS/CPU 向けビルドがないため、フェデレーションのエンドポイントをここで実行できません。';

  @override
  String get federationTurnedOn => 'フェデレーションはオンです';

  @override
  String get federationTurnedOff => 'フェデレーションはオフです';

  @override
  String get federationToggleFailed => 'フェデレーション設定を変更できませんでした。';

  @override
  String get federationSettingsTitle => 'フェデレーション設定';

  @override
  String get federationSwitchSubtitle => 'ピアツーピア、エンドツーエンド暗号化。ポート開放も DNS も不要。';

  @override
  String get federationStatusSection => '状態';

  @override
  String get federationConnectedRelay => 'リレーに接続済み';

  @override
  String get federationNotRunning => 'エンドポイントが動作していません';

  @override
  String get federationEndpointId => 'エンドポイント ID';

  @override
  String get federationEndpointCopied => 'エンドポイント ID をコピーしました';

  @override
  String get federationPairingRequestsSection => 'ペアリングリクエスト';

  @override
  String get federationRequestsInboxTitle => 'ディスカバリーネットワークからのリクエストを受け付ける';

  @override
  String get federationRequestsInboxSubtitle =>
      'デフォルトはオフ。オフの間、新しいリクエストはトランスポート層で拒否されますが、自分が送ったリクエストへの返答は届きます。';

  @override
  String get federationInboxFailed => 'リクエストの受信設定を変更できませんでした。';

  @override
  String get federationDefaultsSection => '新しいチケットのデフォルト';

  @override
  String get federationDefaultsNote => 'サーバー設定より — チケットごとに変更できます';

  @override
  String get federationOffWarning =>
      'フェデレーションをオフにすると、すべてのピア接続が切れ、再びオンにするまでチケットは非表示になります。ピア側のチケットは残ります。';

  @override
  String federationRequestWantsToPair(String name) {
    return '$name がペアリングを希望しています';
  }

  @override
  String federationRequestToName(String name) {
    return '$name へのリクエスト';
  }

  @override
  String federationRequestOffers(String libraries) {
    return '提供: $libraries';
  }

  @override
  String get federationRequestOffersNothing => '提供なし';

  @override
  String federationRequestYouOffered(String libraries) {
    return 'あなたの提供: $libraries';
  }

  @override
  String get federationRequestYouOfferedNothing => 'あなたの提供なし';

  @override
  String get federationReqSending => '送信中…';

  @override
  String get federationReqWaiting => '相手の返答待ち';

  @override
  String get federationReqSharingBack => 'お返しに共有中…';

  @override
  String get federationReqNeedsAnswer => '返答が必要です';

  @override
  String get federationReqSendingTicket => 'チケットを送信中…';

  @override
  String get federationReqWaitingShare => '相手の共有待ち';

  @override
  String get federationReqDeclined => '拒否されました';

  @override
  String get federationReqYouDeclined => '拒否しました';

  @override
  String get federationReqInboxClosed => '相手の受信箱は閉じています';

  @override
  String get federationReqFederated => 'フェデレーション済み';

  @override
  String get federationReqWithdrawn => '取り下げ';

  @override
  String get federationReqExpired => '期限切れ';

  @override
  String get federationAccept => '承認…';

  @override
  String get federationAcceptAndShare => '承認して共有';

  @override
  String get federationDecline => '拒否';

  @override
  String get federationCancelRequest => 'リクエストを取り消す';

  @override
  String get federationDismiss => '閉じる';

  @override
  String get federationRequestTitle => 'ペアリングリクエスト';

  @override
  String federationRequestReceived(String ago) {
    return '$agoにディスカバリーネットワーク経由で受信';
  }

  @override
  String federationRequestSent(String ago) {
    return '$agoにディスカバリーネットワーク経由で送信';
  }

  @override
  String get federationShareBack => 'お返しに共有';

  @override
  String get federationShareBackNote =>
      '承認するまで何も変わりません。チェックしたライブラリ（1 つ以上）への読み取り専用アクセスが相手に与えられます。';

  @override
  String get federationTheirLimits => '相手の制限';

  @override
  String get federationChange => '変更';

  @override
  String get federationRequestIgnored => 'このサーバーからのリクエストは 7 日間無視されます';

  @override
  String get federationRequestAccepted => 'リクエストを承認しました';

  @override
  String get federationRequestDeclined => 'リクエストを拒否しました';

  @override
  String get federationRequestCancelled => 'リクエストを取り下げました';

  @override
  String get federationRequestActionFailed => 'リクエストを更新できませんでした。';

  @override
  String get federationTicketNameLabel => '誰のためのチケットですか？';

  @override
  String get federationTicketNameHint =>
      'この名前はあなたにしか見えません — 一覧でチケットを見分けるためのものです。';

  @override
  String get federationLibrariesTheyCanRead => '相手が読めるライブラリ';

  @override
  String get federationLimitsSection => '制限';

  @override
  String get federationExactNumbers => '数値で指定';

  @override
  String get federationPresets => 'プリセット';

  @override
  String get federationLimitStreamRate => 'ストリーミング速度';

  @override
  String get federationLimitPerDay => '1 日あたり';

  @override
  String get federationLimitStreams => '同時ストリーム数';

  @override
  String get federationLimitExpires => '有効期限';

  @override
  String get federationUnlimited => '無制限';

  @override
  String get federationNever => 'なし';

  @override
  String federationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日',
    );
    return '$_temp0';
  }

  @override
  String get federationOneYear => '1 年';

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
    return '1 日 $n MB';
  }

  @override
  String federationGbPerDay(int n) {
    return '1 日 $n GB';
  }

  @override
  String federationStreamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ストリーム',
    );
    return '$_temp0';
  }

  @override
  String get federationNeverExpires => '無期限';

  @override
  String federationExpiresIn(String when) {
    return '期限: $when';
  }

  @override
  String get federationExpired => '期限切れ';

  @override
  String federationInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日後',
    );
    return '$_temp0';
  }

  @override
  String federationInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 時間後',
    );
    return '$_temp0';
  }

  @override
  String get federationStreamRateField => 'ストリーミング速度（kbps、0 = 無制限）';

  @override
  String get federationPerDayField => '1 日の上限（MB、0 = 無制限）';

  @override
  String get federationStreamsField => '最大ストリーム数（0 = 無制限）';

  @override
  String get federationExpiresField => '有効期限（日数、0 = 無期限）';

  @override
  String get federationCreateTicket => 'チケットを発行';

  @override
  String get federationMintFailed => 'チケットを発行できませんでした。';

  @override
  String get federationNoLibraries => 'このサーバーには共有できるライブラリがありません。';

  @override
  String get federationTicketTitle => 'チケット';

  @override
  String federationTicketFor(String name) {
    return '$name 用のチケット';
  }

  @override
  String federationTicketReads(String libraries) {
    return '読み取り: $libraries';
  }

  @override
  String get federationTicketQrHint => '同じ部屋にいるなら、これをスキャンしてもらいましょう。';

  @override
  String get federationTicketWarning =>
      'このチケットを持つ人は、使用または取り消されるまでこれらのライブラリを読めます。プライベートな手段で送ってください — 最初に使ったサーバーのものになります。';

  @override
  String get federationCopyTicket => 'チケットをコピー';

  @override
  String get federationTicketCopied => 'チケットをコピーしました';

  @override
  String get federationSendByText => 'メッセージで送る…';

  @override
  String get federationTicketRevokeNote =>
      'フェデレーション画面からいつでも取り消せます。相手が再インストールした場合は「使用状態をリセット」でチケットを再び使えるようにできます。';

  @override
  String get federationTicketNotRunning =>
      'フェデレーションのエンドポイントが動作していないため、送るチケットがまだありません。フェデレーションをオンにしてから戻ってきてください。';

  @override
  String federationShareMessage(String libraries, String ticket) {
    return 'mStream の音楽ライブラリを共有します — $libraries（読み取り専用）。mStream アプリで「フェデレーション → ピアを追加」を開き、このチケットを貼り付けてください:\n\n$ticket\n\n一度だけ使えます — いつでも取り消せます。';
  }

  @override
  String get federationShareSubject => 'mStream フェデレーションチケット';

  @override
  String get federationKeyClaimed => '使用済み';

  @override
  String get federationKeyNotClaimed => '未使用';

  @override
  String federationKeyTodayUsage(String amount) {
    return '今日 $amount';
  }

  @override
  String federationKeyLastUsed(String ago) {
    return '最終使用: $ago';
  }

  @override
  String get federationKeyNeverUsed => '使用履歴なし';

  @override
  String federationKeyClaimedAgo(String ago) {
    return '使用開始: $ago';
  }

  @override
  String get federationResetBinding => '使用状態をリセット';

  @override
  String get federationResetBindingNote => '相手が再インストールした場合に、チケットを再び使えるようにします。';

  @override
  String get federationBindingReset => 'チケットを再び使えるようになりました';

  @override
  String get federationRevoke => '取り消す';

  @override
  String federationRevokeConfirm(String name) {
    return 'このチケットを取り消しますか？$name はすぐにアクセスできなくなります。';
  }

  @override
  String get federationRevoked => 'チケットを取り消しました';

  @override
  String get federationSaveLimits => '制限を保存';

  @override
  String get federationLimitsSaved => '制限を保存しました';

  @override
  String get federationLimitsFailed => '制限を保存できませんでした。';

  @override
  String get federationSend => '送る';

  @override
  String get federationKeyTitle => '共有ライブラリ';

  @override
  String federationActionFailed(String error) {
    return '失敗しました: $error';
  }

  @override
  String get federationTheirTicket => '相手のチケット';

  @override
  String get federationScanQr => 'QR コードをスキャン';

  @override
  String get federationScannerTitle => 'フェデレーションチケットをスキャン';

  @override
  String get federationPaste => '貼り付け';

  @override
  String get federationTicketPasted => 'クリップボードから貼り付けました。';

  @override
  String get federationNotATicket => 'フェデレーションチケットではないようです。';

  @override
  String get federationTicketTooNew =>
      'このチケットは、このアプリが対応していない新しい mStream のものです。';

  @override
  String get federationTicketExpiredNote => 'このチケットは期限切れです。';

  @override
  String get federationDisplayName => '表示名';

  @override
  String get federationDisplayNameHint => '任意 — サーバーセレクターでの表示名です。';

  @override
  String federationSharesLibraries(String libraries) {
    return '共有: $libraries';
  }

  @override
  String get federationSharesUnknown => 'チケットにライブラリの記載がありません';

  @override
  String federationValidUntil(String date) {
    return '$date まで有効';
  }

  @override
  String federationAddPeerShowsUnder(String server) {
    return '$server の下に表示されます';
  }

  @override
  String federationAddPeerReadOnly(String branch, String name) {
    return '読み取り専用 · セレクターでは $branch $name';
  }

  @override
  String get federationAddPeerDials => 'あなたのサーバーが iroh で接続します';

  @override
  String get federationAddPeerEncrypted => 'エンドツーエンド暗号化 · ポート開放不要';

  @override
  String get federationAddPeerNoTicket => 'チケットがまだない場合は、相手にメッセージで送ってもらいましょう。';

  @override
  String federationPeerAdded(String name) {
    return '$name を追加しました';
  }

  @override
  String get federationAddPeerFailed => 'ピアを追加できませんでした。';

  @override
  String get federationPeerAlreadyAdded => 'このチケットは既にピアとして追加されています。';

  @override
  String get federationLibrariesYouCanRead => '読めるライブラリ';

  @override
  String get federationDiscoverySection => 'ディスカバリー';

  @override
  String get federationAskPeerSimilar => '似ている音楽をこのピアに問い合わせる';

  @override
  String get federationAskPeerSimilarNote => '再生中の曲の情報を送ります — このピアにのみ。';

  @override
  String get federationAutoDjSection => 'Auto DJ';

  @override
  String get federationAutoDjParticipates => 'マルチサーバー Auto DJ に参加';

  @override
  String get federationAutoDjParticipatesNote => 'DJ がオンのとき、自身のライブラリから曲を返します';

  @override
  String get federationAutoDjNotCandidate => 'Auto DJ の候補ではありません';

  @override
  String get federationAutoDjNotCandidateNote => 'ソニック選曲に応答できるサーバーが必要です';

  @override
  String get federationTest => 'テスト';

  @override
  String get federationTesting => 'テスト中…';

  @override
  String get federationTestOk => '到達可能';

  @override
  String federationTestFailed(String error) {
    return '到達できませんでした: $error';
  }

  @override
  String federationCheckedAgo(String ago) {
    return '確認: $ago';
  }

  @override
  String get federationNeverTested => '未テスト';

  @override
  String federationLastSeen(String ago) {
    return '最終検出: $ago';
  }

  @override
  String get federationBrowseLibrary => 'このライブラリを見る';

  @override
  String get federationRemovePeer => 'ピアを削除';

  @override
  String federationRemovePeerConfirm(String name) {
    return '$name を削除しますか？このピアからキューに入れた曲は再生できなくなります。';
  }

  @override
  String federationPeerRemoved(String name) {
    return '$name を削除しました';
  }

  @override
  String get federationShowInPicker => 'サーバーセレクターに表示';

  @override
  String get federationShowInPickerNote => '非表示のピアでも、キューに入れた曲はそのまま再生されます。';

  @override
  String get federationPeerReadOnlyNote => '読み取り専用 — プレイリストと評価は自分のサーバーに残ります。';

  @override
  String get federationPeerLibrariesUnknown =>
      'まだ一覧がありません — 一度開くとライブラリが読み込まれます。';

  @override
  String get federationTransportDirect => 'この端末からの直接トンネル';

  @override
  String get federationTransportRelay => 'リレー待機中';

  @override
  String federationTransportViaParent(String parent) {
    return '$parent 経由';
  }

  @override
  String federationTransportViaParentTunnel(String parent) {
    return '$parent のトンネル経由';
  }

  @override
  String get federationDiscoveryFailed => 'ディスカバリー設定を変更できませんでした。';

  @override
  String get agoJustNow => 'たった今';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分前',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 時間前',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日前',
    );
    return '$_temp0';
  }

  @override
  String get browserP2pNetwork => 'P2P ネットワーク';

  @override
  String get browserP2pOn => 'オン';

  @override
  String get browserP2pOff => 'オフ';

  @override
  String get p2pTitle => 'P2P ネットワーク';

  @override
  String get p2pStatusConnected => '接続済み';

  @override
  String p2pNeighborsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '隣接 $count 台',
    );
    return '$_temp0';
  }

  @override
  String p2pAnnouncingAs(String name) {
    return '$name として公開中';
  }

  @override
  String get p2pStatusSearching => '参加済み · 隣接サーバーを待っています';

  @override
  String p2pStatusReconnecting(int n) {
    return '再接続中 · $n 回目';
  }

  @override
  String get p2pStatusNotJoined => 'まだ参加していません';

  @override
  String get p2pStatusOff => 'オフ';

  @override
  String get p2pStatusUnavailable => 'このプラットフォームでは利用できません';

  @override
  String get p2pStatNeighbors => 'メッシュの隣接サーバー';

  @override
  String get p2pStatNeighborsSub => '有効なゴシップ接続';

  @override
  String get p2pStatKnown => '既知のサーバー';

  @override
  String p2pStatKnownSub(int hidden, int blocked) {
    return '非表示 $hidden · ブロック $blocked';
  }

  @override
  String get p2pStatHeld => '保持中のスナップショット';

  @override
  String p2pStatHeldOf(int held, int max) {
    return '$held / $max';
  }

  @override
  String p2pStatStorage(String used, String cap) {
    return '$used / $cap';
  }

  @override
  String get p2pStatTracks => 'ピアの曲';

  @override
  String p2pStatTracksSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '検索可能、$count ライブラリ',
    );
    return '$_temp0';
  }

  @override
  String get p2pActivity => 'アクティビティ';

  @override
  String get p2pActivitySubtitle => '新しい順 · メモリ内のみ';

  @override
  String get p2pActivityEmpty =>
      'まだありません — メッシュへの参加、スナップショットの取得、ローテーション、復旧のイベントが発生次第ここに表示されます。';

  @override
  String get p2pActivityNote => '完全な履歴はサーバーのログにあります。';

  @override
  String get p2pFromNetwork => 'ネットワークから';

  @override
  String get p2pFindSimilar => 'ネットワークで似た音楽を探す';

  @override
  String p2pFindSimilarSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再生中の曲で「似た曲」を開きます · 取得済み $count ライブラリからの候補',
    );
    return '$_temp0';
  }

  @override
  String get p2pFindSimilarNothingPlaying =>
      'まず何かを再生してください — 「似た曲」は再生中の曲に追従します';

  @override
  String get p2pNewArtistsOnlySub => 'このライブラリに既にいるアーティストの候補を隠す';

  @override
  String get p2pServersYouFollow => 'フォロー中のサーバー';

  @override
  String get p2pServersOnNetwork => 'ネットワーク上のサーバー';

  @override
  String get p2pNoServersYet =>
      'まだサーバーが見つかりません — 友達のチケットでサーバーを追加するか、ゴシップが広がるまで 1 分ほど待ってください。';

  @override
  String p2pHiddenIncompatible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 台のサーバーを非表示 — モデルが非互換',
    );
    return '$_temp0';
  }

  @override
  String get p2pShow => '表示';

  @override
  String get p2pHide => '隠す';

  @override
  String get p2pBefriend => 'サーバーを友達に追加';

  @override
  String get p2pOnline => 'オンライン';

  @override
  String p2pOfflineFor(String ago) {
    return 'オフライン $ago';
  }

  @override
  String p2pTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0';
  }

  @override
  String p2pSeedersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'シーダー $count',
    );
    return '$_temp0';
  }

  @override
  String get p2pChipDownloaded => '取得済み';

  @override
  String get p2pChipUpdate => '更新あり';

  @override
  String get p2pChipNotDownloaded => '未取得';

  @override
  String get p2pChipPinned => '固定';

  @override
  String get p2pChipIncompatible => '非互換モデル';

  @override
  String get p2pChipFederated => 'フェデレーション済み';

  @override
  String get p2pChipTheyAsked => '相手からのリクエスト';

  @override
  String get p2pChipRequestSent => 'リクエスト送信済み';

  @override
  String get p2pSearchingTitle => 'ピアを探しています';

  @override
  String get p2pSearchingBody => 'メッシュは 1 分ほどで形成されます。この画面は自動で更新されます。';

  @override
  String get p2pReconnectingTitle => '再接続中';

  @override
  String p2pReconnectingBody(int n) {
    return 'サイドカーが停止したため再起動しています（$n 回目） — 操作は不要です。';
  }

  @override
  String get p2pJoinTitle => '他の人のライブラリからのおすすめ';

  @override
  String get p2pWhatShared => '共有される内容';

  @override
  String get p2pShared1 => 'メタデータのみのスナップショット';

  @override
  String get p2pShared1Sub => 'アーティスト、タイトル、長さ、音の指紋 — 音声ファイルは一切含まれません';

  @override
  String get p2pShared2 => 'サーバーの名前と説明';

  @override
  String get p2pShared2Sub => 'ネットワーク上の全員に公開され、デフォルトでは公開コミュニティネットワークに載ります';

  @override
  String get p2pHowYouAppear => '表示のされ方';

  @override
  String get p2pServerName => 'サーバー名';

  @override
  String get p2pServerNameHint =>
      '18,000 台の「mStream」の隣に並ぶ「mStream」は、まず変えたくなる名前です。';

  @override
  String get p2pDescription => '説明';

  @override
  String get p2pDescriptionHint => '180 文字まで、任意。';

  @override
  String get p2pAlsoAcceptRequests => 'フェデレーションのリクエストも受け付ける';

  @override
  String get p2pAlsoAcceptRequestsSub =>
      'ライブラリ共有への招待です — 個別に承認するまで何も共有されません。フェデレーションがオンになります。';

  @override
  String get p2pJoin => 'ネットワークに参加';

  @override
  String get p2pJoining => '参加中…';

  @override
  String get p2pJoined => 'ディスカバリーネットワークに参加しました — メッシュの形成に 1 分ほどかかります。';

  @override
  String p2pJoinFailed(String error) {
    return '参加できませんでした: $error';
  }

  @override
  String p2pInboxFailed(String error) {
    return 'ディスカバリーはオンですが、リクエストの受信箱を開始できませんでした: $error';
  }

  @override
  String get p2pUnavailableNote =>
      'このプラットフォーム向けの p2p-sidecar が見つからず、ダウンロード可能なビルドもありません — ネットワークは利用できません。';

  @override
  String get p2pWillDownloadNote => 'サイドカーがまだインストールされていません。参加時に先にダウンロードします。';

  @override
  String get p2pAdminOnlyNote => '参加できるのはサーバーの管理者だけです。';

  @override
  String p2pMemberOffNote(String server) {
    return '$server ではディスカバリーネットワークがオフです。管理者が参加できます。';
  }

  @override
  String p2pMemberNote(String server) {
    return '参加・招待・スナップショットの管理は管理者の役割です。$server に管理者としてサインインすると、ここでネットワークを管理できます。';
  }

  @override
  String get p2pSnapshotSection => 'スナップショット';

  @override
  String p2pDownloadedSize(String size) {
    return '取得済み · $size';
  }

  @override
  String p2pSnapshotSeq(int seq) {
    return 'スナップショット $seq';
  }

  @override
  String p2pNewerAnnounced(int seq) {
    return '新しいもの（$seq）が公開されています';
  }

  @override
  String get p2pNotDownloaded => '未取得';

  @override
  String get p2pNotDownloadedSub => '取得すると「ディスカバー」から検索できます';

  @override
  String get p2pDownload => '取得';

  @override
  String get p2pUpdate => '更新';

  @override
  String get p2pDownloading => '取得中…';

  @override
  String get p2pDownloaded => 'スナップショットを取得しました';

  @override
  String p2pDownloadFailed(String error) {
    return 'スナップショットを取得できませんでした: $error';
  }

  @override
  String get p2pPin => 'このスナップショットを固定';

  @override
  String p2pPinSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ローテーションは $count 日後に使用の少ないスナップショットを解放します。固定したものは残ります。',
    );
    return '$_temp0';
  }

  @override
  String get p2pPinSubNoRotation => 'ローテーションはオフです。固定したスナップショットは容量不足でも残ります。';

  @override
  String get p2pRemoveSnapshot => 'スナップショットを削除';

  @override
  String get p2pSnapshotRemoved => 'スナップショットを削除しました';

  @override
  String get p2pHeldSince => '保持開始';

  @override
  String get p2pTracksLabel => '曲';

  @override
  String get p2pSeedersLabel => 'シーダー';

  @override
  String get p2pSeedersSub => 'スナップショットを配信中';

  @override
  String get p2pFederatedWithYou => 'フェデレーション済み';

  @override
  String get p2pFederatedWithYouSub => '「フェデレーション」を開くと互いに読めるものを確認できます';

  @override
  String get p2pTheyAskedYou => 'フェデレーションのリクエストが届いています';

  @override
  String get p2pTheyAskedYouSub => '「フェデレーション」でリクエストを確認';

  @override
  String get p2pRequestSentTitle => 'リクエスト送信済み';

  @override
  String get p2pRequestSentSub => '相手の返答待ち · 「フェデレーション」で確認';

  @override
  String get p2pAskToFederate => 'ライブラリの共有を依頼';

  @override
  String get p2pAskToFederateSub => 'ネットワーク経由でリクエストを送ります — 今は何も変わりません';

  @override
  String get p2pOpen => '開く';

  @override
  String get p2pReview => '確認';

  @override
  String get p2pForget => 'このサーバーを忘れる';

  @override
  String get p2pForgetSub => 'オフラインで何も取得していません。再び見つかれば戻ります';

  @override
  String p2pForgotten(String name) {
    return '$name を忘れました';
  }

  @override
  String get p2pBlockServer => 'サーバーをブロック';

  @override
  String p2pBlockConfirm(String name) {
    return '$name をブロックしますか？公開情報は無視され、スナップショットは削除されます。';
  }

  @override
  String p2pBlocked(String name) {
    return '$name をブロックしました';
  }

  @override
  String get p2pUnblock => 'ブロック解除';

  @override
  String get p2pUnblocked => 'サーバーのブロックを解除しました';

  @override
  String get p2pIncompatibleNote =>
      '埋め込みモデルが非互換です — このライブラリは、このサーバーの類似検索には使えません。';

  @override
  String get p2pCompatible => '互換モデル';

  @override
  String get p2pModelUnknown => 'モデル不明';

  @override
  String get p2pNoDescription => '説明はありません。';

  @override
  String get p2pUnnamedServer => '名前のないサーバー';

  @override
  String get p2pFederateTitle => 'フェデレーションを依頼';

  @override
  String get p2pFederateNote =>
      'ディスカバリーネットワーク経由でリクエストを送ります。今はアクセスは交換されません — 相手にはあなたの名前、メッセージ、提供内容が見えます。ライブラリは相手が承認した場合にのみ共有されます。';

  @override
  String get p2pMessage => 'メッセージ';

  @override
  String p2pMessageHint(int n) {
    return '任意 · $n / 500';
  }

  @override
  String get p2pShareBackLibraries => '相手が承認したときにお返しに共有するライブラリ';

  @override
  String get p2pShareBackNote => 'すべてのチェックを外すと一方向の依頼になります — こちらは相手のものを読むだけです。';

  @override
  String get p2pSendRequest => 'リクエストを送信';

  @override
  String get p2pRequestSent => 'リクエストを送信しました — 「フェデレーション」で確認できます';

  @override
  String p2pRequestFailed(String error) {
    return 'リクエストを送信できませんでした: $error';
  }

  @override
  String get p2pTheirTicket => '相手のチケット';

  @override
  String get p2pTheirTicketHint => '友達は自分の P2P ネットワーク画面の「友達を招待」でチケットを確認できます。';

  @override
  String get p2pTicketPasted => 'クリップボードから貼り付けました。';

  @override
  String get p2pRememberFriend => 'この友達を記憶する';

  @override
  String get p2pRememberFriendSub => 'サーバー設定に保存され、再起動後も関係が保たれます。';

  @override
  String get p2pJoinFriend => '参加';

  @override
  String get p2pJoinedFriend => '参加しました — メッシュは 1 分ほどで形成されます';

  @override
  String p2pJoinFriendFailed(String error) {
    return '参加できませんでした: $error';
  }

  @override
  String get p2pNotATicket => 'エンドポイントチケットではないようです。';

  @override
  String get p2pScanQr => 'QR コードをスキャン';

  @override
  String get p2pScannerTitle => 'ネットワークチケットをスキャン';

  @override
  String get p2pInviteFriend => '友達を招待';

  @override
  String p2pYourTicketNote(String name) {
    return 'あなたのチケット — 友達がスマートフォンでここに貼り付けると $name を追加できます。これはアドレスであり、認証情報ではありません。';
  }

  @override
  String get p2pTicketCopied => 'チケットをコピーしました';

  @override
  String p2pShareMessage(String ticket) {
    return 'ディスカバリーネットワークで私の mStream サーバーを追加してください — mStream アプリで「P2P ネットワーク → サーバーを友達に追加」を開き、このチケットを貼り付けてください:\n\n$ticket';
  }

  @override
  String get p2pShareSubject => 'mStream ディスカバリーネットワークのチケット';

  @override
  String get p2pTicketNotReady => 'サイドカーがまだ動作していないため、共有できるチケットがありません。';

  @override
  String get p2pSettingsTitle => 'ネットワーク設定';

  @override
  String get p2pSwitchTitle => 'ディスカバリーネットワーク';

  @override
  String get p2pSwitchSub =>
      'メタデータのみのスナップショットをネットワークに公開します。オフにすると離脱します — 収集したデータはローカルに残ります。';

  @override
  String get p2pLeaveConfirm =>
      'ディスカバリーネットワークから離脱しますか？サーバーはスナップショットの公開と取得を停止します。ローカルのディスカバリーはそのまま動作します。';

  @override
  String get p2pLeave => '離脱';

  @override
  String get p2pLeft => 'ディスカバリーネットワークから離脱しました';

  @override
  String p2pLeaveFailed(String error) {
    return '離脱できませんでした: $error';
  }

  @override
  String get p2pEditIdentity => '名前と説明';

  @override
  String get p2pIdentitySaved => '保存しました — ネットワークに公開されました';

  @override
  String p2pSaveFailed(String error) {
    return '保存できませんでした: $error';
  }

  @override
  String get p2pSnapshotsSection => 'スナップショット';

  @override
  String get p2pAutoDownload => '自動取得の上限';

  @override
  String p2pServersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 台',
    );
    return '$_temp0';
  }

  @override
  String get p2pStorageCap => '容量の上限';

  @override
  String get p2pRotate => '取得のローテーション';

  @override
  String get p2pForgetOffline => 'オフラインのサーバーを忘れる';

  @override
  String get p2pMeshSection => 'メッシュ';

  @override
  String get p2pCommunitySeeds => 'コミュニティシード';

  @override
  String get p2pCommunitySeedsOn => '公開シードサーバー経由で接続';

  @override
  String get p2pCommunitySeedsOff => 'オフ — 友達のサーバーのみ。サーバー設定で指定';

  @override
  String p2pBlockedServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ブロック中のサーバー $count 台',
      zero: 'ブロック中のサーバーはありません',
    );
    return '$_temp0';
  }

  @override
  String get p2pBlockedSub => '公開情報を無視し、スナップショットは取得しません';

  @override
  String get p2pBlockedTitle => 'ブロック中のサーバー';

  @override
  String get p2pSaved => '保存しました';

  @override
  String get p2pOff => 'オフ';

  @override
  String get p2pSave => '保存';

  @override
  String get p2pSearchServers => 'サーバーを検索 — 名前または説明';

  @override
  String federationInboxBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フェデレーションのリクエスト $count 件が待機中',
    );
    return '$_temp0';
  }

  @override
  String get federationInboxBannerSub => 'タップして承認または拒否';

  @override
  String federationInboxNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フェデレーションのリクエストが $count 件届いています',
    );
    return '$_temp0';
  }

  @override
  String federationInboxNotificationBody(String server) {
    return '$server に届きました。開いて承認または拒否してください。';
  }

  @override
  String get federationInboxChannelName => 'フェデレーションのリクエスト';

  @override
  String get federationInboxChannelDescription =>
      'いずれかのサーバーにライブラリ共有のリクエストが届きました';

  @override
  String get federationNotifyTitle => 'リクエストを通知する';

  @override
  String get federationNotifySubtitle =>
      'アプリを開いているか再生中にリクエストが届いたら、スマートフォンに通知します';

  @override
  String get autoRecentlyPlayed => '最近再生した曲';

  @override
  String get settingsHistoryEnabled => '再生を記録';

  @override
  String get settingsHistorySend => '再生をサーバーに送信';

  @override
  String get settingsHistoryClear => '履歴を消去';

  @override
  String settingsHistoryClearConfirm(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この端末の再生履歴（$size）を削除します。未同期の再生 $count 件も含まれます。サーバーの履歴は残ります。',
      zero: 'この端末の再生履歴（$size）を削除します。サーバーの履歴は残ります。',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryCleared => '再生履歴を消去しました';

  @override
  String songInfoServerPlays(num count, Object server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$server で $count 回再生',
    );
    return '$_temp0';
  }

  @override
  String songInfoDevicePlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この端末で $count 回再生',
    );
    return '$_temp0';
  }

  @override
  String songInfoLastPlayed(Object ago) {
    return '前回 $ago';
  }

  @override
  String get listeningTitle => '再生統計';

  @override
  String get listeningScopeThisPhone => 'この端末';

  @override
  String get listeningScopeSheetTitle => '表示する内容';

  @override
  String get listeningScopeSheetDevice =>
      'この端末が再生したもの：すべてのサーバー、ローカルファイル、オフラインも含む。この端末に保存。';

  @override
  String get listeningScopeSheetServer =>
      'このサーバーでのあなたの再生（すべてのアプリから：ウェブプレーヤー、他の端末、同期後のこの端末）。';

  @override
  String get listeningScopeSheetLegacy =>
      '再生統計はまだありません — mStream 6.27 以降が必要です。';

  @override
  String listeningScopeSheetPeer(Object server) {
    return '$server でカウント：ピアの曲は、あなたのアカウントがあるサーバーで数えられます。';
  }

  @override
  String get listeningProvenanceDevice =>
      'この端末が再生したもの（すべてのサーバーとローカルファイル）。この端末に保存されています。';

  @override
  String listeningProvenanceServer(Object server) {
    return '$server でのあなたの再生（すべてのアプリから、ピアの曲を含む）。';
  }

  @override
  String listeningProvenancePeer(Object peer, Object server) {
    return '$peer の曲の再生。$server でカウントされています。';
  }

  @override
  String listeningProvenanceFallback(Object server) {
    return '$server から応答がありません — この端末での再生を表示しています。';
  }

  @override
  String listeningProvenanceLegacy(Object server) {
    return '$server には再生統計がまだありません（mStream 6.27 以降）— この端末での再生を表示しています。';
  }

  @override
  String listeningUnsynced(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未同期の再生 $count 件',
    );
    return '$_temp0';
  }

  @override
  String get listeningPeriodWeek => '今週';

  @override
  String get listeningPeriodMonth => '今月';

  @override
  String get listeningPeriodQuarter => '今四半期';

  @override
  String get listeningPeriodYear => '今年';

  @override
  String get listeningPeriodAll => '全期間';

  @override
  String get listeningTilePlays => '再生';

  @override
  String get listeningTileTime => '再生時間';

  @override
  String get listeningTileTracks => '曲';

  @override
  String get listeningTileSkips => 'スキップ';

  @override
  String get listeningTileStreak => '連続日数';

  @override
  String get listeningTileSessions => 'セッション';

  @override
  String listeningDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日',
    );
    return '$_temp0';
  }

  @override
  String get listeningTileSubCounted => 'カウントされた再生';

  @override
  String get listeningTileSubTracks => '異なる曲';

  @override
  String listeningTileSubSkips(Object pct) {
    return '再生開始の $pct%';
  }

  @override
  String listeningTileSubStreak(Object count) {
    return '最長 $count';
  }

  @override
  String listeningTileSubSessions(Object duration) {
    return '1回あたり約 $duration';
  }

  @override
  String get listeningWhenYouListen => '聴いている時間帯';

  @override
  String listeningMostAround(Object hour) {
    return '$hour 頃が最多';
  }

  @override
  String get listeningTop => 'トップ';

  @override
  String get listeningTopTracks => '曲';

  @override
  String get listeningTopArtists => 'アーティスト';

  @override
  String get listeningTopAlbums => 'アルバム';

  @override
  String get listeningByPlays => '再生数';

  @override
  String get listeningByTime => '時間';

  @override
  String listeningPlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回再生',
    );
    return '$_temp0';
  }

  @override
  String listeningTracksCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0';
  }

  @override
  String get listeningRecent => '最近の再生';

  @override
  String get listeningLoadMore => 'さらに読み込む';

  @override
  String get listeningEmptyTitle => 'まだ再生がありません';

  @override
  String get listeningEmptyDevice =>
      '聴くとここに再生が記録されます。この端末は自身の記録を、サーバーはすべてのアプリにまたがるあなたの記録を保持します。';

  @override
  String listeningEmptyServer(Object server) {
    return '$server にはまだ何も報告されていません。この端末の再生は同期後に届きます。';
  }

  @override
  String get listeningEmptyPeriod => 'この期間には何もありません。';

  @override
  String get listeningOutcomeCompleted => '最後まで再生';

  @override
  String get listeningOutcomeSkipped => 'スキップ';

  @override
  String get listeningOutcomeStopped => '停止';

  @override
  String listeningOutcomeAt(Object outcome, Object position) {
    return '$position で$outcome';
  }

  @override
  String get listeningNotCounted => 'カウント対象外';

  @override
  String listeningVia(Object peer) {
    return '$peer 経由';
  }

  @override
  String listeningRepeats(Object count) {
    return '×$count';
  }

  @override
  String get listeningLocalFile => 'ローカルファイル';

  @override
  String get listeningHistoryOff => '再生履歴はオフです。この端末で再生を記録するには、設定でオンにしてください。';

  @override
  String listeningError(Object message) {
    return '読み込めませんでした: $message';
  }

  @override
  String get listeningRetry => '再試行';

  @override
  String get listeningToday => '今日';

  @override
  String get listeningYesterday => '昨日';

  @override
  String get listeningPlaysPerDay => '1日あたりの再生数';

  @override
  String get listeningPlaysPerMonth => '月ごとの再生数';

  @override
  String listeningMostOnDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多は $date：$count 回再生',
    );
    return '$_temp0';
  }

  @override
  String listeningMostInMonth(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多は $month：$count 回再生',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeWidget => 'ホーム画面ウィジェット';

  @override
  String get settingsHomeWidgetSubtitleIos =>
      'ホーム画面を長押しし、ウィジェットを追加して mStream Music を選びます。';

  @override
  String get homeWidgetPickSize => 'サイズを選択';

  @override
  String get homeWidgetPinUnsupported =>
      'このランチャーはここからウィジェットを追加できません。ランチャーのウィジェット一覧から追加してください。';

  @override
  String discoverSheetPeerOnline(String name) {
    return '$name はオンライン';
  }

  @override
  String discoverSheetPeerNotAnswering(String name) {
    return '$name が応答しません';
  }

  @override
  String discoverSheetSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0';
  }

  @override
  String discoverSheetAlbumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚のアルバム',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetNotInLibrary => 'ライブラリにありません';

  @override
  String get discoverSheetInLibrary => 'ライブラリにあります';

  @override
  String discoverSheetYouHaveAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '手元に $count 枚',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetOpenAlbum => 'アルバムを開く';

  @override
  String get discoverSheetQueueAlbum => 'アルバムをキューに追加';

  @override
  String get discoverSheetPlayAlbum => 'アルバムを再生';

  @override
  String get discoverSheetOpenArtist => 'アーティストを開く';

  @override
  String get discoverSheetListen => '聴く';

  @override
  String get discoverSheetKeepCopy => 'コピーを保存';

  @override
  String get discoverSheetOpenElsewhere => 'ほかのサービスで開く';

  @override
  String discoverSheetBrowsePeer(String name) {
    return '$name を見る';
  }

  @override
  String get discoverSheetDownloadToPhone => 'このスマートフォンにダウンロード';

  @override
  String get discoverSheetDownloadToPhoneSub => 'この端末でオフライン再生するため';

  @override
  String discoverSheetAlbumFailed(String name) {
    return '$name からこのアルバムを読み込めませんでした';
  }

  @override
  String discoverAlbumCardMore(String album) {
    return '$album のその他の操作';
  }

  @override
  String get discoverKeepThisSong => 'この曲';

  @override
  String get discoverKeepAlbum => 'アルバム';

  @override
  String get discoverKeepArtist => 'アーティスト';

  @override
  String get discoverKeepWhat => '保存する範囲';

  @override
  String discoverKeepYouHave(int count) {
    return '手元に $count';
  }

  @override
  String discoverKeepOnlyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '持っていない $count 枚だけ',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepFilesGoTo => '保存先';

  @override
  String discoverKeepPathTooLong(int max) {
    return 'このコピーのパスは $max 文字を超えるため、サーバーが受け付けません';
  }

  @override
  String get discoverKeepFolderPerAlbum => 'アルバムごとにフォルダー';

  @override
  String get discoverKeepChange => '変更';

  @override
  String get discoverKeepChangeHint => 'コピーの保存先を変更';

  @override
  String get discoverKeepAddSong => '曲を追加';

  @override
  String get discoverKeepAddAlbum => 'アルバムを追加';

  @override
  String get discoverKeepAddEveryAlbum => 'すべてのアルバムを追加';

  @override
  String discoverKeepAddAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚のアルバムを追加',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepAddMissing => '持っていないアルバムを追加';

  @override
  String get discoverKeepUploadsOff => 'このアカウントはこのサーバーにファイルを追加できません';

  @override
  String get discoverKeepNoLibrary => 'あなたのサーバーには新しいファイルを追加できるライブラリがありません';

  @override
  String get discoverKeepStartFailed => 'サーバーに接続できませんでした。もう一度お試しください。';

  @override
  String get discoverKeepDestChanged =>
      '開いてからファイルの保存先が変わりました。上のパスを確認して、もう一度追加してください。';

  @override
  String get discoverKeepDestChangedTryAgain =>
      '開いてからファイルの保存先が変わりました。上のパスを確認して、もう一度お試しください。';

  @override
  String discoverKeepRetryAddsTo(String path) {
    return '再試行の保存先は $path（現在保存されている場所）です';
  }

  @override
  String discoverKeepAddAgainAddsTo(String path) {
    return 'もう一度追加の保存先は $path（現在保存されている場所）です';
  }

  @override
  String discoverKeepConfirmTitle(int count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$peer から $count 枚のアルバムをコピーしますか？',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepConfirmEveryTitle(String artist, String peer) {
    return '$peer から $artist のすべてのアルバムをコピーしますか？';
  }

  @override
  String discoverKeepConfirmBody(String path) {
    return 'サーバーの $path に、アルバムごとのフォルダーで保存されます。すでにある曲はスキップされます。';
  }

  @override
  String discoverKeepConfirmBodyFlat(String path) {
    return 'サーバーの $path に保存されます。すでにある曲はスキップされます。';
  }

  @override
  String discoverKeepConfirmAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚をコピー',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepConfirmEveryAction => 'すべてコピー';

  @override
  String get discoverJobQueued => '空きを待っています';

  @override
  String get discoverJobQueuedSub => '自動的に始まります';

  @override
  String get discoverJobCopying => 'コピー中';

  @override
  String get discoverJobStarting => '開始しています…';

  @override
  String get discoverJobStopping => '停止しています…';

  @override
  String get discoverJobInCollection => 'コレクションに追加済み';

  @override
  String get discoverJobOwned => 'すでに持っています';

  @override
  String get discoverJobOwnedSub => 'ライブラリにこの曲があります';

  @override
  String get discoverJobSkipped => 'スキップ · すでにファイルがあります';

  @override
  String discoverJobExistsSub(String path) {
    return '$path にすでにファイルがあります · 上書きしていません';
  }

  @override
  String get discoverJobFailed => 'コピーに失敗しました';

  @override
  String get discoverJobFailedSub => 'コピーは完了しませんでした';

  @override
  String get discoverJobNothingCopiedLead => '何もコピーされませんでした';

  @override
  String get discoverJobNothingCopied => 'コピーなし';

  @override
  String get discoverJobStopped => '停止しました';

  @override
  String discoverJobStoppedQuota(String peer) {
    return '$peer の転送上限で停止しました';
  }

  @override
  String discoverJobStoppedBusy(String peer) {
    return '$peer は現在ストリームが多すぎます';
  }

  @override
  String discoverJobStoppedPeer(String peer) {
    return '$peer との接続が切れました';
  }

  @override
  String discoverJobStoppedRefused(String peer) {
    return '$peer はあなたのサーバーのキーでのコピーを許可していません';
  }

  @override
  String get discoverJobCancelledNothing => '停止 · 何もコピーされていません';

  @override
  String discoverJobCancelledSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '停止 · $count 曲コピー済み',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobCancelledSub => 'キャンセルしました';

  @override
  String get discoverJobNothingAll => 'すべて持っています';

  @override
  String discoverJobNothingFrom(String peer) {
    return '$peer からコピーするものはありません';
  }

  @override
  String get discoverJobOnlyGuest => 'その人自身の作品はありません';

  @override
  String discoverJobOnlyGuestSub(String artist, String peer) {
    return '$artist は $peer のアルバムにゲスト参加しているだけです';
  }

  @override
  String discoverJobFromOther(String peer) {
    return '$peer からコピー中';
  }

  @override
  String get discoverJobDone => '完了';

  @override
  String discoverJobCopiedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲コピー',
    );
    return '$_temp0';
  }

  @override
  String discoverJobOwnedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲は所有済み',
    );
    return '$_temp0';
  }

  @override
  String discoverJobFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲失敗',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚のアルバムが失敗',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚のアルバムを除外',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobRetry => '再試行';

  @override
  String get discoverJobAddAgain => 'もう一度追加';

  @override
  String get discoverJobAddToQueue => 'キューに追加';

  @override
  String get discoverMarkWaiting => '待機中';

  @override
  String get discoverMarkCopying => 'コピー中…';

  @override
  String discoverMarkCopyingCount(int done, int total) {
    return 'コピー中 $done/$total';
  }

  @override
  String get discoverMarkStopping => '停止中…';

  @override
  String get discoverMarkInCollection => 'コレクションに追加済み';

  @override
  String get discoverMarkAlreadyYours => '所有済み';

  @override
  String get discoverMarkStopped => '停止';

  @override
  String get discoverMarkRefused => '拒否';

  @override
  String get discoverMarkFailed => '失敗';

  @override
  String get discoverMarkSkipped => 'スキップ';

  @override
  String discoverCopiesCopying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コピー中 $count',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '失敗 $count',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesLabel(String summary) {
    return 'コピー: $summary';
  }

  @override
  String get discoverCopiesTitle => 'コピー';

  @override
  String get discoverCopiesSectionCopying => 'コピー中';

  @override
  String get discoverCopiesSectionAttention => '停止または失敗';

  @override
  String get discoverCopiesSectionFinished => '完了したばかり';

  @override
  String get discoverCopiesClearFinished => '完了済みを消去';

  @override
  String get discoverCopiesEmpty => 'コピー中のものはありません';

  @override
  String get discoverCopiesOpenDiscover => 'ディスカバーを開く';

  @override
  String get discoverCopiesLoadFailed => 'コピーを読み込めませんでした';

  @override
  String get discoverCopiesLoadFailedSub => 'サーバーが応答しませんでした。コピーはサーバー上で続いています。';

  @override
  String get discoverCopiesLoading => 'コピーを読み込み中';

  @override
  String get discoverCopiesKindSong => '曲';

  @override
  String get discoverCopiesKindAlbum => 'アルバム';

  @override
  String get discoverCopiesKindEvery => 'すべてのアルバム';

  @override
  String get discoverCopiesKindMissing => '持っていないもの';

  @override
  String discoverCopiesFrom(String peer) {
    return '$peer から';
  }

  @override
  String discoverCopiesEveryAlbumBy(String artist) {
    return '$artist のすべてのアルバム';
  }

  @override
  String discoverCopiesMissingOf(String artist) {
    return '$artist · 持っていないアルバム';
  }

  @override
  String get discoverCopiesAlreadyFinished => 'すでに完了しています · キャンセルするものはありません';

  @override
  String get discoverCopiesCancelFailed => 'キャンセルできませんでした。もう一度お試しください。';

  @override
  String get discoverCopiesDestChanged =>
      '開始できませんでした：保存先が変わりました — 「コピーを保存」から再試行してください';

  @override
  String discoverToastCopying(String title, String peer) {
    return '$peer から $title をコピー中';
  }

  @override
  String discoverToastCopyingEvery(String artist, String peer) {
    return '$peer から $artist のすべてのアルバムをコピー中';
  }

  @override
  String discoverToastCopyingMissing(String artist, String peer) {
    return '$peer から、持っていない $artist のアルバムをコピー中';
  }

  @override
  String get discoverToastAdded => 'コレクションに追加しました';

  @override
  String get discoverToastAlreadyYours => 'すでにライブラリにあります';

  @override
  String discoverToastFailed(String reason) {
    return 'コピーに失敗しました: $reason';
  }

  @override
  String discoverToastStopped(String reason) {
    return '途中で停止しました: $reason';
  }

  @override
  String get discoverToastLinkFailed => 'そのリンクを開けませんでした';

  @override
  String discoverToastSaved(String path) {
    return '保存しました · コピーは $path に保存されます';
  }

  @override
  String get discoverDestTitle => 'コピーの保存先';

  @override
  String get discoverDestTagDefault => 'ライブラリの既定';

  @override
  String get discoverDestTagYours => 'あなたの設定';

  @override
  String discoverDestLandsAt(String title) {
    return '$title の保存先';
  }

  @override
  String get discoverDestFixLayout => '保存先を確認するには、レイアウトを修正してください';

  @override
  String discoverDestPathTooLong(int max) {
    return 'この曲のパスは $max 文字を超えるため、サーバーが受け付けません';
  }

  @override
  String get discoverDestLibrary => 'ライブラリ';

  @override
  String get discoverDestLayout => 'レイアウト';

  @override
  String get discoverDestPresetArtistAlbum => 'アーティスト / アルバム';

  @override
  String get discoverDestPresetServer => 'サーバー / アーティスト / アルバム';

  @override
  String get discoverDestPresetServerFolders => 'サーバーと同じフォルダー';

  @override
  String get discoverDestPresetLibrary => 'ライブラリのレイアウト';

  @override
  String get discoverDestPresetCustom => 'カスタム';

  @override
  String get discoverDestCustomSub => 'パスを自分で入力';

  @override
  String get discoverDestCustomField => 'カスタムレイアウト';

  @override
  String discoverDestCustomHint(String example) {
    return '例: 友だちから、または $example';
  }

  @override
  String get discoverDestCustomHelp =>
      'フォルダーは / で区切ります。変数を使うとアーティストやアルバムごとに分けられ、固定の名前だとすべてのコピーが同じフォルダーに入ります。';

  @override
  String get discoverDestCustomEmpty => 'パスを入力すると保存先が表示されます';

  @override
  String get discoverDestInsertArtist => 'アーティストを挿入';

  @override
  String get discoverDestInsertAlbum => 'アルバムを挿入';

  @override
  String get discoverDestInsertYear => '年を挿入';

  @override
  String get discoverDestInsertGenre => 'ジャンルを挿入';

  @override
  String get discoverDestInsertAlbumArtist => 'アルバムアーティストを挿入';

  @override
  String get discoverDestInsertPeer => 'サーバー名を挿入';

  @override
  String get discoverDestInsertServerFolder => 'サーバーのフォルダーを挿入';

  @override
  String discoverDestErrUnknownVar(String name, String vars) {
    return '不明な変数 $name です。$vars を使ってください。';
  }

  @override
  String discoverDestErrBraces(String example) {
    return '波かっこの位置が正しくありません。変数は $example のように書きます。';
  }

  @override
  String discoverDestErrBaseBraces(String folder) {
    return '「$folder」は別のデバイスで設定されたフォルダーですが、レイアウトの中では変数として扱われます。ここで名前を変えるか、レイアウトを選んでください。';
  }

  @override
  String get discoverDestErrAbsolute => 'レイアウトは / で始められません。ライブラリの中から始まります。';

  @override
  String get discoverDestErrTraversal => 'パスに「..」フォルダーは使えません。';

  @override
  String get discoverDestErrEmpty => 'フォルダーが作られません。名前か変数を追加してください。';

  @override
  String get discoverDestErrHome => 'パスに ~ や \$HOME は使えません。';

  @override
  String get discoverDestErrGeneric => 'このパスは使えません。';

  @override
  String get discoverDestErrDrive => 'パスに C: のようなドライブ文字は使えません。';

  @override
  String discoverDestErrTooLong(int max) {
    return 'レイアウトは $max 文字までです。';
  }

  @override
  String get discoverDestErrControl => 'パスにタブなどの制御文字は使えません。';

  @override
  String discoverDestMissing(String vars) {
    return 'この曲には値がないため、パスから省かれます: $vars';
  }

  @override
  String get discoverDestGenreSlot => 'ジャンル';

  @override
  String get discoverDestArtistSlot => 'アーティスト';

  @override
  String get discoverDestYearSlot => '年';

  @override
  String get discoverDestServerFolderSlot => 'サーバーのフォルダー';

  @override
  String get discoverDestAlbumArtistSlot => 'album artist';

  @override
  String discoverKeepSlotNote(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$slots は各曲のタグから決まるため、これらの曲は複数のフォルダーに入ることがあります。',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteGenre(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots は各曲のタグから決まるため、これらの曲は複数のフォルダーに入ることがあります（ジャンルのない曲ではそのフォルダーが省かれます）。',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteSong(String slots) {
    return '$slots は曲のタグから決まります（ジャンルのない曲ではそのフォルダーが省かれます）。';
  }

  @override
  String discoverKeepSlotNoteServer(String server) {
    return '$server は各曲がサーバー上のどこにあるかで決まるため、これらの曲は複数のフォルダーに入ることがあります。';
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
          '$slots は各曲のタグから、$server は各曲がサーバー上のどこにあるかで決まるため、これらの曲は複数のフォルダーに入ることがあります。',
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
          '$slots は各曲のタグから、$server は各曲がサーバー上のどこにあるかで決まるため、これらの曲は複数のフォルダーに入ることがあります（ジャンルのない曲ではそのフォルダーが省かれます）。',
    );
    return '$_temp0';
  }

  @override
  String get discoverDestUseDefault => 'ライブラリの既定を使う';

  @override
  String get discoverDestSaving => '保存中…';

  @override
  String get discoverDestLoadFailed => 'コピーの保存先を読み込めませんでした';

  @override
  String get discoverDestLoading => 'コピーの保存先を読み込み中';

  @override
  String get discoverElsewhereExact => '該当ページ';

  @override
  String get discoverElsewhereSearch => '検索';

  @override
  String get discoverElsewhereMbRecording => 'MusicBrainz の録音';

  @override
  String get discoverElsewhereMbReleaseGroup => 'MusicBrainz のリリースグループ';

  @override
  String get discoverElsewhereMbIsrc => 'MusicBrainz の ISRC';

  @override
  String get discoverElsewhereEmpty => 'この曲のリンクはありません';

  @override
  String get discoverElsewhereEmptySub =>
      'MusicBrainz の ID がなく、検索できるタイトルやアーティストもありません。';

  @override
  String get discoverElsewhereFailed => '今はリンクを取得できませんでした';

  @override
  String get discoverElsewhereLoading => 'リンクを検索中';

  @override
  String get discoverElsewhereOpensOutside => 'アプリの外で開きます';

  @override
  String get visualizerMilkdropTitle => 'Milkdrop ビジュアライザー';

  @override
  String get visualizerShadertoyTitle => 'ShaderToy ビジュアライザー';

  @override
  String get realAudioSynthesizedNote => '権限がない場合、ビジュアライザーはシンセサイズされたデータを使用します。';

  @override
  String get realAudioDontAskAgain => '今後確認しない';

  @override
  String get realAudioUseSynthesized => 'シンセサイズデータを使う';

  @override
  String get realAudioUseReal => '実音声を使う';

  @override
  String get queueSharePlaylist => 'プレイリストを共有';

  @override
  String get autoDjStopShort => '停止';

  @override
  String get autoDjPlayFrom => '再生元';

  @override
  String get autoDjAllServers => 'すべてのサーバー';

  @override
  String autoDjServersTakingPart(int count, int total) {
    return '$count/$total';
  }

  @override
  String get autoDjQuickSettings => 'Auto DJ のクイック設定';

  @override
  String get autoDjAllSettings => 'Auto DJ のすべての設定';

  @override
  String autoDjServerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 台のサーバー',
      one: '1 台のサーバー',
    );
    return '$_temp0';
  }

  @override
  String get autoDjFirstSong => '最初の曲';

  @override
  String get autoDjFirstSongRandom => 'ランダム';

  @override
  String get autoDjFirstSongChoose => '選ぶ';

  @override
  String autoDjPercent(int pct) {
    return '$pct%';
  }

  @override
  String get autoDjDrift => '流れに任せる';

  @override
  String get autoDjStayClose => '近くに留まる';

  @override
  String get autoDjGenres => 'ジャンル';

  @override
  String get autoDjGenresOnly => 'のみ';

  @override
  String get autoDjGenresSkip => '除外';

  @override
  String autoDjGenresSkipValue(String genres) {
    return '$genres を除外';
  }

  @override
  String get autoDjRating => '評価';

  @override
  String autoDjRatingValue(String stars) {
    return '$stars★以上';
  }

  @override
  String get autoDjAny => '指定なし';

  @override
  String autoDjLengthOver(String min) {
    return '$min以上';
  }

  @override
  String autoDjLengthUnder(String max) {
    return '$max未満';
  }

  @override
  String autoDjLengthBetween(String min, String max) {
    return '$min–$max';
  }

  @override
  String get autoDjIncludeUnknown => '不明も含める';

  @override
  String get autoDjLengthShortest => '最短';

  @override
  String get autoDjLengthLongest => '最長';

  @override
  String get autoDjWheelHours => '時間';

  @override
  String get autoDjTempo => 'ビートマッチング';

  @override
  String get autoDjSkipWords => '除外ワード';

  @override
  String get autoDjBatch => 'まとめて追加';

  @override
  String get autoDjVaries => 'サーバーごと';

  @override
  String autoDjMax(int count) {
    return '最大$count';
  }

  @override
  String autoDjNeedsServer(String version) {
    return 'サーバー $version+';
  }

  @override
  String get autoDjDiscoveryOff => 'ディスカバリーオフ';

  @override
  String get autoDjStillScanning => 'スキャン中';

  @override
  String get autoDjTooStrict => '厳しすぎ';

  @override
  String get autoDjNotOnPeers => 'ピアでは不可';

  @override
  String get autoDjNoMoodData => 'ムードデータなし';

  @override
  String get autoDjOtherModel => '別の音声モデル';

  @override
  String get autoDjUnreachable => '接続できません';

  @override
  String get autoDjRemember => '記憶する';

  @override
  String get autoDjGenresNone => 'ジャンルなし';

  @override
  String get autoDjNoMatches => '一致なし';

  @override
  String get autoDjRecentlyPlayed => '最近再生した曲';

  @override
  String get autoDjFirstSongRecent => '最近再生した曲';

  @override
  String get autoDjFilters => 'フィルター';

  @override
  String get autoDjMatch => 'マッチング';

  @override
  String get autoDjLearnFromSkips => 'スキップから学習';

  @override
  String get autoDjLearnFromSkipsHint => 'スキップした曲に似た曲は選ばれなくなります';

  @override
  String get autoDjNeedsNewerServer => 'サーバーの更新が必要';

  @override
  String get autoDjSeeds => 'もとにする曲';

  @override
  String get autoDjSeedsDriftHint => '曲は定期的に入れ替わります。曲を固定すると削除されなくなります。';

  @override
  String get autoDjSeedsStayCloseHint => 'すべての曲が固定されました。新しい曲は追加されません。';

  @override
  String get autoDjMoreLike => '増やしたい曲';

  @override
  String get autoDjLessLike => '減らしたい曲';

  @override
  String get autoDjAddSong => '曲を追加';

  @override
  String get autoDjAddSongFromLibrary => 'ライブラリから曲を選ぶ';

  @override
  String get autoDjSeedPickBannerMore => '「増やしたい曲」に追加する曲を選択 — ライブラリ内の好きな曲をタップ';

  @override
  String get autoDjSeedPickBannerLess => '「減らしたい曲」に追加する曲を選択 — ライブラリ内の好きな曲をタップ';

  @override
  String get autoDjUpNext => '次に再生';

  @override
  String get autoDjMoreLikeThis => '似た曲を増やす';

  @override
  String get autoDjLessLikeThis => '似た曲を減らす';

  @override
  String autoDjSeedPin(String title) {
    return '$title を固定';
  }

  @override
  String autoDjSeedMenu(String title) {
    return '$title のオプション';
  }

  @override
  String get autoDjSonicMatch => 'サウンドの一致度';

  @override
  String get autoDjSearchSongs => '曲を検索';

  @override
  String get autoDjSeedMode => '流れに任せるか近くに留まるか';

  @override
  String get autoDjClearPinsOnQueueClear => 'キューのクリア時に固定した曲を削除';

  @override
  String get autoDjSkipped => 'スキップした曲';

  @override
  String get browseLoadFailed =>
      'Couldn\'t load this from the server. Check the connection and try again.';

  @override
  String get settingsSectionVisualizer => 'ビジュアライザー';

  @override
  String get settingsOfflineQueueFooter =>
      'キューのダウンロードのみが対象です。自分でダウンロードした曲は常に残ります。';

  @override
  String settingsAutoDownloadCapValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 曲',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoDownloadCapHint => '0 = 無制限';

  @override
  String get settingsStartupRecentHint => '最近追加された曲';

  @override
  String settingsLetterStripValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件以上',
      zero: '常に表示',
    );
    return '$_temp0';
  }

  @override
  String get settingsLetterStripHint => 'A–Z 順のリストで表示。短いリストでは長い名前を折り返します。';

  @override
  String get settingsHistoryFooter =>
      'Last.fm への Scrobble は、サーバーでアカウントを連携した場合のみ行われます。';

  @override
  String get settingsHistoryEmpty => 'なし';

  @override
  String get settingsHistoryOffTitle => '再生の記録を停止しますか？';

  @override
  String settingsHistoryOffBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この端末の再生履歴を削除します。未同期の再生 $count 件も含まれます。サーバーの履歴は残ります。',
      zero: 'この端末の再生履歴を削除します。サーバーの履歴は残ります。',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryOffConfirm => 'オフにする';

  @override
  String get settingsHistoryClearTitle => '履歴を消去しますか？';

  @override
  String get settingsResetTitle => '設定をリセットしますか？';

  @override
  String get settingsResetBody =>
      'イコライザーとトランスコードのほか、設定画面以外のいくつかのオプションもリセットされます。サーバー、ダウンロード、再生履歴、保存したプリセットは残ります。';

  @override
  String get settingsResetBodyIos =>
      'トランスコードのほか、設定画面以外のいくつかのオプションもリセットされます。サーバー、ダウンロード、再生履歴は残ります。';

  @override
  String get ytdlTitle => 'YouTube から追加';

  @override
  String ytdlHomeAdding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '追加中 $count',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '追加済み $count',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '失敗 $count',
    );
    return '$_temp0';
  }

  @override
  String get ytdlPasteHint => 'YouTube のリンクを貼り付け';

  @override
  String get ytdlPasteFromClipboard => 'クリップボードから貼り付け';

  @override
  String ytdlLandsIn(String path) {
    return '保存先: $path';
  }

  @override
  String get ytdlLimits =>
      '1 リンクにつき動画 1 本 · サーバーは 500 MB または 1 時間で停止 · ライブ配信とプレイリストは不可';

  @override
  String get ytdlEmptyTitle => 'リンクを貼り付けると、曲をライブラリに追加できます。';

  @override
  String get ytdlEmptyWebApp => 'ウェブアプリから追加した曲もここに表示されます。';

  @override
  String ytdlLinkShortSent(String link) {
    return '短縮リンク: $link として送信';
  }

  @override
  String ytdlLinkSentAs(String link) {
    return '$link として送信';
  }

  @override
  String get ytdlLinkNotYoutube =>
      'YouTube のリンクではありません。youtube.com か youtu.be のリンクを貼り付けてください。';

  @override
  String get ytdlLinkPlaylist => 'これはプレイリストです。その中の動画を 1 本開いて、そのリンクをコピーしてください。';

  @override
  String get ytdlLinkInPlaylist => 'プレイリストではなく、この動画だけを追加します。';

  @override
  String get ytdlLinkLive => 'ライブ配信は保存できません。この配信が終了していれば、追加できることがあります。';

  @override
  String get ytdlLinkLiveOlder => 'このサーバーはライブ配信を拒否しません。配信が終了している場合にだけ追加してください。';

  @override
  String get ytdlLookupReading => '動画の情報を読み込み中…';

  @override
  String get ytdlLookupSlow => 'まだ確認中です — YouTube は時間がかかることがあります。';

  @override
  String get ytdlLookupEnterYourself => '情報を自分で入力';

  @override
  String get ytdlLookupFailed =>
      'この動画の情報を読み取れませんでした。非公開、年齢制限付き、またはサーバーからのアクセスがブロックされている可能性があります。';

  @override
  String get ytdlLookupTimedOut =>
      'サーバーの応答に時間がかかりすぎました — まだ YouTube 用のツールを準備している可能性があります。1 分ほどしてからもう一度お試しください。';

  @override
  String get ytdlLookupEnterDetails => '情報を入力';

  @override
  String get ytdlLookupNoTags => 'タグがまだないため、ライブラリの最上位フォルダーに入ります。';

  @override
  String get ytdlLookupFailedUsingYours => 'この動画の情報を読み取れませんでした · 入力した情報が使われます。';

  @override
  String get ytdlLateFound => 'この動画の情報が見つかりました';

  @override
  String get ytdlLateUseThem => '反映する';

  @override
  String get ytdlLateEditsStay => '編集した内容はそのまま残ります。';

  @override
  String get ytdlOffline => 'オフラインです — 接続が戻ると動画の情報を読み込みます。';

  @override
  String get ytdlYtdlpMissing =>
      'このサーバーはまだ YouTube から追加できません。管理者に yt-dlp の設定を依頼してください。';

  @override
  String get ytdlCardNoAlbum => 'アルバムなし';

  @override
  String get ytdlSourceMusic => 'YouTube Music のタグ';

  @override
  String get ytdlSourceSplit => 'アーティストとタイトルは動画タイトルから';

  @override
  String get ytdlSourceSplitAgrees =>
      'アーティストとタイトルは動画タイトルから · YouTube のアーティストと一致';

  @override
  String get ytdlSourceChannel => 'アーティストはチャンネル名かもしれません — 確認してください';

  @override
  String ytdlCleanedFrom(String title) {
    return '「$title」を整理しました';
  }

  @override
  String get ytdlUndoAll => 'すべて元に戻す';

  @override
  String get ytdlEditTags => 'タグを編集';

  @override
  String get ytdlFieldTitle => 'タイトル';

  @override
  String get ytdlHelpMusic => 'YouTube Music から';

  @override
  String get ytdlHelpVideoTitle => '動画タイトルから';

  @override
  String get ytdlHelpVideoTitleCleaned => '動画タイトルから（整理済み）';

  @override
  String get ytdlHelpYoutubeArtist => 'YouTube のアーティスト欄から';

  @override
  String get ytdlHelpYoutubeArtistCheck => 'YouTube のアーティスト欄から — 確認してください';

  @override
  String ytdlHelpYoutubeArtistStripped(String removed) {
    return 'YouTube のアーティスト欄から（「$removed」を削除） — 確認してください';
  }

  @override
  String get ytdlHelpEdited => '編集済み';

  @override
  String get ytdlBlankTitle => '空欄の場合、ファイルには動画の元のタイトルが付きます。';

  @override
  String get ytdlBlankArtistMusic => '空欄の場合、ファイルには YouTube Music のアーティストが残ります。';

  @override
  String ytdlBlankArtistGuess(String name) {
    return '空欄の場合、ファイルには YouTube が推測したアーティストが付きます。多くはチャンネル名そのままです（ここでは「$name」）。';
  }

  @override
  String get ytdlBlankArtistGuessUnnamed =>
      '空欄の場合、ファイルには YouTube が推測したアーティストが付きます。多くはチャンネル名そのままです。';

  @override
  String get ytdlBlankAlbumSingle => 'シングルなら空欄のまま';

  @override
  String get ytdlBlankAlbumKeeps => '空欄なら YouTube のアルバムタグが残ります';

  @override
  String get ytdlBlankYear => '空欄の場合、ファイルには YouTube のアップロード年が付きます。';

  @override
  String get ytdlYearInvalid => '年は 2001 のように 4 桁で入力してください';

  @override
  String ytdlRestoreSplit(String separator) {
    return '$separator で分割';
  }

  @override
  String ytdlOrYoutubeArtist(String name) {
    return 'または YouTube のアーティスト: $name';
  }

  @override
  String get ytdlSwap => 'アーティストとタイトルを入れ替える';

  @override
  String get ytdlSavesTo => '保存先';

  @override
  String get ytdlSavesHere => 'ここに保存';

  @override
  String get ytdlNewTag => '新規';

  @override
  String get ytdlSampleFile => 'ファイル';

  @override
  String get ytdlSampleFileStem => 'Video_title';

  @override
  String ytdlFileAbout(String name) {
    return '予想ファイル名: $name';
  }

  @override
  String ytdlFileAboutLettersDropped(String name) {
    return '予想ファイル名: $name · A–Z 以外の文字はファイル名から除かれます';
  }

  @override
  String get ytdlCheckFailed => 'このフォルダーを確認できませんでした';

  @override
  String get ytdlJustThisSong => 'この曲のみ';

  @override
  String get ytdlUndo => '元に戻す';

  @override
  String ytdlClash(String name) {
    return '「$name」に似たファイルがすでにこのフォルダーにあるようです。サーバーは置き換えないため、失敗する可能性が高いです。';
  }

  @override
  String get ytdlClashChangeFormat => '形式を変更 — 別の形式なら別のファイルになります';

  @override
  String ytdlClashOlder(String name) {
    return '「$name」という名前のファイルがすでにこのフォルダーにあります。このサーバーは新しく追加せず、そのファイルのタグを書き換えます。';
  }

  @override
  String get ytdlChangeFormat => '形式を変更';

  @override
  String get ytdlAddToLibrary => 'ライブラリに追加';

  @override
  String get ytdlAddHere => 'ここに追加';

  @override
  String get ytdlAddAnyway => 'そのまま追加';

  @override
  String get ytdlAlreadyAdding => 'すでにこのフォルダーに追加中です';

  @override
  String get ytdlFormatMenuTitle => '動画の最高音質を次の形式で保存';

  @override
  String ytdlFormatRemembered(String server) {
    return '$server 用に記憶されます';
  }

  @override
  String get ytdlFormatMp3Help => 'どこでも再生できます';

  @override
  String get ytdlFormatM4aHelp => 'Apple デバイスに最適';

  @override
  String get ytdlFormatOpusHelp => '通常は YouTube 本来の音声、再エンコードなし';

  @override
  String get ytdlFormatFlacHelp => 'サイズは大きく、音質は動画以上になりません';

  @override
  String get ytdlFormatWavHelp => '最大サイズ、カバー画像なし';

  @override
  String get ytdlErrFfmpeg => 'サーバーは現在、音声を変換できません。後でもう一度試すか、管理者に問い合わせてください。';

  @override
  String get ytdlErrUploadsOff => 'このアカウントはこのサーバーにファイルを追加できません。';

  @override
  String ytdlErrLibraryGone(String library) {
    return '「$library」にはもうファイルを追加できません。別のライブラリを選んでください。';
  }

  @override
  String ytdlErrLibraryGoneSheet(String library) {
    return '「$library」にはもうファイルを追加できません。';
  }

  @override
  String get ytdlErrNoRoute => 'このサーバーは YouTube からの追加に対応していません。';

  @override
  String ytdlErrFormatOff(String format) {
    return 'このサーバーでは $format で保存できなくなりました';
  }

  @override
  String get ytdlErrPickAnother => '別の形式を選ぶ';

  @override
  String get ytdlErrBadRequest => '何らかの理由で、サーバーがこのリンクを受け付けませんでした。もう一度お試しください。';

  @override
  String get ytdlErrServer => 'サーバーで問題が発生しました。';

  @override
  String ytdlErrOther(String message) {
    return 'サーバーからの応答: 「$message」';
  }

  @override
  String ytdlErrMkdir(String folder) {
    return 'フォルダー「$folder」を作成できませんでした。';
  }

  @override
  String get ytdlSectionAdding => '追加中';

  @override
  String get ytdlSectionAddingNote => 'サーバーで実行中 · アプリからは停止できません';

  @override
  String get ytdlSectionNeedsLook => '要確認';

  @override
  String get ytdlSectionAdded => '追加済み';

  @override
  String ytdlRowAdding(int minutes, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '追加中 · $minutes 分 · $format',
    );
    return '$_temp0';
  }

  @override
  String get ytdlRowStartUnsure => '開始しています… サーバーからまだ応答がありません';

  @override
  String get ytdlRowNotSureStarted => '開始したか不明';

  @override
  String get ytdlRowNotFound => 'サーバー上に見つかりません';

  @override
  String get ytdlRowClash => '失敗 · 同じ名前のファイルがすでにあるようです。何も置き換えていません。';

  @override
  String get ytdlRowFailed =>
      '失敗 · サーバーは理由を返しませんでした。よくある原因: ライブ配信、YouTube によるサーバーの拒否、500 MB または 1 時間の上限。';

  @override
  String get ytdlRowFailedOlder =>
      '失敗 · サーバーは理由を返しませんでした。YouTube がサーバーを拒否した可能性があります。';

  @override
  String get ytdlRowNotSureFinished => '完了したか不明 · アプリを離れている間に終了し、サーバーに記録がありません';

  @override
  String get ytdlRowWaiting => '接続を待機中';

  @override
  String get ytdlRowFileMissing => 'ファイルがありません';

  @override
  String get ytdlRowHide => 'このリストで非表示にする';

  @override
  String get ytdlRowChangeFormatRetry => '形式を変えて再試行';

  @override
  String get ytdlRowShowFolder => 'フォルダーを表示';

  @override
  String get ytdlRowShowInFolder => 'フォルダーで表示';

  @override
  String get ytdlShowEarlier => '以前の曲を表示';

  @override
  String get ytdlWhereTitle => '新しい曲の保存先';

  @override
  String ytdlWhereSub(String server) {
    return '$server 用にこの端末に保存 · ディスカバーのコピーは別の設定を使います。';
  }

  @override
  String ytdlWhereLandsAt(String title) {
    return '「$title」の保存先';
  }

  @override
  String get ytdlWhereLandsAtSample => '曲の保存先';

  @override
  String get ytdlWhereSampleNote => 'リンクを貼り付けるまでは、仮の語句で表示されます。';

  @override
  String ytdlWhereFileNote(String title) {
    return 'ファイル名は動画タイトルから付けられます。ライブラリには「$title」と表示されます。';
  }

  @override
  String ytdlWhereAlwaysEmpty(String vars) {
    return 'YouTube の曲では常に空のため、パスから省かれます: $vars';
  }

  @override
  String get ytdlWhereSetByDiscover => 'ディスカバーで設定';

  @override
  String get ytdlLayoutTop => 'ライブラリの最上位';

  @override
  String get ytdlLayoutTopSub => 'フォルダーなし';

  @override
  String get ytdlLayoutDiscover => 'ディスカバーと同じ';

  @override
  String get ytdlWhereUseForSong => 'この曲だけに使う';

  @override
  String get ytdlWhereNoMkdir =>
      'このアカウントはフォルダーを作成できないため、既存のフォルダーだけが使えます。「ライブラリの最上位」はいつでも使えます。';

  @override
  String get ytdlCustomHelp =>
      'フォルダーは / で区切ります。TITLE はありません — ファイル名は常に動画タイトルから付けられます。';

  @override
  String ytdlErrNeverVar(String name, String vars) {
    return '$name は YouTube の曲では常に空です。$vars を使ってください。';
  }

  @override
  String get ytdlErrBadChars => 'フォルダー名に : * ? \" < > | は使えません。';

  @override
  String ytdlTrapEmpty(String folder) {
    return 'このフォルダー名に入る値がないため、「$folder」という名前になります。アルバムと年を追加するか、別のレイアウトを選んでください。';
  }

  @override
  String ytdlTrapNoYear(String folder) {
    return 'この曲には年がないため、フォルダー名が「$folder」になります。ファイルのタグには引き続き YouTube のアップロード年が付きます。';
  }

  @override
  String ytdlTrapOther(String folder) {
    return 'タグが空のため、フォルダー名が「$folder」になります。タグを入力するか、別のレイアウトを選んでください。';
  }

  @override
  String get ytdlTrapAddYear => '年を追加';

  @override
  String ytdlNoMkdirNew(String folder) {
    return '「$folder」はまだ存在せず、このアカウントはフォルダーを作成できません。';
  }

  @override
  String get ytdlNoMkdirUnchecked => 'このアカウントはフォルダーを作成できず、このフォルダーも確認できませんでした。';

  @override
  String ytdlSaveToInstead(String path) {
    return '代わりに $path に保存';
  }

  @override
  String get ytdlChooseFolderLink => 'フォルダーを選択…';

  @override
  String get ytdlChooseTitle => 'フォルダーを選択';

  @override
  String get ytdlChooseSub => 'このアカウントはフォルダーを作成できないため、既存のフォルダーを選んでください。';

  @override
  String get ytdlChooseEmpty => 'ここにフォルダーはありません。';

  @override
  String get ytdlExplorerEntry => 'YouTube からここに追加';

  @override
  String ytdlSheetInto(String path) {
    return '追加先: $path';
  }

  @override
  String get ytdlSortSubfolders => 'サブフォルダーに分ける…';

  @override
  String get ytdlSubfoldersTitle => 'サブフォルダーに分ける';

  @override
  String get ytdlSubfoldersHere => '今いるフォルダー';

  @override
  String get ytdlSubfoldersRightHere => 'ここに直接';

  @override
  String get ytdlSubfoldersNone => 'サブフォルダーなし';

  @override
  String ytdlSubfoldersNew(int count, String folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しいフォルダーを $count 個作成します: $folders',
    );
    return '$_temp0';
  }

  @override
  String ytdlStripAdding(String title) {
    return '「$title」を追加中…';
  }

  @override
  String ytdlStripAddingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '動画 $count 本を追加中…',
    );
    return '$_temp0';
  }

  @override
  String get ytdlStripSeeAll => 'すべて表示';

  @override
  String get ytdlStripDetails => '詳細';

  @override
  String ytdlToastAdded(String title, String path) {
    return '「$title」を $path に追加しました';
  }

  @override
  String ytdlCouldntAdd(String title) {
    return '「$title」を追加できませんでした';
  }

  @override
  String ytdlToastSaved(String path) {
    return '保存しました · 新しい曲は $path に保存されます';
  }

  @override
  String get ytdlToastHidden => '非表示にしました。サーバーでは処理が続きます。';

  @override
  String get ytdlA11yLinkField => 'YouTube のリンク';

  @override
  String get ytdlA11yClearLink => 'リンクをクリア';

  @override
  String ytdlA11yFormat(String format) {
    return '形式、$format';
  }

  @override
  String ytdlA11yPutBack(String fragment) {
    return '$fragment を戻す';
  }

  @override
  String get ytdlA11yUndoSplit => 'ダッシュでの分割を元に戻す';

  @override
  String get ytdlA11yUndoSplitColon => 'コロンでの分割を元に戻す';

  @override
  String ytdlA11yMoreFor(String title) {
    return '$title のその他の操作';
  }

  @override
  String get ytdlA11yAdding => '追加中';

  @override
  String get ytdlA11yNewFolder => '新しいフォルダー';

  @override
  String ytdlCrumbThen(String previous, String next) {
    return '$previous、その下に $next';
  }

  @override
  String ytdlCrumbNew(String folder) {
    return '$folder、新しいフォルダー';
  }

  @override
  String ytdlCrumbFile(String path, String file) {
    return '$path、ファイル $file';
  }

  @override
  String get ytdlCrumbEmptyBrackets => '空のかっこ';

  @override
  String ytdlCrumbWithEmptyBrackets(String folder) {
    return '$folder、空のかっこ付き';
  }

  @override
  String ytdlA11yVarUsed(String name) {
    return '$name、使用済み';
  }

  @override
  String get ytdlA11yInsertVariable => '変数を挿入';

  @override
  String get ytdlA11yLocked => 'ロック中';

  @override
  String get ytdlA11yFolderPath => 'フォルダーのパス';

  @override
  String ytdlA11yUpTo(String folder) {
    return '$folder に戻る';
  }

  @override
  String get ytdlA11yCover => 'カバー画像';

  @override
  String ytdlSummaryBy(String title, String artist) {
    return '$artist の $title';
  }

  @override
  String ytdlSummaryAlbum(String album) {
    return 'アルバム $album';
  }

  @override
  String get ytdlSummaryNoAlbum => 'アルバムなし';

  @override
  String ytdlSummary(String details, String source, String path) {
    return '$details。$source。保存先は $path。';
  }

  @override
  String get ytdlErrAddOffline => 'オフラインです — 接続が戻ったら、もう一度お試しください。';

  @override
  String get ytdlHelpVideoRelease => '動画の公開日から';

  @override
  String get ytdlChooseLoading => 'フォルダーを読み込み中';

  @override
  String get ytdlRowNoConnection => '開始されませんでした · 端末がサーバーに接続できませんでした';

  @override
  String ytdlServerUnreachable(String server) {
    return '$server に接続できませんでした。サーバーが起動しているか確認して、もう一度お試しください。';
  }

  @override
  String ytdlErrAddUnreachable(String server) {
    return '$server に接続できませんでした — サーバーが起動しているか確認して、もう一度お試しください。';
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
  String get queuePlayNext => '次に再生';

  @override
  String queuePlaysNext(String title) {
    return '次に再生：$title';
  }

  @override
  String get queueRemoveFromQueue => 'キューから削除';

  @override
  String queueRemovedSong(String title) {
    return '$titleを削除しました';
  }

  @override
  String get queueUndo => '元に戻す';

  @override
  String get queueHoldHint => '曲を長押しするとオプションが表示されます。スワイプすると削除できます。';

  @override
  String get discoverToastView => '表示';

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
  String get discoverLeadPinned => 'この曲に固定中';

  @override
  String discoverLeadMatchTo(int percent, String seed) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '「$seed」との一致度 $percentString%';
  }

  @override
  String discoverLeadMatch(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '一致度 $percentString%';
  }

  @override
  String get discoverLeadCopyTitle => 'タイトルをコピー';

  @override
  String get discoverLeadPreviewLabel => '30 秒の試聴';

  @override
  String get discoverLeadPreviewTap => 'タップして 30 秒試聴';

  @override
  String get discoverLeadPreviewLookingUp => '検索中…';

  @override
  String get discoverLeadPreviewNone => '試聴音源が見つかりません';

  @override
  String get discoverLeadPreviewBusy => '混雑中 — 1 分ほどしてからもう一度お試しください';

  @override
  String get discoverLeadPreviewUnavailable => '現在は利用できません';

  @override
  String discoverLeadPreviewProgress(String position, String length) {
    return '$position / $length';
  }

  @override
  String discoverLeadPreviewPlayA11y(String provider) {
    return '$provider の試聴を再生';
  }

  @override
  String discoverLeadPreviewStopA11y(String provider) {
    return '$provider の試聴を停止';
  }

  @override
  String discoverLeadPreviewOpenIn(String service) {
    return '$service で開く';
  }

  @override
  String discoverLeadMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '一致 $percentString%';
  }

  @override
  String discoverLeadLooseMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '弱い一致 $percentString%';
  }

  @override
  String discoverLeadYtIdle(String query) {
    return '「$query」に最も近い動画を探します · まだ何も追加されません';
  }

  @override
  String get discoverLeadYtSearch => 'YouTube で検索';

  @override
  String get discoverLeadYtSearchingTag => '検索中';

  @override
  String discoverLeadYtAsking(String query) {
    return 'YouTube で「$query」を検索中…';
  }

  @override
  String get discoverLeadYtStopWaiting => '待つのをやめる';

  @override
  String get discoverLeadYtSlowHint =>
      'YouTube は 1 分ほどかかることがあります。ここを閉じても大丈夫です — サーバーは検索を続け、結果を数時間覚えています。';

  @override
  String discoverLeadYtFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 件の動画が見つかりました · 1 つ選んでください',
      one: '$countString 件の動画が見つかりました',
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
      other: 'ほか $countString 件',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtFewer => '折りたたむ';

  @override
  String get discoverLeadYtUploadsA11y => 'YouTube の動画';

  @override
  String get discoverLeadYtOpenOnYoutube => 'YouTube で開く';

  @override
  String get discoverLeadYtAddThis => 'これを追加';

  @override
  String get discoverLeadYtOnlyPick => '追加されるのは選んだ動画だけです。';

  @override
  String discoverLeadYtNothing(String query) {
    return 'YouTube には「$query」に近い動画がありません';
  }

  @override
  String get discoverLeadYtSearchAgain => 'もう一度検索';

  @override
  String get discoverLeadYtBusy =>
      'このサーバーでは YouTube が混雑しています — 1 分ほどしてからもう一度お試しください。';

  @override
  String get discoverLeadYtCouldnt => '今は YouTube を検索できませんでした。';

  @override
  String get discoverLeadYtTimedOut =>
      'YouTube から時間内に応答がありませんでした。サーバー側では完了する可能性があります — 1 分ほどしてからもう一度検索してください。';

  @override
  String get discoverLeadYtSomeoneElse =>
      'このサーバーの別のユーザーが今これを追加しています — 少ししてからもう一度お試しください。';

  @override
  String discoverLeadYtQueueFull(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '待機中または実行中のものがすでに $countString 件あります — いくつか終わるまでお待ちください。',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtQueueFullNoCount =>
      '待機中のものが多すぎます — いくつか終わるまでお待ちください。';

  @override
  String get discoverLeadYtStartFailed => '開始できませんでした。もう一度お試しください。';

  @override
  String get discoverLeadYtAlreadyAdding => 'この曲の別の動画をすでに追加中です。';

  @override
  String get discoverLeadAddOff => 'このアカウントでは、曲の追加がたった今オフになりました。';

  @override
  String get discoverLeadOptionOff => 'このオプションは、このサーバーでたった今オフになりました。';

  @override
  String get discoverJobYtChecking => '動画を確認中';

  @override
  String get discoverJobYtSearching => 'YouTube を検索中';

  @override
  String get discoverJobYtFetching => 'YouTube から取得中';

  @override
  String discoverJobYtFetchingPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'YouTube から取得中 · $percentString%';
  }

  @override
  String get discoverJobYtTagging => 'タグを書き込み中';

  @override
  String get discoverJobYtFiling => 'ライブラリに配置中';

  @override
  String discoverJobYtFromChannel(String channel) {
    return '$channel から';
  }

  @override
  String get discoverJobAddFailed => '追加できませんでした';

  @override
  String get discoverJobYtCancelled => '停止 · 何も追加されていません';

  @override
  String get discoverJobYtChooseAnother => '別の動画を選ぶ';

  @override
  String get discoverJobYtErrBroken => 'このサーバーでは現在 YouTube が動作していません。';

  @override
  String discoverJobYtErrNotClose(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'YouTube には十分近い動画がありませんでした（最高一致度 $percentString%）。';
  }

  @override
  String discoverJobYtErrNoResults(String query) {
    return 'YouTube で「$query」は見つかりませんでした。';
  }

  @override
  String get discoverJobYtErrLive => 'この動画はライブ配信です — 別の動画を選んでください。';

  @override
  String discoverJobYtErrTooBig(int size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return 'この動画はこのサーバーの上限（$sizeString MB）を超えています。';
  }

  @override
  String get discoverJobYtErrTooBigNoSize => 'この動画はこのサーバーの上限を超えています。';

  @override
  String get discoverJobYtErrUnreadable => 'この動画を読み取れませんでした — 別の動画を選んでください。';

  @override
  String get discoverJobYtErrTooLong => '30 分を超えたため停止しました。';

  @override
  String get discoverJobYtErrRefused => 'YouTube に取得を拒否されました — 後でもう一度お試しください。';

  @override
  String get discoverJobYtErrNoTitle => 'この曲には検索できるアーティストもタイトルもありません。';

  @override
  String get discoverJobYtErrNoLibrary => 'ファイルを追加できるライブラリがありません。';

  @override
  String get discoverJobYtErrLayout => 'フォルダーのレイアウトでは、この曲の置き場所を決められません。';

  @override
  String get discoverJobYtErrAccountGone => 'これをリクエストしたアカウントはもう存在しません。';

  @override
  String get discoverJobYtErrOther => '問題が発生しました。';

  @override
  String discoverToastAddingYt(String title) {
    return 'YouTube から $title を追加中';
  }

  @override
  String discoverToastAddFailedYt(String reason) {
    return 'YouTube から追加できませんでした: $reason';
  }

  @override
  String get discoverCopiesDestChangedYt =>
      '開始できませんでした：保存先が変わりました — 曲を開いてもう一度追加してください';

  @override
  String get discoverLeadYtChangeHint => '追加した曲の保存先を変更';

  @override
  String get discoverCopiesDestChangedYtMoved => '開始できませんでした：保存先が変わりました';

  @override
  String get discoverCopiesAddThere => '新しい保存先に追加';

  @override
  String get peerRecsTitle => 'ピアのおすすめ';

  @override
  String get peerRecsAll => 'すべて';

  @override
  String get peerRecsAdding => '追加中…';

  @override
  String get peerRecsNoRoom => '空きがありません';

  @override
  String get peerRecsNoPeers => 'ピアはまだありません';

  @override
  String get peerRecsNothingNew => '新しい曲はありません';

  @override
  String get peerRecsPreviewAll => 'すべて試聴';

  @override
  String get peerRecsCopyList => 'リストをコピー';

  @override
  String get peerRecsCopied => 'コピーしました';

  @override
  String get peerRecsNoPreview => '試聴なし';

  @override
  String get peerRecsPeers => 'ピア';

  @override
  String get peerRecsOffline => 'オフライン';

  @override
  String peerRecsAddPeer(String name) {
    return '$nameを追加';
  }

  @override
  String peerRecsPreviewTrack(String title) {
    return '$titleを試聴';
  }

  @override
  String peerRecsPauseTrack(String title) {
    return '$titleの試聴を一時停止';
  }

  @override
  String get peerRecsNextPreview => '次の試聴';

  @override
  String get queueSavePlaylist => 'プレイリストを保存';

  @override
  String get queueSaveEmptyBody => '保存する前にキューに曲を追加してください。';

  @override
  String get queueSaveBlockedTitle => 'このキューは保存できません';

  @override
  String get queueSaveLocalOnlyBody =>
      'キューにこの端末にのみある曲（どのサーバーにもない曲）が含まれています。プレイリストはサーバー上に保存されるため、キュー内のすべての曲が単一のサーバーのものである必要があります。';

  @override
  String queueSaveMultiServerBody(int count, String names) {
    return 'キューには $count 台のサーバー（$names）の曲が混在しています。プレイリストは 1 台のサーバー上に保存されるため、すべての曲が単一のサーバーのものである必要があります。';
  }

  @override
  String queueSaveServerGoneBody(String name) {
    return 'サーバー「$name」はサーバー一覧にありません。そのキューを保存するには再度追加してください。';
  }

  @override
  String get queueSaveFederatedBody =>
      '接続中のサーバーの曲はプレイリストに入れられません — プレイリストは自分のサーバーに残ります。';

  @override
  String queueSaveReplaceTitle(String name) {
    return '「$name」を置き換えますか？';
  }

  @override
  String queueSaveReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このプレイリストの曲が、キュー内の $count 曲に置き換わります。',
    );
    return '$_temp0';
  }

  @override
  String get queueSaveReplace => '置き換える';

  @override
  String queueSavedAs(String name) {
    return 'キューを $name として保存しました';
  }

  @override
  String get queueSaveFailed => 'プレイリストを保存できませんでした。';

  @override
  String get playlistRemoveSong => 'プレイリストから削除';

  @override
  String playlistRemoved(String playlist) {
    return '「$playlist」から削除しました';
  }

  @override
  String get playlistRemoveFailed => '曲を削除できませんでした。もう一度お試しください。';

  @override
  String get playlistReorder => 'プレイリストを並べ替え';

  @override
  String get playlistReorderHint => '曲のハンドルをドラッグして移動します。保存するまでサーバー上では何も変わりません。';

  @override
  String get playlistReorderSaved => '新しい順番を保存しました';

  @override
  String get playlistReorderChanged =>
      'サーバー上でプレイリストが変更されたため、新しい順番は保存されませんでした。サーバーの現在の内容を表示しています。もう一度お試しください。';

  @override
  String get playlistReorderFailed =>
      '新しい順番を保存できませんでした。変更はそのまま残っています。もう一度「保存」をタップしてください。';

  @override
  String get playlistReorderDiscard => '新しい順番を破棄しますか？';

  @override
  String get playlistReorderDiscardAction => '破棄';

  @override
  String get playlistReorderKeepEditing => '編集を続ける';

  @override
  String get playlistReorderMoveUp => '上へ移動';

  @override
  String get playlistReorderMoveDown => '下へ移動';

  @override
  String playlistReorderGrip(String title) {
    return 'ドラッグして$titleを移動';
  }

  @override
  String get keepOffline => 'オフラインで保持';

  @override
  String get keepOfflineOn => 'オフラインで保持中';

  @override
  String get keepOfflineHelp => 'ダウンロードし、この端末で同期を保ちます。';

  @override
  String get keepRatedTitle => '評価した曲をオフラインで保持';

  @override
  String keepRatedStars(int n) {
    return '$nつ星以上';
  }

  @override
  String get keepRatedFiveStars => '5つ星';

  @override
  String get keptOfflineSection => 'その他のオフライン保持';

  @override
  String get keptOfflineNone =>
      'まだありません。「オフラインで保持」はアルバム・アーティスト・プレイリスト・フォルダーにあります。';

  @override
  String get keepQualityTitle => 'オフライン保存の音質';

  @override
  String get keepQualityHelp =>
      'オフラインで保持するアルバム、アーティスト、プレイリスト、フォルダー、評価済みの曲はこの音質で保存されます。ライブラリ全体のコピーは常に元のファイルを保持します。';

  @override
  String get keepQualityOriginal => '元のファイル';

  @override
  String keepQualityTier(String codec, int kbps) {
    return '$codec · $kbps kbps';
  }

  @override
  String get browserSectionOffline => 'オフライン';

  @override
  String get browserBrowseOffline => 'オフラインで閲覧';

  @override
  String get browserBackOnline => 'オンラインに戻る';

  @override
  String get browserOfflineReady => 'ローカルコピー';

  @override
  String get browserOfflineNone => 'コピーはまだありません';

  @override
  String get browserOfflineOn => 'ローカルコピーを使用中';

  @override
  String get browserOfflineAuto => 'サーバーに接続できません';

  @override
  String offlineHeaderStatus(int files, String size) {
    return '$files ファイル · $size';
  }

  @override
  String get keepFolderHelp => 'このフォルダーとその中身すべてを、この端末で同期します。';
}
