// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get mainRemove => 'Убрать';

  @override
  String get playlistActionFailed =>
      'Не удалось сохранить плейлист — возможно, имя уже занято.';

  @override
  String get queueAddNext => 'Добавить следующим';

  @override
  String get queuePlayNow => 'Воспроизвести сейчас';

  @override
  String get queueAddToEnd => 'Добавить в конец очереди';

  @override
  String get shuffle => 'Перемешать';

  @override
  String get variousArtists => 'Разные исполнители';

  @override
  String get appTitle => 'mStream Music';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystemDefault => 'Как в системе';

  @override
  String couldNotOpen(String url) {
    return 'Не удалось открыть $url';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
      zero: 'Нет треков',
    );
    return '$_temp0';
  }

  @override
  String get reset => 'Сбросить';

  @override
  String get themeVelvet => 'Velvet';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get tapAddToQueue => 'Добавить в очередь';

  @override
  String get tapPlayFromHere => 'Воспроизвести отсюда';

  @override
  String get tapAppendAndJump => 'Добавить и воспроизвести';

  @override
  String get visualizerSourceSynthesized => 'Синтезированный';

  @override
  String get visualizerSourceReal => 'Реальный звук';

  @override
  String get downloadsTitle => 'Загрузки';

  @override
  String downloadProgress(String progress) {
    return 'прогресс: $progress%';
  }

  @override
  String get songInfoTitle => 'Сведения о треке';

  @override
  String get lyricsTitle => 'Текст песни';

  @override
  String get lyricsEmpty => 'Текст для этого трека не найден';

  @override
  String get lyricsError => 'Не удалось загрузить текст';

  @override
  String get lyricsRetry => 'Повторить';

  @override
  String get eqTitle => 'Эквалайзер';

  @override
  String get eqOnlyAndroid => 'Эквалайзер доступен только на Android.';

  @override
  String get eqNeedsPlayback =>
      'Эквалайзер этого телефона сообщает о своих полосах только во время воспроизведения. Сохранённый пресет применится, как только они появятся.';

  @override
  String eqInitFailed(String error) {
    return 'Не удалось инициализировать эквалайзер:\n$error';
  }

  @override
  String get eqNoBands =>
      'Аудиодрайвер этого устройства не сообщает о полосах эквалайзера.';

  @override
  String get eqPresetFlat => 'Ровный';

  @override
  String get eqPresetNormal => 'Обычный';

  @override
  String get eqPresetClassical => 'Классика';

  @override
  String get eqPresetDance => 'Танцевальная';

  @override
  String get eqPresetFolk => 'Фолк';

  @override
  String get eqPresetHeavyMetal => 'Хеви-метал';

  @override
  String get eqPresetHipHop => 'Хип-хоп';

  @override
  String get eqPresetJazz => 'Джаз';

  @override
  String get eqPresetPop => 'Поп';

  @override
  String get eqPresetRock => 'Рок';

  @override
  String get eqPresetCustom => 'Своя';

  @override
  String get eqSaveAsPreset => 'Сохранить как пресет';

  @override
  String get eqSavePresetTitle => 'Сохранить пресет';

  @override
  String get eqRenamePresetTitle => 'Переименовать пресет';

  @override
  String get eqPresetNameLabel => 'Название';

  @override
  String get eqSavePresetHint =>
      'Сохраняется на этом телефоне, после встроенных пресетов. Позже удерживайте его чип, чтобы переименовать или удалить.';

  @override
  String get eqReplacePreset => 'Заменить';

  @override
  String get eqPresetNameTaken =>
      'Другой сохранённый пресет уже носит это название.';

  @override
  String eqDeletePresetConfirm(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get eqHoldToCompare => 'Удерживайте для сравнения';

  @override
  String get eqHoldToCompareHint =>
      'Удерживайте, чтобы услышать звук без эквалайзера.';

  @override
  String get eqOptionsTitle => 'Параметры эквалайзера';

  @override
  String get eqPreventClipping => 'Предотвращать клиппинг';

  @override
  String get eqPreventClippingHint => 'Ограничивает пики при усилении полос.';

  @override
  String get eqShowValues => 'Всегда показывать значения полос';

  @override
  String get eqShowValuesHint =>
      'Число над каждой полосой, а не только при перетаскивании.';

  @override
  String get eqOutputsTitle => 'Выходы';

  @override
  String get eqOutputsRowOff => 'Выключено — одна кривая для всех выходов';

  @override
  String eqOutputsNow(String name) {
    return 'Сейчас: $name';
  }

  @override
  String get eqOutputsSwitch => 'Переключать автоматически';

  @override
  String get eqOutputsSwitchHint =>
      'Когда выход меняется, применяется его кривая. Перетаскивание на странице эквалайзера меняет выход, который играет сейчас.';

  @override
  String get eqOutputsRemembered => 'Запомненные выходы';

  @override
  String get eqOutputSpeaker => 'Динамик телефона';

  @override
  String get eqOutputWired => 'Проводные наушники';

  @override
  String get eqOutputUsb => 'USB-аудио';

  @override
  String get eqOutputHdmi => 'HDMI';

  @override
  String get eqOutputBluetooth => 'Bluetooth';

  @override
  String get eqOutputOther => 'Другой выход';

  @override
  String get eqOutputPlayingNow => 'играет сейчас';

  @override
  String eqOutputLastUsed(String date) {
    return 'последний раз $date';
  }

  @override
  String get eqOutputsEmpty =>
      'Выходы появятся здесь, когда вы будете через них слушать.';

  @override
  String eqOutputForgetConfirm(String name) {
    return 'Забыть «$name»? При следующем подключении он появится как новый выход.';
  }

  @override
  String get eqOutputForget => 'Забыть';

  @override
  String eqOutputPickPreset(String name) {
    return 'Пресет для $name';
  }

  @override
  String get eqOutputsHint =>
      'Нажмите на выход, чтобы выбрать его пресет. Смахните, чтобы забыть.';

  @override
  String eqEnabledOnOutput(String name) {
    return 'Вкл. — $name';
  }

  @override
  String get eqOutputNowPill => 'Сейчас';

  @override
  String get eqNeedsPlaybackTitle => 'Запустите трек, чтобы настроить полосы';

  @override
  String get eqPlayQueue => 'Воспроизвести очередь';

  @override
  String eqPlayQueueHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return 'Продолжит с того места, где вы остановились · $_temp0';
  }

  @override
  String get eqDisabledHint => 'Включите эквалайзер, чтобы настроить полосы.';

  @override
  String get eqEnabledOn => 'Включён — усиление применяется к воспроизведению';

  @override
  String get eqEnabledOff => 'Выключен — режим обхода';

  @override
  String get cancel => 'Отмена';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSectionAppearance => 'Внешний вид';

  @override
  String get settingsSectionPlayback => 'Воспроизведение';

  @override
  String get settingsSectionBrowse => 'Библиотека';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsTranscode => 'Перекодировать звук';

  @override
  String get settingsTranscodeSubtitle =>
      'Транслировать перекодированную копию с сервера (файлы меньше, старт немного медленнее). При выключении воспроизводятся исходные файлы.';

  @override
  String get transcodeTitle => 'Перекодирование';

  @override
  String get transcodeCodec => 'Кодек';

  @override
  String get transcodeBitrate => 'Битрейт';

  @override
  String get transcodeAuto => 'Как на сервере';

  @override
  String get transcodeUnavailable =>
      'На этом сервере перекодирование не включено — его треки воспроизводятся в оригинальном качестве.';

  @override
  String get transcodeReloadQueue => 'Применить к текущей очереди';

  @override
  String get transcodeReloadQueueSubtitle =>
      'При изменении настроек перекодирования — включено: перезагрузить всю очередь сейчас (текущий трек ненадолго буферизуется); выключено: меняются только следующие треки, текущий доигрывает без изменений.';

  @override
  String get settingsTapBehavior => 'При нажатии на трек';

  @override
  String get settingsStartupPage => 'Стартовый экран';

  @override
  String get tapSubtitleAddToQueue => 'Добавляет в конец очереди';

  @override
  String get tapSubtitlePlayFromHere =>
      'Заменяет очередь и играет с этого трека';

  @override
  String get tapSubtitleAppendAndJump =>
      'Добавляет в конец очереди и сразу включает';

  @override
  String get settingsVisualizerSource => 'Источник звука';

  @override
  String get visualizerSourceSubtitleSynthesized => 'Разрешение не нужно';

  @override
  String get visualizerSourceSubtitleReal =>
      'Нужно разрешение на микрофон, но он не используется';

  @override
  String get settingsAlbumGrid => 'Альбомы сеткой';

  @override
  String get settingsFileMetadata => 'Сведения о треках в проводнике файлов';

  @override
  String get settingsLetterStrip => 'Полоса A–Z';

  @override
  String get settingsLetterStripSide => 'Сторона';

  @override
  String get settingsLetterStripLeft => 'Слева';

  @override
  String get settingsLetterStripRight => 'Справа';

  @override
  String get settingsReset => 'Сбросить настройки';

  @override
  String get settingsResetDone => 'Настройки сброшены';

  @override
  String get realAudioDialogTitle => 'Использовать реальный звук?';

  @override
  String get realAudioDialogBody =>
      'Чтобы реагировать на воспроизводимый трек, визуализация считывает собственный аудиовыход mStream, а Android позволяет это только при наличии разрешения на микрофон.';

  @override
  String get realAudioPermPermanentlyDenied =>
      'Разрешение отклонено навсегда. Включите его в системных настройках, чтобы использовать реальный звук.';

  @override
  String get realAudioPermDenied =>
      'Разрешение отклонено. Остаёмся на синтезированном звуке.';

  @override
  String get visualizerTapHint =>
      'Нажатие = следующий пресет · стрелка назад (вверху слева) или долгое нажатие для выхода';

  @override
  String get visualizerFailed => 'Не удалось запустить визуализацию';

  @override
  String get visualizerBringingUp => 'Запуск рендерера…';

  @override
  String get visualizerReady => 'Визуализация готова';

  @override
  String get visualizerBridgeFailed => 'Не удалось запустить мост';

  @override
  String visualizerAudioSourceLine(String source) {
    return 'Источник звука: $source';
  }

  @override
  String get visualizerTapToClose => 'Нажмите в любом месте, чтобы закрыть';

  @override
  String get visualizerClose => 'Закрыть визуализацию';

  @override
  String get visualizerPreviousPreset => 'Предыдущий пресет';

  @override
  String get visualizerNextPreset => 'Следующий пресет';

  @override
  String get visualizerUnsupported =>
      'Визуализация сейчас поддерживается только на Android.';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String aboutBuiltBy(String name) {
    return 'Разработчик: $name';
  }

  @override
  String get linkDiscordSubtitle => 'Чат сообщества';

  @override
  String get linkGithubSubtitle => 'Исходный код сервера mStream';

  @override
  String get linkHomepageSubtitle => 'Домашняя страница проекта';

  @override
  String get aboutAttributions => 'Благодарности и лицензии';

  @override
  String get aboutAttributionsSubtitle =>
      'Лицензия, упоминания авторов шейдеров и уведомления об открытом исходном коде.';

  @override
  String get aboutSponsor => 'Поддержать mStream';

  @override
  String get ok => 'ОК';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get info => 'Сведения';

  @override
  String get makeDefault => 'Сделать основным';

  @override
  String get goBack => 'Назад';

  @override
  String get play => 'Воспроизвести';

  @override
  String get playAll => 'Воспроизвести всё';

  @override
  String get rename => 'Переименовать';

  @override
  String get create => 'Создать';

  @override
  String get copy => 'Копировать';

  @override
  String get done => 'Готово';

  @override
  String get copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get attributionsTitle => 'Благодарности и лицензии';

  @override
  String get attributionsSectionLicense => 'Лицензия';

  @override
  String get attributionsSectionShaders => 'Шейдеры визуализации';

  @override
  String get attributionsSectionLibraries => 'Нативные библиотеки';

  @override
  String get attributionsSectionEverythingElse => 'Всё остальное';

  @override
  String get attributionsLicenseBody =>
      'Свободное программное обеспечение под лицензией GNU General Public License v3.0. Вы можете использовать, изучать, распространять и изменять его на этих условиях.';

  @override
  String get attributionsPackages =>
      'Лицензии пакетов с открытым исходным кодом';

  @override
  String get attributionsPackagesSubtitle =>
      'Полные тексты лицензий для всех включённых пакетов Flutter/Dart.';

  @override
  String get manageServersTitle => 'Управление серверами';

  @override
  String get manageServerInfo => 'Сведения о сервере';

  @override
  String get manageServerDownloadFolder => 'Папка загрузок:';

  @override
  String get manageServerCopyPath => 'Копировать путь загрузки';

  @override
  String get manageServerPathCopied => 'Путь скопирован в буфер обмена';

  @override
  String get confirmRemoveServerTitle => 'Подтвердите удаление сервера';

  @override
  String get removeSyncedFiles =>
      'Удалить синхронизированные файлы с устройства?';

  @override
  String get playlistsTitle => 'Плейлисты';

  @override
  String get playlistsNew => 'Новый плейлист';

  @override
  String get playlistsEmptyTitle => 'Плейлистов пока нет';

  @override
  String get playlistsEmptyBody =>
      'Создайте плейлист кнопкой «Новый плейлист», затем удерживайте трек в очереди и выберите «Добавить в плейлист».';

  @override
  String get playlistNameHint => 'Название';

  @override
  String get playlistsRename => 'Переименовать плейлист';

  @override
  String get playlistFallbackTitle => 'Плейлист';

  @override
  String get playlistEmptyDetail =>
      'Плейлист пуст.\nДобавляйте треки через очередь.';

  @override
  String get shareEmptyTitle => 'Очередь пуста';

  @override
  String get shareEmptyBody =>
      'Добавьте треки в очередь перед тем, как делиться.';

  @override
  String get shareBlockedTitle => 'Не удаётся поделиться этой очередью';

  @override
  String get shareLocalOnlyBody =>
      'В очереди есть треки, которые находятся только на этом устройстве (ни на одном сервере). Поделиться можно, только когда все треки в очереди с одного сервера.';

  @override
  String shareMultiServerBody(int count, String names) {
    return 'В очереди смешаны треки с $count серверов ($names). Поделиться можно, только когда все треки с одного сервера.';
  }

  @override
  String shareServerGoneBody(String name) {
    return 'Сервера «$name» больше нет в вашем списке серверов. Добавьте его снова, чтобы поделиться его очередью.';
  }

  @override
  String get shareTitle => 'Поделиться плейлистом';

  @override
  String shareSongCount(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0 с $url';
  }

  @override
  String get shareLinkExpires => 'Срок действия ссылки';

  @override
  String get shareExpireNever => 'Никогда';

  @override
  String get shareExpire1Day => 'Через 1 день';

  @override
  String get shareExpire7Days => 'Через 7 дней';

  @override
  String get shareExpire30Days => 'Через 30 дней';

  @override
  String get shareAction => 'Поделиться';

  @override
  String get shareDoneTitle => 'Плейлист доступен по ссылке';

  @override
  String get shareDoneBody =>
      'Любой, у кого есть эта ссылка, может воспроизвести очередь:';

  @override
  String get save => 'Сохранить';

  @override
  String get start => 'Запустить';

  @override
  String get addServerTitle => 'Добавить сервер';

  @override
  String get editServerTitle => 'Изменить сервер';

  @override
  String get fieldServerUrl => 'URL сервера';

  @override
  String get fieldPublicAccess => 'Публичный доступ';

  @override
  String get publicAccessSubtitle =>
      'Сервер общедоступен — имя пользователя и пароль не нужны.';

  @override
  String get fieldUsername => 'Имя пользователя';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get fieldPasswordShow => 'Показать пароль';

  @override
  String get fieldPasswordHide => 'Скрыть пароль';

  @override
  String get fieldSdCard => 'Загружать на SD-карту';

  @override
  String get sdCardSubtitle =>
      'Сохранять загруженную музыку на съёмную SD-карту вместо внутреннего хранилища.';

  @override
  String get testConnectionButton => 'Проверить подключение';

  @override
  String get testing => 'Проверка…';

  @override
  String get connecting => 'Подключение…';

  @override
  String get validatorUrlNeeded => 'Требуется URL сервера';

  @override
  String get validatorUrlParse => 'Не удаётся разобрать URL';

  @override
  String get testEnterUrl => 'Сначала введите URL сервера.';

  @override
  String get testParseUrl => 'Не удалось разобрать URL.';

  @override
  String get testTimedOut => 'Время ожидания подключения истекло.';

  @override
  String get connectionSuccessful => 'Подключение установлено!';

  @override
  String get couldNotReachServer =>
      'Не удалось связаться с сервером. Если требуется вход, отключите «Публичный доступ» и добавьте учётные данные.';

  @override
  String get failedToLogin => 'Не удалось войти';

  @override
  String testConnected(String version) {
    return 'Подключено — mStream v$version';
  }

  @override
  String testConnectFailed(String error) {
    return 'Не удалось подключиться: $error';
  }

  @override
  String get sleepTimerTitle => 'Таймер сна';

  @override
  String get sleepTimerHint =>
      'Выберите интервал, после которого приостановить воспроизведение.';

  @override
  String get sleepTimerCustom => 'Свой';

  @override
  String get sleepTimerCustomHint => 'минуты (1–600)';

  @override
  String get sleepTimerCancel => 'Отменить таймер';

  @override
  String get sleepTimerInvalid => 'Введите число от 1 до 600 минут';

  @override
  String sleepTimerPausesIn(String time) {
    return 'Пауза через $time';
  }

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String sleepTimerSet(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Таймер сна установлен на $minutes минут',
      many: 'Таймер сна установлен на $minutes минут',
      few: 'Таймер сна установлен на $minutes минуты',
      one: 'Таймер сна установлен на $minutes минуту',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Добавить';

  @override
  String get autoDjTitle => 'Авто-DJ';

  @override
  String autoDjSongsPerFetchValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трека',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String autoDjBpmTolerance(int bpm) {
    return '± $bpm BPM';
  }

  @override
  String get autoDjHarmonicTitle => 'Гармоническое сведение';

  @override
  String get autoDjHarmonicHint => 'Следующий трек в совместимой тональности';

  @override
  String get autoDjDurationRange => 'Длительность';

  @override
  String get autoDjMoodTitle => 'Умные фильтры';

  @override
  String get autoDjGenreLoadError => 'Не удалось загрузить жанры';

  @override
  String get download => 'Скачать';

  @override
  String get addAll => 'Добавить всё';

  @override
  String get browserMoreActions => 'Другие действия';

  @override
  String get browserConfirmDeletePlaylist => 'Подтвердите удаление плейлиста';

  @override
  String get browserDeleteFromPhone => 'Удалить с этого телефона';

  @override
  String browserDeleteConfirm(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get browserDeleteFileBody => 'Файл будет удалён с этого телефона.';

  @override
  String get browserDeleteFolderBody =>
      'Папка будет удалена с этого телефона вместе со всем содержимым.';

  @override
  String get browserSearchHint => 'Поиск в базе данных';

  @override
  String get searchCategoriesTooltip => 'Где искать';

  @override
  String get searchCategoriesHeader => 'Искать в';

  @override
  String get searchCategoryArtists => 'Исполнители';

  @override
  String get searchCategoryAlbums => 'Альбомы';

  @override
  String get searchCategorySongs => 'Треки';

  @override
  String get searchCategoryFiles => 'Файлы';

  @override
  String get searchCategoryLyrics => 'Тексты песен';

  @override
  String searchSubheaderResults(String term) {
    return 'Результаты по запросу «$term»';
  }

  @override
  String searchSubheaderCategories(String categories) {
    return 'Поиск в: $categories';
  }

  @override
  String browserDownloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Начато $count загрузок',
      many: 'Начато $count загрузок',
      few: 'Начато $count загрузки',
      one: 'Начата $count загрузка',
    );
    return '$_temp0';
  }

  @override
  String browserSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков добавлено в очередь',
      many: '$count треков добавлено в очередь',
      few: '$count трека добавлено в очередь',
      one: '$count трек добавлен в очередь',
    );
    return '$_temp0';
  }

  @override
  String get tabBrowser => 'Обзор';

  @override
  String get tabQueue => 'Очередь';

  @override
  String get drawerTagline => 'Личный стриминг музыки';

  @override
  String get mainFailedToConnect => 'Не удалось подключиться к серверу';

  @override
  String get mainQueueEmpty => 'Очередь пуста';

  @override
  String get queueEmptyDjHint => 'Авто-DJ включён, и ему нужен первый трек.';

  @override
  String get queueEmptyDjRandom => 'Случайный трек';

  @override
  String get queueEmptyDjChoose => 'Выбрать трек';

  @override
  String get mainClearQueue => 'Очистить очередь';

  @override
  String get mainSync => 'Синхронизировать';

  @override
  String mainQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String get autoDjEnabled => 'Авто-DJ включён';

  @override
  String get autoDjDisabled => 'Авто-DJ выключен';

  @override
  String autoDjEnabledFor(String url) {
    return 'Авто-DJ включён для $url';
  }

  @override
  String get addToPlaylistTitle => 'Добавить в плейлист';

  @override
  String get addToPlaylistEmpty =>
      'Плейлистов пока нет — нажмите +, чтобы создать.';

  @override
  String addedToPlaylist(String name) {
    return 'Добавлено в $name';
  }

  @override
  String get testConnectedSignedIn => 'Подключено — вход выполнен успешно.';

  @override
  String get testSignInFailed =>
      'Сервер доступен, но вход не удался — проверьте имя пользователя и пароль.';

  @override
  String get browserFileExplorer => 'Проводник файлов';

  @override
  String get browserLocalFiles => 'Локальные файлы';

  @override
  String get browserPlaylists => 'Плейлисты';

  @override
  String get browserAlbums => 'Альбомы';

  @override
  String get browserArtists => 'Исполнители';

  @override
  String get browserGenres => 'Жанры';

  @override
  String get genreSourceTags => 'Теги';

  @override
  String get genreSourceGenerated => 'Сгенерированные';

  @override
  String get genreSourceBoth => 'Оба';

  @override
  String get genreSourceMixed => 'Смешанные';

  @override
  String get genreSourceLabel => 'Источник жанров';

  @override
  String get moodFilters => 'Фильтры';

  @override
  String get moodValenceGroup => 'Весёлые, нейтральные или грустные';

  @override
  String get moodEnergyGroup => 'Спокойные, нейтральные или агрессивные';

  @override
  String get moodVoiceGroup => 'Инструментальные или с вокалом';

  @override
  String get moodTagsGroup => 'Теги';

  @override
  String get moodHappy => 'Весёлые';

  @override
  String get moodNeutral => 'Нейтральные';

  @override
  String get moodSad => 'Грустные';

  @override
  String get moodRelaxed => 'Спокойные';

  @override
  String get moodAggressive => 'Агрессивные';

  @override
  String get moodInstrumental => 'Инструментальные';

  @override
  String get moodVocals => 'С вокалом';

  @override
  String get moodAcoustic => 'Акустические';

  @override
  String get moodParty => 'Для вечеринки';

  @override
  String get moodDanceable => 'Танцевальные';

  @override
  String get moodStrict => 'Строго';

  @override
  String get moodStandard => 'Обычно';

  @override
  String get moodLoose => 'Мягко';

  @override
  String get moodStrictnessGroup => 'Строго, обычно или мягко';

  @override
  String get moodSort => 'Сортировка';

  @override
  String get moodSortRating => 'Оценка';

  @override
  String get moodSortNewest => 'Новые';

  @override
  String get moodSortMatch => 'Совпадение';

  @override
  String get browserRecent => 'Недавние';

  @override
  String get browserRated => 'С оценкой';

  @override
  String get browserSectionLibrary => 'Библиотека';

  @override
  String get browserSectionListen => 'Слушать';

  @override
  String get browserSectionNetwork => 'Сеть';

  @override
  String get browserSectionServer => 'Сервер';

  @override
  String get browserFederation => 'Федерация';

  @override
  String get browserAutoDjOn => 'Включён';

  @override
  String get browserAutoDjOff => 'Выключен';

  @override
  String browserSharedLibraries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count общих библиотек',
      many: '$count общих библиотек',
      few: '$count общие библиотеки',
      one: '$count общая библиотека',
    );
    return '$_temp0';
  }

  @override
  String get browserSearch => 'Поиск';

  @override
  String get browserWelcomeTitle => 'Добро пожаловать в mStream';

  @override
  String get browserWelcomeSubtitle => 'Нажмите здесь, чтобы добавить сервер';

  @override
  String get settingsVisualizerKnobs => 'Ползунки настройки';

  @override
  String get settingsVisualizerKnobsSubtitle => 'Только ShaderToy';

  @override
  String get visualizerTuningTitle => 'Настройка';

  @override
  String get close => 'Закрыть';

  @override
  String get migMoveStopped =>
      'Перемещение остановлено — недостаточно места или расположение недоступно.';

  @override
  String get migMoveComplete => 'Перемещение завершено';

  @override
  String migMoveCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Перемещение завершено — пропущено $count файлов (не поддерживаются в месте назначения)',
      many:
          'Перемещение завершено — пропущено $count файлов (не поддерживаются в месте назначения)',
      few:
          'Перемещение завершено — пропущено $count файла (не поддерживаются в месте назначения)',
      one:
          'Перемещение завершено — пропущен $count файл (не поддерживается в месте назначения)',
    );
    return '$_temp0';
  }

  @override
  String migMoving(String progress) {
    return 'Перемещение загрузок… $progress — не закрывайте приложение';
  }

  @override
  String get migRetry => 'Повторить';

  @override
  String get queueDownloadAll => 'Скачать всё';

  @override
  String queueDownloadAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Для воспроизведения офлайн будет скачано $count треков.',
      many: 'Для воспроизведения офлайн будет скачано $count треков.',
      few: 'Для воспроизведения офлайн будет скачано $count трека.',
      one: 'Для воспроизведения офлайн будет скачан $count трек.',
    );
    return '$_temp0';
  }

  @override
  String get mainMore => 'Ещё';

  @override
  String get commonOn => 'Вкл.';

  @override
  String get commonOff => 'Выкл.';

  @override
  String get settingsCastQualitySubtitle4k =>
      'Нужен Chromecast 4K; больше всего нагружает телефон';

  @override
  String get eqCasting =>
      'Эквалайзер регулирует звук на этом устройстве, поэтому он недоступен во время трансляции. Отключитесь, чтобы использовать его.';

  @override
  String get browserNothingToDownload => 'В этом списке нечего скачивать';

  @override
  String get browserDownloadAllTitle => 'Скачать всё';

  @override
  String browserDownloadAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будет скачано $count файлов.',
      many: 'Будет скачано $count файлов.',
      few: 'Будет скачано $count файла.',
      one: 'Будет скачан $count файл.',
    );
    return '$_temp0';
  }

  @override
  String get browserCloseSearch => 'Закрыть поиск';

  @override
  String get browserSearchThisList => 'Поиск в этом списке';

  @override
  String get browserSearchList => 'Поиск в списке';

  @override
  String browserNoMatches(String query) {
    return 'Нет совпадений по запросу «$query»';
  }

  @override
  String get clear => 'Очистить';

  @override
  String get dlLocationUnavailable => 'Расположение загрузки недоступно';

  @override
  String get dlLocationUnavailableServer =>
      'Расположение загрузки недоступно для этого сервера.';

  @override
  String get dlFailed => 'Загрузка не удалась — проверьте подключение.';

  @override
  String get dlFatSkip =>
      'Некоторые треки нельзя сохранить на этой карте — их имена не поддерживаются. Вместо этого они будут воспроизводиться потоком с сервера.';

  @override
  String get dlServerGone => 'Этот сервер больше не настроен.';

  @override
  String get dlStorageUnavailable =>
      'Расположение хранилища недоступно — переподключите SD-карту или измените расположение хранилища этого сервера в разделе «Изменить сервер».';

  @override
  String get dlCouldNotStart =>
      'Не удалось начать загрузку — хранилище недоступно.';

  @override
  String get storageLocationLabel => 'Расположение хранилища';

  @override
  String get storageAppLocal => 'Локально в приложении';

  @override
  String get storagePermanent => 'Постоянное';

  @override
  String get storageSdCard => 'SD-карта';

  @override
  String get storageSdSwitchTitle => 'Сохранять на SD-карту';

  @override
  String get storageSdSwitchSubtitle =>
      'Хранится в папке приложения на SD-карте — разрешение не нужно, но при удалении приложения файлы удаляются.';

  @override
  String get storageHelpAppLocal =>
      'Сохраняется внутри приложения. Удаляется при удалении приложения или очистке его данных.';

  @override
  String get storageHelpPermanent =>
      'Сохраняется в выбранную вами папку. Не удаляется при удалении приложения. Требуется «Доступ ко всем файлам».';

  @override
  String get storageHelpSdCard =>
      'Сохраняется в выбранную вами папку на SD-карте. Файлы могут стать недоступными, если извлечь карту. Некоторые устройства не позволяют приложениям записывать на SD-карты — если выбор папки постоянно не удаётся, используйте «Постоянное» или «Локально в приложении».';

  @override
  String get mirrorRootLabel => 'Папка с локальной копией (необязательно)';

  @override
  String get mirrorRootHelp =>
      'Папка, в которой уже есть копия этой библиотеки, синхронизируемая другим инструментом (Syncthing, rclone, NAS). Найденные там файлы воспроизводятся с диска. Приложение никогда в неё не записывает.';

  @override
  String get libraryCopyTitle => 'Копия библиотеки';

  @override
  String get libraryCopyKeepSection =>
      'Хранить полную копию на этом устройстве';

  @override
  String get libraryCopyKeepHelp =>
      'Каждый трек загружается в исходном качестве и поддерживается в актуальном состоянии: новые файлы добавляются, изменённые заменяются, а удалённые на сервере на время перемещаются в папку корзины.';

  @override
  String get libraryCopyUnsupported =>
      'Этот сервер не поддерживает синхронизацию библиотеки. Нужен mStream 6.27 или новее.';

  @override
  String get libraryCopyNoLibraries =>
      'Библиотеки ещё не получены — откройте сервер один раз и вернитесь.';

  @override
  String get libraryCopyNeverSynced => 'Ещё не синхронизировано';

  @override
  String libraryCopyStatus(String when, int files, String size) {
    return 'Последняя синхронизация $when · файлов: $files · $size';
  }

  @override
  String libraryCopySyncing(int done, int total) {
    return 'Синхронизация… $done из $total';
  }

  @override
  String get libraryCopyPreparing => 'Проверка сервера…';

  @override
  String get libraryCopyWaitingServer =>
      'Ожидание конвертации некоторых файлов сервером';

  @override
  String get libraryCopySyncNow => 'Синхронизировать сейчас';

  @override
  String libraryCopyFailed(int n) {
    return 'Ошибок: $n';
  }

  @override
  String get libraryCopyFailedTitle => 'Файлы с ошибками';

  @override
  String libraryCopyLastRunError(String error) {
    return 'Последняя синхронизация не удалась: $error';
  }

  @override
  String get libraryCopyRetention => 'Хранить удалённые файлы';

  @override
  String libraryCopyRetentionDays(int n) {
    return '$n дн.';
  }

  @override
  String get libraryCopyRetentionForever => 'Бессрочно';

  @override
  String get libraryCopyWifiOnly => 'Только по Wi-Fi';

  @override
  String get libraryCopyDesktopNote =>
      'Синхронизируется, пока приложение открыто.';

  @override
  String get offlineBrowseUnavailable =>
      'Индекса библиотеки ещё нет — синхронизируйте один раз, пока сервер доступен.';

  @override
  String get offlineChip => 'Офлайн-копия';

  @override
  String get storageChooseFolder => 'Выбрать папку';

  @override
  String get storageNoFolderChosen => 'Папка ещё не выбрана';

  @override
  String get storageDownloadFolderLabel => 'Папка загрузок';

  @override
  String get storageDownloadFolderHint => 'имя папки';

  @override
  String get storageBrowse => 'Обзор';

  @override
  String get storageDownloadFolderHelp =>
      'Файлы скачиваются в каталог «media/<folder>» на этом устройстве. Повторное использование папки прежнего сервера сохраняет его скачанные треки при повторном добавлении утраченного сервера.';

  @override
  String get storageNoStorageAvailable => 'Хранилище недоступно';

  @override
  String get storageNoDownloadFolders =>
      'Существующие папки загрузок не найдены';

  @override
  String get storageExistingFolders => 'Существующие папки загрузок';

  @override
  String storageItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String get storageAllFilesAccess =>
      'Предоставьте «Доступ ко всем файлам», чтобы хранить загрузки постоянно, затем снова выберите режим.';

  @override
  String get storageSettings => 'Настройки';

  @override
  String get storageNoVolume => 'Не удалось найти том хранилища';

  @override
  String get storageNotWritable =>
      'В эту папку нельзя записывать — выберите другую.';

  @override
  String get storageNewFolder => 'Новая папка';

  @override
  String get storageFolderNameHint => 'Имя папки';

  @override
  String get storageCouldNotCreateFolder => 'Не удалось создать папку';

  @override
  String get storageNoSubfolders => 'Здесь нет вложенных папок';

  @override
  String get storageUseThisFolder => 'Использовать эту папку';

  @override
  String get storageMovedToNewFolder =>
      'Скачанные файлы перемещены в новую папку.';

  @override
  String get storageMoveAlreadyRunning =>
      'Перемещение уже выполняется — дайте ему сначала завершиться.';

  @override
  String get storageMigrateTitle => 'Другой том хранилища';

  @override
  String storageMigrateBody(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count скачанных файлов этого сервера ($size) находятся на другом томе хранилища, чем новое расположение. Выберите, что делать:',
      many:
          '$count скачанных файлов этого сервера ($size) находятся на другом томе хранилища, чем новое расположение. Выберите, что делать:',
      few:
          '$count скачанных файла этого сервера ($size) находятся на другом томе хранилища, чем новое расположение. Выберите, что делать:',
      one:
          '$count скачанный файл этого сервера ($size) находится на другом томе хранилища, чем новое расположение. Выберите, что делать:',
    );
    return '$_temp0';
  }

  @override
  String storageMigrateNoSpace(String free) {
    return 'Недостаточно свободного места в месте назначения (свободно $free). Перемещение может прерваться на середине — сначала освободите место.';
  }

  @override
  String get storageMigrateMove => 'Переместить их';

  @override
  String get storageMigrateMoveBody =>
      'Копировать в новое расположение в фоне, удаляя каждую старую копию по мере перемещения. Не закрывайте приложение, пока не завершится.';

  @override
  String get storageMigrateLeave => 'Оставить их';

  @override
  String get storageMigrateLeaveBody =>
      'Переключиться сейчас; старые загрузки останутся на месте и будут скачаны заново в новом расположении.';

  @override
  String get storageMigrateDelete => 'Удалить старые загрузки';

  @override
  String get storageMigrateDeleteBody =>
      'Переключиться сейчас и удалить старые файлы; они будут скачаны заново в новом расположении.';

  @override
  String get storageMovingBackground =>
      'Перемещение ваших загрузок в фоне — не закрывайте приложение.';

  @override
  String get storageChooseFolderFirst => 'Сначала выберите папку загрузок.';

  @override
  String get storageChooseSdFolderFirst =>
      'Сначала выберите папку на SD-карте. Если отклоняются все папки, возможно, ваше устройство не позволяет приложениям записывать на карту — используйте «Постоянное» или «Локально в приложении».';

  @override
  String get castPlayOn => 'Воспроизвести на';

  @override
  String get castPlayOnTooltip => 'Воспроизвести на…';

  @override
  String get castSearching => 'Поиск устройств для трансляции…';

  @override
  String get castNotSeeing =>
      'Не видите своё устройство? Убедитесь, что оно в той же сети Wi-Fi.';

  @override
  String get castVisualizer => 'Транслировать визуализацию';

  @override
  String get castVisualizerSubtitle => 'Только Chromecast';

  @override
  String get castThisDevice => 'Это устройство';

  @override
  String get visualizerNoKnobs => 'У этого шейдера нет ползунков.';

  @override
  String get nowPlaying => 'Сейчас играет';

  @override
  String get settingsPlayerLayout => 'Макет экрана «Сейчас играет»';

  @override
  String get playerLayoutSmall => 'Маленький';

  @override
  String get playerLayoutMedium => 'Средний';

  @override
  String get playerLayoutLarge => 'Большой';

  @override
  String get playerLayoutXl => 'XL';

  @override
  String get queueNothingToDownloadEmpty => 'Очередь пуста — нечего скачивать';

  @override
  String get queueNothingToDownloadSaved =>
      'Нечего скачивать — треки уже сохранены';

  @override
  String get settingsAccentColor => 'Акцентный цвет';

  @override
  String get accentThemeDefault => 'Из темы';

  @override
  String get accentCustom => 'Свой';

  @override
  String get lanOnYourNetwork => 'Серверы в вашей локальной сети';

  @override
  String get lanSearching => 'Поиск серверов…';

  @override
  String get lanRefresh => 'Обновить';

  @override
  String lanServerVersion(String version) {
    return 'mStream v$version';
  }

  @override
  String lanLoginTitle(String name) {
    return 'Вход на сервер $name';
  }

  @override
  String get lanUnreachable => 'Не удалось связаться с этим сервером по сети.';

  @override
  String get lanNoCode =>
      'Быстрое подключение включено на этом сервере, но код сопряжения не был опубликован. Войдите как администратор или попросите оператора включить публикацию кода.';

  @override
  String get settingsResumeQueue => 'Восстанавливать очередь при запуске';

  @override
  String get settingsOfflineQueue => 'Скачивать очередь';

  @override
  String get settingsOfflineQueueSubtitle =>
      'Воспроизведение не прервётся при обрыве связи.';

  @override
  String get settingsOfflineQueueWifiOnly => 'Только по Wi-Fi';

  @override
  String get settingsAutoDownloadCap => 'Лимит загрузок';

  @override
  String get settingsAutoDownloadCapUnlimited => 'Без ограничений';

  @override
  String get settingsAutoDownloadCapField => 'Треки';

  @override
  String get settingsAutoDownloadCapDialogBody =>
      'Сколько треков хранить скачанными, считая с текущего. Старые сверх лимита удаляются по мере скачивания новых.';

  @override
  String get downloadWaitingWifi => 'Ожидание Wi-Fi';

  @override
  String get settingsRatingHalf => 'Оценки с шагом в ползвезды';

  @override
  String get settingsRatingHalfSubtitle => 'Удерживайте звезду';

  @override
  String get ratingTitle => 'Оценить';

  @override
  String get ratingFailed => 'Не удалось сохранить оценку';

  @override
  String get diagnosticsTitle => 'Диагностика';

  @override
  String get diagnosticsEnable => 'Включить журналирование';

  @override
  String get diagnosticsHint =>
      'Журналы хранятся на вашем устройстве. Токены скрываются перед копированием или отправкой.';

  @override
  String get diagnosticsVerbose => 'Подробное журналирование';

  @override
  String get diagnosticsVerboseHint =>
      'Также записывает частые события, например смену фокуса приложения. Нужно только при диагностике проблем с воспроизведением.';

  @override
  String get diagnosticsCopy => 'Копировать';

  @override
  String get diagnosticsShare => 'Поделиться';

  @override
  String get diagnosticsClear => 'Очистить';

  @override
  String get diagnosticsCopied => 'Журналы скопированы в буфер обмена';

  @override
  String get diagnosticsEmpty => 'Журналов пока нет';

  @override
  String get storageAppExternal => 'Внешнее хранилище приложения';

  @override
  String get storageAppSdCard => 'SD-карта приложения';

  @override
  String get selfSignedTitle => 'Разрешить самоподписанный сертификат';

  @override
  String get selfSignedSubtitle =>
      'Пропускать проверку TLS для этого сервера. Включайте только в доверенной сети.';

  @override
  String get importedShadersTitle => 'Импортированные шейдеры';

  @override
  String get importedShadersRescan => 'Пересканировать папку';

  @override
  String get importedShadersDropHint =>
      'Поместите файлы .glsl в эту папку, затем нажмите «Пересканировать»:';

  @override
  String get importedShadersCopyPath => 'Копировать путь';

  @override
  String get importedShadersReachableHint =>
      'Доступна по USB. Удаляется вместе с mStream.';

  @override
  String get importedShadersRemove => 'Удалить';

  @override
  String get importedShadersEmptyTitle => 'Шейдеров пока нет';

  @override
  String get importedShadersEmptyBody =>
      'Скопируйте файлы .glsl в стиле Shadertoy в папку выше, затем нажмите «Пересканировать».';

  @override
  String get importedShadersInvalid =>
      'Может не запуститься: нет mainImage или main';

  @override
  String get importedShadersImportDownloads =>
      'Импортировать .glsl из «Загрузок»';

  @override
  String importedShadersDownloadsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count шейдера',
      many: 'Импортировано $count шейдеров',
      few: 'Импортировано $count шейдера',
      one: 'Импортирован $count шейдер',
    );
    return '$_temp0';
  }

  @override
  String get importedShadersDownloadsNone =>
      'В «Загрузках» нет новых файлов .glsl';

  @override
  String get importedShadersDownloadsNoPermission =>
      'Для чтения «Загрузок» нужно разрешение на доступ к хранилищу';

  @override
  String get addServerTabUrl => 'URL сервера';

  @override
  String get addServerTabQuickConnect => 'Быстрое подключение';

  @override
  String get irohPairingHeader => 'Подключение по коду сопряжения';

  @override
  String get irohPairingBody =>
      'Включите «Remote Access» (удалённый доступ) на сервере, затем вставьте его код сопряжения или отсканируйте QR-код.';

  @override
  String get irohPairingCodeLabel => 'Код сопряжения';

  @override
  String get irohPairingCodeHint =>
      'Вставьте код из панели «Remote Access» сервера';

  @override
  String get irohShowPairingCode => 'Показать код сопряжения';

  @override
  String get irohQrBody =>
      'Отсканируйте его приложением mStream на другом устройстве, чтобы подключить его к этому серверу, или скопируйте код и вставьте там.';

  @override
  String get irohQrCaution =>
      'Любой, у кого есть этот код, может подключиться к вашему серверу.';

  @override
  String get irohScanQr => 'Сканировать QR';

  @override
  String get irohPaste => 'Вставить';

  @override
  String get irohTestConnection => 'Проверить подключение';

  @override
  String get irohTesting => 'Проверка…';

  @override
  String get irohScannerTitle => 'Сканировать QR-код сопряжения';

  @override
  String get irohQrAndroidOnly =>
      'Сканирование QR недоступно на этом устройстве.';

  @override
  String get irohAndroidOnly =>
      'Быстрое подключение недоступно на этом устройстве.';

  @override
  String get irohCameraPermission =>
      'Для сканирования кода нужно разрешение на использование камеры.';

  @override
  String get irohPasteFirst =>
      'Сначала вставьте или отсканируйте код сопряжения.';

  @override
  String get irohTestFirst => 'Сначала проверьте подключение.';

  @override
  String get irohTestConnected => 'Подключено через туннель iroh';

  @override
  String irohTestConnectedVersion(String version) {
    return 'Подключено через туннель iroh — mStream v$version';
  }

  @override
  String get irohPathSuffixDirect => ' · напрямую';

  @override
  String get irohPathSuffixRelay => ' · через ретранслятор';

  @override
  String get irohTunnelNoAnswer =>
      'The tunnel connected, but the server closed the request without answering. On the server, check the bind address and port mStream listens on (the tunnel reaches it at 127.0.0.1), then try again.';

  @override
  String get irohTunnelTimeout =>
      'Туннель открыт, но сервер не ответил вовремя.';

  @override
  String irohTunnelTestFailed(String error) {
    return 'Проверка туннеля не удалась: $error';
  }

  @override
  String get irohSignInHeader => 'Вход';

  @override
  String get irohSigningIn => 'Выполняется вход…';

  @override
  String get irohSignInSave => 'Войти и сохранить';

  @override
  String get irohSignInTimeout => 'Время ожидания входа истекло.';

  @override
  String irohSignInFailed(String error) {
    return 'Не удалось войти: $error';
  }

  @override
  String irohSignInFailedHttp(int status) {
    return 'Не удалось войти (HTTP $status). Проверьте имя пользователя и пароль.';
  }

  @override
  String get irohBannerConnecting => 'Подключение к серверу…';

  @override
  String get irohBannerReconnecting => 'Повторное подключение к серверу…';

  @override
  String get irohBannerDisconnected => 'Соединение с сервером разорвано.';

  @override
  String get irohBannerRelay =>
      'Подключено через ретранслятор — более медленный путь.';

  @override
  String get irohBannerRepair =>
      'Сопряжение сервера изменилось — выполните его заново, чтобы переподключиться.';

  @override
  String get irohRepairAction => 'Повторить сопряжение';

  @override
  String get irohRetry => 'Повторить';

  @override
  String get irohRepairTitle => 'Повторное сопряжение сервера';

  @override
  String get irohRepairBody =>
      'Код сопряжения этого сервера изменился (его секрет был обновлён). Вставьте или отсканируйте новый код из панели «Remote Access» сервера.';

  @override
  String get irohRepairFailed =>
      'Не удалось подключиться с этим кодом — проверьте его и попробуйте снова.';

  @override
  String get irohPathDirect => 'Напрямую';

  @override
  String get irohPathRelay => 'Ретранслятор';

  @override
  String get irohCastUnavailable =>
      'Трансляция на внешние устройства недоступна для одноранговых (iroh) серверов — воспроизведение остаётся на этом устройстве.';

  @override
  String get irohShareUnavailable =>
      'Функция «Поделиться» недоступна для одноранговых (iroh) серверов — у них нет публичного URL для ссылки.';

  @override
  String get discoverTitle => 'Похожее';

  @override
  String get discoverPageTitle => 'Открытия';

  @override
  String discoverPageWindowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageWindowAll => 'Всегда';

  @override
  String discoverPageWidened(String window) {
    return 'За последние $window ничего нет, поэтому эти — из более раннего времени.';
  }

  @override
  String get discoverPageBasedOn => 'На основе';

  @override
  String get discoverPageBasedOnLast => 'На основе последних';

  @override
  String get discoverPageBasedOnAllTime => 'Период';

  @override
  String get discoverPageMoreOptions => 'Другие параметры';

  @override
  String get discoverPageNewSeeds => 'Новые исходные треки';

  @override
  String get discoverPageAlbumsLibrary => 'Альбомы из вашей библиотеки';

  @override
  String discoverPageAlbumsPeer(String name) {
    return 'Альбомы с сервера «$name»';
  }

  @override
  String get discoverPageAlbumsPeers => 'Альбомы с подключённых серверов';

  @override
  String get discoverPageSongsLibrary => 'Треки из вашей библиотеки';

  @override
  String discoverPageSongsPeer(String name) {
    return 'Треки с сервера «$name»';
  }

  @override
  String get discoverPageSongsPeers => 'Треки с подключённых серверов';

  @override
  String get discoverPageLibraryNothing =>
      'В вашей библиотеке нет ничего нового, похожего на эти треки.';

  @override
  String get discoverPagePeersQuiet =>
      'С подключённых серверов пока ничего нет.';

  @override
  String get discoverPagePeersFailed =>
      'Не удалось связаться с подключёнными серверами.';

  @override
  String get discoverPageSaveAsPlaylist => 'Сохранить как плейлист';

  @override
  String get discoverPageBrowseLibrary => 'Открыть библиотеку';

  @override
  String get discoverPageAgoToday => 'сегодня';

  @override
  String get discoverPageAgoYesterday => 'вчера';

  @override
  String discoverPageAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца назад',
      many: '$count месяцев назад',
      few: '$count месяца назад',
      one: '$count месяц назад',
    );
    return '$_temp0';
  }

  @override
  String discoverPageAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года назад',
      many: '$count лет назад',
      few: '$count года назад',
      one: '$count год назад',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageRandomTitle =>
      'Дослушайте несколько треков, и эта страница узнает ваш вкус';

  @override
  String get discoverPageRandomBody =>
      '«Открытия» опираются на треки, которые вы дослушиваете до конца. Пропущенные не считаются. Пока таких нет, вот подборка вокруг случайного трека из вашей библиотеки.';

  @override
  String get discoverPageAnotherPick => 'Другой трек';

  @override
  String get discoverPageChooseSong => 'Выбрать трек…';

  @override
  String get discoverPageError =>
      'Не удалось загрузить «Открытия». Проверьте подключение и попробуйте ещё раз.';

  @override
  String get discoverPageRetry => 'Повторить';

  @override
  String get discoverPagePickedHeader => 'Выбрано на этот раз';

  @override
  String get discoverPageRandomHeader => 'Случайный выбор';

  @override
  String get discoverPageDroppedHeader => 'Исключённые';

  @override
  String get discoverPageDroppedNote => 'включите, чтобы вернуть';

  @override
  String discoverPagePlayedTimes(int count) {
    return 'слушали $count×';
  }

  @override
  String get discoverPageListenedTo => 'прослушан';

  @override
  String get discoverPageNotAnalyzed => 'ещё не проанализирован';

  @override
  String get discoverPageAddOwn => 'Добавьте свой';

  @override
  String get discoverPageAddOwnSub => 'трек, которого хочется больше';

  @override
  String get discoverPagePickSong => 'Выбрать трек…';

  @override
  String get discoverPagePickSongSub =>
      'найдите в библиотеке или возьмите случайный';

  @override
  String discoverPageUseThese(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Использовать эти $count',
      many: 'Использовать эти $count',
      few: 'Использовать эти $count',
      one: 'Использовать $count',
    );
    return '$_temp0';
  }

  @override
  String get discoverMatchedBySound => 'Подобрано по звучанию';

  @override
  String get discoverSimilarTracks => 'Похожие треки';

  @override
  String get discoverSimilarArtists => 'Похожие исполнители';

  @override
  String get discoverFromNetwork => 'Из сети';

  @override
  String get discoverFromPeers => 'От ваших пиров';

  @override
  String get discoverQueueAll => 'Добавить все в очередь';

  @override
  String get discoverNewArtistsOnly => 'Только новые исполнители';

  @override
  String get discoverNotAnalyzed =>
      'Этот трек ещё не проанализирован — похожие треки появятся, когда сканирование дойдёт до него.';

  @override
  String get discoverScanPendingTitle => 'Пока ничего не проанализировано';

  @override
  String get discoverScanPendingBody =>
      'На этом сервере подбор по звучанию включён, но музыка ещё не проанализирована. Похожие треки появятся после сканирования.';

  @override
  String get discoverCheckAgain => 'Проверить снова';

  @override
  String get discoverTurnedOff =>
      'Подбор по звучанию отключён на этом сервере.';

  @override
  String get pathScanPending =>
      'На этом сервере музыка ещё не проанализирована, поэтому прокладывать путь не по чему. Заработает после сканирования.';

  @override
  String get discoverNothingFound => 'Совпадений не найдено.';

  @override
  String get discoverNoSeed => 'Включите трек, чтобы открыть похожую музыку.';

  @override
  String get discoverLeadCopied => 'Скопировано — идите искать!';

  @override
  String get discoverOpenMusicBrainz => 'Открыть на MusicBrainz';

  @override
  String get discoverNetworkWarmingUp =>
      'Данных из сети пока нет — библиотеки пиров загружаются в фоне, как только обнаружены другие серверы.';

  @override
  String get discoverNetworkNothingNew =>
      'Ничего нового для этого трека — в сети нет незнакомых совпадений.';

  @override
  String get discoverPeersUnreachable =>
      'Ваши пиры не ответили — возможно, они сейчас офлайн.';

  @override
  String get discoverPeersNothingNew =>
      'Ничего нового для этого трека на серверах ваших пиров.';

  @override
  String get autoDjSonicTitle => 'Похожее звучание';

  @override
  String get autoDjSonicSeedLabel => 'Стартовый трек';

  @override
  String get autoDjSonicSeedNone => 'Не задан — сессию задаёт играющий трек.';

  @override
  String get autoDjSonicSeedBanner =>
      'Выберите стартовый трек — коснитесь любого трека в библиотеке';

  @override
  String get autoDjSonicSeedSearchHint => 'Найти трек…';

  @override
  String get autoDjSonicSeedRandom => 'Случайный трек';

  @override
  String get autoDjSonicSeedRemove => 'Убрать стартовый трек';

  @override
  String get autoDjSonicSeedFailed => 'Не удалось получить трек';

  @override
  String get autoDjSeedNoMatch => 'Нет треков под ваши фильтры';

  @override
  String get discoverFindSimilar => 'Найти похожие';

  @override
  String get discoverStartSession => 'Запустить звуковую сессию';

  @override
  String get discoverStartSessionSubtitle =>
      'Бесконечная музыка, звучащая как этот трек — заменит вашу очередь.';

  @override
  String get discoverStartSessionSubtitleRandom =>
      'Бесконечная музыка со случайного стартового трека — заменит вашу очередь.';

  @override
  String get discoverSessionStarted =>
      'Звуковая сессия запущена — Авто-DJ включён.';

  @override
  String get autoDjSonicAnchorRolling => 'Следовать настроению';

  @override
  String get autoDjSonicAnchorLocked => 'Держаться стартового трека';

  @override
  String get autoDjSonicAnchorRollingHint =>
      'Каждый трек следует недавнему звучанию сессии — она может медленно меняться.';

  @override
  String get autoDjSonicAnchorLockedHint =>
      'Каждый трек остаётся близким к стартовому треку всю сессию.';

  @override
  String get trackAddToPlaylist => 'Добавить в плейлист';

  @override
  String get trackAddToPlaylistFailed => 'Не удалось добавить в плейлист.';

  @override
  String get discoverPlayPathTo => 'Проиграть путь к…';

  @override
  String get pathScreenTitle => 'Звуковой путь';

  @override
  String get pathStartNotAnalyzed =>
      'Начальный трек ещё не проанализирован — дождитесь сканирования или выберите другой.';

  @override
  String get pathEndNotAnalyzed =>
      'Конечный трек ещё не проанализирован — дождитесь сканирования или выберите другой.';

  @override
  String get pathStartSong => 'Начальный трек';

  @override
  String get pathEndSong => 'Конечный трек';

  @override
  String get pathLength => 'Длина';

  @override
  String get pathRegenerate => 'Пересоздать';

  @override
  String get pathSaveAsPlaylist => 'Сохранить как плейлист';

  @override
  String get pathSetupHint =>
      'Выберите начальный и конечный трек — путь между ними заполнится сам.';

  @override
  String get pathNotSet => 'Не выбрано';

  @override
  String get pathUsePlaying => 'Текущий трек';

  @override
  String get pathSearchSong => 'Поиск';

  @override
  String get pathBrowseLibrary => 'Обзор библиотеки';

  @override
  String get pathBuild => 'Построить путь';

  @override
  String get pathStartOver => 'Начать заново';

  @override
  String get pathPickBannerStart =>
      'Выберите начальный трек — коснитесь любого трека в библиотеке';

  @override
  String get pathPickBannerEnd =>
      'Выберите конечный трек — коснитесь любого трека в библиотеке';

  @override
  String get pathNothingPlaying => 'Сейчас ничего не играет';

  @override
  String pathPickOnServer(String server) {
    return 'Выберите трек на сервере $server';
  }

  @override
  String get welcomeTranslationNote =>
      'Этот язык переведён машинно и может звучать неестественно.';

  @override
  String get welcomeTranslationCta => 'Помочь с переводом mStream';

  @override
  String get setupTitle => 'Быстрая настройка';

  @override
  String get setupSkip => 'Пропустить';

  @override
  String get setupNext => 'Далее';

  @override
  String get setupFinish => 'Готово';

  @override
  String get setupBack => 'Назад';

  @override
  String get setupAccentTitle => 'Выберите цвет';

  @override
  String get setupAccentBody =>
      'Акцентный цвет выделяет кнопки, ползунки и элементы управления плеером. Коснитесь любого, чтобы попробовать.';

  @override
  String get setupPlaybackTitle => 'При нажатии на трек';

  @override
  String get setupOfflineTitle => 'Очередь доступна и офлайн';

  @override
  String get realAudioNoMic => 'mStream никогда не использует ваш микрофон.';

  @override
  String get playlistEmpty => 'Плейлист пуст';

  @override
  String get trackRating => 'Оценка';

  @override
  String albumDiscNumber(int n) {
    return 'Диск $n';
  }

  @override
  String get autoDjStartPickBanner =>
      'Выберите первый трек — коснитесь любого трека в библиотеке';

  @override
  String get autoDjStartAskShort => 'Спрашивать';

  @override
  String serverVersionLabel(String version) {
    return 'Сервер v$version';
  }

  @override
  String get serverVersionUnknown => 'Версия сервера неизвестна';

  @override
  String get serverUpdateUrgent => 'Обновите сервер';

  @override
  String get serverUpdateAvailable => 'Доступно обновление сервера';

  @override
  String serverTooOldWarning(String version) {
    return 'Версия этого сервера — v$version. Некоторым функциям нужна v5.5 или новее, они будут недоступны.';
  }

  @override
  String get torrentScreenTitle => 'Добавить торрент';

  @override
  String get torrentNoServer => 'Сервер не настроен.';

  @override
  String get torrentServerLabel => 'Сервер';

  @override
  String get torrentLibraryLabel => 'Библиотека';

  @override
  String get torrentNoLibraries => 'На этом сервере нет библиотек';

  @override
  String get torrentSourceLabel => 'Источник';

  @override
  String get torrentChooseFile => 'Выбрать файл .torrent';

  @override
  String get torrentOr => 'или';

  @override
  String get torrentMagnetLabel => 'Magnet-ссылка';

  @override
  String get torrentMagnetInvalid => 'Недействительная magnet-ссылка';

  @override
  String torrentNotATorrent(String name) {
    return '«$name» не является файлом .torrent';
  }

  @override
  String get torrentOpenWith => 'Открыть в другом приложении';

  @override
  String get torrentOpenWithNone =>
      'На этом устройстве нет приложения, способного открыть файл .torrent';

  @override
  String get torrentOpenWithFailed =>
      'Не удалось передать торрент другому приложению';

  @override
  String get torrentIntentTitle => 'Торрент получен';

  @override
  String get torrentIntentBody =>
      'Добавьте его в библиотеку на сервере mStream или передайте другому приложению.';

  @override
  String get torrentIntentAdd => 'Добавить в mStream';

  @override
  String get torrentIntentDontAsk =>
      'Всегда добавлять в mStream и больше не спрашивать';

  @override
  String get settingsTorrentAskTitle => 'Спрашивать, что делать с торрентами';

  @override
  String get settingsTorrentDefaultTitle =>
      'Приложение по умолчанию для торрентов';

  @override
  String get settingsTorrentDefaultSub => 'Открывает настройки Android';

  @override
  String get settingsTorrentDefaultFailed =>
      'Не удалось открыть настройки Android';

  @override
  String get torrentAutoDetect => 'Определить метаданные';

  @override
  String get torrentDetecting => 'Определение…';

  @override
  String get torrentDetectNoMetadata =>
      'Недостаточно метаданных — заполните поля вручную';

  @override
  String get torrentDetected => 'Метаданные определены';

  @override
  String get torrentDetectGuess => 'Приблизительная оценка — проверьте поля';

  @override
  String get torrentMetadataLabel => 'Метаданные';

  @override
  String get torrentArtistLabel => 'Исполнитель';

  @override
  String get torrentAlbumLabel => 'Альбом';

  @override
  String get torrentYearLabel => 'Год';

  @override
  String get torrentDestinationLabel => 'Место назначения';

  @override
  String get torrentPathLabel => 'Путь в библиотеке';

  @override
  String torrentPreviewNoLibrary(String path) {
    return '‹без библиотеки›/$path';
  }

  @override
  String get torrentPreviewContents => '‹содержимое торрента›';

  @override
  String get torrentRenameRoot => 'Переименовать корневую папку торрента';

  @override
  String get torrentRenameRootSub =>
      'Сделать таким же, как имя папки назначения';

  @override
  String get torrentForceFresh => 'Принудительно скачать заново';

  @override
  String get torrentForceFreshSub =>
      'Не проверять файлы, уже имеющиеся на сервере';

  @override
  String get torrentSubmit => 'Добавить торрент';

  @override
  String get torrentSubmitting => 'Добавление…';

  @override
  String get torrentUnavailable => 'Торренты недоступны на этом сервере.';

  @override
  String get torrentPickLibrary => 'Выберите библиотеку';

  @override
  String get torrentOneSource =>
      'Укажите magnet-ссылку или файл .torrent (что-то одно)';

  @override
  String get torrentPathEmpty => 'Путь назначения пуст';

  @override
  String get torrentSeeded => 'Уже на диске — раздаётся';

  @override
  String get torrentAlreadyInClient => 'Уже в торрент-клиенте';

  @override
  String get torrentInvalidFile => 'Некорректный торрент-файл';

  @override
  String get torrentSeedCheckFailed =>
      'Не удалось проверить существующие файлы — скачиваем заново';

  @override
  String get torrentPartialTitle => 'Некоторые файлы уже существуют';

  @override
  String get torrentPartialBody =>
      'Укажите торренту существующую копию, чтобы раздавать её и скачать только недостающее.';

  @override
  String torrentPartialCount(String matched, String total) {
    return '$matched/$total файлов здесь';
  }

  @override
  String torrentPartialMissing(String missing) {
    return ' · скачать $missing';
  }

  @override
  String get torrentDownloadFresh => 'Всё равно скачать заново';

  @override
  String get torrentMatchNoFolder =>
      'У этого совпадения нет имени папки — используйте «Всё равно скачать заново»';

  @override
  String torrentAdded(String name) {
    return 'Добавлено: «$name»';
  }

  @override
  String torrentDuplicate(String name) {
    return '«$name» уже в клиенте';
  }

  @override
  String serverPickerVia(String parent) {
    return 'через $parent';
  }

  @override
  String get browserFederatedReadOnly => 'Сервер только для чтения';

  @override
  String get browserFederatedReadOnlyNote =>
      'Плейлисты и оценки остаются на вашем сервере';

  @override
  String get federatedShareUnavailable =>
      'Треками с общего сервера нельзя поделиться отсюда — они находятся в чужой библиотеке.';

  @override
  String get federatedForget => 'Забыть';

  @override
  String get federatedHide => 'Скрыть из списка серверов';

  @override
  String get federatedShow => 'Показать в списке серверов';

  @override
  String federatedNoLongerListed(String parent) {
    return '$parent больше не делится этим сервером';
  }

  @override
  String get federationTitle => 'Федерация';

  @override
  String get federationStatusOn => 'Включена · подключено к ретранслятору';

  @override
  String get federationStatusConnecting => 'Включена · подключение…';

  @override
  String get federationStatusOff => 'Выключена';

  @override
  String get federationStatusUnavailable => 'Недоступно на этой платформе';

  @override
  String get federationSharedWithYou => 'Доступно вам';

  @override
  String get federationRequestsSection => 'Запросы';

  @override
  String get federationYourSharedLibraries => 'Ваши общие библиотеки';

  @override
  String get federationAddPeer => 'Добавить пир';

  @override
  String get federationShareLibrary => 'Поделиться библиотекой';

  @override
  String get federationNoPeersYet => 'С этим сервером пока ничем не делятся.';

  @override
  String get federationNoKeysYet =>
      'Билетов пока нет — поделитесь библиотекой, чтобы создать билет.';

  @override
  String get federationNoRequests =>
      'Запросов пока нет — серверы из сети обнаружения найдут вас здесь.';

  @override
  String get federationClipboardTicket => 'Билет в буфере обмена';

  @override
  String federationTicketPreview(String name, String libraries) {
    return '$name · делится: $libraries';
  }

  @override
  String federationTicketPreviewNoLibraries(String name) {
    return '$name';
  }

  @override
  String get federationUnnamedServer => 'Сервер без имени';

  @override
  String get federationAddPeerAction => 'Добавить';

  @override
  String get federationPeerLive => 'на связи';

  @override
  String get federationPeerConnecting => 'подключение…';

  @override
  String get federationPeerDirectTunnel => 'прямой туннель';

  @override
  String federationPeerViaParent(String parent) {
    return 'через $parent';
  }

  @override
  String federationPeerViaTunnel(String parent) {
    return 'через туннель сервера $parent';
  }

  @override
  String get federationPeerMissing => 'больше не доступен';

  @override
  String get federationPeerHidden => 'скрыт из списка серверов';

  @override
  String federationMemberNote(String server) {
    return 'Делиться может только администратор. Создание билетов, добавление пиров и ответы на запросы объединения требуют входа администратором на сервер $server — того же, что открывает панель администратора.';
  }

  @override
  String get federationRestrictedNote =>
      'Этот сервер принимает административные вызовы только из своей сети. Подключитесь из дома, чтобы управлять доступом здесь.';

  @override
  String get federationDisabledNote =>
      'Административный API на этом сервере выключен.';

  @override
  String get federationUnsupportedNote =>
      'Этот сервер слишком стар, чтобы управлять федерацией из приложения. Обновите mStream.';

  @override
  String get federationLoadFailed => 'Не удалось связаться с сервером.';

  @override
  String get federationRetry => 'Повторить';

  @override
  String get federationOffTitle => 'Делитесь библиотеками с серверами друзей';

  @override
  String get federationOffBody =>
      'Объедините два сервера mStream, чтобы слушать музыку друг друга. Вы обмениваетесь билетами — билет можно отправить сообщением, отсканировать или вставить.';

  @override
  String get federationOffPoint1Title => 'Только чтение, сквозное шифрование';

  @override
  String get federationOffPoint1Body =>
      'Плейлисты и оценки не покидают ваш сервер';

  @override
  String get federationOffPoint2Title => 'Без проброса портов и DNS';

  @override
  String get federationOffPoint2Body =>
      'iroh находит путь — напрямую, когда может, через ретранслятор, когда нужно';

  @override
  String get federationOffPoint3Title => 'Билеты можно отозвать';

  @override
  String get federationOffPoint3Body =>
      'Каждый используется один раз, и его можно отключить в любой момент';

  @override
  String get federationOffAdminOnly =>
      'Включить это может только администратор сервера.';

  @override
  String federationOffMemberNote(String server) {
    return 'Федерация на сервере $server выключена. Администратор может её включить.';
  }

  @override
  String get federationTurnOn => 'Включить федерацию';

  @override
  String get federationUnavailableNote =>
      'У компонента iroh нет сборки для ОС/процессора этого сервера, поэтому конечная точка федерации здесь не запустится.';

  @override
  String get federationTurnedOn => 'Федерация включена';

  @override
  String get federationTurnedOff => 'Федерация выключена';

  @override
  String get federationToggleFailed =>
      'Не удалось изменить настройку федерации.';

  @override
  String get federationSettingsTitle => 'Настройки федерации';

  @override
  String get federationSwitchSubtitle =>
      'Одноранговое соединение, сквозное шифрование. Без проброса портов, без DNS.';

  @override
  String get federationStatusSection => 'Состояние';

  @override
  String get federationConnectedRelay => 'Подключено к ретранслятору';

  @override
  String get federationNotRunning => 'Конечная точка не запущена';

  @override
  String get federationEndpointId => 'ID конечной точки';

  @override
  String get federationEndpointCopied => 'ID конечной точки скопирован';

  @override
  String get federationPairingRequestsSection => 'Запросы объединения';

  @override
  String get federationRequestsInboxTitle =>
      'Принимать запросы из сети обнаружения';

  @override
  String get federationRequestsInboxSubtitle =>
      'По умолчанию выключено. Когда выключено, новые запросы отклоняются на транспортном уровне; ответы на ваши собственные запросы всё равно приходят.';

  @override
  String get federationInboxFailed => 'Не удалось изменить приём запросов.';

  @override
  String get federationDefaultsSection =>
      'Значения по умолчанию для новых билетов';

  @override
  String get federationDefaultsNote =>
      'Из конфигурации сервера — каждый билет может их изменить';

  @override
  String get federationOffWarning =>
      'Выключение федерации обрывает все связи с пирами и скрывает ваши билеты, пока она снова не включится. Пиры сохраняют свои билеты.';

  @override
  String federationRequestWantsToPair(String name) {
    return '$name хочет объединиться';
  }

  @override
  String federationRequestToName(String name) {
    return 'Запрос серверу $name';
  }

  @override
  String federationRequestOffers(String libraries) {
    return 'Предлагает: $libraries';
  }

  @override
  String get federationRequestOffersNothing => 'Ничего не предлагает';

  @override
  String federationRequestYouOffered(String libraries) {
    return 'Вы предложили: $libraries';
  }

  @override
  String get federationRequestYouOfferedNothing => 'Вы ничего не предложили';

  @override
  String get federationReqSending => 'отправка…';

  @override
  String get federationReqWaiting => 'ждём ответа';

  @override
  String get federationReqSharingBack => 'делимся в ответ…';

  @override
  String get federationReqNeedsAnswer => 'нужен ваш ответ';

  @override
  String get federationReqSendingTicket => 'отправляем ваш билет…';

  @override
  String get federationReqWaitingShare => 'ждём ответного доступа';

  @override
  String get federationReqDeclined => 'отклонён';

  @override
  String get federationReqYouDeclined => 'вы отклонили';

  @override
  String get federationReqInboxClosed => 'они не принимают запросы';

  @override
  String get federationReqFederated => 'объединено';

  @override
  String get federationReqWithdrawn => 'отозван';

  @override
  String get federationReqExpired => 'истёк';

  @override
  String get federationAccept => 'Принять…';

  @override
  String get federationAcceptAndShare => 'Принять и поделиться';

  @override
  String get federationDecline => 'Отклонить';

  @override
  String get federationCancelRequest => 'Отозвать запрос';

  @override
  String get federationDismiss => 'Убрать';

  @override
  String get federationRequestTitle => 'Запрос объединения';

  @override
  String federationRequestReceived(String ago) {
    return 'Получен $ago через сеть обнаружения';
  }

  @override
  String federationRequestSent(String ago) {
    return 'Отправлен $ago через сеть обнаружения';
  }

  @override
  String get federationShareBack => 'Поделиться в ответ';

  @override
  String get federationShareBackNote =>
      'Ничего не передаётся, пока вы не примете запрос. Они получат доступ только для чтения к отмеченным библиотекам — хотя бы одной.';

  @override
  String get federationTheirLimits => 'Их ограничения';

  @override
  String get federationChange => 'Изменить';

  @override
  String get federationRequestIgnored =>
      'Запросы от этого сервера игнорируются 7 дней';

  @override
  String get federationRequestAccepted => 'Запрос принят';

  @override
  String get federationRequestDeclined => 'Запрос отклонён';

  @override
  String get federationRequestCancelled => 'Запрос отозван';

  @override
  String get federationRequestActionFailed => 'Не удалось обновить запрос.';

  @override
  String get federationTicketNameLabel => 'Для кого это?';

  @override
  String get federationTicketNameHint =>
      'Это имя видите только вы — так билет будет подписан в вашем списке.';

  @override
  String get federationLibrariesTheyCanRead =>
      'Библиотеки, которые они смогут читать';

  @override
  String get federationLimitsSection => 'Ограничения';

  @override
  String get federationExactNumbers => 'Точные значения';

  @override
  String get federationPresets => 'Пресеты';

  @override
  String get federationLimitStreamRate => 'Скорость потока';

  @override
  String get federationLimitPerDay => 'В день';

  @override
  String get federationLimitStreams => 'Потоков одновременно';

  @override
  String get federationLimitExpires => 'Истекает';

  @override
  String get federationUnlimited => 'Без ограничений';

  @override
  String get federationNever => 'Никогда';

  @override
  String federationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get federationOneYear => '1 год';

  @override
  String federationKbps(int n) {
    return '$n кбит/с';
  }

  @override
  String federationMbps(int n) {
    return '$n Мбит/с';
  }

  @override
  String federationMbPerDay(int n) {
    return '$n МБ в день';
  }

  @override
  String federationGbPerDay(int n) {
    return '$n ГБ в день';
  }

  @override
  String federationStreamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count потоков',
      many: '$count потоков',
      few: '$count потока',
      one: '$count поток',
    );
    return '$_temp0';
  }

  @override
  String get federationNeverExpires => 'не истекает';

  @override
  String federationExpiresIn(String when) {
    return 'истекает $when';
  }

  @override
  String get federationExpired => 'истёк';

  @override
  String federationInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count дней',
      many: 'через $count дней',
      few: 'через $count дня',
      one: 'через $count день',
    );
    return '$_temp0';
  }

  @override
  String federationInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count часов',
      many: 'через $count часов',
      few: 'через $count часа',
      one: 'через $count час',
    );
    return '$_temp0';
  }

  @override
  String get federationStreamRateField =>
      'Скорость (кбит/с, 0 = без ограничений)';

  @override
  String get federationPerDayField => 'Дневная квота (МБ, 0 = без ограничений)';

  @override
  String get federationStreamsField => 'Макс. потоков (0 = без ограничений)';

  @override
  String get federationExpiresField => 'Срок действия, дней (0 = бессрочно)';

  @override
  String get federationCreateTicket => 'Создать билет';

  @override
  String get federationMintFailed => 'Не удалось создать билет.';

  @override
  String get federationNoLibraries =>
      'На этом сервере нет библиотек, которыми можно поделиться.';

  @override
  String get federationTicketTitle => 'Ваш билет';

  @override
  String federationTicketFor(String name) {
    return 'Билет: $name';
  }

  @override
  String federationTicketReads(String libraries) {
    return 'Читает: $libraries';
  }

  @override
  String get federationTicketQrHint => 'В одной комнате? Дайте отсканировать.';

  @override
  String get federationTicketWarning =>
      'Любой, у кого есть этот билет, может читать эти библиотеки, пока он не использован или не отозван. Отправляйте его по приватному каналу — билет достаётся первому серверу, который его использует.';

  @override
  String get federationCopyTicket => 'Скопировать билет';

  @override
  String get federationTicketCopied => 'Билет скопирован';

  @override
  String get federationSendByText => 'Отправить сообщением…';

  @override
  String get federationTicketRevokeNote =>
      'Отозвать можно в любой момент в разделе «Федерация». Если друг переустановил сервер, «Сбросить привязку» позволит использовать билет снова.';

  @override
  String get federationTicketNotRunning =>
      'Конечная точка федерации не запущена, поэтому отправлять пока нечего. Включите федерацию и вернитесь.';

  @override
  String federationShareMessage(String libraries, String ticket) {
    return 'Делюсь с тобой своей музыкальной библиотекой mStream — $libraries, только чтение. В приложении mStream открой «Федерация → Добавить пир» и вставь этот билет:\n\n$ticket\n\nОн работает один раз — я могу отозвать его в любой момент.';
  }

  @override
  String get federationShareSubject => 'Билет федерации mStream';

  @override
  String get federationKeyClaimed => 'использован';

  @override
  String get federationKeyNotClaimed => 'ещё не использован';

  @override
  String federationKeyTodayUsage(String amount) {
    return '$amount сегодня';
  }

  @override
  String federationKeyLastUsed(String ago) {
    return 'Последнее использование $ago';
  }

  @override
  String get federationKeyNeverUsed => 'Не использовался';

  @override
  String federationKeyClaimedAgo(String ago) {
    return 'Использован $ago';
  }

  @override
  String get federationResetBinding => 'Сбросить привязку';

  @override
  String get federationResetBindingNote =>
      'Друг переустановил сервер? Позвольте использовать билет снова.';

  @override
  String get federationBindingReset => 'Билет можно использовать снова';

  @override
  String get federationRevoke => 'Отозвать';

  @override
  String federationRevokeConfirm(String name) {
    return 'Отозвать этот билет? $name сразу потеряет доступ.';
  }

  @override
  String get federationRevoked => 'Билет отозван';

  @override
  String get federationSaveLimits => 'Сохранить ограничения';

  @override
  String get federationLimitsSaved => 'Ограничения сохранены';

  @override
  String get federationLimitsFailed => 'Не удалось сохранить ограничения.';

  @override
  String get federationSend => 'Отправить';

  @override
  String get federationKeyTitle => 'Общая библиотека';

  @override
  String federationActionFailed(String error) {
    return 'Не сработало: $error';
  }

  @override
  String get federationTheirTicket => 'Их билет';

  @override
  String get federationScanQr => 'Сканировать QR-код';

  @override
  String get federationScannerTitle => 'Сканировать билет федерации';

  @override
  String get federationPaste => 'Вставить';

  @override
  String get federationTicketPasted => 'Вставлено из буфера обмена.';

  @override
  String get federationNotATicket => 'Это не похоже на билет федерации.';

  @override
  String get federationTicketTooNew =>
      'Этот билет от более новой версии mStream, чем понимает это приложение.';

  @override
  String get federationTicketExpiredNote => 'Срок действия этого билета истёк.';

  @override
  String get federationDisplayName => 'Отображаемое имя';

  @override
  String get federationDisplayNameHint =>
      'Необязательно — так сервер будет показан в списке серверов.';

  @override
  String federationSharesLibraries(String libraries) {
    return 'Делится: $libraries';
  }

  @override
  String get federationSharesUnknown => 'Библиотеки в билете не указаны';

  @override
  String federationValidUntil(String date) {
    return 'действует до $date';
  }

  @override
  String federationAddPeerShowsUnder(String server) {
    return 'Появится в группе «$server»';
  }

  @override
  String federationAddPeerReadOnly(String branch, String name) {
    return 'Только чтение · $branch $name в списке серверов';
  }

  @override
  String get federationAddPeerDials =>
      'Ваш сервер подключается к нему через iroh';

  @override
  String get federationAddPeerEncrypted =>
      'Сквозное шифрование · без проброса портов';

  @override
  String get federationAddPeerNoTicket =>
      'Билета ещё нет? Попросите прислать его сообщением.';

  @override
  String federationPeerAdded(String name) {
    return '$name добавлен';
  }

  @override
  String get federationAddPeerFailed => 'Не удалось добавить пир.';

  @override
  String get federationPeerAlreadyAdded => 'Этот билет уже добавлен как пир.';

  @override
  String get federationLibrariesYouCanRead =>
      'Библиотеки, которые вы можете читать';

  @override
  String get federationDiscoverySection => 'Открытия';

  @override
  String get federationAskPeerSimilar =>
      'Запрашивать у этого пира похожую музыку';

  @override
  String get federationAskPeerSimilarNote =>
      'Отправляет то, что вы слушаете — только этому пиру.';

  @override
  String get federationAutoDjSection => 'Авто-DJ';

  @override
  String get federationAutoDjParticipates =>
      'Участвует в многосерверном Авто-DJ';

  @override
  String get federationAutoDjParticipatesNote =>
      'Отвечает из своей библиотеки, когда DJ включён';

  @override
  String get federationAutoDjNotCandidate => 'Не кандидат для Авто-DJ';

  @override
  String get federationAutoDjNotCandidateNote =>
      'Нужен сервер, умеющий подбирать треки по звучанию';

  @override
  String get federationTest => 'Проверить';

  @override
  String get federationTesting => 'Проверка…';

  @override
  String get federationTestOk => 'Доступен';

  @override
  String federationTestFailed(String error) {
    return 'Не удалось связаться: $error';
  }

  @override
  String federationCheckedAgo(String ago) {
    return 'Проверено $ago';
  }

  @override
  String get federationNeverTested => 'Не проверялся';

  @override
  String federationLastSeen(String ago) {
    return 'Последний раз на связи $ago';
  }

  @override
  String get federationBrowseLibrary => 'Открыть эту библиотеку';

  @override
  String get federationRemovePeer => 'Удалить пир';

  @override
  String federationRemovePeerConfirm(String name) {
    return 'Удалить $name? Треки из очереди с этого пира перестанут играть.';
  }

  @override
  String federationPeerRemoved(String name) {
    return '$name удалён';
  }

  @override
  String get federationShowInPicker => 'Показывать в списке серверов';

  @override
  String get federationShowInPickerNote =>
      'Скрытые пиры продолжают играть то, что вы поставили из них в очередь.';

  @override
  String get federationPeerReadOnlyNote =>
      'Только чтение — плейлисты и оценки остаются на вашем сервере.';

  @override
  String get federationPeerLibrariesUnknown =>
      'Пока не загружено — откройте его один раз, чтобы получить список библиотек.';

  @override
  String get federationTransportDirect => 'Прямой туннель с этого телефона';

  @override
  String get federationTransportRelay => 'Ретранслятор наготове';

  @override
  String federationTransportViaParent(String parent) {
    return 'Через $parent';
  }

  @override
  String federationTransportViaParentTunnel(String parent) {
    return 'Через $parent по его туннелю';
  }

  @override
  String get federationDiscoveryFailed =>
      'Не удалось изменить настройку подбора похожей музыки.';

  @override
  String get agoJustNow => 'только что';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мин назад',
      many: '$count мин назад',
      few: '$count мин назад',
      one: '$count мин назад',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч назад',
      many: '$count ч назад',
      few: '$count ч назад',
      one: '$count ч назад',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get browserP2pNetwork => 'P2P-сеть';

  @override
  String get browserP2pOn => 'Включена';

  @override
  String get browserP2pOff => 'Выключена';

  @override
  String get p2pTitle => 'P2P-сеть';

  @override
  String get p2pStatusConnected => 'Подключено';

  @override
  String p2pNeighborsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count соседей',
      many: '$count соседей',
      few: '$count соседа',
      one: '$count сосед',
    );
    return '$_temp0';
  }

  @override
  String p2pAnnouncingAs(String name) {
    return 'объявляется как $name';
  }

  @override
  String get p2pStatusSearching => 'В сети · ожидание соседей';

  @override
  String p2pStatusReconnecting(int n) {
    return 'Переподключение · попытка $n';
  }

  @override
  String get p2pStatusNotJoined => 'Ещё не в сети';

  @override
  String get p2pStatusOff => 'Выключена';

  @override
  String get p2pStatusUnavailable => 'Недоступно на этой платформе';

  @override
  String get p2pStatNeighbors => 'соседей в сети';

  @override
  String get p2pStatNeighborsSub => 'активные gossip-соединения';

  @override
  String get p2pStatKnown => 'известных серверов';

  @override
  String p2pStatKnownSub(int hidden, int blocked) {
    return '$hidden скрыто · $blocked заблокировано';
  }

  @override
  String get p2pStatHeld => 'снимков хранится';

  @override
  String p2pStatHeldOf(int held, int max) {
    return '$held из $max';
  }

  @override
  String p2pStatStorage(String used, String cap) {
    return '$used из $cap';
  }

  @override
  String get p2pStatTracks => 'треков у пиров';

  @override
  String p2pStatTracksSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'доступно для поиска, $count библиотек',
      many: 'доступно для поиска, $count библиотек',
      few: 'доступно для поиска, $count библиотеки',
      one: 'доступно для поиска, $count библиотека',
    );
    return '$_temp0';
  }

  @override
  String get p2pActivity => 'Активность';

  @override
  String get p2pActivitySubtitle => 'сначала новые · только в памяти';

  @override
  String get p2pActivityEmpty =>
      'Пока ничего — подключения к сети, загрузки снимков, ротация и восстановление появляются здесь по мере того, как происходят.';

  @override
  String get p2pActivityNote => 'Полная история — в журналах сервера.';

  @override
  String get p2pFromNetwork => 'Из сети';

  @override
  String get p2pFindSimilar => 'Найти похожую музыку в сети';

  @override
  String p2pFindSimilarSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Открывает «Похожее» для играющего трека · подсказки из $count загруженных библиотек',
      many:
          'Открывает «Похожее» для играющего трека · подсказки из $count загруженных библиотек',
      few:
          'Открывает «Похожее» для играющего трека · подсказки из $count загруженных библиотек',
      one:
          'Открывает «Похожее» для играющего трека · подсказки из $count загруженной библиотеки',
    );
    return '$_temp0';
  }

  @override
  String get p2pFindSimilarNothingPlaying =>
      'Сначала включите что-нибудь — «Похожее» следует за текущим треком';

  @override
  String get p2pNewArtistsOnlySub =>
      'Скрывать подсказки по исполнителям, которые уже есть в этой библиотеке';

  @override
  String get p2pServersYouFollow => 'Серверы, за которыми вы следите';

  @override
  String get p2pServersOnNetwork => 'Серверы в сети';

  @override
  String get p2pNoServersYet =>
      'Пока ни одного сервера — добавьте сервер по билету друга или дайте сети минуту.';

  @override
  String p2pHiddenIncompatible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count серверов скрыто — несовместимая модель',
      many: '$count серверов скрыто — несовместимая модель',
      few: '$count сервера скрыты — несовместимая модель',
      one: '$count сервер скрыт — несовместимая модель',
    );
    return '$_temp0';
  }

  @override
  String get p2pShow => 'Показать';

  @override
  String get p2pHide => 'Скрыть';

  @override
  String get p2pBefriend => 'Добавить сервер друга';

  @override
  String get p2pOnline => 'в сети';

  @override
  String p2pOfflineFor(String ago) {
    return 'не в сети $ago';
  }

  @override
  String p2pTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String p2pSeedersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сидов',
      many: '$count сидов',
      few: '$count сида',
      one: '$count сид',
    );
    return '$_temp0';
  }

  @override
  String get p2pChipDownloaded => 'загружено';

  @override
  String get p2pChipUpdate => 'есть обновление';

  @override
  String get p2pChipNotDownloaded => 'не загружено';

  @override
  String get p2pChipPinned => 'закреплено';

  @override
  String get p2pChipIncompatible => 'несовместимая модель';

  @override
  String get p2pChipFederated => 'объединено';

  @override
  String get p2pChipTheyAsked => 'они попросили вас';

  @override
  String get p2pChipRequestSent => 'запрос отправлен';

  @override
  String get p2pSearchingTitle => 'Поиск пиров';

  @override
  String get p2pSearchingBody =>
      'Сеть собирается около минуты. Этот экран обновляется сам.';

  @override
  String get p2pReconnectingTitle => 'Переподключение';

  @override
  String p2pReconnectingBody(int n) {
    return 'Вспомогательный процесс (sidecar) упал и перезапускается (попытка $n) — ничего делать не нужно.';
  }

  @override
  String get p2pJoinTitle => 'Рекомендации из чужих библиотек';

  @override
  String get p2pWhatShared => 'Что передаётся';

  @override
  String get p2pShared1 => 'Снимок только из метаданных';

  @override
  String get p2pShared1Sub =>
      'Исполнитель, название, длительность, звуковые отпечатки — никогда аудиофайлы';

  @override
  String get p2pShared2 => 'Имя и описание вашего сервера';

  @override
  String get p2pShared2Sub =>
      'Видны всем в сети, по умолчанию в публичной сети сообщества';

  @override
  String get p2pHowYouAppear => 'Как вас видят';

  @override
  String get p2pServerName => 'Имя сервера';

  @override
  String get p2pServerNameHint =>
      '«mStream» рядом с 18 000 других «mStream» — первое, что захочется поменять.';

  @override
  String get p2pDescription => 'Описание';

  @override
  String get p2pDescriptionHint => '180 символов, необязательно.';

  @override
  String get p2pAlsoAcceptRequests => 'Также принимать запросы объединения';

  @override
  String get p2pAlsoAcceptRequestsSub =>
      'Приглашения делиться библиотеками — ничего не передаётся, пока вы не одобрите каждое. Включает федерацию.';

  @override
  String get p2pJoin => 'Подключиться к сети';

  @override
  String get p2pJoining => 'Подключение…';

  @override
  String get p2pJoined => 'Вы в сети обнаружения — дайте ей минуту собраться.';

  @override
  String p2pJoinFailed(String error) {
    return 'Не удалось подключиться к сети: $error';
  }

  @override
  String p2pInboxFailed(String error) {
    return 'Обнаружение включено, но приём запросов не запустился: $error';
  }

  @override
  String get p2pUnavailableNote =>
      'Двоичный файл p2p-sidecar для этой платформы не найден, и загружаемой сборки нет — сеть недоступна.';

  @override
  String get p2pWillDownloadNote =>
      'Вспомогательный процесс (sidecar) ещё не установлен; при подключении он будет загружен.';

  @override
  String get p2pAdminOnlyNote =>
      'Подключиться к сети может только администратор сервера.';

  @override
  String p2pMemberOffNote(String server) {
    return 'Сеть обнаружения на сервере $server выключена. Администратор может её включить.';
  }

  @override
  String p2pMemberNote(String server) {
    return 'Подключение к сети, приглашения и снимки — задачи администратора. Войдите на сервер $server как администратор, чтобы управлять сетью здесь.';
  }

  @override
  String get p2pSnapshotSection => 'Снимок';

  @override
  String p2pDownloadedSize(String size) {
    return 'Загружено · $size';
  }

  @override
  String p2pSnapshotSeq(int seq) {
    return 'Снимок $seq';
  }

  @override
  String p2pNewerAnnounced(int seq) {
    return 'объявлен более новый ($seq)';
  }

  @override
  String get p2pNotDownloaded => 'Не загружено';

  @override
  String get p2pNotDownloadedSub =>
      'Загрузите, чтобы искать по нему в «Открытиях»';

  @override
  String get p2pDownload => 'Загрузить';

  @override
  String get p2pUpdate => 'Обновить';

  @override
  String get p2pDownloading => 'Загрузка…';

  @override
  String get p2pDownloaded => 'Снимок загружен';

  @override
  String p2pDownloadFailed(String error) {
    return 'Не удалось загрузить снимок: $error';
  }

  @override
  String get p2pPin => 'Закрепить этот снимок';

  @override
  String p2pPinSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ротация освобождает наименее используемые снимки через $count дней; закреплённый остаётся.',
      many:
          'Ротация освобождает наименее используемые снимки через $count дней; закреплённый остаётся.',
      few:
          'Ротация освобождает наименее используемые снимки через $count дня; закреплённый остаётся.',
      one:
          'Ротация освобождает наименее используемые снимки через $count день; закреплённый остаётся.',
    );
    return '$_temp0';
  }

  @override
  String get p2pPinSubNoRotation =>
      'Ротация выключена; закреплённый снимок переживёт и нехватку места.';

  @override
  String get p2pRemoveSnapshot => 'Удалить снимок';

  @override
  String get p2pSnapshotRemoved => 'Снимок удалён';

  @override
  String get p2pHeldSince => 'хранится с';

  @override
  String get p2pTracksLabel => 'треков';

  @override
  String get p2pSeedersLabel => 'сидов';

  @override
  String get p2pSeedersSub => 'раздают снимок';

  @override
  String get p2pFederatedWithYou => 'Объединён с вами';

  @override
  String get p2pFederatedWithYouSub =>
      'Откройте «Федерацию», чтобы увидеть, что вы читаете друг у друга';

  @override
  String get p2pTheyAskedYou => 'Просят объединиться';

  @override
  String get p2pTheyAskedYouSub => 'Рассмотрите запрос в разделе «Федерация»';

  @override
  String get p2pRequestSentTitle => 'Запрос отправлен';

  @override
  String get p2pRequestSentSub => 'Ждём ответа · следите в разделе «Федерация»';

  @override
  String get p2pAskToFederate => 'Попросить поделиться библиотеками';

  @override
  String get p2pAskToFederateSub =>
      'Отправляет запрос через сеть — пока ничего не передаётся';

  @override
  String get p2pOpen => 'Открыть';

  @override
  String get p2pReview => 'Рассмотреть';

  @override
  String get p2pForget => 'Забыть этот сервер';

  @override
  String get p2pForgetSub =>
      'Не в сети и ничего не загружено; вернётся, если снова появится';

  @override
  String p2pForgotten(String name) {
    return '$name забыт';
  }

  @override
  String get p2pBlockServer => 'Заблокировать сервер';

  @override
  String p2pBlockConfirm(String name) {
    return 'Заблокировать $name? Его объявления будут игнорироваться, а снимок будет удалён.';
  }

  @override
  String p2pBlocked(String name) {
    return '$name заблокирован';
  }

  @override
  String get p2pUnblock => 'Разблокировать';

  @override
  String get p2pUnblocked => 'Сервер разблокирован';

  @override
  String get p2pIncompatibleNote =>
      'Несовместимая модель эмбеддингов — его библиотека не годится для поиска похожего на этом сервере.';

  @override
  String get p2pCompatible => 'совместимая модель';

  @override
  String get p2pModelUnknown => 'модель неизвестна';

  @override
  String get p2pNoDescription => 'Без описания.';

  @override
  String get p2pUnnamedServer => 'Сервер без имени';

  @override
  String get p2pFederateTitle => 'Попросить объединиться';

  @override
  String get p2pFederateNote =>
      'Отправляет запрос через сеть обнаружения. Сейчас доступ не передаётся — они увидят ваше имя, сообщение и предложение; библиотеки станут общими, только если они согласятся.';

  @override
  String get p2pMessage => 'Сообщение';

  @override
  String p2pMessageHint(int n) {
    return 'Необязательно · $n / 500';
  }

  @override
  String get p2pShareBackLibraries =>
      'Библиотеки, которыми вы поделитесь в ответ, если они согласятся';

  @override
  String get p2pShareBackNote =>
      'Снимите все отметки для односторонней просьбы — вы будете только читать их библиотеки.';

  @override
  String get p2pSendRequest => 'Отправить запрос';

  @override
  String get p2pRequestSent =>
      'Запрос отправлен — следите в разделе «Федерация»';

  @override
  String p2pRequestFailed(String error) {
    return 'Не удалось отправить запрос: $error';
  }

  @override
  String get p2pTheirTicket => 'Их билет';

  @override
  String get p2pTheirTicketHint =>
      'Друг найдёт свой билет в разделе «Пригласить друга» на своём экране P2P-сети.';

  @override
  String get p2pTicketPasted => 'Вставлено из буфера обмена.';

  @override
  String get p2pRememberFriend => 'Запомнить этого друга';

  @override
  String get p2pRememberFriendSub =>
      'Сохраняется в конфигурации сервера, чтобы дружба пережила перезапуски.';

  @override
  String get p2pJoinFriend => 'Подключиться';

  @override
  String get p2pJoinedFriend => 'Подключено — сеть соберётся за минуту';

  @override
  String p2pJoinFriendFailed(String error) {
    return 'Не удалось подключиться: $error';
  }

  @override
  String get p2pNotATicket => 'Это не похоже на билет конечной точки.';

  @override
  String get p2pScanQr => 'Сканировать QR-код';

  @override
  String get p2pScannerTitle => 'Сканировать сетевой билет';

  @override
  String get p2pInviteFriend => 'Пригласить друга';

  @override
  String p2pYourTicketNote(String name) {
    return 'Ваш билет — друг вставляет его здесь на своём телефоне, чтобы добавить $name. Это адрес, а не ключ доступа.';
  }

  @override
  String get p2pTicketCopied => 'Билет скопирован';

  @override
  String p2pShareMessage(String ticket) {
    return 'Добавь мой сервер mStream в сети обнаружения — в приложении mStream открой «P2P-сеть → Добавить сервер друга» и вставь этот билет:\n\n$ticket';
  }

  @override
  String get p2pShareSubject => 'Билет сети обнаружения mStream';

  @override
  String get p2pTicketNotReady =>
      'Вспомогательный процесс (sidecar) ещё не запущен, поэтому делиться пока нечем.';

  @override
  String get p2pSettingsTitle => 'Настройки сети';

  @override
  String get p2pSwitchTitle => 'Сеть обнаружения';

  @override
  String get p2pSwitchSub =>
      'Объявляет в сети снимок только из метаданных. Выключите, чтобы выйти — собранные данные останутся локально.';

  @override
  String get p2pLeaveConfirm =>
      'Выйти из сети обнаружения? Сервер перестанет объявлять и загружать снимки. Локальный подбор по звучанию продолжит работать.';

  @override
  String get p2pLeave => 'Выйти';

  @override
  String get p2pLeft => 'Вы вышли из сети обнаружения';

  @override
  String p2pLeaveFailed(String error) {
    return 'Не удалось выйти из сети: $error';
  }

  @override
  String get p2pEditIdentity => 'Имя и описание';

  @override
  String get p2pIdentitySaved => 'Сохранено — объявлено в сети';

  @override
  String p2pSaveFailed(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get p2pSnapshotsSection => 'Снимки';

  @override
  String get p2pAutoDownload => 'Автозагрузка до';

  @override
  String p2pServersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count серверов',
      many: '$count серверов',
      few: '$count серверов',
      one: '$count сервера',
    );
    return '$_temp0';
  }

  @override
  String get p2pStorageCap => 'Лимит хранилища';

  @override
  String get p2pRotate => 'Ротация загрузок';

  @override
  String get p2pForgetOffline => 'Забывать недоступные серверы';

  @override
  String get p2pMeshSection => 'Сеть';

  @override
  String get p2pCommunitySeeds => 'Стартовые серверы сообщества';

  @override
  String get p2pCommunitySeedsOn =>
      'Подключение через публичные стартовые серверы';

  @override
  String get p2pCommunitySeedsOff =>
      'Выключено — только серверы друзей; задаётся в конфигурации сервера';

  @override
  String p2pBlockedServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заблокированных серверов',
      many: '$count заблокированных серверов',
      few: '$count заблокированных сервера',
      one: '$count заблокированный сервер',
      zero: 'Нет заблокированных серверов',
    );
    return '$_temp0';
  }

  @override
  String get p2pBlockedSub =>
      'Объявления игнорируются, снимки никогда не загружаются';

  @override
  String get p2pBlockedTitle => 'Заблокированные серверы';

  @override
  String get p2pSaved => 'Сохранено';

  @override
  String get p2pOff => 'Выключена';

  @override
  String get p2pSave => 'Сохранить';

  @override
  String get p2pSearchServers => 'Поиск серверов — имя или описание';

  @override
  String federationInboxBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запросов объединения ожидают',
      many: '$count запросов объединения ожидают',
      few: '$count запроса объединения ожидают',
      one: '$count запрос объединения ожидает',
    );
    return '$_temp0';
  }

  @override
  String get federationInboxBannerSub => 'Нажмите, чтобы принять или отклонить';

  @override
  String federationInboxNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ожидают $count запросов объединения',
      many: 'Ожидают $count запросов объединения',
      few: 'Ожидают $count запроса объединения',
      one: 'Ожидает $count запрос объединения',
    );
    return '$_temp0';
  }

  @override
  String federationInboxNotificationBody(String server) {
    return 'На сервере $server. Откройте, чтобы принять или отклонить.';
  }

  @override
  String get federationInboxChannelName => 'Запросы объединения';

  @override
  String get federationInboxChannelDescription =>
      'На один из ваших серверов пришёл запрос на общий доступ к библиотекам';

  @override
  String get federationNotifyTitle => 'Уведомлять о запросах';

  @override
  String get federationNotifySubtitle =>
      'Уведомление на телефоне, когда запрос приходит при открытом приложении или во время воспроизведения';

  @override
  String get autoRecentlyPlayed => 'Недавно прослушанные';

  @override
  String get settingsHistoryEnabled => 'Записывать прослушивания';

  @override
  String get settingsHistorySend => 'Отправлять прослушивания на серверы';

  @override
  String get settingsHistoryClear => 'Очистить историю';

  @override
  String settingsHistoryClearConfirm(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Будет удалена история прослушиваний на этом телефоне ($size), включая $count ещё не синхронизированных прослушивания. На серверах всё останется.',
      many:
          'Будет удалена история прослушиваний на этом телефоне ($size), включая $count ещё не синхронизированных прослушиваний. На серверах всё останется.',
      few:
          'Будет удалена история прослушиваний на этом телефоне ($size), включая $count ещё не синхронизированных прослушивания. На серверах всё останется.',
      one:
          'Будет удалена история прослушиваний на этом телефоне ($size), включая $count ещё не синхронизированное прослушивание. На серверах всё останется.',
      zero:
          'Будет удалена история прослушиваний на этом телефоне ($size). На серверах всё останется.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryCleared => 'История прослушиваний очищена';

  @override
  String songInfoServerPlays(num count, Object server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прослушивания на $server',
      many: '$count прослушиваний на $server',
      few: '$count прослушивания на $server',
      one: '$count прослушивание на $server',
    );
    return '$_temp0';
  }

  @override
  String songInfoDevicePlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прослушивания на этом телефоне',
      many: '$count прослушиваний на этом телефоне',
      few: '$count прослушивания на этом телефоне',
      one: '$count прослушивание на этом телефоне',
    );
    return '$_temp0';
  }

  @override
  String songInfoLastPlayed(Object ago) {
    return 'последний раз $ago';
  }

  @override
  String get listeningTitle => 'Статистика прослушиваний';

  @override
  String get listeningScopeThisPhone => 'Этот телефон';

  @override
  String get listeningScopeSheetTitle => 'Что показывать';

  @override
  String get listeningScopeSheetDevice =>
      'Что воспроизводил этот телефон: все серверы, локальные файлы, офлайн. Хранится на этом устройстве.';

  @override
  String get listeningScopeSheetServer =>
      'Ваши прослушивания на этом сервере из всех приложений — веб-плеера, других телефонов и этого телефона после синхронизации.';

  @override
  String get listeningScopeSheetLegacy =>
      'Статистики прослушиваний пока нет — нужен mStream 6.27 или новее.';

  @override
  String listeningScopeSheetPeer(Object server) {
    return 'Учитываются на $server: треки пира считаются там, где живёт ваш аккаунт.';
  }

  @override
  String get listeningProvenanceDevice =>
      'Что воспроизводил этот телефон, на всех серверах и для локальных файлов. Хранится на этом устройстве.';

  @override
  String listeningProvenanceServer(Object server) {
    return 'Ваши прослушивания на $server из всех приложений, включая треки его пиров.';
  }

  @override
  String listeningProvenancePeer(Object peer, Object server) {
    return 'Ваши прослушивания треков $peer, учтённые на $server.';
  }

  @override
  String listeningProvenanceFallback(Object server) {
    return '$server не ответил — показаны прослушивания этого телефона на нём.';
  }

  @override
  String listeningProvenanceLegacy(Object server) {
    return '$server пока не ведёт статистику прослушиваний (mStream 6.27+) — показаны прослушивания этого телефона на нём.';
  }

  @override
  String listeningUnsynced(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прослушивания ещё не синхронизированы',
      many: '$count прослушиваний ещё не синхронизированы',
      few: '$count прослушивания ещё не синхронизированы',
      one: '$count прослушивание ещё не синхронизировано',
    );
    return '$_temp0';
  }

  @override
  String get listeningPeriodWeek => 'Эта неделя';

  @override
  String get listeningPeriodMonth => 'Этот месяц';

  @override
  String get listeningPeriodQuarter => 'Этот квартал';

  @override
  String get listeningPeriodYear => 'Этот год';

  @override
  String get listeningPeriodAll => 'За всё время';

  @override
  String get listeningTilePlays => 'Прослушивания';

  @override
  String get listeningTileTime => 'Время прослушивания';

  @override
  String get listeningTileTracks => 'Треки';

  @override
  String get listeningTileSkips => 'Пропуски';

  @override
  String get listeningTileStreak => 'Серия';

  @override
  String get listeningTileSessions => 'Сеансы';

  @override
  String listeningDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get listeningTileSubCounted => 'засчитанные прослушивания';

  @override
  String get listeningTileSubTracks => 'разных треков';

  @override
  String listeningTileSubSkips(Object pct) {
    return '$pct % запусков';
  }

  @override
  String listeningTileSubStreak(Object count) {
    return 'самая длинная: $count';
  }

  @override
  String listeningTileSubSessions(Object duration) {
    return 'около $duration каждый';
  }

  @override
  String get listeningWhenYouListen => 'Когда вы слушаете';

  @override
  String listeningMostAround(Object hour) {
    return 'Больше всего около $hour';
  }

  @override
  String get listeningTop => 'Топ';

  @override
  String get listeningTopTracks => 'Треки';

  @override
  String get listeningTopArtists => 'Исполнители';

  @override
  String get listeningTopAlbums => 'Альбомы';

  @override
  String get listeningByPlays => 'Прослушивания';

  @override
  String get listeningByTime => 'Время';

  @override
  String listeningPlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прослушивания',
      many: '$count прослушиваний',
      few: '$count прослушивания',
      one: '$count прослушивание',
    );
    return '$_temp0';
  }

  @override
  String listeningTracksCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трека',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String get listeningRecent => 'Недавние прослушивания';

  @override
  String get listeningLoadMore => 'Загрузить ещё';

  @override
  String get listeningEmptyTitle => 'Прослушиваний пока нет';

  @override
  String get listeningEmptyDevice =>
      'Прослушивания появляются здесь по мере того, как вы слушаете. Этот телефон ведёт свою запись; ваш сервер ведёт вашу — по всем приложениям.';

  @override
  String listeningEmptyServer(Object server) {
    return 'На $server пока ничего не передано. Прослушивания с этого телефона появятся после синхронизации.';
  }

  @override
  String get listeningEmptyPeriod => 'За этот период ничего нет.';

  @override
  String get listeningOutcomeCompleted => 'Дослушано';

  @override
  String get listeningOutcomeSkipped => 'Пропущено';

  @override
  String get listeningOutcomeStopped => 'Остановлено';

  @override
  String listeningOutcomeAt(Object outcome, Object position) {
    return '$outcome на $position';
  }

  @override
  String get listeningNotCounted => 'не засчитано';

  @override
  String listeningVia(Object peer) {
    return 'через $peer';
  }

  @override
  String listeningRepeats(Object count) {
    return '×$count';
  }

  @override
  String get listeningLocalFile => 'Локальный файл';

  @override
  String get listeningHistoryOff =>
      'История прослушиваний выключена. Включите её в настройках, чтобы записывать прослушивания на этом телефоне.';

  @override
  String listeningError(Object message) {
    return 'Не удалось загрузить: $message';
  }

  @override
  String get listeningRetry => 'Повторить';

  @override
  String get listeningToday => 'Сегодня';

  @override
  String get listeningYesterday => 'Вчера';

  @override
  String get listeningPlaysPerDay => 'Прослушиваний в день';

  @override
  String get listeningPlaysPerMonth => 'Прослушиваний в месяц';

  @override
  String listeningMostOnDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Больше всего $date: $count прослушивания',
      many: 'Больше всего $date: $count прослушиваний',
      few: 'Больше всего $date: $count прослушивания',
      one: 'Больше всего $date: $count прослушивание',
    );
    return '$_temp0';
  }

  @override
  String listeningMostInMonth(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Больше всего: $month — $count прослушивания',
      many: 'Больше всего: $month — $count прослушиваний',
      few: 'Больше всего: $month — $count прослушивания',
      one: 'Больше всего: $month — $count прослушивание',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeWidget => 'Виджет на главном экране';

  @override
  String get settingsHomeWidgetSubtitleIos =>
      'Удерживайте главный экран, добавьте виджет и выберите mStream Music.';

  @override
  String get homeWidgetPickSize => 'Выберите размер';

  @override
  String get homeWidgetPinUnsupported =>
      'Этот лаунчер не может добавлять виджеты отсюда. Воспользуйтесь его собственным списком виджетов.';

  @override
  String discoverSheetPeerOnline(String name) {
    return '«$name» в сети';
  }

  @override
  String discoverSheetPeerNotAnswering(String name) {
    return '«$name» не отвечает';
  }

  @override
  String discoverSheetSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трека',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String discoverSheetAlbumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбома',
      many: '$count альбомов',
      few: '$count альбома',
      one: '$count альбом',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetNotInLibrary => 'нет в вашей библиотеке';

  @override
  String get discoverSheetInLibrary => 'есть в вашей библиотеке';

  @override
  String discoverSheetYouHaveAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'у вас $count альбома',
      many: 'у вас $count альбомов',
      few: 'у вас $count альбома',
      one: 'у вас $count альбом',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetOpenAlbum => 'Открыть альбом';

  @override
  String get discoverSheetQueueAlbum => 'Добавить альбом в очередь';

  @override
  String get discoverSheetPlayAlbum => 'Воспроизвести альбом';

  @override
  String get discoverSheetOpenArtist => 'Открыть исполнителя';

  @override
  String get discoverSheetListen => 'Слушать';

  @override
  String get discoverSheetKeepCopy => 'Сохранить копию';

  @override
  String get discoverSheetOpenElsewhere => 'Открыть в другом месте';

  @override
  String discoverSheetBrowsePeer(String name) {
    return 'Обзор «$name»';
  }

  @override
  String get discoverSheetDownloadToPhone => 'Скачать на этот телефон';

  @override
  String get discoverSheetDownloadToPhoneSub =>
      'Для прослушивания офлайн на этом устройстве';

  @override
  String discoverSheetAlbumFailed(String name) {
    return 'Не удалось загрузить этот альбом с «$name»';
  }

  @override
  String discoverAlbumCardMore(String album) {
    return 'Ещё для «$album»';
  }

  @override
  String get discoverKeepThisSong => 'Этот трек';

  @override
  String get discoverKeepAlbum => 'Альбом';

  @override
  String get discoverKeepArtist => 'Исполнитель';

  @override
  String get discoverKeepWhat => 'Что сохранить';

  @override
  String discoverKeepYouHave(int count) {
    return 'у вас $count';
  }

  @override
  String discoverKeepOnlyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Только $count альбома, которых у вас нет',
      many: 'Только $count альбомов, которых у вас нет',
      few: 'Только $count альбома, которых у вас нет',
      one: 'Только $count альбом, которого у вас нет',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepFilesGoTo => 'Файлы попадут в';

  @override
  String discoverKeepPathTooLong(int max) {
    return 'Путь этой копии превысил бы $max символов — больше, чем принимает сервер';
  }

  @override
  String get discoverKeepFolderPerAlbum => 'по папке на альбом';

  @override
  String get discoverKeepChange => 'Изменить';

  @override
  String get discoverKeepChangeHint => 'Изменить, куда сохраняются копии';

  @override
  String get discoverKeepAddSong => 'Добавить трек';

  @override
  String get discoverKeepAddAlbum => 'Добавить альбом';

  @override
  String get discoverKeepAddEveryAlbum => 'Добавить все альбомы';

  @override
  String discoverKeepAddAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавить $count альбома',
      many: 'Добавить $count альбомов',
      few: 'Добавить $count альбома',
      one: 'Добавить $count альбом',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepAddMissing => 'Добавить альбомы, которых у вас нет';

  @override
  String get discoverKeepUploadsOff =>
      'Ваша учётная запись не может добавлять файлы на этот сервер';

  @override
  String get discoverKeepNoLibrary =>
      'Ни одна библиотека на вашем сервере не принимает новые файлы';

  @override
  String get discoverKeepStartFailed =>
      'Не удалось связаться с вашим сервером. Попробуйте ещё раз.';

  @override
  String get discoverKeepDestChanged =>
      'Место для файлов изменилось с момента открытия. Проверьте путь выше и добавьте снова.';

  @override
  String get discoverKeepDestChangedTryAgain =>
      'Место для файлов изменилось с момента открытия. Проверьте путь выше и попробуйте ещё раз.';

  @override
  String discoverKeepRetryAddsTo(String path) {
    return 'Повтор сохранит в $path — ваше текущее сохранённое место';
  }

  @override
  String discoverKeepAddAgainAddsTo(String path) {
    return 'Повторное добавление сохранит в $path — ваше текущее сохранённое место';
  }

  @override
  String discoverKeepConfirmTitle(int count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скопировать $count альбома с «$peer»?',
      many: 'Скопировать $count альбомов с «$peer»?',
      few: 'Скопировать $count альбома с «$peer»?',
      one: 'Скопировать $count альбом с «$peer»?',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepConfirmEveryTitle(String artist, String peer) {
    return 'Скопировать все альбомы исполнителя $artist с «$peer»?';
  }

  @override
  String discoverKeepConfirmBody(String path) {
    return 'Они попадут на ваш сервер в $path, по папке на альбом. Треки, которые у вас уже есть, будут пропущены.';
  }

  @override
  String discoverKeepConfirmBodyFlat(String path) {
    return 'Они попадут на ваш сервер в $path. Треки, которые у вас уже есть, будут пропущены.';
  }

  @override
  String discoverKeepConfirmAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скопировать $count альбома',
      many: 'Скопировать $count альбомов',
      few: 'Скопировать $count альбома',
      one: 'Скопировать $count альбом',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepConfirmEveryAction => 'Скопировать все альбомы';

  @override
  String get discoverJobQueued => 'Ожидает свободного места';

  @override
  String get discoverJobQueuedSub => 'Начнётся автоматически';

  @override
  String get discoverJobCopying => 'Копирование';

  @override
  String get discoverJobStarting => 'Запуск…';

  @override
  String get discoverJobStopping => 'Остановка…';

  @override
  String get discoverJobInCollection => 'В вашей коллекции';

  @override
  String get discoverJobOwned => 'Уже у вас';

  @override
  String get discoverJobOwnedSub => 'Этот трек уже есть в вашей библиотеке';

  @override
  String get discoverJobSkipped => 'Пропущено · там уже есть файл';

  @override
  String discoverJobExistsSub(String path) {
    return 'По пути $path уже есть файл · ничего не перезаписано';
  }

  @override
  String get discoverJobFailed => 'Не удалось скопировать';

  @override
  String get discoverJobFailedSub => 'Копирование не завершилось';

  @override
  String get discoverJobNothingCopiedLead => 'Ничего не скопировано';

  @override
  String get discoverJobNothingCopied => 'ничего не скопировано';

  @override
  String get discoverJobStopped => 'Остановлено';

  @override
  String discoverJobStoppedQuota(String peer) {
    return 'Остановлено лимитом передачи «$peer»';
  }

  @override
  String discoverJobStoppedBusy(String peer) {
    return '«$peer» сейчас обслуживает слишком много потоков';
  }

  @override
  String discoverJobStoppedPeer(String peer) {
    return '«$peer» отключился';
  }

  @override
  String discoverJobStoppedRefused(String peer) {
    return '«$peer» не разрешает копирование с ключом вашего сервера';
  }

  @override
  String get discoverJobCancelledNothing =>
      'Остановлено · ничего не скопировано';

  @override
  String discoverJobCancelledSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Остановлено · скопировано $count',
      many: 'Остановлено · скопировано $count',
      few: 'Остановлено · скопировано $count',
      one: 'Остановлено · скопирован $count',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobCancelledSub => 'Вы отменили копирование';

  @override
  String get discoverJobNothingAll => 'У вас уже всё есть';

  @override
  String discoverJobNothingFrom(String peer) {
    return 'Нечего копировать с «$peer»';
  }

  @override
  String get discoverJobOnlyGuest =>
      'Нет их собственных альбомов для копирования';

  @override
  String discoverJobOnlyGuestSub(String artist, String peer) {
    return '$artist лишь участвует как гость в альбомах «$peer»';
  }

  @override
  String discoverJobFromOther(String peer) {
    return 'Копирование с «$peer»';
  }

  @override
  String get discoverJobDone => 'Готово';

  @override
  String discoverJobCopiedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'скопировано $count',
      many: 'скопировано $count',
      few: 'скопировано $count',
      one: 'скопирован $count',
    );
    return '$_temp0';
  }

  @override
  String discoverJobOwnedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уже были у вас',
      many: '$count уже были у вас',
      few: '$count уже были у вас',
      one: '$count уже был у вас',
    );
    return '$_temp0';
  }

  @override
  String discoverJobFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count с ошибкой',
      many: '$count с ошибкой',
      few: '$count с ошибкой',
      one: '$count с ошибкой',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбома с ошибкой',
      many: '$count альбомов с ошибкой',
      few: '$count альбома с ошибкой',
      one: '$count альбом с ошибкой',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбома пропущено',
      many: '$count альбомов пропущено',
      few: '$count альбома пропущено',
      one: '$count альбом пропущен',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobRetry => 'Повторить';

  @override
  String get discoverJobAddAgain => 'Добавить снова';

  @override
  String get discoverJobAddToQueue => 'Добавить в очередь';

  @override
  String get discoverMarkWaiting => 'ожидает';

  @override
  String get discoverMarkCopying => 'копируется…';

  @override
  String discoverMarkCopyingCount(int done, int total) {
    return 'копируется $done из $total';
  }

  @override
  String get discoverMarkStopping => 'останавливается…';

  @override
  String get discoverMarkInCollection => 'в вашей коллекции';

  @override
  String get discoverMarkAlreadyYours => 'уже у вас';

  @override
  String get discoverMarkStopped => 'остановлено';

  @override
  String get discoverMarkRefused => 'отказано';

  @override
  String get discoverMarkFailed => 'ошибка';

  @override
  String get discoverMarkSkipped => 'пропущено';

  @override
  String discoverCopiesCopying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Копируются $count',
      many: 'Копируются $count',
      few: 'Копируются $count',
      one: 'Копируется $count',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count с ошибкой',
      many: '$count с ошибкой',
      few: '$count с ошибкой',
      one: '$count с ошибкой',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesLabel(String summary) {
    return 'Копии: $summary';
  }

  @override
  String get discoverCopiesTitle => 'Копии';

  @override
  String get discoverCopiesSectionCopying => 'Копируются';

  @override
  String get discoverCopiesSectionAttention => 'Остановлены или с ошибкой';

  @override
  String get discoverCopiesSectionFinished => 'Только что завершены';

  @override
  String get discoverCopiesClearFinished => 'Убрать завершённые';

  @override
  String get discoverCopiesEmpty => 'Ничего не копируется';

  @override
  String get discoverCopiesOpenDiscover => 'Открыть «Открытия»';

  @override
  String get discoverCopiesLoadFailed => 'Не удалось загрузить ваши копии';

  @override
  String get discoverCopiesLoadFailedSub =>
      'Ваш сервер не ответил. Копирование там продолжается.';

  @override
  String get discoverCopiesLoading => 'Загрузка ваших копий';

  @override
  String get discoverCopiesKindSong => 'Трек';

  @override
  String get discoverCopiesKindAlbum => 'Альбом';

  @override
  String get discoverCopiesKindEvery => 'Все альбомы';

  @override
  String get discoverCopiesKindMissing => 'Чего у вас нет';

  @override
  String discoverCopiesFrom(String peer) {
    return 'с «$peer»';
  }

  @override
  String discoverCopiesEveryAlbumBy(String artist) {
    return 'Все альбомы исполнителя $artist';
  }

  @override
  String discoverCopiesMissingOf(String artist) {
    return '$artist · альбомы, которых у вас нет';
  }

  @override
  String get discoverCopiesAlreadyFinished => 'Уже завершено · нечего отменять';

  @override
  String get discoverCopiesCancelFailed =>
      'Не удалось отменить. Попробуйте ещё раз.';

  @override
  String get discoverCopiesDestChanged =>
      'Не удалось начать: место для файлов изменилось — повторите из «Сохранить копию»';

  @override
  String discoverToastCopying(String title, String peer) {
    return 'Копирование «$title» с «$peer»';
  }

  @override
  String discoverToastCopyingEvery(String artist, String peer) {
    return 'Копирование всех альбомов исполнителя $artist с «$peer»';
  }

  @override
  String discoverToastCopyingMissing(String artist, String peer) {
    return 'Копирование с «$peer» альбомов исполнителя $artist, которых у вас нет';
  }

  @override
  String get discoverToastAdded => 'Добавлено в вашу коллекцию';

  @override
  String get discoverToastAlreadyYours => 'Уже есть в вашей библиотеке';

  @override
  String discoverToastFailed(String reason) {
    return 'Не удалось скопировать: $reason';
  }

  @override
  String discoverToastStopped(String reason) {
    return 'Остановлено раньше времени: $reason';
  }

  @override
  String get discoverToastLinkFailed => 'Не удалось открыть ссылку';

  @override
  String discoverToastSaved(String path) {
    return 'Сохранено · копии попадут в $path';
  }

  @override
  String get discoverDestTitle => 'Куда попадают копии';

  @override
  String get discoverDestTagDefault => 'по умолчанию для библиотеки';

  @override
  String get discoverDestTagYours => 'ваш';

  @override
  String discoverDestLandsAt(String title) {
    return '«$title» попадёт в';
  }

  @override
  String get discoverDestFixLayout =>
      'Исправьте структуру папок, чтобы увидеть, куда попадут файлы';

  @override
  String discoverDestPathTooLong(int max) {
    return 'Путь этого трека превысил бы $max символов — больше, чем принимает сервер';
  }

  @override
  String get discoverDestLibrary => 'Библиотека';

  @override
  String get discoverDestLayout => 'Структура папок';

  @override
  String get discoverDestPresetArtistAlbum => 'Исполнитель / Альбом';

  @override
  String get discoverDestPresetServer => 'Сервер / Исполнитель / Альбом';

  @override
  String get discoverDestPresetServerFolders => 'Те же папки, что на сервере';

  @override
  String get discoverDestPresetLibrary => 'Структура библиотеки';

  @override
  String get discoverDestPresetCustom => 'Своя';

  @override
  String get discoverDestCustomSub => 'Введите свой путь';

  @override
  String get discoverDestCustomField => 'Своя структура папок';

  @override
  String discoverDestCustomHint(String example) {
    return 'напр. От друзей или $example';
  }

  @override
  String get discoverDestCustomHelp =>
      'Разделяйте папки знаком /. Переменные раскладывают копии по исполнителю, альбому…; постоянное имя кладёт все копии в одну папку.';

  @override
  String get discoverDestCustomEmpty =>
      'Введите путь, чтобы увидеть, куда попадут файлы';

  @override
  String get discoverDestInsertArtist => 'Вставить исполнителя';

  @override
  String get discoverDestInsertAlbum => 'Вставить альбом';

  @override
  String get discoverDestInsertYear => 'Вставить год';

  @override
  String get discoverDestInsertGenre => 'Вставить жанр';

  @override
  String get discoverDestInsertAlbumArtist => 'Вставить исполнителя альбома';

  @override
  String get discoverDestInsertPeer => 'Вставить имя сервера';

  @override
  String get discoverDestInsertServerFolder => 'Вставить папку на сервере';

  @override
  String discoverDestErrUnknownVar(String name, String vars) {
    return 'Неизвестная переменная $name. Используйте $vars.';
  }

  @override
  String discoverDestErrBraces(String example) {
    return 'Фигурная скобка не на месте — переменные пишутся так: $example.';
  }

  @override
  String discoverDestErrBaseBraces(String folder) {
    return '«$folder» — папка, заданная на другом устройстве, но в структуре папок это имя читается как переменная. Переименуйте её здесь или выберите структуру.';
  }

  @override
  String get discoverDestErrAbsolute =>
      'Структура не может начинаться с / — она начинается внутри библиотеки.';

  @override
  String get discoverDestErrTraversal => 'Путь не может содержать папки «..».';

  @override
  String get discoverDestErrEmpty =>
      'Так не получится ни одной папки — добавьте имя или переменную.';

  @override
  String get discoverDestErrHome => 'Путь не может содержать ~ или \$HOME.';

  @override
  String get discoverDestErrGeneric => 'Этот путь нельзя использовать.';

  @override
  String get discoverDestErrDrive =>
      'Путь не может содержать букву диска, например C:.';

  @override
  String discoverDestErrTooLong(int max) {
    return 'Структура может содержать не более $max символов.';
  }

  @override
  String get discoverDestErrControl =>
      'Путь не может содержать табуляцию и другие управляющие символы.';

  @override
  String discoverDestMissing(String vars) {
    return 'У этого трека нет значения, поэтому не входит в путь: $vars';
  }

  @override
  String get discoverDestGenreSlot => 'жанр';

  @override
  String get discoverDestArtistSlot => 'исполнитель';

  @override
  String get discoverDestYearSlot => 'год';

  @override
  String get discoverDestServerFolderSlot => 'папка на сервере';

  @override
  String get discoverDestAlbumArtistSlot => 'album artist';

  @override
  String discoverKeepSlotNote(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots берутся из тегов каждого трека, поэтому эти треки могут попасть в разные папки.',
      many:
          '$slots берутся из тегов каждого трека, поэтому эти треки могут попасть в разные папки.',
      few:
          '$slots берутся из тегов каждого трека, поэтому эти треки могут попасть в разные папки.',
      one:
          '$slots берётся из тегов каждого трека, поэтому эти треки могут попасть в разные папки.',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteGenre(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots берутся из тегов каждого трека, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
      many:
          '$slots берутся из тегов каждого трека, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
      few:
          '$slots берутся из тегов каждого трека, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
      one:
          '$slots берётся из тегов каждого трека, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteSong(String slots) {
    return '$slots берётся из тегов трека (у трека без жанра эта папка пропускается).';
  }

  @override
  String discoverKeepSlotNoteServer(String server) {
    return '$server зависит от того, где каждый трек лежит на сервере, поэтому эти треки могут попасть в разные папки.';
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
          '$slots берутся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки.',
      many:
          '$slots берутся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки.',
      few:
          '$slots берутся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки.',
      one:
          '$slots берётся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки.',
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
          '$slots берутся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
      many:
          '$slots берутся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
      few:
          '$slots берутся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
      one:
          '$slots берётся из тегов каждого трека, а $server — из того, где он лежит на сервере, поэтому эти треки могут попасть в разные папки (у трека без жанра эта папка пропускается).',
    );
    return '$_temp0';
  }

  @override
  String get discoverDestUseDefault =>
      'Использовать настройку библиотеки по умолчанию';

  @override
  String get discoverDestSaving => 'Сохранение…';

  @override
  String get discoverDestLoadFailed =>
      'Не удалось загрузить, куда попадают копии';

  @override
  String get discoverDestLoading => 'Загрузка места для копий';

  @override
  String get discoverElsewhereExact => 'Точные страницы';

  @override
  String get discoverElsewhereSearch => 'Поиск';

  @override
  String get discoverElsewhereMbRecording => 'Запись в MusicBrainz';

  @override
  String get discoverElsewhereMbReleaseGroup => 'Группа релизов в MusicBrainz';

  @override
  String get discoverElsewhereMbIsrc => 'ISRC в MusicBrainz';

  @override
  String get discoverElsewhereEmpty => 'Для этого трека нет ссылок';

  @override
  String get discoverElsewhereEmptySub =>
      'У него нет идентификаторов MusicBrainz, а также названия или исполнителя для поиска.';

  @override
  String get discoverElsewhereFailed => 'Сейчас не удалось найти ссылки';

  @override
  String get discoverElsewhereLoading => 'Поиск ссылок';

  @override
  String get discoverElsewhereOpensOutside => 'Откроется вне приложения';

  @override
  String get visualizerMilkdropTitle => 'Визуализация Milkdrop';

  @override
  String get visualizerShadertoyTitle => 'Визуализация ShaderToy';

  @override
  String get realAudioSynthesizedNote =>
      'Без разрешения визуализация использует синтезированные данные.';

  @override
  String get realAudioDontAskAgain => 'Больше не спрашивать';

  @override
  String get realAudioUseSynthesized => 'Использовать синтезированные данные';

  @override
  String get realAudioUseReal => 'Использовать реальный звук';

  @override
  String get queueSharePlaylist => 'Поделиться плейлистом';

  @override
  String get autoDjStopShort => 'Остановить';

  @override
  String get autoDjPlayFrom => 'Источник';

  @override
  String get autoDjAllServers => 'Все серверы';

  @override
  String autoDjServersTakingPart(int count, int total) {
    return '$count из $total';
  }

  @override
  String get autoDjQuickSettings => 'Быстрые настройки Авто-DJ';

  @override
  String get autoDjAllSettings => 'Все настройки Авто-DJ';

  @override
  String autoDjServerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сервера',
      many: '$count серверов',
      few: '$count сервера',
      one: '$count сервер',
    );
    return '$_temp0';
  }

  @override
  String get autoDjFirstSong => 'Первый трек';

  @override
  String get autoDjFirstSongRandom => 'Случайный';

  @override
  String get autoDjFirstSongChoose => 'Выбрать';

  @override
  String autoDjPercent(int pct) {
    return '$pct%';
  }

  @override
  String get autoDjDrift => 'Дрейфовать';

  @override
  String get autoDjStayClose => 'Держаться рядом';

  @override
  String get autoDjGenres => 'Жанры';

  @override
  String get autoDjGenresOnly => 'Только';

  @override
  String get autoDjGenresSkip => 'Исключить';

  @override
  String autoDjGenresSkipValue(String genres) {
    return 'Без: $genres';
  }

  @override
  String get autoDjRating => 'Оценка';

  @override
  String autoDjRatingValue(String stars) {
    return '$stars★+';
  }

  @override
  String get autoDjAny => 'Не важно';

  @override
  String autoDjLengthOver(String min) {
    return '$min+';
  }

  @override
  String autoDjLengthUnder(String max) {
    return 'До $max';
  }

  @override
  String autoDjLengthBetween(String min, String max) {
    return '$min–$max';
  }

  @override
  String get autoDjIncludeUnknown => 'Включая неизвестные';

  @override
  String get autoDjLengthShortest => 'Не короче';

  @override
  String get autoDjLengthLongest => 'Не длиннее';

  @override
  String get autoDjWheelHours => 'ч';

  @override
  String get autoDjTempo => 'Битматчинг';

  @override
  String get autoDjSkipWords => 'Стоп-слова';

  @override
  String get autoDjBatch => 'Пакет';

  @override
  String get autoDjVaries => 'По-разному';

  @override
  String autoDjMax(int count) {
    return 'макс. $count';
  }

  @override
  String autoDjNeedsServer(String version) {
    return 'Сервер $version+';
  }

  @override
  String get autoDjDiscoveryOff => 'Подбор выключен';

  @override
  String get autoDjStillScanning => 'Идёт сканирование';

  @override
  String get autoDjTooStrict => 'Слишком строго';

  @override
  String get autoDjNotOnPeers => 'Не для пиров';

  @override
  String get autoDjNoMoodData => 'Нет данных о настроении';

  @override
  String get autoDjOtherModel => 'Другая аудиомодель';

  @override
  String get autoDjUnreachable => 'Недоступен';

  @override
  String get autoDjRemember => 'Запомнить';

  @override
  String get autoDjGenresNone => 'Нет жанров';

  @override
  String get autoDjNoMatches => 'Ничего не найдено';

  @override
  String get autoDjRecentlyPlayed => 'Недавно прослушанные';

  @override
  String get autoDjFirstSongRecent => 'Недавние';

  @override
  String get autoDjFilters => 'Фильтры';

  @override
  String get autoDjMatch => 'Сочетаемость';

  @override
  String get autoDjLearnFromSkips => 'Учитывать пропуски';

  @override
  String get autoDjLearnFromSkipsHint =>
      'Если пропустить трек, похожие треки не будут выбираться';

  @override
  String get autoDjNeedsNewerServer => 'Нужна новая версия сервера';

  @override
  String get autoDjSeeds => 'Исходные треки';

  @override
  String get autoDjSeedsDriftHint =>
      'Треки регулярно сменяются. Закрепите трек, чтобы он остался.';

  @override
  String get autoDjSeedsStayCloseHint =>
      'Теперь все треки закреплены. Новые треки не будут добавляться.';

  @override
  String get autoDjMoreLike => 'Больше похожих';

  @override
  String get autoDjLessLike => 'Меньше похожих';

  @override
  String get autoDjAddSong => 'Добавить трек';

  @override
  String get autoDjAddSongFromLibrary => 'Выбрать трек в библиотеке';

  @override
  String get autoDjSeedPickBannerMore =>
      'Выберите трек для «Больше похожих» — коснитесь любого трека в библиотеке';

  @override
  String get autoDjSeedPickBannerLess =>
      'Выберите трек для «Меньше похожих» — коснитесь любого трека в библиотеке';

  @override
  String get autoDjUpNext => 'Далее';

  @override
  String get autoDjMoreLikeThis => 'Больше похожих';

  @override
  String get autoDjLessLikeThis => 'Меньше похожих';

  @override
  String autoDjSeedPin(String title) {
    return 'Закрепить «$title»';
  }

  @override
  String autoDjSeedMenu(String title) {
    return 'Действия для «$title»';
  }

  @override
  String get autoDjSonicMatch => 'Степень сходства звучания';

  @override
  String get autoDjSearchSongs => 'Поиск треков';

  @override
  String get autoDjSeedMode => 'Дрейфовать или держаться рядом';

  @override
  String get autoDjClearPinsOnQueueClear =>
      'Удалять закреплённые треки при очистке очереди';

  @override
  String get autoDjSkipped => 'Пропущенные';

  @override
  String get browseLoadFailed =>
      'Couldn\'t load this from the server. Check the connection and try again.';

  @override
  String get settingsSectionVisualizer => 'Визуализация';

  @override
  String get settingsOfflineQueueFooter =>
      'Только для очереди. Скачанные вами треки остаются всегда.';

  @override
  String settingsAutoDownloadCapValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трека',
      many: '$count треков',
      few: '$count трека',
      one: '$count трек',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoDownloadCapHint => '0 = без ограничений';

  @override
  String get settingsStartupRecentHint => 'Недавно добавленные';

  @override
  String settingsLetterStripValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'От $count элемента',
      many: 'От $count элементов',
      few: 'От $count элементов',
      one: 'От $count элемента',
      zero: 'Всегда',
    );
    return '$_temp0';
  }

  @override
  String get settingsLetterStripHint =>
      'В списках A–Z. В коротких длинные названия переносятся.';

  @override
  String get settingsHistoryFooter =>
      'Серверы скробблят в Last.fm, только если вы привязали к ним аккаунт.';

  @override
  String get settingsHistoryEmpty => 'Пусто';

  @override
  String get settingsHistoryOffTitle => 'Выключить запись прослушиваний?';

  @override
  String settingsHistoryOffBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Будет удалена история прослушиваний на этом телефоне, включая $count ещё не синхронизированных прослушивания. На серверах всё останется.',
      many:
          'Будет удалена история прослушиваний на этом телефоне, включая $count ещё не синхронизированных прослушиваний. На серверах всё останется.',
      few:
          'Будет удалена история прослушиваний на этом телефоне, включая $count ещё не синхронизированных прослушивания. На серверах всё останется.',
      one:
          'Будет удалена история прослушиваний на этом телефоне, включая $count ещё не синхронизированное прослушивание. На серверах всё останется.',
      zero:
          'Будет удалена история прослушиваний на этом телефоне. На серверах всё останется.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryOffConfirm => 'Выключить';

  @override
  String get settingsHistoryClearTitle => 'Очистить историю?';

  @override
  String get settingsResetTitle => 'Сбросить настройки?';

  @override
  String get settingsResetBody =>
      'Также сбросятся эквалайзер, перекодирование и несколько параметров вне настроек. Серверы, загрузки, история прослушиваний и сохранённые пресеты останутся.';

  @override
  String get settingsResetBodyIos =>
      'Также сбросятся перекодирование и несколько параметров вне настроек. Серверы, загрузки и история прослушиваний останутся.';

  @override
  String get ytdlTitle => 'Добавить с YouTube';

  @override
  String ytdlHomeAdding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В работе: $count',
      many: 'В работе: $count',
      few: 'В работе: $count',
      one: 'В работе: $count',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Готово: $count',
      many: 'Готово: $count',
      few: 'Готово: $count',
      one: 'Готово: $count',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count с ошибкой',
      many: '$count с ошибкой',
      few: '$count с ошибкой',
      one: '$count с ошибкой',
    );
    return '$_temp0';
  }

  @override
  String get ytdlPasteHint => 'Вставьте ссылку на YouTube';

  @override
  String get ytdlPasteFromClipboard => 'Вставить из буфера обмена';

  @override
  String ytdlLandsIn(String path) {
    return 'Попадёт в папку $path';
  }

  @override
  String get ytdlLimits =>
      'Одно видео на ссылку · сервер прерывает добавление на 500 МБ или через час · без прямых эфиров и плейлистов';

  @override
  String get ytdlEmptyTitle =>
      'Вставьте ссылку, чтобы добавить трек в библиотеку.';

  @override
  String get ytdlEmptyWebApp =>
      'Треки, добавленные из веб-плеера, тоже появятся здесь.';

  @override
  String ytdlLinkShortSent(String link) {
    return 'Короткая ссылка: отправляется как $link';
  }

  @override
  String ytdlLinkSentAs(String link) {
    return 'Отправляется как $link';
  }

  @override
  String get ytdlLinkNotYoutube =>
      'Это не ссылка на YouTube. Вставьте ссылку с youtube.com или youtu.be.';

  @override
  String get ytdlLinkPlaylist =>
      'Это плейлист. Откройте в нём одно видео и скопируйте его ссылку.';

  @override
  String get ytdlLinkInPlaylist => 'Только это видео, без плейлиста.';

  @override
  String get ytdlLinkLive =>
      'Прямые эфиры сохранить нельзя. Если этот эфир уже закончился, может получиться.';

  @override
  String get ytdlLinkLiveOlder =>
      'Этот сервер не отклоняет прямые эфиры. Добавляйте, только если эфир уже закончился.';

  @override
  String get ytdlLookupReading => 'Получение сведений о видео…';

  @override
  String get ytdlLookupSlow => 'Всё ещё ищем — YouTube иногда долго отвечает.';

  @override
  String get ytdlLookupEnterYourself => 'Заполнить вручную';

  @override
  String get ytdlLookupFailed =>
      'Не удалось получить сведения о видео. Возможно, оно приватное, с возрастным ограничением или заблокировано для сервера.';

  @override
  String get ytdlLookupTimedOut =>
      'Сервер отвечал слишком долго — возможно, он ещё готовится к работе с YouTube. Попробуйте через минуту.';

  @override
  String get ytdlLookupEnterDetails => 'Ввести вручную';

  @override
  String get ytdlLookupNoTags =>
      'Тегов пока нет, поэтому трек попадёт в корневую папку библиотеки.';

  @override
  String get ytdlLookupFailedUsingYours =>
      'Не удалось получить сведения о видео · Будет использовано то, что вы ввели.';

  @override
  String get ytdlLateFound => 'Найдены сведения о видео';

  @override
  String get ytdlLateUseThem => 'Применить';

  @override
  String get ytdlLateEditsStay => 'Ваши правки останутся.';

  @override
  String get ytdlOffline =>
      'Вы офлайн — поиск начнётся, когда вы снова будете в сети.';

  @override
  String get ytdlYtdlpMissing =>
      'Этот сервер пока не умеет добавлять треки с YouTube. Попросите администратора установить yt-dlp.';

  @override
  String get ytdlCardNoAlbum => 'Без альбома';

  @override
  String get ytdlSourceMusic => 'Теги из YouTube Music';

  @override
  String get ytdlSourceSplit => 'Исполнитель и название из заголовка видео';

  @override
  String get ytdlSourceSplitAgrees =>
      'Исполнитель и название из заголовка видео · совпадает с исполнителем на YouTube';

  @override
  String get ytdlSourceChannel =>
      'Исполнителем может быть название канала — проверьте';

  @override
  String ytdlCleanedFrom(String title) {
    return 'Лишнее убрано из «$title»';
  }

  @override
  String get ytdlUndoAll => 'Вернуть всё';

  @override
  String get ytdlEditTags => 'Изменить теги';

  @override
  String get ytdlFieldTitle => 'Название';

  @override
  String get ytdlHelpMusic => 'Из YouTube Music';

  @override
  String get ytdlHelpVideoTitle => 'Из заголовка видео';

  @override
  String get ytdlHelpVideoTitleCleaned => 'Из заголовка видео, без лишнего';

  @override
  String get ytdlHelpYoutubeArtist => 'Из поля исполнителя на YouTube';

  @override
  String get ytdlHelpYoutubeArtistCheck =>
      'Из поля исполнителя на YouTube — проверьте';

  @override
  String ytdlHelpYoutubeArtistStripped(String removed) {
    return 'Из поля исполнителя на YouTube, убрано «$removed» — проверьте';
  }

  @override
  String get ytdlHelpEdited => 'Изменено';

  @override
  String get ytdlBlankTitle => 'Пусто: файл получит исходный заголовок видео.';

  @override
  String get ytdlBlankArtistMusic =>
      'Пусто: в файле останется исполнитель из YouTube Music.';

  @override
  String ytdlBlankArtistGuess(String name) {
    return 'Пусто: файл получит исполнителя, которого угадал YouTube, — часто это просто название канала (здесь «$name»).';
  }

  @override
  String get ytdlBlankArtistGuessUnnamed =>
      'Пусто: файл получит исполнителя, которого угадал YouTube, — часто это просто название канала.';

  @override
  String get ytdlBlankAlbumSingle => 'Оставьте пустым для сингла';

  @override
  String get ytdlBlankAlbumKeeps => 'Пусто: останется альбом из тегов YouTube';

  @override
  String get ytdlBlankYear =>
      'Пусто: файл получит год публикации видео на YouTube.';

  @override
  String get ytdlYearInvalid => 'Год — это 4 цифры, например 2001';

  @override
  String ytdlRestoreSplit(String separator) {
    return 'Разделено по $separator';
  }

  @override
  String ytdlOrYoutubeArtist(String name) {
    return 'Или исполнитель с YouTube: $name';
  }

  @override
  String get ytdlSwap => 'Поменять исполнителя и название местами';

  @override
  String get ytdlSavesTo => 'Сохранится в';

  @override
  String get ytdlSavesHere => 'Сохранится здесь';

  @override
  String get ytdlNewTag => 'новая';

  @override
  String get ytdlSampleFile => 'файл';

  @override
  String get ytdlSampleFileStem => 'Video_title';

  @override
  String ytdlFileAbout(String name) {
    return 'вероятно, $name';
  }

  @override
  String ytdlFileAboutLettersDropped(String name) {
    return 'вероятно, $name · буквы вне A–Z удаляются из имён файлов';
  }

  @override
  String get ytdlCheckFailed => 'Не удалось проверить эту папку';

  @override
  String get ytdlJustThisSong => 'Только для этого трека';

  @override
  String get ytdlUndo => 'Отменить';

  @override
  String ytdlClash(String name) {
    return 'Похоже, в этой папке уже есть что-то вроде «$name». Сервер не заменит этот файл, так что, скорее всего, ничего не выйдет.';
  }

  @override
  String get ytdlClashChangeFormat =>
      'Сменить формат — в другом формате получится другой файл';

  @override
  String ytdlClashOlder(String name) {
    return 'Файл «$name» уже есть в этой папке. Этот сервер перезапишет теги этого файла, а не добавит новый.';
  }

  @override
  String get ytdlChangeFormat => 'Сменить формат';

  @override
  String get ytdlAddToLibrary => 'Добавить в библиотеку';

  @override
  String get ytdlAddHere => 'Добавить сюда';

  @override
  String get ytdlAddAnyway => 'Всё равно добавить';

  @override
  String get ytdlAlreadyAdding => 'Уже добавляется в эту папку';

  @override
  String get ytdlFormatMenuTitle => 'Лучший звук из видео в формате';

  @override
  String ytdlFormatRemembered(String server) {
    return 'Запомнено для сервера $server';
  }

  @override
  String get ytdlFormatMp3Help => 'Воспроизводится везде';

  @override
  String get ytdlFormatM4aHelp => 'Подходит для устройств Apple';

  @override
  String get ytdlFormatOpusHelp =>
      'Обычно родной звук YouTube, без перекодирования';

  @override
  String get ytdlFormatFlacHelp => 'Больше, но не лучше звука видео';

  @override
  String get ytdlFormatWavHelp => 'Самый большой, без обложки';

  @override
  String get ytdlErrFfmpeg =>
      'Сервер сейчас не может перекодировать звук. Попробуйте позже или обратитесь к администратору.';

  @override
  String get ytdlErrUploadsOff =>
      'Ваша учётная запись не может добавлять файлы на этот сервер.';

  @override
  String ytdlErrLibraryGone(String library) {
    return 'Вы больше не можете добавлять файлы в библиотеку «$library». Выберите другую библиотеку.';
  }

  @override
  String ytdlErrLibraryGoneSheet(String library) {
    return 'Вы больше не можете добавлять файлы в библиотеку «$library».';
  }

  @override
  String get ytdlErrNoRoute =>
      'Этот сервер не поддерживает добавление с YouTube.';

  @override
  String ytdlErrFormatOff(String format) {
    return 'Этот сервер больше не сохраняет в формате $format';
  }

  @override
  String get ytdlErrPickAnother => 'выбрать другой';

  @override
  String get ytdlErrBadRequest =>
      'Что-то в этой ссылке не устроило сервер. Попробуйте ещё раз.';

  @override
  String get ytdlErrServer => 'На сервере что-то пошло не так.';

  @override
  String ytdlErrOther(String message) {
    return 'Ответ сервера: «$message»';
  }

  @override
  String ytdlErrMkdir(String folder) {
    return 'Не удалось создать папку «$folder».';
  }

  @override
  String get ytdlSectionAdding => 'Добавляются';

  @override
  String get ytdlSectionAddingNote =>
      'Идёт на сервере · из приложения не остановить';

  @override
  String get ytdlSectionNeedsLook => 'Требуют внимания';

  @override
  String get ytdlSectionAdded => 'Добавлены';

  @override
  String ytdlRowAdding(int minutes, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Добавляется · $minutes мин · $format',
      many: 'Добавляется · $minutes мин · $format',
      few: 'Добавляется · $minutes мин · $format',
      one: 'Добавляется · $minutes мин · $format',
    );
    return '$_temp0';
  }

  @override
  String get ytdlRowStartUnsure => 'Запуск… сервер пока не ответил';

  @override
  String get ytdlRowNotSureStarted => 'Неизвестно, началось ли добавление';

  @override
  String get ytdlRowNotFound => 'Не найдено на сервере';

  @override
  String get ytdlRowClash =>
      'Ошибка · похоже, файл с таким именем там уже есть. Ничего не перезаписано.';

  @override
  String get ytdlRowFailed =>
      'Ошибка · сервер не сообщил причину. Частые причины: прямой эфир, отказ YouTube, больше 500 МБ или дольше часа.';

  @override
  String get ytdlRowFailedOlder =>
      'Ошибка · сервер не сообщил причину. Возможно, YouTube отказал серверу.';

  @override
  String get ytdlRowNotSureFinished =>
      'Неизвестно, завершилось ли добавление · задача закончилась, пока приложение было неактивно, а на сервере нет записи о ней';

  @override
  String get ytdlRowWaiting => 'Ожидание подключения';

  @override
  String get ytdlRowFileMissing => 'Файл отсутствует';

  @override
  String get ytdlRowHide => 'Скрыть из списка';

  @override
  String get ytdlRowChangeFormatRetry => 'Сменить формат и повторить';

  @override
  String get ytdlRowShowFolder => 'Показать папку';

  @override
  String get ytdlRowShowInFolder => 'Показать в папке';

  @override
  String get ytdlShowEarlier => 'Показать более ранние';

  @override
  String get ytdlWhereTitle => 'Куда попадают новые треки';

  @override
  String ytdlWhereSub(String server) {
    return 'Хранится на этом телефоне для сервера $server · у копий из «Открытий» своя настройка.';
  }

  @override
  String ytdlWhereLandsAt(String title) {
    return '«$title» попадёт в';
  }

  @override
  String get ytdlWhereLandsAtSample => 'Трек попадёт в';

  @override
  String get ytdlWhereSampleNote =>
      'Пока вы не вставите ссылку, показаны условные названия.';

  @override
  String ytdlWhereFileNote(String title) {
    return 'Имя файла берётся из заголовка видео; в библиотеке трек будет называться «$title».';
  }

  @override
  String ytdlWhereAlwaysEmpty(String vars) {
    return 'У треков с YouTube всегда пусто, поэтому не входит в путь: $vars';
  }

  @override
  String get ytdlWhereSetByDiscover => 'Задано в «Открытиях»';

  @override
  String get ytdlLayoutTop => 'Корень библиотеки';

  @override
  String get ytdlLayoutTopSub => 'Без папок';

  @override
  String get ytdlLayoutDiscover => 'Как в «Открытиях»';

  @override
  String get ytdlWhereUseForSong => 'Применить к этому треку';

  @override
  String get ytdlWhereNoMkdir =>
      'Ваша учётная запись не может создавать папки, поэтому подойдут только существующие. Корень библиотеки подходит всегда.';

  @override
  String get ytdlCustomHelp =>
      'Разделяйте папки знаком /. Переменной TITLE нет — имя файла всегда берётся из заголовка видео.';

  @override
  String ytdlErrNeverVar(String name, String vars) {
    return 'Переменная $name у треков с YouTube всегда пуста. Используйте $vars.';
  }

  @override
  String get ytdlErrBadChars =>
      'Имя папки не может содержать : * ? \" < > или |.';

  @override
  String ytdlTrapEmpty(String folder) {
    return 'Для этой папки нет значений, поэтому она будет называться «$folder». Добавьте альбом и год или выберите другую структуру папок.';
  }

  @override
  String ytdlTrapNoYear(String folder) {
    return 'У этого трека нет года, поэтому папка будет называться «$folder». В теге файла всё равно будет год публикации на YouTube.';
  }

  @override
  String ytdlTrapOther(String folder) {
    return 'Один из тегов пуст, поэтому папка будет называться «$folder». Заполните теги или выберите другую структуру папок.';
  }

  @override
  String get ytdlTrapAddYear => 'Добавить год';

  @override
  String ytdlNoMkdirNew(String folder) {
    return 'Папки «$folder» ещё нет, а ваша учётная запись не может создавать папки.';
  }

  @override
  String get ytdlNoMkdirUnchecked =>
      'Ваша учётная запись не может создавать папки, а эту папку не удалось проверить.';

  @override
  String ytdlSaveToInstead(String path) {
    return 'Сохранить в папку $path';
  }

  @override
  String get ytdlChooseFolderLink => 'Выбрать папку…';

  @override
  String get ytdlChooseTitle => 'Выберите папку';

  @override
  String get ytdlChooseSub =>
      'Ваша учётная запись не может создавать папки, поэтому выберите существующую.';

  @override
  String get ytdlChooseEmpty => 'Здесь нет папок.';

  @override
  String get ytdlExplorerEntry => 'Добавить сюда с YouTube';

  @override
  String ytdlSheetInto(String path) {
    return 'В папку $path';
  }

  @override
  String get ytdlSortSubfolders => 'Разложить по вложенным папкам…';

  @override
  String get ytdlSubfoldersTitle => 'Разложить по вложенным папкам';

  @override
  String get ytdlSubfoldersHere => 'Текущая папка';

  @override
  String get ytdlSubfoldersRightHere => 'Прямо сюда';

  @override
  String get ytdlSubfoldersNone => 'Без вложенных папок';

  @override
  String ytdlSubfoldersNew(int count, String folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будет создано $count новой папки: $folders',
      many: 'Будет создано $count новых папок: $folders',
      few: 'Будут созданы $count новые папки: $folders',
      one: 'Будет создана $count новая папка: $folders',
    );
    return '$_temp0';
  }

  @override
  String ytdlStripAdding(String title) {
    return 'Добавляется «$title»…';
  }

  @override
  String ytdlStripAddingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавляются $count видео…',
      many: 'Добавляются $count видео…',
      few: 'Добавляются $count видео…',
      one: 'Добавляется $count видео…',
    );
    return '$_temp0';
  }

  @override
  String get ytdlStripSeeAll => 'Показать все';

  @override
  String get ytdlStripDetails => 'Подробнее';

  @override
  String ytdlToastAdded(String title, String path) {
    return 'Трек «$title» добавлен в папку $path';
  }

  @override
  String ytdlCouldntAdd(String title) {
    return 'Не удалось добавить «$title»';
  }

  @override
  String ytdlToastSaved(String path) {
    return 'Сохранено · новые треки попадут в папку $path';
  }

  @override
  String get ytdlToastHidden => 'Скрыто. Сервер продолжает работу.';

  @override
  String get ytdlA11yLinkField => 'Ссылка на YouTube';

  @override
  String get ytdlA11yClearLink => 'Очистить ссылку';

  @override
  String ytdlA11yFormat(String format) {
    return 'Формат, $format';
  }

  @override
  String ytdlA11yPutBack(String fragment) {
    return 'Вернуть $fragment';
  }

  @override
  String get ytdlA11yUndoSplit => 'Отменить разделение по тире';

  @override
  String get ytdlA11yUndoSplitColon => 'Отменить разделение по двоеточию';

  @override
  String ytdlA11yMoreFor(String title) {
    return 'Ещё для «$title»';
  }

  @override
  String get ytdlA11yAdding => 'Добавляется';

  @override
  String get ytdlA11yNewFolder => 'новая папка';

  @override
  String ytdlCrumbThen(String previous, String next) {
    return '$previous, затем $next';
  }

  @override
  String ytdlCrumbNew(String folder) {
    return '$folder, новая папка';
  }

  @override
  String ytdlCrumbFile(String path, String file) {
    return '$path, файл $file';
  }

  @override
  String get ytdlCrumbEmptyBrackets => 'пустые скобки';

  @override
  String ytdlCrumbWithEmptyBrackets(String folder) {
    return '$folder с пустыми скобками';
  }

  @override
  String ytdlA11yVarUsed(String name) {
    return '$name, уже используется';
  }

  @override
  String get ytdlA11yInsertVariable => 'Вставить переменную';

  @override
  String get ytdlA11yLocked => 'Заблокировано';

  @override
  String get ytdlA11yFolderPath => 'Путь к папке';

  @override
  String ytdlA11yUpTo(String folder) {
    return 'Вверх к папке $folder';
  }

  @override
  String get ytdlA11yCover => 'Обложка';

  @override
  String ytdlSummaryBy(String title, String artist) {
    return '$title, исполнитель $artist';
  }

  @override
  String ytdlSummaryAlbum(String album) {
    return 'альбом $album';
  }

  @override
  String get ytdlSummaryNoAlbum => 'без альбома';

  @override
  String ytdlSummary(String details, String source, String path) {
    return '$details. $source. Место сохранения: $path.';
  }

  @override
  String get ytdlErrAddOffline =>
      'Вы офлайн — попробуйте ещё раз, когда снова будете в сети.';

  @override
  String get ytdlHelpVideoRelease => 'Из даты выхода видео';

  @override
  String get ytdlChooseLoading => 'Загрузка папок';

  @override
  String get ytdlRowNoConnection =>
      'Не началось · телефон не смог связаться с сервером';

  @override
  String ytdlServerUnreachable(String server) {
    return 'Не удалось связаться с сервером $server. Проверьте, что он запущен, и попробуйте ещё раз.';
  }

  @override
  String ytdlErrAddUnreachable(String server) {
    return 'Не удалось связаться с сервером $server — проверьте, что он запущен, и попробуйте ещё раз.';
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
  String get queuePlayNext => 'Воспроизвести следующим';

  @override
  String queuePlaysNext(String title) {
    return 'Следующий трек: $title';
  }

  @override
  String get queueRemoveFromQueue => 'Убрать из очереди';

  @override
  String queueRemovedSong(String title) {
    return 'Убрано из очереди: $title';
  }

  @override
  String get queueUndo => 'Отменить';

  @override
  String get queueHoldHint =>
      'Удерживайте трек, чтобы открыть его действия. Смахните его, чтобы убрать.';

  @override
  String get discoverToastView => 'Открыть';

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
  String get discoverLeadPinned => 'Закреплено на этом треке';

  @override
  String discoverLeadMatchTo(int percent, String seed) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Совпадение $percentString% с «$seed»';
  }

  @override
  String discoverLeadMatch(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Совпадение $percentString%';
  }

  @override
  String get discoverLeadCopyTitle => 'Копировать название';

  @override
  String get discoverLeadPreviewLabel => '30-секундный фрагмент';

  @override
  String get discoverLeadPreviewTap => 'Нажмите, чтобы послушать 30 секунд';

  @override
  String get discoverLeadPreviewLookingUp => 'Поиск…';

  @override
  String get discoverLeadPreviewNone => 'Фрагмент не найден';

  @override
  String get discoverLeadPreviewBusy =>
      'Сервис занят — попробуйте через минуту';

  @override
  String get discoverLeadPreviewUnavailable => 'Сейчас недоступно';

  @override
  String discoverLeadPreviewProgress(String position, String length) {
    return '$position из $length';
  }

  @override
  String discoverLeadPreviewPlayA11y(String provider) {
    return 'Воспроизвести фрагмент из $provider';
  }

  @override
  String discoverLeadPreviewStopA11y(String provider) {
    return 'Остановить фрагмент из $provider';
  }

  @override
  String discoverLeadPreviewOpenIn(String service) {
    return 'Открыть в $service';
  }

  @override
  String discoverLeadMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'совпадение $percentString%';
  }

  @override
  String discoverLeadLooseMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'неточное $percentString%';
  }

  @override
  String discoverLeadYtIdle(String query) {
    return 'Найдёт самое похожее видео по запросу «$query» · пока ничего не добавляется';
  }

  @override
  String get discoverLeadYtSearch => 'Искать на YouTube';

  @override
  String get discoverLeadYtSearchingTag => 'Поиск';

  @override
  String discoverLeadYtAsking(String query) {
    return 'Запрос к YouTube: «$query»…';
  }

  @override
  String get discoverLeadYtStopWaiting => 'Перестать ждать';

  @override
  String get discoverLeadYtSlowHint =>
      'YouTube может отвечать около минуты. Это окно можно закрыть — сервер продолжит поиск и запомнит ответ на несколько часов.';

  @override
  String discoverLeadYtFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $countString видео · выберите одно',
      many: 'Найдено $countString видео · выберите одно',
      few: 'Найдено $countString видео · выберите одно',
      one: 'Найдено $countString видео',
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
      other: 'ещё $countString',
      many: 'ещё $countString',
      few: 'ещё $countString',
      one: 'ещё $countString',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtFewer => 'Свернуть';

  @override
  String get discoverLeadYtUploadsA11y => 'Видео на YouTube';

  @override
  String get discoverLeadYtOpenOnYoutube => 'Открыть на YouTube';

  @override
  String get discoverLeadYtAddThis => 'Добавить это';

  @override
  String get discoverLeadYtOnlyPick => 'Добавится только выбранное видео.';

  @override
  String discoverLeadYtNothing(String query) {
    return 'На YouTube нет ничего похожего на «$query»';
  }

  @override
  String get discoverLeadYtSearchAgain => 'Искать снова';

  @override
  String get discoverLeadYtBusy =>
      'YouTube на этом сервере сейчас занят — попробуйте через минуту.';

  @override
  String get discoverLeadYtCouldnt =>
      'Сейчас не удалось выполнить поиск на YouTube.';

  @override
  String get discoverLeadYtTimedOut =>
      'YouTube не ответил вовремя. Сервер может ещё закончить поиск — повторите его через минуту.';

  @override
  String get discoverLeadYtSomeoneElse =>
      'Кто-то другой на этом сервере сейчас добавляет этот трек — попробуйте чуть позже.';

  @override
  String discoverLeadYtQueueFull(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'У вас уже $countString добавления в ожидании или в работе — дождитесь, пока что-нибудь завершится.',
      many:
          'У вас уже $countString добавлений в ожидании или в работе — дождитесь, пока что-нибудь завершится.',
      few:
          'У вас уже $countString добавления в ожидании или в работе — дождитесь, пока что-нибудь завершится.',
      one:
          'У вас уже $countString добавление в ожидании или в работе — дождитесь, пока что-нибудь завершится.',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtQueueFullNoCount =>
      'Слишком много добавлений в ожидании — дождитесь, пока что-нибудь завершится.';

  @override
  String get discoverLeadYtStartFailed =>
      'Не удалось запустить. Попробуйте ещё раз.';

  @override
  String get discoverLeadYtAlreadyAdding =>
      'Другое видео этого трека уже добавляется.';

  @override
  String get discoverLeadAddOff =>
      'Для вашей учётной записи только что отключили добавление треков.';

  @override
  String get discoverLeadOptionOff =>
      'Эту возможность только что отключили на этом сервере.';

  @override
  String get discoverJobYtChecking => 'Проверка видео';

  @override
  String get discoverJobYtSearching => 'Поиск на YouTube';

  @override
  String get discoverJobYtFetching => 'Получение аудио с YouTube';

  @override
  String discoverJobYtFetchingPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Получение аудио с YouTube · $percentString%';
  }

  @override
  String get discoverJobYtTagging => 'Запись тегов';

  @override
  String get discoverJobYtFiling => 'Размещение в вашей библиотеке';

  @override
  String discoverJobYtFromChannel(String channel) {
    return 'с канала $channel';
  }

  @override
  String get discoverJobAddFailed => 'Не удалось добавить';

  @override
  String get discoverJobYtCancelled => 'Остановлено · ничего не добавлено';

  @override
  String get discoverJobYtChooseAnother => 'Выбрать другое';

  @override
  String get discoverJobYtErrBroken =>
      'YouTube сейчас не работает на этом сервере.';

  @override
  String discoverJobYtErrNotClose(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'На YouTube не нашлось ничего достаточно похожего (лучшее совпадение — $percentString%).';
  }

  @override
  String discoverJobYtErrNoResults(String query) {
    return 'YouTube ничего не нашёл по запросу «$query».';
  }

  @override
  String get discoverJobYtErrLive =>
      'Это видео — прямой эфир, выберите другое.';

  @override
  String discoverJobYtErrTooBig(int size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return 'Это видео больше, чем разрешает этот сервер ($sizeString МБ).';
  }

  @override
  String get discoverJobYtErrTooBigNoSize =>
      'Это видео больше, чем разрешает этот сервер.';

  @override
  String get discoverJobYtErrUnreadable =>
      'Не удалось прочитать это видео — выберите другое.';

  @override
  String get discoverJobYtErrTooLong =>
      'Добавление длилось дольше 30 минут и было остановлено.';

  @override
  String get discoverJobYtErrRefused =>
      'YouTube не отдал видео — попробуйте позже.';

  @override
  String get discoverJobYtErrNoTitle =>
      'У этого трека нет исполнителя или названия для поиска.';

  @override
  String get discoverJobYtErrNoLibrary =>
      'Нет библиотеки, в которую вы можете добавлять файлы.';

  @override
  String get discoverJobYtErrLayout =>
      'Ваша структура папок не подходит для этого трека.';

  @override
  String get discoverJobYtErrAccountGone =>
      'Учётной записи, которая это запросила, больше нет.';

  @override
  String get discoverJobYtErrOther => 'Что-то пошло не так.';

  @override
  String discoverToastAddingYt(String title) {
    return 'Добавление «$title» с YouTube';
  }

  @override
  String discoverToastAddFailedYt(String reason) {
    return 'Не удалось добавить с YouTube: $reason';
  }

  @override
  String get discoverCopiesDestChangedYt =>
      'Не удалось начать: место для файлов изменилось — откройте трек и добавьте его снова';

  @override
  String get discoverLeadYtChangeHint =>
      'Изменить, куда сохраняются добавленные треки';

  @override
  String get discoverCopiesDestChangedYtMoved =>
      'Не удалось начать: место для файлов изменилось';

  @override
  String get discoverCopiesAddThere => 'Добавить туда';

  @override
  String get peerRecsTitle => 'Рекомендации пиров';

  @override
  String get peerRecsAll => 'Все';

  @override
  String get peerRecsAdding => 'Загрузка…';

  @override
  String get peerRecsNoRoom => 'Нет места';

  @override
  String get peerRecsNoPeers => 'Пиров пока нет';

  @override
  String get peerRecsNothingNew => 'Ничего нового';

  @override
  String get peerRecsPreviewAll => 'Прослушать все';

  @override
  String get peerRecsCopyList => 'Копировать список';

  @override
  String get peerRecsCopied => 'Скопировано';

  @override
  String get peerRecsNoPreview => 'Нет фрагмента';

  @override
  String get peerRecsPeers => 'Пиры';

  @override
  String get peerRecsOffline => 'не в сети';

  @override
  String peerRecsAddPeer(String name) {
    return 'Добавить $name';
  }

  @override
  String peerRecsPreviewTrack(String title) {
    return 'Прослушать фрагмент: $title';
  }

  @override
  String peerRecsPauseTrack(String title) {
    return 'Приостановить фрагмент: $title';
  }

  @override
  String get peerRecsNextPreview => 'Следующий фрагмент';

  @override
  String get queueSavePlaylist => 'Сохранить плейлист';

  @override
  String get queueSaveEmptyBody =>
      'Добавьте треки в очередь перед сохранением.';

  @override
  String get queueSaveBlockedTitle => 'Не удаётся сохранить эту очередь';

  @override
  String get queueSaveLocalOnlyBody =>
      'В очереди есть треки, которые находятся только на этом устройстве (ни на одном сервере). Плейлист хранится на сервере, поэтому все треки в очереди должны быть с одного сервера.';

  @override
  String queueSaveMultiServerBody(int count, String names) {
    return 'В очереди смешаны треки с $count серверов ($names). Плейлист хранится на одном сервере, поэтому все треки должны быть с одного сервера.';
  }

  @override
  String queueSaveServerGoneBody(String name) {
    return 'Сервера «$name» больше нет в вашем списке серверов. Добавьте его снова, чтобы сохранить его очередь.';
  }

  @override
  String get queueSaveFederatedBody =>
      'Треки с подключённого сервера нельзя добавить в плейлист — плейлисты остаются на вашем сервере.';

  @override
  String queueSaveReplaceTitle(String name) {
    return 'Заменить плейлист «$name»?';
  }

  @override
  String queueSaveReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Его содержимое заменится очередью ($count трека).',
      many: 'Его содержимое заменится очередью ($count треков).',
      few: 'Его содержимое заменится очередью ($count трека).',
      one: 'Его содержимое заменится очередью ($count трек).',
    );
    return '$_temp0';
  }

  @override
  String get queueSaveReplace => 'Заменить';

  @override
  String queueSavedAs(String name) {
    return 'Очередь сохранена как плейлист «$name»';
  }

  @override
  String get queueSaveFailed => 'Не удалось сохранить плейлист.';

  @override
  String get playlistRemoveSong => 'Убрать из плейлиста';

  @override
  String playlistRemoved(String playlist) {
    return 'Убрано из плейлиста «$playlist»';
  }

  @override
  String get playlistRemoveFailed =>
      'Не удалось убрать трек. Попробуйте ещё раз.';

  @override
  String get playlistReorder => 'Изменить порядок треков';

  @override
  String get playlistReorderHint =>
      'Перетащите трек за маркер, чтобы переместить его. На сервере ничего не изменится, пока вы не сохраните.';

  @override
  String get playlistReorderSaved => 'Новый порядок сохранён';

  @override
  String get playlistReorderChanged =>
      'Плейлист изменился на сервере, поэтому новый порядок не сохранён. Теперь он показывает то, что есть на сервере, — попробуйте ещё раз.';

  @override
  String get playlistReorderFailed =>
      'Не удалось сохранить новый порядок. Ваши изменения на месте — нажмите «Сохранить», чтобы попробовать ещё раз.';

  @override
  String get playlistReorderDiscard => 'Не сохранять новый порядок?';

  @override
  String get playlistReorderDiscardAction => 'Не сохранять';

  @override
  String get playlistReorderKeepEditing => 'Продолжить';

  @override
  String get playlistReorderMoveUp => 'Переместить вверх';

  @override
  String get playlistReorderMoveDown => 'Переместить вниз';

  @override
  String playlistReorderGrip(String title) {
    return 'Перетащите, чтобы переместить трек «$title»';
  }

  @override
  String get keepOffline => 'Хранить офлайн';

  @override
  String get keepOfflineOn => 'Хранится офлайн';

  @override
  String get keepOfflineHelp =>
      'Загружается и синхронизируется на этом устройстве.';

  @override
  String get keepRatedTitle => 'Хранить оценённые треки офлайн';

  @override
  String keepRatedStars(int n) {
    return 'От $n звёзд';
  }

  @override
  String get keepRatedFiveStars => '5 звёзд';

  @override
  String get keptOfflineSection => 'Также хранится офлайн';

  @override
  String get keptOfflineNone =>
      'Пока ничего. «Хранить офлайн» есть у альбомов, исполнителей, плейлистов и папок.';

  @override
  String get keepQualityTitle => 'Качество офлайн-копий';

  @override
  String get keepQualityHelp =>
      'Альбомы, исполнители, плейлисты, папки и оценённые треки, хранимые офлайн, сохраняются в этом качестве. Копии всей библиотеки всегда хранят исходные файлы.';

  @override
  String get keepQualityOriginal => 'Исходные файлы';

  @override
  String keepQualityTier(String codec, int kbps) {
    return '$codec · $kbps кбит/с';
  }

  @override
  String get browserSectionOffline => 'Офлайн';

  @override
  String get browserBrowseOffline => 'Просмотр офлайн';

  @override
  String get browserBackOnline => 'Снова онлайн';

  @override
  String get browserOfflineReady => 'Локальная копия';

  @override
  String get browserOfflineNone => 'Копии пока нет';

  @override
  String get browserOfflineOn => 'Используется локальная копия';

  @override
  String get browserOfflineAuto => 'Сервер недоступен';

  @override
  String offlineHeaderStatus(int files, String size) {
    return 'Файлов: $files · $size';
  }

  @override
  String get keepFolderHelp =>
      'Эта папка и всё её содержимое синхронизируются на этом устройстве.';
}
