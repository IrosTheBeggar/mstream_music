// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get mainRemove => 'Quitar';

  @override
  String get playlistActionFailed =>
      'No se pudo guardar la lista de reproducción: puede que el nombre ya esté en uso.';

  @override
  String get queueAddNext => 'Añadir a continuación';

  @override
  String get queuePlayNow => 'Reproducir ahora';

  @override
  String get queueAddToEnd => 'Añadir al final de la cola';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get variousArtists => 'Varios artistas';

  @override
  String get appTitle => 'mStream Music';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminado del sistema';

  @override
  String couldNotOpen(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
      zero: 'Sin pistas',
    );
    return '$_temp0';
  }

  @override
  String get reset => 'Restablecer';

  @override
  String get themeVelvet => 'Velvet';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get tapAddToQueue => 'Añadir a la cola';

  @override
  String get tapPlayFromHere => 'Reproducir desde aquí';

  @override
  String get tapAppendAndJump => 'Añadir y reproducir';

  @override
  String get visualizerSourceSynthesized => 'Sintetizado';

  @override
  String get visualizerSourceReal => 'Audio real';

  @override
  String get downloadsTitle => 'Descargas';

  @override
  String downloadProgress(String progress) {
    return 'progreso: $progress %';
  }

  @override
  String get songInfoTitle => 'Información de la canción';

  @override
  String get lyricsTitle => 'Letra';

  @override
  String get lyricsEmpty => 'No se encontró la letra de esta canción';

  @override
  String get lyricsError => 'No se pudo cargar la letra';

  @override
  String get lyricsRetry => 'Reintentar';

  @override
  String get eqTitle => 'Ecualizador';

  @override
  String get eqOnlyAndroid => 'El ecualizador solo está disponible en Android.';

  @override
  String get eqNeedsPlayback =>
      'El ecualizador de este teléfono solo informa de sus bandas cuando hay audio en reproducción. Tu preajuste guardado se aplica en cuanto aparecen.';

  @override
  String eqInitFailed(String error) {
    return 'No se pudo inicializar el ecualizador:\n$error';
  }

  @override
  String get eqNoBands =>
      'El controlador de audio de este dispositivo no informa de ninguna banda de ecualización.';

  @override
  String get eqPresetFlat => 'Plano';

  @override
  String get eqPresetNormal => 'Normal';

  @override
  String get eqPresetClassical => 'Clásica';

  @override
  String get eqPresetDance => 'Dance';

  @override
  String get eqPresetFolk => 'Folk';

  @override
  String get eqPresetHeavyMetal => 'Heavy metal';

  @override
  String get eqPresetHipHop => 'Hip hop';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetCustom => 'Personalizado';

  @override
  String get eqSaveAsPreset => 'Guardar como preajuste';

  @override
  String get eqSavePresetTitle => 'Guardar preajuste';

  @override
  String get eqRenamePresetTitle => 'Cambiar nombre del preajuste';

  @override
  String get eqPresetNameLabel => 'Nombre';

  @override
  String get eqSavePresetHint =>
      'Se guarda en este teléfono, después de los preajustes integrados. Mantén pulsado su chip más tarde para cambiarle el nombre o eliminarlo.';

  @override
  String get eqReplacePreset => 'Reemplazar';

  @override
  String get eqPresetNameTaken =>
      'Otro preajuste guardado ya tiene este nombre.';

  @override
  String eqDeletePresetConfirm(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get eqHoldToCompare => 'Mantén para comparar';

  @override
  String get eqHoldToCompareHint =>
      'Mantén pulsado para oír el sonido sin el ecualizador.';

  @override
  String get eqOptionsTitle => 'Opciones del ecualizador';

  @override
  String get eqPreventClipping => 'Evitar la saturación';

  @override
  String get eqPreventClippingHint =>
      'Limita los picos cuando se realzan las bandas.';

  @override
  String get eqShowValues => 'Mostrar siempre los valores de las bandas';

  @override
  String get eqShowValuesHint =>
      'Un número sobre cada banda, no solo al arrastrar.';

  @override
  String get eqOutputsTitle => 'Salidas';

  @override
  String get eqOutputsRowOff => 'Desactivado: una curva para todas las salidas';

  @override
  String eqOutputsNow(String name) {
    return '$name ahora';
  }

  @override
  String get eqOutputsSwitch => 'Cambiar automáticamente';

  @override
  String get eqOutputsSwitchHint =>
      'Cuando cambia la salida, se aplica su curva. Arrastrar en la página del ecualizador edita la salida que suena ahora.';

  @override
  String get eqOutputsRemembered => 'Salidas recordadas';

  @override
  String get eqOutputSpeaker => 'Altavoz del teléfono';

  @override
  String get eqOutputWired => 'Auriculares con cable';

  @override
  String get eqOutputUsb => 'Audio USB';

  @override
  String get eqOutputHdmi => 'HDMI';

  @override
  String get eqOutputBluetooth => 'Bluetooth';

  @override
  String get eqOutputOther => 'Otra salida';

  @override
  String get eqOutputPlayingNow => 'sonando ahora';

  @override
  String eqOutputLastUsed(String date) {
    return 'último uso $date';
  }

  @override
  String get eqOutputsEmpty =>
      'Las salidas aparecen aquí a medida que escuchas con ellas.';

  @override
  String eqOutputForgetConfirm(String name) {
    return '¿Olvidar «$name»? Volverá como salida nueva la próxima vez que se conecte.';
  }

  @override
  String get eqOutputForget => 'Olvidar';

  @override
  String eqOutputPickPreset(String name) {
    return 'Preajuste para $name';
  }

  @override
  String get eqOutputsHint =>
      'Toca una salida para elegir su preajuste. Deslízala para olvidarla.';

  @override
  String eqEnabledOnOutput(String name) {
    return 'Activado — $name';
  }

  @override
  String get eqOutputNowPill => 'Ahora';

  @override
  String get eqNeedsPlaybackTitle =>
      'Inicia una canción para configurar las bandas';

  @override
  String get eqPlayQueue => 'Reproducir la cola';

  @override
  String eqPlayQueueHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return 'Continúa donde lo dejaste · $_temp0';
  }

  @override
  String get eqDisabledHint => 'Activa el ecualizador para ajustar las bandas.';

  @override
  String get eqEnabledOn => 'Activado — ganancias aplicadas a la reproducción';

  @override
  String get eqEnabledOff => 'Desactivado — modo de derivación';

  @override
  String get cancel => 'Cancelar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionAppearance => 'Apariencia';

  @override
  String get settingsSectionPlayback => 'Reproducción';

  @override
  String get settingsSectionBrowse => 'Biblioteca';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsTranscode => 'Transcodificar audio';

  @override
  String get settingsTranscodeSubtitle =>
      'Transmite una copia transcodificada desde el servidor (archivos más pequeños, inicio algo más lento). Desactivado reproduce los archivos originales.';

  @override
  String get transcodeTitle => 'Transcodificación';

  @override
  String get transcodeCodec => 'Códec';

  @override
  String get transcodeBitrate => 'Tasa de bits';

  @override
  String get transcodeAuto => 'Predeterminado del servidor';

  @override
  String get transcodeUnavailable =>
      'Este servidor no tiene la transcodificación habilitada: sus pistas se transmiten en calidad original.';

  @override
  String get transcodeReloadQueue => 'Aplicar a la cola actual';

  @override
  String get transcodeReloadQueueSubtitle =>
      'Al cambiar los ajustes de transcodificación — marcado: recargar toda la cola ahora (la pista en reproducción vuelve a cargarse en el búfer brevemente); sin marcar: solo cambian las pistas siguientes, la actual termina sin cambios.';

  @override
  String get settingsTapBehavior => 'Al tocar una canción';

  @override
  String get settingsStartupPage => 'Pantalla de inicio';

  @override
  String get tapSubtitleAddToQueue => 'La añade al final de la cola';

  @override
  String get tapSubtitlePlayFromHere =>
      'Reemplaza la cola y reproduce desde esa canción';

  @override
  String get tapSubtitleAppendAndJump =>
      'La añade al final de la cola y la reproduce ahora';

  @override
  String get settingsVisualizerSource => 'Fuente de audio';

  @override
  String get visualizerSourceSubtitleSynthesized => 'No necesita permiso';

  @override
  String get visualizerSourceSubtitleReal =>
      'Necesita permiso de micrófono, pero nunca usa el micrófono';

  @override
  String get settingsAlbumGrid => 'Cuadrícula de álbumes';

  @override
  String get settingsFileMetadata =>
      'Info de canciones en el explorador de archivos';

  @override
  String get settingsLetterStrip => 'Barra A–Z';

  @override
  String get settingsLetterStripSide => 'Lado';

  @override
  String get settingsLetterStripLeft => 'Izquierda';

  @override
  String get settingsLetterStripRight => 'Derecha';

  @override
  String get settingsReset => 'Restablecer ajustes';

  @override
  String get settingsResetDone => 'Ajustes restablecidos';

  @override
  String get realAudioDialogTitle => '¿Usar audio real?';

  @override
  String get realAudioDialogBody =>
      'Para reaccionar a la canción que suena, el visualizador lee la salida de audio del propio mStream, y Android solo lo permite con el permiso de micrófono.';

  @override
  String get realAudioPermPermanentlyDenied =>
      'Permiso denegado permanentemente. Actívalo en los ajustes del sistema para usar audio real.';

  @override
  String get realAudioPermDenied =>
      'Permiso denegado. Se mantiene el audio sintetizado.';

  @override
  String get visualizerTapHint =>
      'Tocar = siguiente preset · flecha atrás (arriba a la izquierda) o mantén pulsado para salir';

  @override
  String get visualizerFailed => 'El visualizador no pudo iniciarse';

  @override
  String get visualizerBringingUp => 'Iniciando el renderizador…';

  @override
  String get visualizerReady => 'Visualizador listo';

  @override
  String get visualizerBridgeFailed => 'El puente no pudo iniciarse';

  @override
  String visualizerAudioSourceLine(String source) {
    return 'Fuente de audio: $source';
  }

  @override
  String get visualizerTapToClose => 'Toca en cualquier lugar para cerrar';

  @override
  String get visualizerClose => 'Cerrar visualizador';

  @override
  String get visualizerPreviousPreset => 'Preset anterior';

  @override
  String get visualizerNextPreset => 'Siguiente preset';

  @override
  String get visualizerUnsupported =>
      'El visualizador actualmente solo es compatible con Android.';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String aboutBuiltBy(String name) {
    return 'Creado por $name';
  }

  @override
  String get linkDiscordSubtitle => 'Chat de la comunidad';

  @override
  String get linkGithubSubtitle => 'Código fuente del servidor mStream';

  @override
  String get linkHomepageSubtitle => 'Página del proyecto';

  @override
  String get aboutAttributions => 'Atribuciones';

  @override
  String get aboutAttributionsSubtitle =>
      'Licencia, créditos de shaders y avisos de código abierto.';

  @override
  String get aboutSponsor => 'Patrocinar mStream';

  @override
  String get ok => 'Aceptar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get info => 'Información';

  @override
  String get makeDefault => 'Establecer como predeterminado';

  @override
  String get goBack => 'Volver';

  @override
  String get play => 'Reproducir';

  @override
  String get playAll => 'Reproducir todo';

  @override
  String get rename => 'Renombrar';

  @override
  String get create => 'Crear';

  @override
  String get copy => 'Copiar';

  @override
  String get done => 'Listo';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get attributionsTitle => 'Atribuciones';

  @override
  String get attributionsSectionLicense => 'Licencia';

  @override
  String get attributionsSectionShaders => 'Shaders del visualizador';

  @override
  String get attributionsSectionLibraries => 'Bibliotecas nativas';

  @override
  String get attributionsSectionEverythingElse => 'Todo lo demás';

  @override
  String get attributionsLicenseBody =>
      'Software libre bajo la GNU General Public License v3.0. Puedes usarlo, estudiarlo, compartirlo y modificarlo bajo esos términos.';

  @override
  String get attributionsPackages => 'Licencias de paquetes de código abierto';

  @override
  String get attributionsPackagesSubtitle =>
      'Textos completos de licencia de todos los paquetes Flutter/Dart incluidos.';

  @override
  String get manageServersTitle => 'Gestionar servidores';

  @override
  String get manageServerInfo => 'Información del servidor';

  @override
  String get manageServerDownloadFolder => 'Carpeta de descargas:';

  @override
  String get manageServerCopyPath => 'Copiar ruta de descarga';

  @override
  String get manageServerPathCopied => 'Ruta copiada al portapapeles';

  @override
  String get confirmRemoveServerTitle => 'Confirmar eliminación del servidor';

  @override
  String get removeSyncedFiles =>
      '¿Eliminar los archivos sincronizados del dispositivo?';

  @override
  String get playlistsTitle => 'Listas de reproducción';

  @override
  String get playlistsNew => 'Nueva lista de reproducción';

  @override
  String get playlistsEmptyTitle => 'Aún no hay listas de reproducción';

  @override
  String get playlistsEmptyBody =>
      'Crea una con el botón Nueva lista de reproducción y luego mantén pulsada una canción de la cola y elige Añadir a lista de reproducción.';

  @override
  String get playlistNameHint => 'Nombre';

  @override
  String get playlistsRename => 'Renombrar lista de reproducción';

  @override
  String get playlistFallbackTitle => 'Lista de reproducción';

  @override
  String get playlistEmptyDetail =>
      'La lista de reproducción está vacía.\nAñade pistas desde la cola.';

  @override
  String get shareEmptyTitle => 'Cola vacía';

  @override
  String get shareEmptyBody => 'Añade canciones a la cola antes de compartir.';

  @override
  String get shareBlockedTitle => 'No se puede compartir esta cola';

  @override
  String get shareLocalOnlyBody =>
      'La cola contiene canciones que solo están en este dispositivo (en ningún servidor). Compartir solo funciona cuando todas las canciones de la cola provienen de un único servidor.';

  @override
  String shareMultiServerBody(int count, String names) {
    return 'La cola mezcla canciones de $count servidores ($names). Compartir solo funciona cuando todas las canciones provienen de un único servidor.';
  }

  @override
  String shareServerGoneBody(String name) {
    return 'El servidor \"$name\" ya no está en tu lista de servidores. Vuelve a añadirlo para compartir su cola.';
  }

  @override
  String get shareTitle => 'Compartir lista de reproducción';

  @override
  String shareSongCount(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0 de $url';
  }

  @override
  String get shareLinkExpires => 'El enlace caduca';

  @override
  String get shareExpireNever => 'Nunca';

  @override
  String get shareExpire1Day => 'Tras 1 día';

  @override
  String get shareExpire7Days => 'Tras 7 días';

  @override
  String get shareExpire30Days => 'Tras 30 días';

  @override
  String get shareAction => 'Compartir';

  @override
  String get shareDoneTitle => 'Lista de reproducción compartida';

  @override
  String get shareDoneBody =>
      'Cualquiera con este enlace puede reproducir la cola:';

  @override
  String get save => 'Guardar';

  @override
  String get start => 'Iniciar';

  @override
  String get addServerTitle => 'Añadir servidor';

  @override
  String get editServerTitle => 'Editar servidor';

  @override
  String get fieldServerUrl => 'URL del servidor';

  @override
  String get fieldPublicAccess => 'Acceso público';

  @override
  String get publicAccessSubtitle =>
      'El servidor es de acceso público — no se necesita usuario ni contraseña.';

  @override
  String get fieldUsername => 'Usuario';

  @override
  String get fieldPassword => 'Contraseña';

  @override
  String get fieldPasswordShow => 'Mostrar contraseña';

  @override
  String get fieldPasswordHide => 'Ocultar contraseña';

  @override
  String get fieldSdCard => 'Descargar a la tarjeta SD';

  @override
  String get sdCardSubtitle =>
      'Guarda la música descargada en la tarjeta SD extraíble en lugar del almacenamiento interno.';

  @override
  String get testConnectionButton => 'Probar conexión';

  @override
  String get testing => 'Probando…';

  @override
  String get connecting => 'Conectando…';

  @override
  String get validatorUrlNeeded => 'Se necesita la URL del servidor';

  @override
  String get validatorUrlParse => 'No se puede analizar la URL';

  @override
  String get testEnterUrl => 'Primero introduce la URL de un servidor.';

  @override
  String get testParseUrl => 'No se pudo analizar la URL.';

  @override
  String get testTimedOut => 'Se agotó el tiempo de conexión.';

  @override
  String get connectionSuccessful => '¡Conexión correcta!';

  @override
  String get couldNotReachServer =>
      'No se pudo contactar con el servidor. Si requiere inicio de sesión, desactiva \"Acceso público\" y añade las credenciales.';

  @override
  String get failedToLogin => 'Error al iniciar sesión';

  @override
  String testConnected(String version) {
    return 'Conectado — mStream v$version';
  }

  @override
  String testConnectFailed(String error) {
    return 'No se pudo conectar: $error';
  }

  @override
  String get sleepTimerTitle => 'Temporizador de apagado';

  @override
  String get sleepTimerHint =>
      'Elige una duración tras la cual pausar la reproducción.';

  @override
  String get sleepTimerCustom => 'Personalizado';

  @override
  String get sleepTimerCustomHint => 'minutos (1–600)';

  @override
  String get sleepTimerCancel => 'Cancelar temporizador';

  @override
  String get sleepTimerInvalid => 'Introduce un número entre 1 y 600 minutos';

  @override
  String sleepTimerPausesIn(String time) {
    return 'Se pausa en $time';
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
      other: 'Temporizador de apagado configurado para $minutes minutos',
      one: 'Temporizador de apagado configurado para 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Añadir';

  @override
  String get autoDjTitle => 'Auto DJ';

  @override
  String autoDjSongsPerFetchValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String autoDjBpmTolerance(int bpm) {
    return '± $bpm BPM';
  }

  @override
  String get autoDjHarmonicTitle => 'Mezcla armónica';

  @override
  String get autoDjHarmonicHint =>
      'Siguiente canción en una tonalidad compatible';

  @override
  String get autoDjDurationRange => 'Duración';

  @override
  String get autoDjMoodTitle => 'Filtros inteligentes';

  @override
  String get autoDjGenreLoadError => 'No se pudieron cargar los géneros';

  @override
  String get download => 'Descargar';

  @override
  String get addAll => 'Añadir todo';

  @override
  String get browserMoreActions => 'Más acciones';

  @override
  String get browserConfirmDeletePlaylist =>
      'Confirmar eliminación de la lista de reproducción';

  @override
  String get browserDeleteFromPhone => 'Eliminar de este teléfono';

  @override
  String browserDeleteConfirm(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get browserDeleteFileBody =>
      'El archivo se eliminará de este teléfono.';

  @override
  String get browserDeleteFolderBody =>
      'La carpeta se eliminará de este teléfono, con todo lo que contiene.';

  @override
  String get browserSearchHint => 'Buscar en la base de datos';

  @override
  String get searchCategoriesTooltip => 'Qué buscar';

  @override
  String get searchCategoriesHeader => 'Buscar en';

  @override
  String get searchCategoryArtists => 'Artistas';

  @override
  String get searchCategoryAlbums => 'Álbumes';

  @override
  String get searchCategorySongs => 'Canciones';

  @override
  String get searchCategoryFiles => 'Archivos';

  @override
  String get searchCategoryLyrics => 'Letras';

  @override
  String searchSubheaderResults(String term) {
    return 'Resultados de “$term”';
  }

  @override
  String searchSubheaderCategories(String categories) {
    return 'Buscando en: $categories';
  }

  @override
  String browserDownloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas iniciadas',
      one: '1 descarga iniciada',
    );
    return '$_temp0';
  }

  @override
  String browserSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones añadidas a la cola',
      one: '1 canción añadida a la cola',
    );
    return '$_temp0';
  }

  @override
  String get tabBrowser => 'Explorador';

  @override
  String get tabQueue => 'Cola';

  @override
  String get drawerTagline => 'Streaming de música personal';

  @override
  String get mainFailedToConnect => 'Error al conectar con el servidor';

  @override
  String get mainQueueEmpty => 'La cola está vacía';

  @override
  String get queueEmptyDjHint =>
      'Auto DJ está activado y necesita una primera canción.';

  @override
  String get queueEmptyDjRandom => 'Canción al azar';

  @override
  String get queueEmptyDjChoose => 'Elegir una canción';

  @override
  String get mainClearQueue => 'Vaciar la cola';

  @override
  String get mainSync => 'Sincronizar';

  @override
  String mainQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String get autoDjEnabled => 'Auto DJ activado';

  @override
  String get autoDjDisabled => 'Auto DJ desactivado';

  @override
  String autoDjEnabledFor(String url) {
    return 'Auto DJ activado para $url';
  }

  @override
  String get addToPlaylistTitle => 'Añadir a lista de reproducción';

  @override
  String get addToPlaylistEmpty =>
      'Aún no hay listas de reproducción — toca + para crear una.';

  @override
  String addedToPlaylist(String name) {
    return 'Añadido a $name';
  }

  @override
  String get testConnectedSignedIn =>
      'Conectado — sesión iniciada correctamente.';

  @override
  String get testSignInFailed =>
      'Se contactó con el servidor, pero el inicio de sesión falló — comprueba tu usuario y contraseña.';

  @override
  String get browserFileExplorer => 'Explorador de archivos';

  @override
  String get browserLocalFiles => 'Archivos locales';

  @override
  String get browserPlaylists => 'Listas de reproducción';

  @override
  String get browserAlbums => 'Álbumes';

  @override
  String get browserArtists => 'Artistas';

  @override
  String get browserGenres => 'Géneros';

  @override
  String get genreSourceTags => 'Etiquetas';

  @override
  String get genreSourceGenerated => 'Generados';

  @override
  String get genreSourceBoth => 'Ambos';

  @override
  String get genreSourceMixed => 'Mixto';

  @override
  String get genreSourceLabel => 'Origen de los géneros';

  @override
  String get moodFilters => 'Filtros';

  @override
  String get moodValenceGroup => 'Alegre, neutral o triste';

  @override
  String get moodEnergyGroup => 'Relajado, neutral o agresivo';

  @override
  String get moodVoiceGroup => 'Instrumental o vocal';

  @override
  String get moodTagsGroup => 'Etiquetas';

  @override
  String get moodHappy => 'Alegre';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodSad => 'Triste';

  @override
  String get moodRelaxed => 'Relajado';

  @override
  String get moodAggressive => 'Agresivo';

  @override
  String get moodInstrumental => 'Instrumental';

  @override
  String get moodVocals => 'Vocal';

  @override
  String get moodAcoustic => 'Acústico';

  @override
  String get moodParty => 'Fiesta';

  @override
  String get moodDanceable => 'Bailable';

  @override
  String get moodStrict => 'Estricto';

  @override
  String get moodStandard => 'Estándar';

  @override
  String get moodLoose => 'Flexible';

  @override
  String get moodStrictnessGroup => 'Estricto, estándar o flexible';

  @override
  String get moodSort => 'Ordenar';

  @override
  String get moodSortRating => 'Valoración';

  @override
  String get moodSortNewest => 'Más recientes';

  @override
  String get moodSortMatch => 'Coincidencia';

  @override
  String get browserRecent => 'Recientes';

  @override
  String get browserRated => 'Valoradas';

  @override
  String get browserSectionLibrary => 'Biblioteca';

  @override
  String get browserSectionListen => 'Escuchar';

  @override
  String get browserSectionNetwork => 'Red';

  @override
  String get browserSectionServer => 'Servidor';

  @override
  String get browserFederation => 'Federación';

  @override
  String get browserAutoDjOn => 'Activado';

  @override
  String get browserAutoDjOff => 'Desactivado';

  @override
  String browserSharedLibraries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bibliotecas compartidas',
      one: '1 biblioteca compartida',
    );
    return '$_temp0';
  }

  @override
  String get browserSearch => 'Buscar';

  @override
  String get browserWelcomeTitle => 'Bienvenido a mStream';

  @override
  String get browserWelcomeSubtitle => 'Toca aquí para añadir un servidor';

  @override
  String get settingsVisualizerKnobs => 'Deslizadores de ajuste';

  @override
  String get settingsVisualizerKnobsSubtitle => 'Solo ShaderToy';

  @override
  String get visualizerTuningTitle => 'Ajuste';

  @override
  String get close => 'Cerrar';

  @override
  String get migMoveStopped =>
      'Traslado detenido — no hay espacio suficiente o la ubicación no está disponible.';

  @override
  String get migMoveComplete => 'Traslado completado';

  @override
  String migMoveCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Traslado completado — $count archivos omitidos (no compatibles en el destino)',
      one:
          'Traslado completado — 1 archivo omitido (no compatible en el destino)',
    );
    return '$_temp0';
  }

  @override
  String migMoving(String progress) {
    return 'Trasladando descargas… $progress — mantén la aplicación abierta';
  }

  @override
  String get migRetry => 'Reintentar';

  @override
  String get queueDownloadAll => 'Descargar todo';

  @override
  String queueDownloadAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se descargarán $count pistas para reproducción sin conexión.',
      one: 'Se descargará 1 pista para reproducción sin conexión.',
    );
    return '$_temp0';
  }

  @override
  String get mainMore => 'Más';

  @override
  String get commonOn => 'Activado';

  @override
  String get commonOff => 'Desactivado';

  @override
  String get settingsCastQualitySubtitle4k =>
      'Necesita un Chromecast 4K; máxima carga para el teléfono';

  @override
  String get eqCasting =>
      'El ecualizador ajusta el audio en este dispositivo, así que no está disponible mientras se transmite. Desconecta para usarlo.';

  @override
  String get browserNothingToDownload =>
      'No hay nada que descargar en esta lista';

  @override
  String get browserDownloadAllTitle => 'Descargar todo';

  @override
  String browserDownloadAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se descargarán $count archivos.',
      one: 'Se descargará 1 archivo.',
    );
    return '$_temp0';
  }

  @override
  String get browserCloseSearch => 'Cerrar búsqueda';

  @override
  String get browserSearchThisList => 'Buscar en esta lista';

  @override
  String get browserSearchList => 'Buscar en la lista';

  @override
  String browserNoMatches(String query) {
    return 'Sin coincidencias para \"$query\"';
  }

  @override
  String get clear => 'Borrar';

  @override
  String get dlLocationUnavailable => 'Ubicación de descarga no disponible';

  @override
  String get dlLocationUnavailableServer =>
      'Ubicación de descarga no disponible para este servidor.';

  @override
  String get dlFailed => 'Una descarga falló — comprueba tu conexión.';

  @override
  String get dlFatSkip =>
      'Algunas pistas no se pueden guardar en esta tarjeta — sus nombres no son compatibles. En su lugar se transmiten.';

  @override
  String get dlServerGone => 'Ese servidor ya no está configurado.';

  @override
  String get dlStorageUnavailable =>
      'Ubicación de almacenamiento no disponible — vuelve a conectar la tarjeta SD o cambia la ubicación de almacenamiento de este servidor en Editar servidor.';

  @override
  String get dlCouldNotStart =>
      'No se pudo iniciar la descarga — almacenamiento no disponible.';

  @override
  String get storageLocationLabel => 'Ubicación de almacenamiento';

  @override
  String get storageAppLocal => 'Local de la app';

  @override
  String get storagePermanent => 'Permanente';

  @override
  String get storageSdCard => 'Tarjeta SD';

  @override
  String get storageSdSwitchTitle => 'Guardar en la tarjeta SD';

  @override
  String get storageSdSwitchSubtitle =>
      'Se guarda en la carpeta de la app en la tarjeta SD — no requiere permisos, pero se elimina al desinstalar la app.';

  @override
  String get storageHelpAppLocal =>
      'Guardado dentro de la aplicación. Se elimina al desinstalar o borrar los datos de la app.';

  @override
  String get storageHelpPermanent =>
      'Guardado en una carpeta que elijas. Se conserva al desinstalar la aplicación. Requiere \"Acceso a todos los archivos\".';

  @override
  String get storageHelpSdCard =>
      'Guardado en una carpeta de la tarjeta SD que elijas. Puede dejar de estar disponible si se retira la tarjeta. Algunos dispositivos no permiten que las apps escriban en tarjetas SD — si la selección de carpeta sigue fallando, usa Permanente o Local de la app.';

  @override
  String get mirrorRootLabel => 'Carpeta de copia local (opcional)';

  @override
  String get mirrorRootHelp =>
      'Una carpeta que ya contiene una copia de esta biblioteca, sincronizada por otra herramienta (Syncthing, rclone, un NAS). Los archivos encontrados allí se reproducen desde el disco. La app nunca escribe en ella.';

  @override
  String get libraryCopyTitle => 'Copia de la biblioteca';

  @override
  String get libraryCopyKeepSection =>
      'Mantener una copia completa en este dispositivo';

  @override
  String get libraryCopyKeepHelp =>
      'Cada pista se descarga en calidad original y se mantiene sincronizada: llegan los archivos nuevos, se reemplazan los modificados y los eliminados en el servidor pasan un tiempo a una carpeta de papelera.';

  @override
  String get libraryCopyUnsupported =>
      'Este servidor no ofrece sincronización de biblioteca. Necesita mStream 6.27 o más reciente.';

  @override
  String get libraryCopyNoLibraries =>
      'Aún no se han detectado bibliotecas: abre el servidor una vez y vuelve.';

  @override
  String get libraryCopyNeverSynced => 'Todavía no sincronizado';

  @override
  String libraryCopyStatus(String when, int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files archivos',
      one: '$files archivo',
    );
    return 'Última sincronización $when · $_temp0 · $size';
  }

  @override
  String libraryCopySyncing(int done, int total) {
    return 'Sincronizando… $done de $total';
  }

  @override
  String get libraryCopyPreparing => 'Comprobando el servidor…';

  @override
  String get libraryCopyWaitingServer =>
      'Esperando a que el servidor convierta algunos archivos';

  @override
  String get libraryCopySyncNow => 'Sincronizar ahora';

  @override
  String libraryCopyFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n archivos fallaron',
      one: '$n archivo falló',
    );
    return '$_temp0';
  }

  @override
  String get libraryCopyFailedTitle => 'Archivos fallidos';

  @override
  String libraryCopyLastRunError(String error) {
    return 'La última sincronización falló: $error';
  }

  @override
  String get libraryCopyRetention =>
      'Conservar los archivos eliminados durante';

  @override
  String libraryCopyRetentionDays(int n) {
    return '$n días';
  }

  @override
  String get libraryCopyRetentionForever => 'Para siempre';

  @override
  String get libraryCopyWifiOnly => 'Solo con Wi-Fi';

  @override
  String get libraryCopyDesktopNote =>
      'Se sincroniza mientras la app está abierta.';

  @override
  String get offlineBrowseUnavailable =>
      'Aún no hay índice de la biblioteca: sincroniza una vez mientras el servidor esté disponible.';

  @override
  String get offlineChip => 'Copia sin conexión';

  @override
  String get storageChooseFolder => 'Elegir carpeta';

  @override
  String get storageNoFolderChosen => 'Aún no se ha elegido ninguna carpeta';

  @override
  String get storageDownloadFolderLabel => 'Carpeta de descargas';

  @override
  String get storageDownloadFolderHint => 'nombre de la carpeta';

  @override
  String get storageBrowse => 'Examinar';

  @override
  String get storageDownloadFolderHelp =>
      'Los archivos se descargan en un directorio \'media/<carpeta>\' de este dispositivo. Reutilizar la carpeta de un servidor anterior conserva sus canciones descargadas al volver a añadir un servidor perdido.';

  @override
  String get storageNoStorageAvailable => 'No hay almacenamiento disponible';

  @override
  String get storageNoDownloadFolders =>
      'No se encontraron carpetas de descarga existentes';

  @override
  String get storageExistingFolders => 'Carpetas de descarga existentes';

  @override
  String storageItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get storageAllFilesAccess =>
      'Concede \"Acceso a todos los archivos\" para almacenar las descargas de forma permanente y luego vuelve a elegir el modo.';

  @override
  String get storageSettings => 'Ajustes';

  @override
  String get storageNoVolume =>
      'No se pudo localizar un volumen de almacenamiento';

  @override
  String get storageNotWritable =>
      'Esa carpeta no admite escritura — elige otra.';

  @override
  String get storageNewFolder => 'Nueva carpeta';

  @override
  String get storageFolderNameHint => 'Nombre de la carpeta';

  @override
  String get storageCouldNotCreateFolder => 'No se pudo crear la carpeta';

  @override
  String get storageNoSubfolders => 'No hay subcarpetas aquí';

  @override
  String get storageUseThisFolder => 'Usar esta carpeta';

  @override
  String get storageMovedToNewFolder =>
      'Se trasladaron los archivos descargados a la nueva carpeta.';

  @override
  String get storageMoveAlreadyRunning =>
      'Ya hay un traslado en curso — deja que termine primero.';

  @override
  String get storageMigrateTitle => 'Volumen de almacenamiento distinto';

  @override
  String storageMigrateBody(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Los $count archivos descargados de este servidor ($size) están en un volumen de almacenamiento distinto al de la nueva ubicación. Elige qué hacer:',
      one:
          'El archivo descargado de este servidor ($size) está en un volumen de almacenamiento distinto al de la nueva ubicación. Elige qué hacer:',
    );
    return '$_temp0';
  }

  @override
  String storageMigrateNoSpace(String free) {
    return 'No hay espacio libre suficiente en el destino ($free libres). Un traslado podría interrumpirse a medio camino — libera espacio primero.';
  }

  @override
  String get storageMigrateMove => 'Trasladarlos';

  @override
  String get storageMigrateMoveBody =>
      'Copia a la nueva ubicación en segundo plano, eliminando cada copia antigua a medida que avanza. Mantén la aplicación abierta hasta que termine.';

  @override
  String get storageMigrateLeave => 'Dejarlos';

  @override
  String get storageMigrateLeaveBody =>
      'Cambia ahora; las descargas antiguas se quedan donde están y se vuelven a descargar en la nueva ubicación.';

  @override
  String get storageMigrateDelete => 'Eliminar descargas antiguas';

  @override
  String get storageMigrateDeleteBody =>
      'Cambia ahora y elimina los archivos antiguos; se volverán a descargar en la nueva ubicación.';

  @override
  String get storageMovingBackground =>
      'Trasladando tus descargas en segundo plano — mantén la aplicación abierta.';

  @override
  String get storageChooseFolderFirst =>
      'Primero elige una carpeta de descargas.';

  @override
  String get storageChooseSdFolderFirst =>
      'Primero elige una carpeta en la tarjeta SD. Si se rechazan todas las carpetas, puede que tu dispositivo no permita que las apps escriban en la tarjeta — usa Permanente o Local de la app en su lugar.';

  @override
  String get castPlayOn => 'Reproducir en';

  @override
  String get castPlayOnTooltip => 'Reproducir en…';

  @override
  String get castSearching => 'Buscando dispositivos de Cast…';

  @override
  String get castNotSeeing =>
      '¿No ves tu dispositivo? Asegúrate de que esté en la misma red Wi-Fi.';

  @override
  String get castVisualizer => 'Transmitir el visualizador';

  @override
  String get castVisualizerSubtitle => 'Solo Chromecast';

  @override
  String get castThisDevice => 'Este dispositivo';

  @override
  String get visualizerNoKnobs => 'Este shader no tiene deslizadores.';

  @override
  String get nowPlaying => 'Reproduciendo ahora';

  @override
  String get settingsPlayerLayout => 'Diseño de Reproduciendo ahora';

  @override
  String get playerLayoutSmall => 'Pequeño';

  @override
  String get playerLayoutMedium => 'Mediano';

  @override
  String get playerLayoutLarge => 'Grande';

  @override
  String get playerLayoutXl => 'XL';

  @override
  String get queueNothingToDownloadEmpty =>
      'La cola está vacía — no hay nada que descargar';

  @override
  String get queueNothingToDownloadSaved =>
      'No hay nada que descargar — las pistas ya están guardadas';

  @override
  String get settingsAccentColor => 'Color de acento';

  @override
  String get accentThemeDefault => 'Predeterminado del tema';

  @override
  String get accentCustom => 'Personalizado';

  @override
  String get lanOnYourNetwork => 'Servidores en tu red local';

  @override
  String get lanSearching => 'Buscando servidores…';

  @override
  String get lanRefresh => 'Actualizar';

  @override
  String lanServerVersion(String version) {
    return 'mStream v$version';
  }

  @override
  String lanLoginTitle(String name) {
    return 'Inicia sesión en $name';
  }

  @override
  String get lanUnreachable =>
      'No se pudo contactar con este servidor en la red.';

  @override
  String get lanNoCode =>
      'Conexión rápida está activada en este servidor, pero no compartió un código de emparejamiento. Inicia sesión como administrador o pide al operador que active el uso compartido del código.';

  @override
  String get settingsResumeQueue => 'Reanudar la cola al iniciar';

  @override
  String get settingsOfflineQueue => 'Descargar la cola';

  @override
  String get settingsOfflineQueueSubtitle =>
      'La reproducción sigue aunque se pierda la conexión.';

  @override
  String get settingsOfflineQueueWifiOnly => 'Solo con Wi-Fi';

  @override
  String get settingsAutoDownloadCap => 'Límite de descarga';

  @override
  String get settingsAutoDownloadCapUnlimited => 'Sin límite';

  @override
  String get settingsAutoDownloadCapField => 'Canciones';

  @override
  String get settingsAutoDownloadCapDialogBody =>
      'Cuántas canciones mantener descargadas, contando desde la que suena. Las anteriores que queden fuera se eliminan al llegar otras nuevas.';

  @override
  String get downloadWaitingWifi => 'Esperando Wi-Fi';

  @override
  String get settingsRatingHalf => 'Valoraciones de media estrella';

  @override
  String get settingsRatingHalfSubtitle => 'Mantén pulsada una estrella';

  @override
  String get ratingTitle => 'Valorar';

  @override
  String get ratingFailed => 'No se pudo guardar la valoración';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsEnable => 'Activar registro';

  @override
  String get diagnosticsHint =>
      'Los registros se quedan en tu dispositivo. Los tokens se ocultan antes de copiar o compartir.';

  @override
  String get diagnosticsVerbose => 'Registro detallado';

  @override
  String get diagnosticsVerboseHint =>
      'Registra también eventos muy frecuentes, como los cambios de foco de la app. Solo hace falta al diagnosticar un problema de reproducción.';

  @override
  String get diagnosticsCopy => 'Copiar';

  @override
  String get diagnosticsShare => 'Compartir';

  @override
  String get diagnosticsClear => 'Borrar';

  @override
  String get diagnosticsCopied => 'Registros copiados al portapapeles';

  @override
  String get diagnosticsEmpty => 'Aún no hay registros';

  @override
  String get storageAppExternal => 'Externo de la app';

  @override
  String get storageAppSdCard => 'Tarjeta SD de la app';

  @override
  String get selfSignedTitle => 'Permitir certificado autofirmado';

  @override
  String get selfSignedSubtitle =>
      'Omite la validación TLS de este servidor. Actívalo solo en una red de confianza.';

  @override
  String get importedShadersTitle => 'Shaders importados';

  @override
  String get importedShadersRescan => 'Volver a escanear la carpeta';

  @override
  String get importedShadersDropHint =>
      'Coloca archivos .glsl en esta carpeta y luego pulsa Volver a escanear:';

  @override
  String get importedShadersCopyPath => 'Copiar ruta';

  @override
  String get importedShadersReachableHint =>
      'Accesible por USB. Se elimina al desinstalar mStream.';

  @override
  String get importedShadersRemove => 'Eliminar';

  @override
  String get importedShadersEmptyTitle => 'Aún no hay shaders';

  @override
  String get importedShadersEmptyBody =>
      'Copia archivos .glsl al estilo Shadertoy en la carpeta de arriba y luego toca Volver a escanear.';

  @override
  String get importedShadersInvalid =>
      'Puede que no funcione: sin mainImage ni main';

  @override
  String get importedShadersImportDownloads => 'Importar .glsl desde Descargas';

  @override
  String importedShadersDownloadsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shaders importados',
      one: '$count shader importado',
    );
    return '$_temp0';
  }

  @override
  String get importedShadersDownloadsNone =>
      'No hay archivos .glsl nuevos en Descargas';

  @override
  String get importedShadersDownloadsNoPermission =>
      'Se necesita el permiso de almacenamiento para leer Descargas';

  @override
  String get addServerTabUrl => 'URL del servidor';

  @override
  String get addServerTabQuickConnect => 'Conexión rápida';

  @override
  String get irohPairingHeader => 'Conectar con un código de emparejamiento';

  @override
  String get irohPairingBody =>
      'Activa \"Remote Access\" (acceso remoto) en el servidor y luego pega su código de emparejamiento o escanea el QR.';

  @override
  String get irohPairingCodeLabel => 'Código de emparejamiento';

  @override
  String get irohPairingCodeHint =>
      'Pega el código del panel Remote Access del servidor';

  @override
  String get irohShowPairingCode => 'Mostrar código de emparejamiento';

  @override
  String get irohQrBody =>
      'Escanéalo con la app de mStream en otro dispositivo para conectarlo a este servidor, o copia el código y pégalo allí.';

  @override
  String get irohQrCaution =>
      'Cualquiera con este código puede conectarse a tu servidor.';

  @override
  String get irohScanQr => 'Escanear QR';

  @override
  String get irohPaste => 'Pegar';

  @override
  String get irohTestConnection => 'Probar conexión';

  @override
  String get irohTesting => 'Probando…';

  @override
  String get irohScannerTitle => 'Escanear QR de emparejamiento';

  @override
  String get irohQrAndroidOnly =>
      'El escaneo de QR no está disponible en este dispositivo.';

  @override
  String get irohAndroidOnly =>
      'Conexión rápida no está disponible en este dispositivo.';

  @override
  String get irohCameraPermission =>
      'Se necesita el permiso de cámara para escanear un código.';

  @override
  String get irohPasteFirst =>
      'Primero pega o escanea un código de emparejamiento.';

  @override
  String get irohTestFirst => 'Primero prueba la conexión.';

  @override
  String get irohTestConnected => 'Conectado a través del túnel iroh';

  @override
  String irohTestConnectedVersion(String version) {
    return 'Conectado a través del túnel iroh — mStream v$version';
  }

  @override
  String get irohPathSuffixDirect => ' · directa';

  @override
  String get irohPathSuffixRelay => ' · vía relay';

  @override
  String get irohTunnelNoAnswer =>
      'The tunnel connected, but the server closed the request without answering. On the server, check the bind address and port mStream listens on (the tunnel reaches it at 127.0.0.1), then try again.';

  @override
  String get irohTunnelTimeout =>
      'El túnel se abrió, pero el servidor no respondió a tiempo.';

  @override
  String irohTunnelTestFailed(String error) {
    return 'Falló la prueba del túnel: $error';
  }

  @override
  String get irohSignInHeader => 'Iniciar sesión';

  @override
  String get irohSigningIn => 'Iniciando sesión…';

  @override
  String get irohSignInSave => 'Iniciar sesión y guardar';

  @override
  String get irohSignInTimeout => 'Se agotó el tiempo de inicio de sesión.';

  @override
  String irohSignInFailed(String error) {
    return 'Error al iniciar sesión: $error';
  }

  @override
  String irohSignInFailedHttp(int status) {
    return 'Error al iniciar sesión (HTTP $status). Comprueba tu usuario y contraseña.';
  }

  @override
  String get irohBannerConnecting => 'Conectando con el servidor…';

  @override
  String get irohBannerReconnecting => 'Reconectando con el servidor…';

  @override
  String get irohBannerDisconnected => 'Desconectado del servidor.';

  @override
  String get irohBannerRelay => 'Conectado vía relay — ruta más lenta.';

  @override
  String get irohBannerRepair =>
      'El emparejamiento del servidor cambió — vuelve a emparejar para reconectar.';

  @override
  String get irohRepairAction => 'Volver a emparejar';

  @override
  String get irohRetry => 'Reintentar';

  @override
  String get irohRepairTitle => 'Volver a emparejar el servidor';

  @override
  String get irohRepairBody =>
      'El código de emparejamiento de este servidor cambió (se renovó su secreto). Pega o escanea el nuevo código desde el panel Remote Access del servidor.';

  @override
  String get irohRepairFailed =>
      'No se pudo conectar con ese código — revísalo e inténtalo de nuevo.';

  @override
  String get irohPathDirect => 'Directa';

  @override
  String get irohPathRelay => 'Relay';

  @override
  String get irohCastUnavailable =>
      'La transmisión a dispositivos externos no está disponible con servidores P2P (iroh) — la reproducción se queda en este dispositivo.';

  @override
  String get irohShareUnavailable =>
      'Compartir no está disponible con servidores P2P (iroh) — no tienen una URL pública a la que enlazar.';

  @override
  String get discoverTitle => 'Más como esto';

  @override
  String get discoverPageTitle => 'Descubrir';

  @override
  String discoverPageWindowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageWindowAll => 'Todo';

  @override
  String discoverPageWidened(String window) {
    return 'No hay nada en los últimos $window, así que estas vienen de antes.';
  }

  @override
  String get discoverPageBasedOn => 'Basado en';

  @override
  String get discoverPageBasedOnLast => 'Basado en los últimos';

  @override
  String get discoverPageBasedOnAllTime => 'Periodo';

  @override
  String get discoverPageMoreOptions => 'Más opciones';

  @override
  String get discoverPageNewSeeds => 'Nuevas canciones base';

  @override
  String get discoverPageAlbumsLibrary => 'Álbumes de tu biblioteca';

  @override
  String discoverPageAlbumsPeer(String name) {
    return 'Álbumes de $name';
  }

  @override
  String get discoverPageAlbumsPeers => 'Álbumes de servidores conectados';

  @override
  String get discoverPageSongsLibrary => 'Canciones de tu biblioteca';

  @override
  String discoverPageSongsPeer(String name) {
    return 'Canciones de $name';
  }

  @override
  String get discoverPageSongsPeers => 'Canciones de servidores conectados';

  @override
  String get discoverPageLibraryNothing =>
      'Nada nuevo de tu biblioteca suena como estas canciones.';

  @override
  String get discoverPagePeersQuiet =>
      'Ahora mismo no hay nada de tus servidores conectados.';

  @override
  String get discoverPagePeersFailed =>
      'No se pudo contactar con tus servidores conectados.';

  @override
  String get discoverPageSaveAsPlaylist => 'Guardar como lista de reproducción';

  @override
  String get discoverPageBrowseLibrary => 'Explorar tu biblioteca';

  @override
  String get discoverPageAgoToday => 'hoy';

  @override
  String get discoverPageAgoYesterday => 'ayer';

  @override
  String discoverPageAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count meses',
      one: 'hace 1 mes',
    );
    return '$_temp0';
  }

  @override
  String discoverPageAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count años',
      one: 'hace 1 año',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageRandomTitle =>
      'Escucha unas cuantas canciones enteras y esta página aprenderá tu gusto';

  @override
  String get discoverPageRandomBody =>
      'Descubrir se basa en las canciones que escuchas hasta el final. Las saltadas nunca cuentan. Hasta que haya algunas, aquí tienes sugerencias en torno a una canción al azar de tu biblioteca.';

  @override
  String get discoverPageAnotherPick => 'Otra al azar';

  @override
  String get discoverPageChooseSong => 'Elegir una canción…';

  @override
  String get discoverPageError =>
      'No se pudo cargar Descubrir. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get discoverPageRetry => 'Reintentar';

  @override
  String get discoverPagePickedHeader => 'Elegidas para esta visita';

  @override
  String get discoverPageRandomHeader => 'Selección aleatoria';

  @override
  String get discoverPageDroppedHeader => 'Excluidas';

  @override
  String get discoverPageDroppedNote => 'actívala para recuperarla';

  @override
  String discoverPagePlayedTimes(int count) {
    return 'escuchada $count×';
  }

  @override
  String get discoverPageListenedTo => 'escuchada';

  @override
  String get discoverPageNotAnalyzed => 'aún sin analizar';

  @override
  String get discoverPageAddOwn => 'Añade la tuya';

  @override
  String get discoverPageAddOwnSub => 'una canción de la que quieras más';

  @override
  String get discoverPagePickSong => 'Elegir una canción…';

  @override
  String get discoverPagePickSongSub =>
      'busca en tu biblioteca o elige una al azar';

  @override
  String discoverPageUseThese(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usar estas $count',
      one: 'Usar esta 1',
    );
    return '$_temp0';
  }

  @override
  String get discoverMatchedBySound => 'Coincidencias por sonido';

  @override
  String get discoverSimilarTracks => 'Pistas similares';

  @override
  String get discoverSimilarArtists => 'Artistas similares';

  @override
  String get discoverFromNetwork => 'De la red';

  @override
  String get discoverFromPeers => 'De tus pares';

  @override
  String get discoverQueueAll => 'Añadir todo a la cola';

  @override
  String get discoverNewArtistsOnly => 'Solo artistas nuevos';

  @override
  String get discoverNotAnalyzed =>
      'Esta canción aún no se ha analizado — las canciones similares aparecerán cuando el análisis de descubrimiento la procese.';

  @override
  String get discoverScanPendingTitle => 'Aún no hay nada analizado';

  @override
  String get discoverScanPendingBody =>
      'Este servidor tiene el descubrimiento activado, pero todavía no ha analizado ninguna canción. Las canciones similares aparecerán cuando el análisis de descubrimiento se haya ejecutado.';

  @override
  String get discoverCheckAgain => 'Comprobar de nuevo';

  @override
  String get discoverTurnedOff =>
      'El descubrimiento se ha desactivado en este servidor.';

  @override
  String get pathScanPending =>
      'Este servidor todavía no ha analizado ninguna canción, así que no hay nada por lo que trazar un camino. Funcionará cuando el análisis de descubrimiento se haya ejecutado.';

  @override
  String get discoverNothingFound => 'No se encontraron coincidencias.';

  @override
  String get discoverNoSeed =>
      'Reproduce una canción para descubrir música similar.';

  @override
  String get discoverLeadCopied => 'Copiado — ¡ve a buscarla!';

  @override
  String get discoverOpenMusicBrainz => 'Abrir en MusicBrainz';

  @override
  String get discoverNetworkWarmingUp =>
      'Aún no hay datos de la red — las bibliotecas de los pares se descargan en segundo plano cuando se detectan otros servidores.';

  @override
  String get discoverNetworkNothingNew =>
      'Nada nuevo para esta canción — la red no tiene coincidencias desconocidas.';

  @override
  String get discoverPeersUnreachable =>
      'Tus pares no respondieron — puede que estén desconectados ahora mismo.';

  @override
  String get discoverPeersNothingNew =>
      'Nada nuevo para esta canción en los servidores de tus pares.';

  @override
  String get autoDjSonicTitle => 'Similitud sonora';

  @override
  String get autoDjSonicSeedLabel => 'Canción semilla';

  @override
  String get autoDjSonicSeedNone =>
      'Sin semilla — la canción en reproducción ancla la sesión.';

  @override
  String get autoDjSonicSeedBanner =>
      'Elige la canción semilla — toca una pista en cualquier parte de la biblioteca';

  @override
  String get autoDjSonicSeedSearchHint => 'Buscar una canción…';

  @override
  String get autoDjSonicSeedRandom => 'Canción aleatoria';

  @override
  String get autoDjSonicSeedRemove => 'Quitar canción semilla';

  @override
  String get autoDjSonicSeedFailed => 'No se pudo obtener una canción';

  @override
  String get autoDjSeedNoMatch => 'Ninguna canción coincide con tus filtros';

  @override
  String get discoverFindSimilar => 'Buscar similares';

  @override
  String get discoverStartSession => 'Iniciar una sesión sonora';

  @override
  String get discoverStartSessionSubtitle =>
      'Música sin fin que suena como esta — reemplaza tu cola.';

  @override
  String get discoverStartSessionSubtitleRandom =>
      'Música sin fin desde una canción inicial aleatoria — reemplaza tu cola.';

  @override
  String get discoverSessionStarted =>
      'Sesión sonora iniciada — Auto DJ activado.';

  @override
  String get autoDjSonicAnchorRolling => 'Seguir el ambiente';

  @override
  String get autoDjSonicAnchorLocked => 'Mantener la semilla';

  @override
  String get autoDjSonicAnchorRollingHint =>
      'Cada canción sigue el sonido reciente de la sesión — puede evolucionar poco a poco.';

  @override
  String get autoDjSonicAnchorLockedHint =>
      'Cada canción se mantiene cerca de la canción semilla durante toda la sesión.';

  @override
  String get trackAddToPlaylist => 'Añadir a lista de reproducción';

  @override
  String get trackAddToPlaylistFailed =>
      'No se pudo añadir a la lista de reproducción.';

  @override
  String get discoverPlayPathTo => 'Reproducir un camino hacia…';

  @override
  String get pathScreenTitle => 'Camino sonoro';

  @override
  String get pathStartNotAnalyzed =>
      'La canción inicial aún no se ha analizado — espera al análisis de descubrimiento o elige otra.';

  @override
  String get pathEndNotAnalyzed =>
      'La canción de destino aún no se ha analizado — espera al análisis de descubrimiento o elige otra.';

  @override
  String get pathStartSong => 'Canción inicial';

  @override
  String get pathEndSong => 'Canción final';

  @override
  String get pathLength => 'Longitud';

  @override
  String get pathRegenerate => 'Regenerar';

  @override
  String get pathSaveAsPlaylist => 'Guardar como lista de reproducción';

  @override
  String get pathSetupHint =>
      'Elige una canción de inicio y una de destino — el viaje entre ellas se completa solo.';

  @override
  String get pathNotSet => 'Sin elegir';

  @override
  String get pathUsePlaying => 'Usar la canción actual';

  @override
  String get pathSearchSong => 'Buscar';

  @override
  String get pathBrowseLibrary => 'Explorar biblioteca';

  @override
  String get pathBuild => 'Crear el viaje';

  @override
  String get pathStartOver => 'Empezar de nuevo';

  @override
  String get pathPickBannerStart =>
      'Elige la canción de inicio — toca una pista en cualquier parte de la biblioteca';

  @override
  String get pathPickBannerEnd =>
      'Elige la canción de destino — toca una pista en cualquier parte de la biblioteca';

  @override
  String get pathNothingPlaying => 'No se está reproduciendo nada';

  @override
  String pathPickOnServer(String server) {
    return 'Elige una pista en $server';
  }

  @override
  String get welcomeTranslationNote =>
      'Este idioma se tradujo automáticamente y puede sonar raro.';

  @override
  String get welcomeTranslationCta => 'Ayuda a traducir mStream';

  @override
  String get setupTitle => 'Configuración rápida';

  @override
  String get setupSkip => 'Omitir';

  @override
  String get setupNext => 'Siguiente';

  @override
  String get setupFinish => 'Finalizar';

  @override
  String get setupBack => 'Atrás';

  @override
  String get setupAccentTitle => 'Elige tu color';

  @override
  String get setupAccentBody =>
      'El color de acento resalta botones, deslizadores y los controles del reproductor. Toca uno para probarlo.';

  @override
  String get setupPlaybackTitle => 'Cuando tocas una canción';

  @override
  String get setupOfflineTitle => 'Mantén tu cola disponible sin conexión';

  @override
  String get realAudioNoMic => 'mStream nunca usa tu micrófono.';

  @override
  String get playlistEmpty => 'La lista de reproducción está vacía';

  @override
  String get trackRating => 'Valoración';

  @override
  String albumDiscNumber(int n) {
    return 'Disco $n';
  }

  @override
  String get autoDjStartPickBanner =>
      'Elige la primera canción — toca una pista en cualquier parte de la biblioteca';

  @override
  String get autoDjStartAskShort => 'Preguntar';

  @override
  String serverVersionLabel(String version) {
    return 'Servidor v$version';
  }

  @override
  String get serverVersionUnknown => 'Versión del servidor desconocida';

  @override
  String get serverUpdateUrgent => 'Actualiza tu servidor';

  @override
  String get serverUpdateAvailable => 'Actualización de servidor disponible';

  @override
  String serverTooOldWarning(String version) {
    return 'Este servidor es la v$version. Algunas funciones requieren la v5.5 o posterior y no estarán disponibles.';
  }

  @override
  String get torrentScreenTitle => 'Añadir torrent';

  @override
  String get torrentNoServer => 'No hay ningún servidor configurado.';

  @override
  String get torrentServerLabel => 'Servidor';

  @override
  String get torrentLibraryLabel => 'Biblioteca';

  @override
  String get torrentNoLibraries => 'No hay bibliotecas en este servidor';

  @override
  String get torrentSourceLabel => 'Origen';

  @override
  String get torrentChooseFile => 'Elegir archivo .torrent';

  @override
  String get torrentOr => 'o';

  @override
  String get torrentMagnetLabel => 'Enlace magnet';

  @override
  String get torrentMagnetInvalid => 'Enlace magnet no válido';

  @override
  String torrentNotATorrent(String name) {
    return '\"$name\" no es un archivo .torrent';
  }

  @override
  String get torrentOpenWith => 'Abrir en otra aplicación';

  @override
  String get torrentOpenWithNone =>
      'Ninguna aplicación de este dispositivo puede abrir un archivo .torrent';

  @override
  String get torrentOpenWithFailed =>
      'No se pudo pasar el torrent a otra aplicación';

  @override
  String get torrentIntentTitle => 'Torrent recibido';

  @override
  String get torrentIntentBody =>
      'Añádelo a una biblioteca de tu servidor mStream o pásalo a otra aplicación.';

  @override
  String get torrentIntentAdd => 'Añadir a mStream';

  @override
  String get torrentIntentDontAsk =>
      'Añadir siempre a mStream, no volver a preguntar';

  @override
  String get settingsTorrentAskTitle => 'Preguntar qué hacer con los torrents';

  @override
  String get settingsTorrentDefaultTitle =>
      'Aplicación predeterminada para torrents';

  @override
  String get settingsTorrentDefaultSub => 'Abre los ajustes de Android';

  @override
  String get settingsTorrentDefaultFailed =>
      'No se pudieron abrir los ajustes de Android';

  @override
  String get torrentAutoDetect => 'Detectar metadatos';

  @override
  String get torrentDetecting => 'Detectando…';

  @override
  String get torrentDetectNoMetadata =>
      'Metadatos insuficientes — rellena los campos a mano';

  @override
  String get torrentDetected => 'Metadatos detectados';

  @override
  String get torrentDetectGuess =>
      'Estimación aproximada — verifica los campos';

  @override
  String get torrentMetadataLabel => 'Metadatos';

  @override
  String get torrentArtistLabel => 'Artista';

  @override
  String get torrentAlbumLabel => 'Álbum';

  @override
  String get torrentYearLabel => 'Año';

  @override
  String get torrentDestinationLabel => 'Destino';

  @override
  String get torrentPathLabel => 'Ruta en la biblioteca';

  @override
  String torrentPreviewNoLibrary(String path) {
    return '‹sin biblioteca›/$path';
  }

  @override
  String get torrentPreviewContents => '‹contenido del torrent›';

  @override
  String get torrentRenameRoot => 'Renombrar la carpeta raíz del torrent';

  @override
  String get torrentRenameRootSub =>
      'Igualarla al nombre de la carpeta de destino';

  @override
  String get torrentForceFresh => 'Forzar descarga nueva';

  @override
  String get torrentForceFreshSub =>
      'No comprobar si los archivos ya están en el servidor';

  @override
  String get torrentSubmit => 'Añadir torrent';

  @override
  String get torrentSubmitting => 'Añadiendo…';

  @override
  String get torrentUnavailable =>
      'Los torrents no están disponibles en este servidor.';

  @override
  String get torrentPickLibrary => 'Elige una biblioteca';

  @override
  String get torrentOneSource =>
      'Añade un enlace magnet o un archivo .torrent (solo uno)';

  @override
  String get torrentPathEmpty => 'La ruta de destino está vacía';

  @override
  String get torrentSeeded => 'Ya está en el disco — sembrando ahora';

  @override
  String get torrentAlreadyInClient => 'Ya está en el cliente de torrents';

  @override
  String get torrentInvalidFile => 'Archivo torrent no válido';

  @override
  String get torrentSeedCheckFailed =>
      'No se pudo comprobar si hay archivos existentes — descargando de nuevo';

  @override
  String get torrentPartialTitle => 'Algunos archivos ya existen';

  @override
  String get torrentPartialBody =>
      'Apunta el torrent a una copia existente para sembrarla y descargar solo lo que falta.';

  @override
  String torrentPartialCount(String matched, String total) {
    return '$matched/$total archivos aquí';
  }

  @override
  String torrentPartialMissing(String missing) {
    return ' · $missing por descargar';
  }

  @override
  String get torrentDownloadFresh => 'Descargar de nuevo igualmente';

  @override
  String get torrentMatchNoFolder =>
      'Esa coincidencia no tiene nombre de carpeta — usa \'Descargar de nuevo igualmente\'';

  @override
  String torrentAdded(String name) {
    return '\"$name\" añadido';
  }

  @override
  String torrentDuplicate(String name) {
    return '\"$name\" ya está en el cliente';
  }

  @override
  String serverPickerVia(String parent) {
    return 'vía $parent';
  }

  @override
  String get browserFederatedReadOnly => 'Servidor de solo lectura';

  @override
  String get browserFederatedReadOnlyNote =>
      'Las listas y valoraciones se quedan en tu propio servidor';

  @override
  String get federatedShareUnavailable =>
      'Las pistas de un servidor compartido no se pueden compartir desde aquí — están en la biblioteca de otra persona.';

  @override
  String get federatedForget => 'Olvidar';

  @override
  String get federatedHide => 'Ocultar en el selector';

  @override
  String get federatedShow => 'Mostrar en el selector';

  @override
  String federatedNoLongerListed(String parent) {
    return '$parent ya no lo comparte';
  }

  @override
  String get federationTitle => 'Federación';

  @override
  String get federationStatusOn => 'Activa · conectada al relay';

  @override
  String get federationStatusConnecting => 'Activa · conectando…';

  @override
  String get federationStatusOff => 'Desactivada';

  @override
  String get federationStatusUnavailable => 'No disponible en esta plataforma';

  @override
  String get federationSharedWithYou => 'Compartido contigo';

  @override
  String get federationRequestsSection => 'Solicitudes';

  @override
  String get federationYourSharedLibraries => 'Tus bibliotecas compartidas';

  @override
  String get federationAddPeer => 'Añadir un par';

  @override
  String get federationShareLibrary => 'Compartir una biblioteca';

  @override
  String get federationNoPeersYet =>
      'Todavía no se comparte nada con este servidor.';

  @override
  String get federationNoKeysYet =>
      'Aún no hay tickets — comparte una biblioteca para crear uno.';

  @override
  String get federationNoRequests =>
      'Aún no hay solicitudes — los servidores de la red de descubrimiento pueden encontrarte aquí.';

  @override
  String get federationClipboardTicket => 'Ticket en el portapapeles';

  @override
  String federationTicketPreview(String name, String libraries) {
    return '$name · comparte $libraries';
  }

  @override
  String federationTicketPreviewNoLibraries(String name) {
    return '$name';
  }

  @override
  String get federationUnnamedServer => 'Servidor sin nombre';

  @override
  String get federationAddPeerAction => 'Añadir par';

  @override
  String get federationPeerLive => 'en línea';

  @override
  String get federationPeerConnecting => 'conectando…';

  @override
  String get federationPeerDirectTunnel => 'túnel directo';

  @override
  String federationPeerViaParent(String parent) {
    return 'vía $parent';
  }

  @override
  String federationPeerViaTunnel(String parent) {
    return 'por el túnel de $parent';
  }

  @override
  String get federationPeerMissing => 'ya no se comparte';

  @override
  String get federationPeerHidden => 'oculto en el selector';

  @override
  String federationMemberNote(String server) {
    return 'Compartir es tarea del administrador. Crear tickets, añadir pares y responder solicitudes de emparejamiento requieren iniciar sesión como administrador en $server — la misma sesión que abre el panel de administración.';
  }

  @override
  String get federationRestrictedNote =>
      'Este servidor solo acepta llamadas de administración desde su propia red. Conéctate desde casa para gestionar el uso compartido aquí.';

  @override
  String get federationDisabledNote =>
      'La API de administración está desactivada en este servidor.';

  @override
  String get federationUnsupportedNote =>
      'Este servidor es demasiado antiguo para gestionar la federación desde la app. Actualiza mStream.';

  @override
  String get federationLoadFailed => 'No se pudo contactar con el servidor.';

  @override
  String get federationRetry => 'Reintentar';

  @override
  String get federationOffTitle =>
      'Comparte bibliotecas con los servidores de tus amigos';

  @override
  String get federationOffBody =>
      'Empareja dos servidores mStream para escuchar la música del otro. Lo que se intercambia son tickets — envía uno por mensaje, escanéalo o pégalo.';

  @override
  String get federationOffPoint1Title =>
      'Solo lectura, cifrado de extremo a extremo';

  @override
  String get federationOffPoint1Body =>
      'Las listas y valoraciones nunca salen de tu servidor';

  @override
  String get federationOffPoint2Title => 'Sin abrir puertos ni DNS';

  @override
  String get federationOffPoint2Body =>
      'iroh encuentra el camino — directo cuando puede, por relay cuando debe';

  @override
  String get federationOffPoint3Title => 'Tickets que puedes revocar';

  @override
  String get federationOffPoint3Body =>
      'Cada uno se canjea una sola vez y se puede cortar en cualquier momento';

  @override
  String get federationOffAdminOnly =>
      'Solo el administrador del servidor puede activarlo.';

  @override
  String federationOffMemberNote(String server) {
    return 'La federación está desactivada en $server. Su administrador puede activarla.';
  }

  @override
  String get federationTurnOn => 'Activar la federación';

  @override
  String get federationUnavailableNote =>
      'El componente iroh no tiene compilación para el sistema/CPU de este servidor, así que el punto de conexión de federación no puede ejecutarse aquí.';

  @override
  String get federationTurnedOn => 'La federación está activa';

  @override
  String get federationTurnedOff => 'La federación está desactivada';

  @override
  String get federationToggleFailed =>
      'No se pudo cambiar el ajuste de federación.';

  @override
  String get federationSettingsTitle => 'Ajustes de federación';

  @override
  String get federationSwitchSubtitle =>
      'Entre pares, cifrado de extremo a extremo. Sin abrir puertos, sin DNS.';

  @override
  String get federationStatusSection => 'Estado';

  @override
  String get federationConnectedRelay => 'Conectado al relay';

  @override
  String get federationNotRunning => 'El punto de conexión no está en marcha';

  @override
  String get federationEndpointId => 'ID del punto de conexión';

  @override
  String get federationEndpointCopied => 'ID del punto de conexión copiado';

  @override
  String get federationPairingRequestsSection =>
      'Solicitudes de emparejamiento';

  @override
  String get federationRequestsInboxTitle =>
      'Aceptar solicitudes de la red de descubrimiento';

  @override
  String get federationRequestsInboxSubtitle =>
      'Desactivado por defecto. Si está desactivado, las nuevas solicitudes se rechazan en el transporte; las respuestas a tus propias solicitudes siguen llegando.';

  @override
  String get federationInboxFailed =>
      'No se pudo cambiar la bandeja de solicitudes.';

  @override
  String get federationDefaultsSection =>
      'Valores por defecto de los nuevos tickets';

  @override
  String get federationDefaultsNote =>
      'De la configuración del servidor — cada ticket puede cambiarlos';

  @override
  String get federationOffWarning =>
      'Desactivar la federación corta todos los puentes con pares y oculta tus tickets hasta que vuelva a activarse. Los pares conservan sus tickets.';

  @override
  String federationRequestWantsToPair(String name) {
    return '$name quiere emparejarse';
  }

  @override
  String federationRequestToName(String name) {
    return 'Solicitud a $name';
  }

  @override
  String federationRequestOffers(String libraries) {
    return 'Ofrece $libraries';
  }

  @override
  String get federationRequestOffersNothing => 'No ofrece nada';

  @override
  String federationRequestYouOffered(String libraries) {
    return 'Ofreciste $libraries';
  }

  @override
  String get federationRequestYouOfferedNothing => 'No ofreciste nada';

  @override
  String get federationReqSending => 'enviando…';

  @override
  String get federationReqWaiting => 'esperando su respuesta';

  @override
  String get federationReqSharingBack => 'compartiendo a cambio…';

  @override
  String get federationReqNeedsAnswer => 'necesita tu respuesta';

  @override
  String get federationReqSendingTicket => 'enviando tu ticket…';

  @override
  String get federationReqWaitingShare => 'esperando a que compartan';

  @override
  String get federationReqDeclined => 'rechazada';

  @override
  String get federationReqYouDeclined => 'la rechazaste';

  @override
  String get federationReqInboxClosed => 'su bandeja está cerrada';

  @override
  String get federationReqFederated => 'federada';

  @override
  String get federationReqWithdrawn => 'retirada';

  @override
  String get federationReqExpired => 'caducada';

  @override
  String get federationAccept => 'Aceptar…';

  @override
  String get federationAcceptAndShare => 'Aceptar y compartir';

  @override
  String get federationDecline => 'Rechazar';

  @override
  String get federationCancelRequest => 'Cancelar solicitud';

  @override
  String get federationDismiss => 'Descartar';

  @override
  String get federationRequestTitle => 'Solicitud de emparejamiento';

  @override
  String federationRequestReceived(String ago) {
    return 'Recibida $ago por la red de descubrimiento';
  }

  @override
  String federationRequestSent(String ago) {
    return 'Enviada $ago por la red de descubrimiento';
  }

  @override
  String get federationShareBack => 'Compartir a cambio';

  @override
  String get federationShareBackNote =>
      'No se intercambia nada hasta que aceptes. Tendrán acceso de solo lectura a las bibliotecas que marques — al menos una.';

  @override
  String get federationTheirLimits => 'Sus límites';

  @override
  String get federationChange => 'Cambiar';

  @override
  String get federationRequestIgnored =>
      'Las solicitudes de este servidor se ignorarán durante 7 días';

  @override
  String get federationRequestAccepted => 'Solicitud aceptada';

  @override
  String get federationRequestDeclined => 'Solicitud rechazada';

  @override
  String get federationRequestCancelled => 'Solicitud retirada';

  @override
  String get federationRequestActionFailed =>
      'No se pudo actualizar la solicitud.';

  @override
  String get federationTicketNameLabel => '¿Para quién es?';

  @override
  String get federationTicketNameHint =>
      'Solo tú ves este nombre — etiqueta el ticket en tu lista.';

  @override
  String get federationLibrariesTheyCanRead => 'Bibliotecas que podrán leer';

  @override
  String get federationLimitsSection => 'Límites';

  @override
  String get federationExactNumbers => 'Valores exactos';

  @override
  String get federationPresets => 'Presets';

  @override
  String get federationLimitStreamRate => 'Velocidad de streaming';

  @override
  String get federationLimitPerDay => 'Por día';

  @override
  String get federationLimitStreams => 'Streams simultáneos';

  @override
  String get federationLimitExpires => 'Caduca';

  @override
  String get federationUnlimited => 'Sin límite';

  @override
  String get federationNever => 'Nunca';

  @override
  String federationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get federationOneYear => '1 año';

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
    return '$n MB al día';
  }

  @override
  String federationGbPerDay(int n) {
    return '$n GB al día';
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
  String get federationNeverExpires => 'no caduca';

  @override
  String federationExpiresIn(String when) {
    return 'caduca $when';
  }

  @override
  String get federationExpired => 'caducado';

  @override
  String federationInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count días',
      one: 'en 1 día',
    );
    return '$_temp0';
  }

  @override
  String federationInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count horas',
      one: 'en 1 hora',
    );
    return '$_temp0';
  }

  @override
  String get federationStreamRateField => 'Velocidad (kbps, 0 = sin límite)';

  @override
  String get federationPerDayField => 'Cuota diaria (MB, 0 = sin límite)';

  @override
  String get federationStreamsField => 'Streams máx. (0 = sin límite)';

  @override
  String get federationExpiresField => 'Caduca en días (0 = nunca)';

  @override
  String get federationCreateTicket => 'Crear ticket';

  @override
  String get federationMintFailed => 'No se pudo crear el ticket.';

  @override
  String get federationNoLibraries =>
      'Este servidor no tiene bibliotecas que compartir.';

  @override
  String get federationTicketTitle => 'Tu ticket';

  @override
  String federationTicketFor(String name) {
    return 'Ticket para $name';
  }

  @override
  String federationTicketReads(String libraries) {
    return 'Lee $libraries';
  }

  @override
  String get federationTicketQrHint =>
      '¿En la misma habitación? Deja que lo escaneen.';

  @override
  String get federationTicketWarning =>
      'Cualquiera que tenga este ticket puede leer esas bibliotecas hasta que se canjee o se revoque. Envíalo por un canal privado — el primer servidor que lo use se lo queda.';

  @override
  String get federationCopyTicket => 'Copiar ticket';

  @override
  String get federationTicketCopied => 'Ticket copiado';

  @override
  String get federationSendByText => 'Enviar por mensaje…';

  @override
  String get federationTicketRevokeNote =>
      'Revócalo en cualquier momento desde Federación. Si reinstalan, \"Restablecer canje\" permite canjear el ticket de nuevo.';

  @override
  String get federationTicketNotRunning =>
      'El punto de conexión de federación no está en marcha, así que todavía no hay ticket que enviar. Activa la federación y vuelve.';

  @override
  String federationShareMessage(String libraries, String ticket) {
    return 'Comparto contigo mi biblioteca de música de mStream — $libraries, solo lectura. En la app de mStream abre Federación → Añadir un par y pega este ticket:\n\n$ticket\n\nFunciona una sola vez — puedo revocarlo cuando quiera.';
  }

  @override
  String get federationShareSubject => 'Ticket de federación de mStream';

  @override
  String get federationKeyClaimed => 'canjeado';

  @override
  String get federationKeyNotClaimed => 'aún sin canjear';

  @override
  String federationKeyTodayUsage(String amount) {
    return '$amount hoy';
  }

  @override
  String federationKeyLastUsed(String ago) {
    return 'Último uso $ago';
  }

  @override
  String get federationKeyNeverUsed => 'Nunca usado';

  @override
  String federationKeyClaimedAgo(String ago) {
    return 'Canjeado $ago';
  }

  @override
  String get federationResetBinding => 'Restablecer canje';

  @override
  String get federationResetBindingNote =>
      '¿Reinstalaron? Permite canjear el ticket de nuevo.';

  @override
  String get federationBindingReset => 'El ticket puede canjearse de nuevo';

  @override
  String get federationRevoke => 'Revocar';

  @override
  String federationRevokeConfirm(String name) {
    return '¿Revocar este ticket? $name pierde el acceso de inmediato.';
  }

  @override
  String get federationRevoked => 'Ticket revocado';

  @override
  String get federationSaveLimits => 'Guardar límites';

  @override
  String get federationLimitsSaved => 'Límites guardados';

  @override
  String get federationLimitsFailed => 'No se pudieron guardar los límites.';

  @override
  String get federationSend => 'Enviar';

  @override
  String get federationKeyTitle => 'Biblioteca compartida';

  @override
  String federationActionFailed(String error) {
    return 'No ha funcionado: $error';
  }

  @override
  String get federationTheirTicket => 'Su ticket';

  @override
  String get federationScanQr => 'Escanear un código QR';

  @override
  String get federationScannerTitle => 'Escanear un ticket de federación';

  @override
  String get federationPaste => 'Pegar';

  @override
  String get federationTicketPasted => 'Pegado desde el portapapeles.';

  @override
  String get federationNotATicket => 'Eso no parece un ticket de federación.';

  @override
  String get federationTicketTooNew =>
      'Este ticket viene de un mStream más nuevo de lo que esta app entiende.';

  @override
  String get federationTicketExpiredNote => 'Este ticket ha caducado.';

  @override
  String get federationDisplayName => 'Nombre para mostrar';

  @override
  String get federationDisplayNameHint =>
      'Opcional — cómo aparece en tu selector de servidores.';

  @override
  String federationSharesLibraries(String libraries) {
    return 'Comparte $libraries';
  }

  @override
  String get federationSharesUnknown => 'El ticket no indica las bibliotecas';

  @override
  String federationValidUntil(String date) {
    return 'válido hasta $date';
  }

  @override
  String federationAddPeerShowsUnder(String server) {
    return 'Aparece debajo de $server';
  }

  @override
  String federationAddPeerReadOnly(String branch, String name) {
    return 'Solo lectura · $branch $name en el selector';
  }

  @override
  String get federationAddPeerDials => 'Tu servidor se conecta a él por iroh';

  @override
  String get federationAddPeerEncrypted =>
      'Cifrado de extremo a extremo · sin abrir puertos';

  @override
  String get federationAddPeerNoTicket =>
      '¿Aún sin ticket? Pide que te envíen uno por mensaje.';

  @override
  String federationPeerAdded(String name) {
    return '$name añadido';
  }

  @override
  String get federationAddPeerFailed => 'No se pudo añadir el par.';

  @override
  String get federationPeerAlreadyAdded =>
      'Este ticket ya está añadido como par.';

  @override
  String get federationLibrariesYouCanRead => 'Bibliotecas que puedes leer';

  @override
  String get federationDiscoverySection => 'Descubrimiento';

  @override
  String get federationAskPeerSimilar => 'Pedir a este par música parecida';

  @override
  String get federationAskPeerSimilarNote =>
      'Envía lo que estás escuchando — solo a este par.';

  @override
  String get federationAutoDjSection => 'Auto DJ';

  @override
  String get federationAutoDjParticipates =>
      'Participa en el Auto DJ multiservidor';

  @override
  String get federationAutoDjParticipatesNote =>
      'Responde con su propia biblioteca cuando el DJ está activo';

  @override
  String get federationAutoDjNotCandidate => 'No es candidato para Auto DJ';

  @override
  String get federationAutoDjNotCandidateNote =>
      'Necesita un servidor que pueda responder a las selecciones sonoras';

  @override
  String get federationTest => 'Probar';

  @override
  String get federationTesting => 'Probando…';

  @override
  String get federationTestOk => 'Accesible';

  @override
  String federationTestFailed(String error) {
    return 'No se pudo contactar: $error';
  }

  @override
  String federationCheckedAgo(String ago) {
    return 'Comprobado $ago';
  }

  @override
  String get federationNeverTested => 'Nunca probado';

  @override
  String federationLastSeen(String ago) {
    return 'Visto por última vez $ago';
  }

  @override
  String get federationBrowseLibrary => 'Explorar esta biblioteca';

  @override
  String get federationRemovePeer => 'Quitar par';

  @override
  String federationRemovePeerConfirm(String name) {
    return '¿Quitar $name? Las pistas en cola de ese par dejarán de sonar.';
  }

  @override
  String federationPeerRemoved(String name) {
    return '$name quitado';
  }

  @override
  String get federationShowInPicker => 'Mostrar en el selector de servidores';

  @override
  String get federationShowInPickerNote =>
      'Los pares ocultos siguen reproduciendo lo que pusiste en cola desde ellos.';

  @override
  String get federationPeerReadOnlyNote =>
      'Solo lectura — las listas y valoraciones se quedan en tu propio servidor.';

  @override
  String get federationPeerLibrariesUnknown =>
      'Aún sin listar — ábrelo una vez para cargar sus bibliotecas.';

  @override
  String get federationTransportDirect => 'Túnel directo desde este teléfono';

  @override
  String get federationTransportRelay => 'Relay en espera';

  @override
  String federationTransportViaParent(String parent) {
    return 'A través de $parent';
  }

  @override
  String federationTransportViaParentTunnel(String parent) {
    return 'A través de $parent por su túnel';
  }

  @override
  String get federationDiscoveryFailed =>
      'No se pudo cambiar el ajuste de descubrimiento.';

  @override
  String get agoJustNow => 'ahora mismo';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count min',
      one: 'hace 1 min',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count h',
      one: 'hace 1 h',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get browserP2pNetwork => 'Red P2P';

  @override
  String get browserP2pOn => 'Activa';

  @override
  String get browserP2pOff => 'Desactivada';

  @override
  String get p2pTitle => 'Red P2P';

  @override
  String get p2pStatusConnected => 'Conectado';

  @override
  String p2pNeighborsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vecinos',
      one: '1 vecino',
    );
    return '$_temp0';
  }

  @override
  String p2pAnnouncingAs(String name) {
    return 'anunciado como $name';
  }

  @override
  String get p2pStatusSearching => 'Unido · esperando vecinos';

  @override
  String p2pStatusReconnecting(int n) {
    return 'Reconectando · intento $n';
  }

  @override
  String get p2pStatusNotJoined => 'Aún no unido';

  @override
  String get p2pStatusOff => 'Desactivada';

  @override
  String get p2pStatusUnavailable => 'No disponible en esta plataforma';

  @override
  String get p2pStatNeighbors => 'vecinos de la malla';

  @override
  String get p2pStatNeighborsSub => 'enlaces de gossip activos';

  @override
  String get p2pStatKnown => 'servidores conocidos';

  @override
  String p2pStatKnownSub(int hidden, int blocked) {
    return '$hidden ocultos · $blocked bloqueados';
  }

  @override
  String get p2pStatHeld => 'snapshots guardados';

  @override
  String p2pStatHeldOf(int held, int max) {
    return '$held de $max';
  }

  @override
  String p2pStatStorage(String used, String cap) {
    return '$used de $cap';
  }

  @override
  String get p2pStatTracks => 'pistas de pares';

  @override
  String p2pStatTracksSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'buscables, $count bibliotecas',
      one: 'buscables, 1 biblioteca',
    );
    return '$_temp0';
  }

  @override
  String get p2pActivity => 'Actividad';

  @override
  String get p2pActivitySubtitle => 'lo más reciente primero · solo en memoria';

  @override
  String get p2pActivityEmpty =>
      'Nada todavía — las uniones a la malla, las descargas de snapshots, la rotación y las recuperaciones aparecen aquí según ocurren.';

  @override
  String get p2pActivityNote =>
      'El historial completo está en los registros del servidor.';

  @override
  String get p2pFromNetwork => 'De la red';

  @override
  String get p2pFindSimilar => 'Buscar música parecida en la red';

  @override
  String p2pFindSimilarSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Abre Más como esto para la pista que suena ahora · sugerencias de $count bibliotecas descargadas',
      one:
          'Abre Más como esto para la pista que suena ahora · sugerencias de 1 biblioteca descargada',
    );
    return '$_temp0';
  }

  @override
  String get p2pFindSimilarNothingPlaying =>
      'Reproduce algo primero — Más como esto sigue la pista actual';

  @override
  String get p2pNewArtistsOnlySub =>
      'Ocultar sugerencias de artistas que ya están en esta biblioteca';

  @override
  String get p2pServersYouFollow => 'Servidores que sigues';

  @override
  String get p2pServersOnNetwork => 'Servidores en la red';

  @override
  String get p2pNoServersYet =>
      'Aún no se ha oído ningún servidor — añade uno con el ticket de un amigo o dale un minuto al gossip.';

  @override
  String p2pHiddenIncompatible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores ocultos — modelo incompatible',
      one: '1 servidor oculto — modelo incompatible',
    );
    return '$_temp0';
  }

  @override
  String get p2pShow => 'Mostrar';

  @override
  String get p2pHide => 'Ocultar';

  @override
  String get p2pBefriend => 'Añadir un servidor amigo';

  @override
  String get p2pOnline => 'en línea';

  @override
  String p2pOfflineFor(String ago) {
    return 'sin conexión desde $ago';
  }

  @override
  String p2pTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String p2pSeedersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semillas',
      one: '1 semilla',
    );
    return '$_temp0';
  }

  @override
  String get p2pChipDownloaded => 'descargado';

  @override
  String get p2pChipUpdate => 'actualización disponible';

  @override
  String get p2pChipNotDownloaded => 'sin descargar';

  @override
  String get p2pChipPinned => 'fijado';

  @override
  String get p2pChipIncompatible => 'modelo incompatible';

  @override
  String get p2pChipFederated => 'federado';

  @override
  String get p2pChipTheyAsked => 'te lo pidieron';

  @override
  String get p2pChipRequestSent => 'solicitud enviada';

  @override
  String get p2pSearchingTitle => 'Buscando pares';

  @override
  String get p2pSearchingBody =>
      'La malla se teje en un minuto más o menos. Esta pantalla se actualiza sola.';

  @override
  String get p2pReconnectingTitle => 'Reconectando';

  @override
  String p2pReconnectingBody(int n) {
    return 'El sidecar murió y se está relanzando (intento $n) — no hay que hacer nada.';
  }

  @override
  String get p2pJoinTitle =>
      'Recomendaciones de las bibliotecas de otras personas';

  @override
  String get p2pWhatShared => 'Qué se comparte';

  @override
  String get p2pShared1 => 'Un snapshot solo con metadatos';

  @override
  String get p2pShared1Sub =>
      'Artista, título, duración, huellas sonoras — nunca archivos de audio';

  @override
  String get p2pShared2 => 'El nombre y la descripción de tu servidor';

  @override
  String get p2pShared2Sub =>
      'Visibles para todos en la red, por defecto la red comunitaria pública';

  @override
  String get p2pHowYouAppear => 'Cómo apareces';

  @override
  String get p2pServerName => 'Nombre del servidor';

  @override
  String get p2pServerNameHint =>
      '“mStream” junto a otros 18.000 mStream es lo primero que conviene cambiar.';

  @override
  String get p2pDescription => 'Descripción';

  @override
  String get p2pDescriptionHint => '180 caracteres, opcional.';

  @override
  String get p2pAlsoAcceptRequests =>
      'Aceptar también solicitudes de federación';

  @override
  String get p2pAlsoAcceptRequestsSub =>
      'Invitaciones a compartir bibliotecas — no se comparte nada hasta que apruebes cada una. Activa la federación.';

  @override
  String get p2pJoin => 'Unirse a la red';

  @override
  String get p2pJoining => 'Uniéndose…';

  @override
  String get p2pJoined =>
      'Unido a la red de descubrimiento — dale un minuto a la malla.';

  @override
  String p2pJoinFailed(String error) {
    return 'No fue posible unirse a la red: $error';
  }

  @override
  String p2pInboxFailed(String error) {
    return 'El descubrimiento está activo, pero la bandeja de solicitudes no arrancó: $error';
  }

  @override
  String get p2pUnavailableNote =>
      'No se encontró el binario p2p-sidecar para esta plataforma y no hay ninguno descargable — la red no está disponible.';

  @override
  String get p2pWillDownloadNote =>
      'El sidecar aún no está instalado; al unirte se descarga primero.';

  @override
  String get p2pAdminOnlyNote =>
      'Solo el administrador del servidor puede unirse.';

  @override
  String p2pMemberOffNote(String server) {
    return 'La red de descubrimiento está desactivada en $server. Su administrador puede unirse.';
  }

  @override
  String p2pMemberNote(String server) {
    return 'Unirse, invitar y gestionar snapshots son tareas del administrador. Inicia sesión en $server como administrador para gestionar la red aquí.';
  }

  @override
  String get p2pSnapshotSection => 'Snapshot';

  @override
  String p2pDownloadedSize(String size) {
    return 'Descargado · $size';
  }

  @override
  String p2pSnapshotSeq(int seq) {
    return 'Snapshot $seq';
  }

  @override
  String p2pNewerAnnounced(int seq) {
    return 'hay uno más nuevo ($seq) anunciado';
  }

  @override
  String get p2pNotDownloaded => 'Sin descargar';

  @override
  String get p2pNotDownloadedSub =>
      'Descárgalo para buscar en él desde Descubrir';

  @override
  String get p2pDownload => 'Descargar';

  @override
  String get p2pUpdate => 'Actualizar';

  @override
  String get p2pDownloading => 'Descargando…';

  @override
  String get p2pDownloaded => 'Snapshot descargado';

  @override
  String p2pDownloadFailed(String error) {
    return 'No se pudo descargar el snapshot: $error';
  }

  @override
  String get p2pPin => 'Fijar este snapshot';

  @override
  String p2pPinSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La rotación libera los snapshots menos usados tras $count días; uno fijado se queda.',
      one:
          'La rotación libera los snapshots menos usados tras 1 día; uno fijado se queda.',
    );
    return '$_temp0';
  }

  @override
  String get p2pPinSubNoRotation =>
      'La rotación está desactivada; un snapshot fijado también sobrevive a la falta de espacio.';

  @override
  String get p2pRemoveSnapshot => 'Quitar snapshot';

  @override
  String get p2pSnapshotRemoved => 'Snapshot quitado';

  @override
  String get p2pHeldSince => 'guardado desde';

  @override
  String get p2pTracksLabel => 'pistas';

  @override
  String get p2pSeedersLabel => 'semillas';

  @override
  String get p2pSeedersSub => 'sirven el snapshot';

  @override
  String get p2pFederatedWithYou => 'Federado contigo';

  @override
  String get p2pFederatedWithYouSub =>
      'Abre Federación para ver qué lee cada uno del otro';

  @override
  String get p2pTheyAskedYou => 'Pidieron federarse';

  @override
  String get p2pTheyAskedYouSub => 'Revisa la solicitud en Federación';

  @override
  String get p2pRequestSentTitle => 'Solicitud enviada';

  @override
  String get p2pRequestSentSub =>
      'Esperando su respuesta · síguela en Federación';

  @override
  String get p2pAskToFederate => 'Pedir que compartan bibliotecas';

  @override
  String get p2pAskToFederateSub =>
      'Envía una solicitud por la red — por ahora no se intercambia nada';

  @override
  String get p2pOpen => 'Abrir';

  @override
  String get p2pReview => 'Revisar';

  @override
  String get p2pForget => 'Olvidar este servidor';

  @override
  String get p2pForgetSub =>
      'Sin conexión y sin nada descargado; vuelve si se le oye de nuevo';

  @override
  String p2pForgotten(String name) {
    return '$name olvidado';
  }

  @override
  String get p2pBlockServer => 'Bloquear servidor';

  @override
  String p2pBlockConfirm(String name) {
    return '¿Bloquear $name? Sus anuncios se ignoran y su snapshot se elimina.';
  }

  @override
  String p2pBlocked(String name) {
    return '$name bloqueado';
  }

  @override
  String get p2pUnblock => 'Desbloquear';

  @override
  String get p2pUnblocked => 'Servidor desbloqueado';

  @override
  String get p2pIncompatibleNote =>
      'Modelo de embeddings incompatible — su biblioteca no puede alimentar la búsqueda de similares de este servidor.';

  @override
  String get p2pCompatible => 'modelo compatible';

  @override
  String get p2pModelUnknown => 'modelo desconocido';

  @override
  String get p2pNoDescription => 'Sin descripción.';

  @override
  String get p2pUnnamedServer => 'Servidor sin nombre';

  @override
  String get p2pFederateTitle => 'Pedir federación';

  @override
  String get p2pFederateNote =>
      'Envía una solicitud por la red de descubrimiento. Ahora no se intercambia ningún acceso — verán tu nombre, tu mensaje y tu oferta; las bibliotecas solo se comparten si aceptan.';

  @override
  String get p2pMessage => 'Mensaje';

  @override
  String p2pMessageHint(int n) {
    return 'Opcional · $n / 500';
  }

  @override
  String get p2pShareBackLibraries =>
      'Bibliotecas que compartirás a cambio si aceptan';

  @override
  String get p2pShareBackNote =>
      'Desmarca todo para una solicitud unilateral — solo leerías las suyas.';

  @override
  String get p2pSendRequest => 'Enviar solicitud';

  @override
  String get p2pRequestSent => 'Solicitud enviada — síguela en Federación';

  @override
  String p2pRequestFailed(String error) {
    return 'No se pudo enviar la solicitud: $error';
  }

  @override
  String get p2pTheirTicket => 'Su ticket';

  @override
  String get p2pTheirTicketHint =>
      'Un amigo encuentra el suyo en \"Invitar a un amigo\" en su pantalla de Red P2P.';

  @override
  String get p2pTicketPasted => 'Pegado desde el portapapeles.';

  @override
  String get p2pRememberFriend => 'Recordar este amigo';

  @override
  String get p2pRememberFriendSub =>
      'Se guarda en la configuración del servidor para que la amistad sobreviva a los reinicios.';

  @override
  String get p2pJoinFriend => 'Unirse';

  @override
  String get p2pJoinedFriend => 'Unido — la malla se teje en un minuto';

  @override
  String p2pJoinFriendFailed(String error) {
    return 'No fue posible unirse: $error';
  }

  @override
  String get p2pNotATicket => 'Eso no parece un ticket de punto de conexión.';

  @override
  String get p2pScanQr => 'Escanear un código QR';

  @override
  String get p2pScannerTitle => 'Escanear un ticket de red';

  @override
  String get p2pInviteFriend => 'Invitar a un amigo';

  @override
  String p2pYourTicketNote(String name) {
    return 'Tu ticket — un amigo lo pega aquí en su teléfono para añadir $name. Es una dirección, no una credencial.';
  }

  @override
  String get p2pTicketCopied => 'Ticket copiado';

  @override
  String p2pShareMessage(String ticket) {
    return 'Añade mi servidor mStream en la red de descubrimiento — en la app de mStream abre Red P2P → Añadir un servidor amigo y pega este ticket:\n\n$ticket';
  }

  @override
  String get p2pShareSubject => 'Ticket de red de descubrimiento de mStream';

  @override
  String get p2pTicketNotReady =>
      'El sidecar aún no está en marcha, así que todavía no hay ticket que compartir.';

  @override
  String get p2pSettingsTitle => 'Ajustes de red';

  @override
  String get p2pSwitchTitle => 'Red de descubrimiento';

  @override
  String get p2pSwitchSub =>
      'Anuncia un snapshot solo con metadatos a la red. Desactívala para salir — los datos recopilados se quedan en local.';

  @override
  String get p2pLeaveConfirm =>
      '¿Salir de la red de descubrimiento? Tu servidor deja de anunciar y descargar snapshots. El descubrimiento local sigue funcionando.';

  @override
  String get p2pLeave => 'Salir';

  @override
  String get p2pLeft => 'Has salido de la red de descubrimiento';

  @override
  String p2pLeaveFailed(String error) {
    return 'No se pudo salir de la red: $error';
  }

  @override
  String get p2pEditIdentity => 'Nombre y descripción';

  @override
  String get p2pIdentitySaved => 'Guardado — anunciado a la red';

  @override
  String p2pSaveFailed(String error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get p2pSnapshotsSection => 'Snapshots';

  @override
  String get p2pAutoDownload => 'Descarga automática hasta';

  @override
  String p2pServersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores',
      one: '1 servidor',
    );
    return '$_temp0';
  }

  @override
  String get p2pStorageCap => 'Límite de almacenamiento';

  @override
  String get p2pRotate => 'Rotar descargas';

  @override
  String get p2pForgetOffline => 'Olvidar servidores sin conexión';

  @override
  String get p2pMeshSection => 'Malla';

  @override
  String get p2pCommunitySeeds => 'Semillas comunitarias';

  @override
  String get p2pCommunitySeedsOn =>
      'Arranque a través de los servidores semilla públicos';

  @override
  String get p2pCommunitySeedsOff =>
      'Desactivadas — solo servidores amigos; se define en la configuración del servidor';

  @override
  String p2pBlockedServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores bloqueados',
      one: '1 servidor bloqueado',
      zero: 'Ningún servidor bloqueado',
    );
    return '$_temp0';
  }

  @override
  String get p2pBlockedSub => 'Anuncios ignorados, snapshots nunca descargados';

  @override
  String get p2pBlockedTitle => 'Servidores bloqueados';

  @override
  String get p2pSaved => 'Guardado';

  @override
  String get p2pOff => 'Desactivada';

  @override
  String get p2pSave => 'Guardar';

  @override
  String get p2pSearchServers => 'Buscar servidores — nombre o descripción';

  @override
  String federationInboxBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes de federación en espera',
      one: '1 solicitud de federación en espera',
    );
    return '$_temp0';
  }

  @override
  String get federationInboxBannerSub => 'Toca para aceptar o rechazar';

  @override
  String federationInboxNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count solicitudes de federación en espera',
      one: 'Hay una solicitud de federación en espera',
    );
    return '$_temp0';
  }

  @override
  String federationInboxNotificationBody(String server) {
    return 'En $server. Abre para aceptar o rechazar.';
  }

  @override
  String get federationInboxChannelName => 'Solicitudes de federación';

  @override
  String get federationInboxChannelDescription =>
      'Llegó una solicitud para compartir bibliotecas en uno de tus servidores';

  @override
  String get federationNotifyTitle => 'Avisarme de las solicitudes';

  @override
  String get federationNotifySubtitle =>
      'Una notificación en el teléfono cuando llega una solicitud mientras la app está abierta o reproduciendo';

  @override
  String get autoRecentlyPlayed => 'Reproducido recientemente';

  @override
  String get settingsHistoryEnabled => 'Registrar reproducciones';

  @override
  String get settingsHistorySend => 'Enviar reproducciones a los servidores';

  @override
  String get settingsHistoryClear => 'Borrar historial';

  @override
  String settingsHistoryClearConfirm(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Esto borra el historial de escucha de este teléfono ($size), incluidas $count reproducciones sin sincronizar. Los servidores conservan el suyo.',
      one:
          'Esto borra el historial de escucha de este teléfono ($size), incluida $count reproducción sin sincronizar. Los servidores conservan el suyo.',
      zero:
          'Esto borra el historial de escucha de este teléfono ($size). Los servidores conservan el suyo.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryCleared => 'Historial de escucha borrado';

  @override
  String songInfoServerPlays(num count, Object server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproducciones en $server',
      one: '1 reproducción en $server',
    );
    return '$_temp0';
  }

  @override
  String songInfoDevicePlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproducciones en este teléfono',
      one: '1 reproducción en este teléfono',
    );
    return '$_temp0';
  }

  @override
  String songInfoLastPlayed(Object ago) {
    return 'última vez $ago';
  }

  @override
  String get listeningTitle => 'Estadísticas de escucha';

  @override
  String get listeningScopeThisPhone => 'Este teléfono';

  @override
  String get listeningScopeSheetTitle => 'Qué mostrar';

  @override
  String get listeningScopeSheetDevice =>
      'Lo que reprodujo este teléfono: todos los servidores, archivos locales, sin conexión. Se guarda en este dispositivo.';

  @override
  String get listeningScopeSheetServer =>
      'Tus reproducciones en este servidor desde cualquier app: el reproductor web, otros teléfonos y este teléfono una vez sincronizado.';

  @override
  String get listeningScopeSheetLegacy =>
      'Aún sin estadísticas de escucha: requiere mStream 6.27 o posterior.';

  @override
  String listeningScopeSheetPeer(Object server) {
    return 'Contadas en $server: las pistas de un par cuentan donde vive tu cuenta.';
  }

  @override
  String get listeningProvenanceDevice =>
      'Lo que reprodujo este teléfono, en todos los servidores y con archivos locales. Se guarda en este dispositivo.';

  @override
  String listeningProvenanceServer(Object server) {
    return 'Tus reproducciones en $server desde cualquier app, incluidas las pistas de sus pares.';
  }

  @override
  String listeningProvenancePeer(Object peer, Object server) {
    return 'Tus reproducciones de las pistas de $peer, contadas en $server.';
  }

  @override
  String listeningProvenanceFallback(Object server) {
    return '$server no respondió: se muestran las reproducciones de este teléfono en él.';
  }

  @override
  String listeningProvenanceLegacy(Object server) {
    return '$server aún no tiene estadísticas de escucha (mStream 6.27+): se muestran las reproducciones de este teléfono en él.';
  }

  @override
  String listeningUnsynced(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproducciones sin sincronizar',
      one: '1 reproducción sin sincronizar',
    );
    return '$_temp0';
  }

  @override
  String get listeningPeriodWeek => 'Esta semana';

  @override
  String get listeningPeriodMonth => 'Este mes';

  @override
  String get listeningPeriodQuarter => 'Este trimestre';

  @override
  String get listeningPeriodYear => 'Este año';

  @override
  String get listeningPeriodAll => 'Todo el tiempo';

  @override
  String get listeningTilePlays => 'Reproducciones';

  @override
  String get listeningTileTime => 'Tiempo de escucha';

  @override
  String get listeningTileTracks => 'Pistas';

  @override
  String get listeningTileSkips => 'Saltos';

  @override
  String get listeningTileStreak => 'Racha';

  @override
  String get listeningTileSessions => 'Sesiones';

  @override
  String listeningDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get listeningTileSubCounted => 'reproducciones contadas';

  @override
  String get listeningTileSubTracks => 'pistas distintas';

  @override
  String listeningTileSubSkips(Object pct) {
    return '$pct % de los inicios';
  }

  @override
  String listeningTileSubStreak(Object count) {
    return 'la más larga: $count';
  }

  @override
  String listeningTileSubSessions(Object duration) {
    return 'unos $duration cada una';
  }

  @override
  String get listeningWhenYouListen => 'Cuándo escuchas';

  @override
  String listeningMostAround(Object hour) {
    return 'Más sobre las $hour';
  }

  @override
  String get listeningTop => 'Top';

  @override
  String get listeningTopTracks => 'Pistas';

  @override
  String get listeningTopArtists => 'Artistas';

  @override
  String get listeningTopAlbums => 'Álbumes';

  @override
  String get listeningByPlays => 'Reproducciones';

  @override
  String get listeningByTime => 'Tiempo';

  @override
  String listeningPlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproducciones',
      one: '1 reproducción',
    );
    return '$_temp0';
  }

  @override
  String listeningTracksCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String get listeningRecent => 'Reproducciones recientes';

  @override
  String get listeningLoadMore => 'Cargar más';

  @override
  String get listeningEmptyTitle => 'Aún no hay reproducciones';

  @override
  String get listeningEmptyDevice =>
      'Las reproducciones aparecen aquí mientras escuchas. Este teléfono guarda su propio registro; tu servidor guarda el tuyo en todas las apps.';

  @override
  String listeningEmptyServer(Object server) {
    return 'Todavía no se ha informado nada a $server. Las reproducciones de este teléfono llegarán cuando se sincronicen.';
  }

  @override
  String get listeningEmptyPeriod => 'Nada en este período.';

  @override
  String get listeningOutcomeCompleted => 'Completada';

  @override
  String get listeningOutcomeSkipped => 'Saltada';

  @override
  String get listeningOutcomeStopped => 'Detenida';

  @override
  String listeningOutcomeAt(Object outcome, Object position) {
    return '$outcome en $position';
  }

  @override
  String get listeningNotCounted => 'no contada';

  @override
  String listeningVia(Object peer) {
    return 'vía $peer';
  }

  @override
  String listeningRepeats(Object count) {
    return '×$count';
  }

  @override
  String get listeningLocalFile => 'Archivo local';

  @override
  String get listeningHistoryOff =>
      'El historial de escucha está desactivado. Actívalo en los ajustes para registrar las reproducciones en este teléfono.';

  @override
  String listeningError(Object message) {
    return 'No se pudo cargar: $message';
  }

  @override
  String get listeningRetry => 'Reintentar';

  @override
  String get listeningToday => 'Hoy';

  @override
  String get listeningYesterday => 'Ayer';

  @override
  String get listeningPlaysPerDay => 'Reproducciones por día';

  @override
  String get listeningPlaysPerMonth => 'Reproducciones por mes';

  @override
  String listeningMostOnDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Más el $date: $count reproducciones',
      one: 'Más el $date: 1 reproducción',
    );
    return '$_temp0';
  }

  @override
  String listeningMostInMonth(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Más en $month: $count reproducciones',
      one: 'Más en $month: 1 reproducción',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeWidget => 'Widget de pantalla de inicio';

  @override
  String get settingsHomeWidgetSubtitleIos =>
      'Mantén pulsada la pantalla de inicio, añade un widget y elige mStream Music.';

  @override
  String get homeWidgetPickSize => 'Elige un tamaño';

  @override
  String get homeWidgetPinUnsupported =>
      'Este launcher no puede añadir widgets desde aquí. Usa su propio selector de widgets.';

  @override
  String discoverSheetPeerOnline(String name) {
    return '$name en línea';
  }

  @override
  String discoverSheetPeerNotAnswering(String name) {
    return '$name no responde';
  }

  @override
  String discoverSheetSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String discoverSheetAlbumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetNotInLibrary => 'no está en tu biblioteca';

  @override
  String get discoverSheetInLibrary => 'en tu biblioteca';

  @override
  String discoverSheetYouHaveAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tienes $count álbumes',
      one: 'tienes 1 álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetOpenAlbum => 'Abrir álbum';

  @override
  String get discoverSheetQueueAlbum => 'Añadir álbum a la cola';

  @override
  String get discoverSheetPlayAlbum => 'Reproducir álbum';

  @override
  String get discoverSheetOpenArtist => 'Abrir artista';

  @override
  String get discoverSheetListen => 'Escuchar';

  @override
  String get discoverSheetKeepCopy => 'Guardar una copia';

  @override
  String get discoverSheetOpenElsewhere => 'Abrir en otro sitio';

  @override
  String discoverSheetBrowsePeer(String name) {
    return 'Explorar $name';
  }

  @override
  String get discoverSheetDownloadToPhone => 'Descargar en este teléfono';

  @override
  String get discoverSheetDownloadToPhoneSub =>
      'Para escuchar sin conexión en este dispositivo';

  @override
  String discoverSheetAlbumFailed(String name) {
    return 'No se pudo cargar este álbum desde $name';
  }

  @override
  String discoverAlbumCardMore(String album) {
    return 'Más opciones de $album';
  }

  @override
  String get discoverKeepThisSong => 'Esta canción';

  @override
  String get discoverKeepAlbum => 'Álbum';

  @override
  String get discoverKeepArtist => 'Artista';

  @override
  String get discoverKeepWhat => 'Qué guardar';

  @override
  String discoverKeepYouHave(int count) {
    return 'tienes $count';
  }

  @override
  String discoverKeepOnlyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo los $count álbumes que no tienes',
      one: 'Solo el álbum que no tienes',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepFilesGoTo => 'Los archivos van a';

  @override
  String discoverKeepPathTooLong(int max) {
    return 'La ruta de esta copia pasaría de $max caracteres, más de lo que admite el servidor';
  }

  @override
  String get discoverKeepFolderPerAlbum => 'una carpeta por álbum';

  @override
  String get discoverKeepChange => 'Cambiar';

  @override
  String get discoverKeepChangeHint => 'Cambiar dónde se guardan las copias';

  @override
  String get discoverKeepAddSong => 'Añadir canción';

  @override
  String get discoverKeepAddAlbum => 'Añadir álbum';

  @override
  String get discoverKeepAddEveryAlbum => 'Añadir todos los álbumes';

  @override
  String discoverKeepAddAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count álbumes',
      one: 'Añadir 1 álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepAddMissing => 'Añadir los álbumes que no tienes';

  @override
  String get discoverKeepUploadsOff =>
      'Tu cuenta no puede añadir archivos a este servidor';

  @override
  String get discoverKeepNoLibrary =>
      'Ninguna biblioteca de tu servidor admite archivos nuevos';

  @override
  String get discoverKeepStartFailed =>
      'No se pudo contactar con tu servidor. Inténtalo de nuevo.';

  @override
  String get discoverKeepDestChanged =>
      'El lugar donde se guardan los archivos cambió desde que abriste esto. Revisa la ruta de arriba y añade de nuevo.';

  @override
  String get discoverKeepDestChangedTryAgain =>
      'El lugar donde se guardan los archivos cambió desde que abriste esto. Revisa la ruta de arriba e inténtalo de nuevo.';

  @override
  String discoverKeepRetryAddsTo(String path) {
    return 'Reintentar guarda en $path, tu lugar guardado ahora';
  }

  @override
  String discoverKeepAddAgainAddsTo(String path) {
    return 'Añadir de nuevo guarda en $path, tu lugar guardado ahora';
  }

  @override
  String discoverKeepConfirmTitle(int count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Copiar $count álbumes de $peer?',
      one: '¿Copiar 1 álbum de $peer?',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepConfirmEveryTitle(String artist, String peer) {
    return '¿Copiar todos los álbumes de $artist desde $peer?';
  }

  @override
  String discoverKeepConfirmBody(String path) {
    return 'Se guardan en tu servidor en $path, una carpeta por álbum. Se omiten las canciones que ya tienes.';
  }

  @override
  String discoverKeepConfirmBodyFlat(String path) {
    return 'Se guardan en tu servidor en $path. Se omiten las canciones que ya tienes.';
  }

  @override
  String discoverKeepConfirmAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiar $count álbumes',
      one: 'Copiar 1 álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepConfirmEveryAction => 'Copiar todos los álbumes';

  @override
  String get discoverJobQueued => 'Esperando un hueco libre';

  @override
  String get discoverJobQueuedSub => 'Empezará sola';

  @override
  String get discoverJobCopying => 'Copiando';

  @override
  String get discoverJobStarting => 'Empezando…';

  @override
  String get discoverJobStopping => 'Deteniendo…';

  @override
  String get discoverJobInCollection => 'En tu colección';

  @override
  String get discoverJobOwned => 'Ya es tuyo';

  @override
  String get discoverJobOwnedSub => 'Tu biblioteca ya tiene esta canción';

  @override
  String get discoverJobSkipped => 'Omitido · ya hay un archivo ahí';

  @override
  String discoverJobExistsSub(String path) {
    return 'Ya hay un archivo en $path · no se sobrescribió nada';
  }

  @override
  String get discoverJobFailed => 'La copia falló';

  @override
  String get discoverJobFailedSub => 'La copia no terminó';

  @override
  String get discoverJobNothingCopiedLead => 'No se copió nada';

  @override
  String get discoverJobNothingCopied => 'no se copió nada';

  @override
  String get discoverJobStopped => 'Detenido';

  @override
  String discoverJobStoppedQuota(String peer) {
    return 'El límite de transferencia de $peer lo detuvo';
  }

  @override
  String discoverJobStoppedBusy(String peer) {
    return '$peer está sirviendo demasiadas reproducciones ahora mismo';
  }

  @override
  String discoverJobStoppedPeer(String peer) {
    return '$peer dejó de estar disponible';
  }

  @override
  String discoverJobStoppedRefused(String peer) {
    return '$peer no permite copias con la clave de tu servidor';
  }

  @override
  String get discoverJobCancelledNothing => 'Detenido · no se copió nada';

  @override
  String discoverJobCancelledSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Detenido · $count copiadas',
      one: 'Detenido · 1 copiada',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobCancelledSub => 'Lo cancelaste';

  @override
  String get discoverJobNothingAll => 'Ya lo tienes todo';

  @override
  String discoverJobNothingFrom(String peer) {
    return 'Nada que copiar de $peer';
  }

  @override
  String get discoverJobOnlyGuest => 'Nada suyo que copiar';

  @override
  String discoverJobOnlyGuestSub(String artist, String peer) {
    return '$artist solo aparece como invitado en los álbumes de $peer';
  }

  @override
  String discoverJobFromOther(String peer) {
    return 'Copiando desde $peer';
  }

  @override
  String get discoverJobDone => 'Terminado';

  @override
  String discoverJobCopiedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copiadas',
      one: '1 copiada',
    );
    return '$_temp0';
  }

  @override
  String discoverJobOwnedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ya eran tuyas',
      one: '1 ya era tuya',
    );
    return '$_temp0';
  }

  @override
  String discoverJobFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fallaron',
      one: '1 falló',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes fallaron',
      one: '1 álbum falló',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes omitidos',
      one: '1 álbum omitido',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobRetry => 'Reintentar';

  @override
  String get discoverJobAddAgain => 'Añadir de nuevo';

  @override
  String get discoverJobAddToQueue => 'Añadir a la cola';

  @override
  String get discoverMarkWaiting => 'en espera';

  @override
  String get discoverMarkCopying => 'copiando…';

  @override
  String discoverMarkCopyingCount(int done, int total) {
    return 'copiando $done de $total';
  }

  @override
  String get discoverMarkStopping => 'deteniendo…';

  @override
  String get discoverMarkInCollection => 'en tu colección';

  @override
  String get discoverMarkAlreadyYours => 'ya es tuyo';

  @override
  String get discoverMarkStopped => 'detenido';

  @override
  String get discoverMarkRefused => 'rechazado';

  @override
  String get discoverMarkFailed => 'falló';

  @override
  String get discoverMarkSkipped => 'omitido';

  @override
  String discoverCopiesCopying(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiando $count',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fallaron',
      one: '1 falló',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesLabel(String summary) {
    return 'Copias: $summary';
  }

  @override
  String get discoverCopiesTitle => 'Copias';

  @override
  String get discoverCopiesSectionCopying => 'Copiando';

  @override
  String get discoverCopiesSectionAttention => 'Detenidas o fallidas';

  @override
  String get discoverCopiesSectionFinished => 'Recién terminadas';

  @override
  String get discoverCopiesClearFinished => 'Borrar terminadas';

  @override
  String get discoverCopiesEmpty => 'Nada copiándose';

  @override
  String get discoverCopiesOpenDiscover => 'Abrir Descubrir';

  @override
  String get discoverCopiesLoadFailed => 'No se pudieron cargar tus copias';

  @override
  String get discoverCopiesLoadFailedSub =>
      'Tu servidor no respondió. Las copias siguen en marcha allí.';

  @override
  String get discoverCopiesLoading => 'Cargando tus copias';

  @override
  String get discoverCopiesKindSong => 'Canción';

  @override
  String get discoverCopiesKindAlbum => 'Álbum';

  @override
  String get discoverCopiesKindEvery => 'Todos los álbumes';

  @override
  String get discoverCopiesKindMissing => 'Lo que te falta';

  @override
  String discoverCopiesFrom(String peer) {
    return 'desde $peer';
  }

  @override
  String discoverCopiesEveryAlbumBy(String artist) {
    return 'Todos los álbumes de $artist';
  }

  @override
  String discoverCopiesMissingOf(String artist) {
    return '$artist · álbumes que no tienes';
  }

  @override
  String get discoverCopiesAlreadyFinished =>
      'Ya terminó · no hay nada que cancelar';

  @override
  String get discoverCopiesCancelFailed =>
      'No se pudo cancelar. Inténtalo de nuevo.';

  @override
  String get discoverCopiesDestChanged =>
      'No se pudo iniciar: cambió dónde se guardan los archivos — reinténtalo desde Guardar una copia';

  @override
  String discoverToastCopying(String title, String peer) {
    return 'Copiando $title desde $peer';
  }

  @override
  String discoverToastCopyingEvery(String artist, String peer) {
    return 'Copiando todos los álbumes de $artist desde $peer';
  }

  @override
  String discoverToastCopyingMissing(String artist, String peer) {
    return 'Copiando desde $peer los álbumes de $artist que no tienes';
  }

  @override
  String get discoverToastAdded => 'Añadido a tu colección';

  @override
  String get discoverToastAlreadyYours => 'Ya está en tu biblioteca';

  @override
  String discoverToastFailed(String reason) {
    return 'La copia falló: $reason';
  }

  @override
  String discoverToastStopped(String reason) {
    return 'Se detuvo antes de tiempo: $reason';
  }

  @override
  String get discoverToastLinkFailed => 'No se pudo abrir ese enlace';

  @override
  String discoverToastSaved(String path) {
    return 'Guardado · las copias van a $path';
  }

  @override
  String get discoverDestTitle => 'Dónde se guardan las copias';

  @override
  String get discoverDestTagDefault => 'predeterminado de la biblioteca';

  @override
  String get discoverDestTagYours => 'tuyo';

  @override
  String discoverDestLandsAt(String title) {
    return '$title se guarda en';
  }

  @override
  String get discoverDestFixLayout =>
      'Corrige el diseño para ver dónde se guardan los archivos';

  @override
  String discoverDestPathTooLong(int max) {
    return 'La ruta de esta canción pasaría de $max caracteres, más de lo que admite el servidor';
  }

  @override
  String get discoverDestLibrary => 'Biblioteca';

  @override
  String get discoverDestLayout => 'Diseño';

  @override
  String get discoverDestPresetArtistAlbum => 'Artista / Álbum';

  @override
  String get discoverDestPresetServer => 'Servidor / Artista / Álbum';

  @override
  String get discoverDestPresetServerFolders =>
      'Las mismas carpetas que en el servidor';

  @override
  String get discoverDestPresetLibrary => 'Diseño de la biblioteca';

  @override
  String get discoverDestPresetCustom => 'Personalizado';

  @override
  String get discoverDestCustomSub => 'Escribe tu propia ruta';

  @override
  String get discoverDestCustomField => 'Diseño personalizado';

  @override
  String discoverDestCustomHint(String example) {
    return 'p. ej. De amigos o $example';
  }

  @override
  String get discoverDestCustomHelp =>
      'Separa las carpetas con /. Las variables ordenan las copias por artista, álbum…; un nombre fijo pone todas las copias en la misma carpeta.';

  @override
  String get discoverDestCustomEmpty =>
      'Escribe una ruta para ver dónde se guardan los archivos';

  @override
  String get discoverDestInsertArtist => 'Insertar artista';

  @override
  String get discoverDestInsertAlbum => 'Insertar álbum';

  @override
  String get discoverDestInsertYear => 'Insertar año';

  @override
  String get discoverDestInsertGenre => 'Insertar género';

  @override
  String get discoverDestInsertAlbumArtist => 'Insertar artista del álbum';

  @override
  String get discoverDestInsertPeer => 'Insertar nombre del servidor';

  @override
  String get discoverDestInsertServerFolder => 'Insertar carpeta del servidor';

  @override
  String discoverDestErrUnknownVar(String name, String vars) {
    return 'Variable desconocida $name. Usa $vars.';
  }

  @override
  String discoverDestErrBraces(String example) {
    return 'Hay una llave fuera de lugar: las variables se escriben como $example.';
  }

  @override
  String discoverDestErrBaseBraces(String folder) {
    return '«$folder» es una carpeta elegida en otro dispositivo, pero en un diseño se lee como una variable. Cámbiale el nombre aquí o elige un diseño.';
  }

  @override
  String get discoverDestErrAbsolute =>
      'Un diseño no puede empezar con /: empieza dentro de la biblioteca.';

  @override
  String get discoverDestErrTraversal =>
      'Una ruta no puede contener carpetas «..».';

  @override
  String get discoverDestErrEmpty =>
      'Eso no crea ninguna carpeta: añade un nombre o una variable.';

  @override
  String get discoverDestErrHome => 'Una ruta no puede contener ~ ni \$HOME.';

  @override
  String get discoverDestErrGeneric => 'Esa ruta no se puede usar.';

  @override
  String get discoverDestErrDrive =>
      'Una ruta no puede usar una letra de unidad como C:.';

  @override
  String discoverDestErrTooLong(int max) {
    return 'Un diseño puede tener como máximo $max caracteres.';
  }

  @override
  String get discoverDestErrControl =>
      'Una ruta no puede contener tabulaciones ni otros caracteres de control.';

  @override
  String discoverDestMissing(String vars) {
    return 'Sin valor para esta canción, así que queda fuera de la ruta: $vars';
  }

  @override
  String get discoverDestGenreSlot => 'género';

  @override
  String get discoverDestArtistSlot => 'artista';

  @override
  String get discoverDestYearSlot => 'año';

  @override
  String get discoverDestServerFolderSlot => 'carpeta del servidor';

  @override
  String get discoverDestAlbumArtistSlot => 'album artist';

  @override
  String discoverKeepSlotNote(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots salen de las etiquetas de cada canción, así que estas canciones pueden acabar en más de una carpeta.',
      one:
          '$slots sale de las etiquetas de cada canción, así que estas canciones pueden acabar en más de una carpeta.',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteGenre(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots salen de las etiquetas de cada canción, así que estas canciones pueden acabar en más de una carpeta (si una canción no tiene género, esa carpeta se omite).',
      one:
          '$slots sale de las etiquetas de cada canción, así que estas canciones pueden acabar en más de una carpeta (si una canción no tiene género, esa carpeta se omite).',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteSong(String slots) {
    return '$slots sale de las etiquetas de la canción (si una canción no tiene género, esa carpeta se omite).';
  }

  @override
  String discoverKeepSlotNoteServer(String server) {
    return '$server sale de dónde está cada canción en el servidor, así que estas canciones pueden acabar en más de una carpeta.';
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
          '$slots salen de las etiquetas de cada canción y $server de dónde está en el servidor, así que estas canciones pueden acabar en más de una carpeta.',
      one:
          '$slots sale de las etiquetas de cada canción y $server de dónde está en el servidor, así que estas canciones pueden acabar en más de una carpeta.',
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
          '$slots salen de las etiquetas de cada canción y $server de dónde está en el servidor, así que estas canciones pueden acabar en más de una carpeta (si una canción no tiene género, esa carpeta se omite).',
      one:
          '$slots sale de las etiquetas de cada canción y $server de dónde está en el servidor, así que estas canciones pueden acabar en más de una carpeta (si una canción no tiene género, esa carpeta se omite).',
    );
    return '$_temp0';
  }

  @override
  String get discoverDestUseDefault =>
      'Usar el predeterminado de la biblioteca';

  @override
  String get discoverDestSaving => 'Guardando…';

  @override
  String get discoverDestLoadFailed =>
      'No se pudo cargar dónde se guardan las copias';

  @override
  String get discoverDestLoading => 'Cargando dónde se guardan las copias';

  @override
  String get discoverElsewhereExact => 'Páginas exactas';

  @override
  String get discoverElsewhereSearch => 'Buscar';

  @override
  String get discoverElsewhereMbRecording => 'Grabación en MusicBrainz';

  @override
  String get discoverElsewhereMbReleaseGroup =>
      'Grupo de lanzamientos en MusicBrainz';

  @override
  String get discoverElsewhereMbIsrc => 'ISRC en MusicBrainz';

  @override
  String get discoverElsewhereEmpty => 'No hay enlaces para esta canción';

  @override
  String get discoverElsewhereEmptySub =>
      'No tiene identificadores de MusicBrainz ni título o artista que buscar.';

  @override
  String get discoverElsewhereFailed => 'No se pudieron buscar enlaces ahora';

  @override
  String get discoverElsewhereLoading => 'Buscando enlaces';

  @override
  String get discoverElsewhereOpensOutside => 'Se abre fuera de la app';

  @override
  String get visualizerMilkdropTitle => 'Visualizador Milkdrop';

  @override
  String get visualizerShadertoyTitle => 'Visualizador ShaderToy';

  @override
  String get realAudioSynthesizedNote =>
      'Sin el permiso, el visualizador usa datos sintetizados.';

  @override
  String get realAudioDontAskAgain => 'No volver a preguntar';

  @override
  String get realAudioUseSynthesized => 'Usar datos sintetizados';

  @override
  String get realAudioUseReal => 'Usar audio real';

  @override
  String get queueSharePlaylist => 'Compartir lista de reproducción';

  @override
  String get autoDjStopShort => 'Detener';

  @override
  String get autoDjPlayFrom => 'Reproducir desde';

  @override
  String get autoDjAllServers => 'Todos los servidores';

  @override
  String autoDjServersTakingPart(int count, int total) {
    return '$count de $total';
  }

  @override
  String get autoDjQuickSettings => 'Ajustes rápidos de Auto DJ';

  @override
  String get autoDjAllSettings => 'Todos los ajustes de Auto DJ';

  @override
  String autoDjServerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores',
      one: '1 servidor',
    );
    return '$_temp0';
  }

  @override
  String get autoDjFirstSong => 'Primera canción';

  @override
  String get autoDjFirstSongRandom => 'Aleatoria';

  @override
  String get autoDjFirstSongChoose => 'Elegir';

  @override
  String autoDjPercent(int pct) {
    return '$pct %';
  }

  @override
  String get autoDjDrift => 'Evolucionar';

  @override
  String get autoDjStayClose => 'Quedarse cerca';

  @override
  String get autoDjGenres => 'Géneros';

  @override
  String get autoDjGenresOnly => 'Solo';

  @override
  String get autoDjGenresSkip => 'Omitir';

  @override
  String autoDjGenresSkipValue(String genres) {
    return 'Sin $genres';
  }

  @override
  String get autoDjRating => 'Valoración';

  @override
  String autoDjRatingValue(String stars) {
    return '$stars★+';
  }

  @override
  String get autoDjAny => 'Cualquiera';

  @override
  String autoDjLengthOver(String min) {
    return '$min+';
  }

  @override
  String autoDjLengthUnder(String max) {
    return 'Menos de $max';
  }

  @override
  String autoDjLengthBetween(String min, String max) {
    return '$min–$max';
  }

  @override
  String get autoDjIncludeUnknown => 'Incluir desconocidas';

  @override
  String get autoDjLengthShortest => 'Mínimo';

  @override
  String get autoDjLengthLongest => 'Máximo';

  @override
  String get autoDjWheelHours => 'h';

  @override
  String get autoDjTempo => 'Beatmatching';

  @override
  String get autoDjSkipWords => 'Palabras a omitir';

  @override
  String get autoDjBatch => 'Lote';

  @override
  String get autoDjVaries => 'Varía';

  @override
  String autoDjMax(int count) {
    return 'máx. $count';
  }

  @override
  String autoDjNeedsServer(String version) {
    return 'Servidor $version+';
  }

  @override
  String get autoDjDiscoveryOff => 'Sin descubrimiento';

  @override
  String get autoDjStillScanning => 'Aún escaneando';

  @override
  String get autoDjTooStrict => 'Demasiado estricto';

  @override
  String get autoDjNotOnPeers => 'No en pares';

  @override
  String get autoDjNoMoodData => 'Sin datos de ánimo';

  @override
  String get autoDjOtherModel => 'Otro modelo de audio';

  @override
  String get autoDjUnreachable => 'Inaccesible';

  @override
  String get autoDjRemember => 'Recordar';

  @override
  String get autoDjGenresNone => 'Sin géneros';

  @override
  String get autoDjNoMatches => 'Sin resultados';

  @override
  String get autoDjRecentlyPlayed => 'Reproducido recientemente';

  @override
  String get autoDjFirstSongRecent => 'Recientes';

  @override
  String get autoDjFilters => 'Filtros';

  @override
  String get autoDjMatch => 'Afinidad';

  @override
  String get autoDjLearnFromSkips => 'Aprender de los saltos';

  @override
  String get autoDjLearnFromSkipsHint =>
      'Saltar una canción evitará que se elijan canciones similares';

  @override
  String get autoDjNeedsNewerServer => 'Requiere un servidor más reciente';

  @override
  String get autoDjSeeds => 'Canciones base';

  @override
  String get autoDjSeedsDriftHint =>
      'Las canciones se renuevan con regularidad. Fija una canción para que se quede.';

  @override
  String get autoDjSeedsStayCloseHint =>
      'Ahora todas las canciones están fijadas. No se añadirán canciones nuevas.';

  @override
  String get autoDjMoreLike => 'Más como estas';

  @override
  String get autoDjLessLike => 'Menos como estas';

  @override
  String get autoDjAddSong => 'Añadir canción';

  @override
  String get autoDjAddSongFromLibrary => 'Elegir una canción de la biblioteca';

  @override
  String get autoDjSeedPickBannerMore =>
      'Elige una canción para «Más como estas» — toca una pista en cualquier parte de la biblioteca';

  @override
  String get autoDjSeedPickBannerLess =>
      'Elige una canción para «Menos como estas» — toca una pista en cualquier parte de la biblioteca';

  @override
  String get autoDjUpNext => 'A continuación';

  @override
  String get autoDjMoreLikeThis => 'Más como esta';

  @override
  String get autoDjLessLikeThis => 'Menos como esta';

  @override
  String autoDjSeedPin(String title) {
    return 'Fijar $title';
  }

  @override
  String autoDjSeedMenu(String title) {
    return 'Opciones de $title';
  }

  @override
  String get autoDjSonicMatch => 'Grado de similitud sonora';

  @override
  String get autoDjSearchSongs => 'Buscar canciones';

  @override
  String get autoDjSeedMode => 'Evolucionar o quedarse cerca';

  @override
  String get autoDjClearPinsOnQueueClear =>
      'Quitar las canciones fijadas al vaciar la cola';

  @override
  String get autoDjSkipped => 'Saltadas';

  @override
  String get browseLoadFailed =>
      'Couldn\'t load this from the server. Check the connection and try again.';

  @override
  String get settingsSectionVisualizer => 'Visualizador';

  @override
  String get settingsOfflineQueueFooter =>
      'Solo descargas de la cola. Lo que descargas tú se conserva siempre.';

  @override
  String settingsAutoDownloadCapValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '$count canción',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoDownloadCapHint => '0 = sin límite';

  @override
  String get settingsStartupRecentHint => 'Añadido recientemente';

  @override
  String settingsLetterStripValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count+ elementos',
      one: '$count+ elementos',
      zero: 'Siempre',
    );
    return '$_temp0';
  }

  @override
  String get settingsLetterStripHint =>
      'En listas A–Z. En las más cortas, los nombres largos ocupan varias líneas.';

  @override
  String get settingsHistoryFooter =>
      'Los servidores solo envían reproducciones a Last.fm si tienen una cuenta vinculada.';

  @override
  String get settingsHistoryEmpty => 'Vacío';

  @override
  String get settingsHistoryOffTitle => '¿Dejar de registrar reproducciones?';

  @override
  String settingsHistoryOffBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Esto borra el historial de escucha de este teléfono, incluidas $count reproducciones sin sincronizar. Los servidores conservan el suyo.',
      one:
          'Esto borra el historial de escucha de este teléfono, incluida $count reproducción sin sincronizar. Los servidores conservan el suyo.',
      zero:
          'Esto borra el historial de escucha de este teléfono. Los servidores conservan el suyo.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryOffConfirm => 'Desactivar';

  @override
  String get settingsHistoryClearTitle => '¿Borrar historial?';

  @override
  String get settingsResetTitle => '¿Restablecer ajustes?';

  @override
  String get settingsResetBody =>
      'También restablece el ecualizador, la transcodificación y algunas opciones fuera de los ajustes. Se conservan servidores, descargas, historial de escucha y preajustes guardados.';

  @override
  String get settingsResetBodyIos =>
      'También restablece la transcodificación y algunas opciones fuera de los ajustes. Se conservan servidores, descargas e historial de escucha.';

  @override
  String get ytdlTitle => 'Añadir desde YouTube';

  @override
  String ytdlHomeAdding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en curso',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count añadidas',
      one: '$count añadida',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fallaron',
      one: '$count falló',
    );
    return '$_temp0';
  }

  @override
  String get ytdlPasteHint => 'Pega un enlace de YouTube';

  @override
  String get ytdlPasteFromClipboard => 'Pegar del portapapeles';

  @override
  String ytdlLandsIn(String path) {
    return 'Se guarda en $path';
  }

  @override
  String get ytdlLimits =>
      'Un vídeo por enlace · el servidor se detiene a los 500 MB o tras una hora · sin directos ni listas de reproducción';

  @override
  String get ytdlEmptyTitle =>
      'Pega un enlace para añadir una canción a tu biblioteca.';

  @override
  String get ytdlEmptyWebApp =>
      'Las canciones añadidas desde el reproductor web también aparecen aquí.';

  @override
  String ytdlLinkShortSent(String link) {
    return 'Enlace corto: se envía como $link';
  }

  @override
  String ytdlLinkSentAs(String link) {
    return 'Se envía como $link';
  }

  @override
  String get ytdlLinkNotYoutube =>
      'Eso no es un enlace de YouTube. Pega uno de youtube.com o youtu.be.';

  @override
  String get ytdlLinkPlaylist =>
      'Es una lista de reproducción. Abre uno de sus vídeos y copia ese enlace.';

  @override
  String get ytdlLinkInPlaylist =>
      'Solo este vídeo, no la lista de reproducción.';

  @override
  String get ytdlLinkLive =>
      'Los directos no se pueden guardar. Si este ya terminó, puede que funcione.';

  @override
  String get ytdlLinkLiveOlder =>
      'Este servidor no detiene los directos. Añádelo solo si el directo ya terminó.';

  @override
  String get ytdlLookupReading => 'Leyendo el vídeo…';

  @override
  String get ytdlLookupSlow => 'Todavía buscando — YouTube a veces tarda.';

  @override
  String get ytdlLookupEnterYourself => 'Introducir los datos a mano';

  @override
  String get ytdlLookupFailed =>
      'No se pudieron leer los datos de este vídeo. Puede que sea privado, tenga restricción de edad o esté bloqueado para el servidor.';

  @override
  String get ytdlLookupTimedOut =>
      'El servidor tardó demasiado — puede que aún esté preparando su herramienta de YouTube. Inténtalo de nuevo en un minuto.';

  @override
  String get ytdlLookupEnterDetails => 'Introducir datos';

  @override
  String get ytdlLookupNoTags =>
      'Aún no hay etiquetas, así que va a la carpeta raíz de la biblioteca.';

  @override
  String get ytdlLookupFailedUsingYours =>
      'No se pudieron leer los datos de este vídeo · Se usarán los tuyos.';

  @override
  String get ytdlLateFound => 'Se encontraron datos para este vídeo';

  @override
  String get ytdlLateUseThem => 'Usarlos';

  @override
  String get ytdlLateEditsStay => 'Tus cambios se mantienen.';

  @override
  String get ytdlOffline =>
      'Estás sin conexión — la búsqueda se hará cuando vuelvas a conectarte.';

  @override
  String get ytdlYtdlpMissing =>
      'Este servidor aún no puede añadir desde YouTube. Pide a su administrador que configure yt-dlp.';

  @override
  String get ytdlCardNoAlbum => 'Sin álbum';

  @override
  String get ytdlSourceMusic => 'Etiquetas de YouTube Music';

  @override
  String get ytdlSourceSplit => 'Artista y título tomados del título del vídeo';

  @override
  String get ytdlSourceSplitAgrees =>
      'Artista y título tomados del título del vídeo · coincide con el artista que indica YouTube';

  @override
  String get ytdlSourceChannel =>
      'El artista puede ser el nombre del canal — compruébalo';

  @override
  String ytdlCleanedFrom(String title) {
    return 'Limpiado a partir de «$title»';
  }

  @override
  String get ytdlUndoAll => 'Deshacer todo';

  @override
  String get ytdlEditTags => 'Editar etiquetas';

  @override
  String get ytdlFieldTitle => 'Título';

  @override
  String get ytdlHelpMusic => 'De YouTube Music';

  @override
  String get ytdlHelpVideoTitle => 'Del título del vídeo';

  @override
  String get ytdlHelpVideoTitleCleaned => 'Del título del vídeo, limpiado';

  @override
  String get ytdlHelpYoutubeArtist => 'Del campo de artista de YouTube';

  @override
  String get ytdlHelpYoutubeArtistCheck =>
      'Del campo de artista de YouTube — compruébalo';

  @override
  String ytdlHelpYoutubeArtistStripped(String removed) {
    return 'Del campo de artista de YouTube, sin «$removed» — compruébalo';
  }

  @override
  String get ytdlHelpEdited => 'Editado';

  @override
  String get ytdlBlankTitle =>
      'Vacío: el archivo lleva el título del propio vídeo.';

  @override
  String get ytdlBlankArtistMusic =>
      'Vacío: el archivo conserva el artista de YouTube Music.';

  @override
  String ytdlBlankArtistGuess(String name) {
    return 'Vacío: el archivo lleva el artista que supone YouTube, a menudo el nombre del canal tal cual (aquí «$name»).';
  }

  @override
  String get ytdlBlankArtistGuessUnnamed =>
      'Vacío: el archivo lleva el artista que supone YouTube, a menudo el nombre del canal tal cual.';

  @override
  String get ytdlBlankAlbumSingle => 'Déjalo vacío si es un sencillo';

  @override
  String get ytdlBlankAlbumKeeps =>
      'Vacío: se conserva la etiqueta de álbum de YouTube';

  @override
  String get ytdlBlankYear =>
      'Vacío: el archivo lleva el año de subida a YouTube.';

  @override
  String get ytdlYearInvalid => 'Un año tiene 4 cifras, como 2001';

  @override
  String ytdlRestoreSplit(String separator) {
    return 'Separado por $separator';
  }

  @override
  String ytdlOrYoutubeArtist(String name) {
    return 'O el artista de YouTube: $name';
  }

  @override
  String get ytdlSwap => 'Intercambiar artista y título';

  @override
  String get ytdlSavesTo => 'Se guarda en';

  @override
  String get ytdlSavesHere => 'Se guarda aquí';

  @override
  String get ytdlNewTag => 'nueva';

  @override
  String get ytdlSampleFile => 'archivo';

  @override
  String get ytdlSampleFileStem => 'Titulo_del_video';

  @override
  String ytdlFileAbout(String name) {
    return 'algo como $name';
  }

  @override
  String ytdlFileAboutLettersDropped(String name) {
    return 'algo como $name · las letras fuera de A–Z se quitan de los nombres de archivo';
  }

  @override
  String get ytdlCheckFailed => 'No se pudo comprobar esta carpeta';

  @override
  String get ytdlJustThisSong => 'Solo esta canción';

  @override
  String get ytdlUndo => 'Deshacer';

  @override
  String ytdlClash(String name) {
    return 'Parece que ya hay algo como «$name» en esta carpeta. El servidor no lo reemplazará, así que lo más probable es que falle.';
  }

  @override
  String get ytdlClashChangeFormat =>
      'Cambiar formato — otro formato crea otro archivo';

  @override
  String ytdlClashOlder(String name) {
    return 'Ya hay un archivo llamado «$name» en esta carpeta. Este servidor volvería a etiquetar ese archivo en lugar de añadir uno nuevo.';
  }

  @override
  String get ytdlChangeFormat => 'Cambiar formato';

  @override
  String get ytdlAddToLibrary => 'Añadir a la biblioteca';

  @override
  String get ytdlAddHere => 'Añadir aquí';

  @override
  String get ytdlAddAnyway => 'Añadir igualmente';

  @override
  String get ytdlAlreadyAdding => 'Ya se está añadiendo a esta carpeta';

  @override
  String get ytdlFormatMenuTitle => 'El mejor audio del vídeo, guardado como';

  @override
  String ytdlFormatRemembered(String server) {
    return 'Recordado para $server';
  }

  @override
  String get ytdlFormatMp3Help => 'Se reproduce en todas partes';

  @override
  String get ytdlFormatM4aHelp => 'Ideal para dispositivos Apple';

  @override
  String get ytdlFormatOpusHelp =>
      'Suele ser el audio original de YouTube, sin convertir';

  @override
  String get ytdlFormatFlacHelp =>
      'Más grande, pero no mejor que el sonido del vídeo';

  @override
  String get ytdlFormatWavHelp => 'El más grande, sin carátula';

  @override
  String get ytdlErrFfmpeg =>
      'El servidor no puede convertir audio ahora mismo. Inténtalo más tarde o pregunta a su administrador.';

  @override
  String get ytdlErrUploadsOff =>
      'Tu cuenta no puede añadir archivos a este servidor.';

  @override
  String ytdlErrLibraryGone(String library) {
    return 'Ya no puedes añadir archivos a «$library». Elige otra biblioteca.';
  }

  @override
  String ytdlErrLibraryGoneSheet(String library) {
    return 'Ya no puedes añadir archivos a «$library».';
  }

  @override
  String get ytdlErrNoRoute => 'Este servidor no permite añadir desde YouTube.';

  @override
  String ytdlErrFormatOff(String format) {
    return 'Este servidor ya no guarda en $format';
  }

  @override
  String get ytdlErrPickAnother => 'elige otro';

  @override
  String get ytdlErrBadRequest =>
      'El servidor no aceptó algo de este enlace. Inténtalo de nuevo.';

  @override
  String get ytdlErrServer => 'Algo salió mal en el servidor.';

  @override
  String ytdlErrOther(String message) {
    return 'El servidor respondió: «$message»';
  }

  @override
  String ytdlErrMkdir(String folder) {
    return 'No se pudo crear la carpeta «$folder».';
  }

  @override
  String get ytdlSectionAdding => 'Añadiendo';

  @override
  String get ytdlSectionAddingNote =>
      'Se ejecuta en el servidor · no se puede detener desde la app';

  @override
  String get ytdlSectionNeedsLook => 'Por revisar';

  @override
  String get ytdlSectionAdded => 'Añadidas';

  @override
  String ytdlRowAdding(int minutes, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Añadiendo · $minutes min · $format',
    );
    return '$_temp0';
  }

  @override
  String get ytdlRowStartUnsure =>
      'Empezando… el servidor aún no ha respondido';

  @override
  String get ytdlRowNotSureStarted => 'No se sabe si empezó';

  @override
  String get ytdlRowNotFound => 'No se encontró en el servidor';

  @override
  String get ytdlRowClash =>
      'Falló · parece que ya hay un archivo con este nombre. No se reemplazó nada.';

  @override
  String get ytdlRowFailed =>
      'Falló · el servidor no dijo por qué. Causas habituales: un directo, un rechazo de YouTube al servidor, 500 MB o una hora.';

  @override
  String get ytdlRowFailedOlder =>
      'Falló · el servidor no dijo por qué. Puede que YouTube haya rechazado al servidor.';

  @override
  String get ytdlRowNotSureFinished =>
      'No se sabe si terminó · acabó mientras la app no estaba activa y el servidor no tiene registro de ello';

  @override
  String get ytdlRowWaiting => 'Esperando conexión';

  @override
  String get ytdlRowFileMissing => 'Falta el archivo';

  @override
  String get ytdlRowHide => 'Ocultar de esta lista';

  @override
  String get ytdlRowChangeFormatRetry => 'Cambiar formato y reintentar';

  @override
  String get ytdlRowShowFolder => 'Mostrar carpeta';

  @override
  String get ytdlRowShowInFolder => 'Mostrar en la carpeta';

  @override
  String get ytdlShowEarlier => 'Mostrar anteriores';

  @override
  String get ytdlWhereTitle => 'Dónde se guardan las canciones nuevas';

  @override
  String ytdlWhereSub(String server) {
    return 'Se recuerda en este teléfono para $server · las copias de Descubrir tienen su propio ajuste.';
  }

  @override
  String ytdlWhereLandsAt(String title) {
    return '«$title» se guarda en';
  }

  @override
  String get ytdlWhereLandsAtSample => 'Una canción se guarda en';

  @override
  String get ytdlWhereSampleNote =>
      'Se muestra con palabras de ejemplo hasta que pegues un enlace.';

  @override
  String ytdlWhereFileNote(String title) {
    return 'El nombre del archivo sale del título del vídeo; tu biblioteca muestra «$title».';
  }

  @override
  String ytdlWhereAlwaysEmpty(String vars) {
    return 'Siempre sin valor en las canciones de YouTube, así que queda fuera: $vars';
  }

  @override
  String get ytdlWhereSetByDiscover => 'Definida por Descubrir';

  @override
  String get ytdlLayoutTop => 'Raíz de la biblioteca';

  @override
  String get ytdlLayoutTopSub => 'Sin carpetas';

  @override
  String get ytdlLayoutDiscover => 'Igual que Descubrir';

  @override
  String get ytdlWhereUseForSong => 'Usar para esta canción';

  @override
  String get ytdlWhereNoMkdir =>
      'Tu cuenta no puede crear carpetas, así que solo sirven las que ya existen. «Raíz de la biblioteca» siempre funciona.';

  @override
  String get ytdlCustomHelp =>
      'Separa las carpetas con /. No hay TITLE — el nombre del archivo siempre sale del título del vídeo.';

  @override
  String ytdlErrNeverVar(String name, String vars) {
    return '$name nunca tiene valor en las canciones de YouTube. Usa $vars.';
  }

  @override
  String get ytdlErrBadChars =>
      'Un nombre de carpeta no puede contener : * ? \" < > ni |.';

  @override
  String ytdlTrapEmpty(String folder) {
    return 'No hay nada para rellenar esta carpeta, así que se llama «$folder». Añade un álbum y un año, o elige otro diseño.';
  }

  @override
  String ytdlTrapNoYear(String folder) {
    return 'Esta canción no tiene año, así que la carpeta queda como «$folder». El archivo sigue llevando el año de subida a YouTube como etiqueta.';
  }

  @override
  String ytdlTrapOther(String folder) {
    return 'Hay una etiqueta vacía, así que la carpeta queda como «$folder». Rellena las etiquetas o elige otro diseño.';
  }

  @override
  String get ytdlTrapAddYear => 'Añadir un año';

  @override
  String ytdlNoMkdirNew(String folder) {
    return '«$folder» aún no existe y tu cuenta no puede crear carpetas.';
  }

  @override
  String get ytdlNoMkdirUnchecked =>
      'Tu cuenta no puede crear carpetas y no se pudo comprobar esta carpeta.';

  @override
  String ytdlSaveToInstead(String path) {
    return 'Guardar en $path en su lugar';
  }

  @override
  String get ytdlChooseFolderLink => 'Elegir una carpeta…';

  @override
  String get ytdlChooseTitle => 'Elegir una carpeta';

  @override
  String get ytdlChooseSub =>
      'Tu cuenta no puede crear carpetas, así que elige una que ya exista.';

  @override
  String get ytdlChooseEmpty => 'No hay carpetas aquí.';

  @override
  String get ytdlExplorerEntry => 'Añadir aquí desde YouTube';

  @override
  String ytdlSheetInto(String path) {
    return 'En $path';
  }

  @override
  String get ytdlSortSubfolders => 'Ordenar en subcarpetas…';

  @override
  String get ytdlSubfoldersTitle => 'Ordenar en subcarpetas';

  @override
  String get ytdlSubfoldersHere => 'La carpeta en la que estás';

  @override
  String get ytdlSubfoldersRightHere => 'Aquí mismo';

  @override
  String get ytdlSubfoldersNone => 'Sin subcarpetas';

  @override
  String ytdlSubfoldersNew(int count, String folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se crearán $count carpetas nuevas: $folders',
      one: 'Se creará $count carpeta nueva: $folders',
    );
    return '$_temp0';
  }

  @override
  String ytdlStripAdding(String title) {
    return 'Añadiendo «$title»…';
  }

  @override
  String ytdlStripAddingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadiendo $count vídeos…',
      one: 'Añadiendo $count vídeo…',
    );
    return '$_temp0';
  }

  @override
  String get ytdlStripSeeAll => 'Ver todo';

  @override
  String get ytdlStripDetails => 'Detalles';

  @override
  String ytdlToastAdded(String title, String path) {
    return 'Se añadió «$title» a $path';
  }

  @override
  String ytdlCouldntAdd(String title) {
    return 'No se pudo añadir «$title»';
  }

  @override
  String ytdlToastSaved(String path) {
    return 'Guardado · las canciones nuevas van a $path';
  }

  @override
  String get ytdlToastHidden => 'Se ocultó. El servidor sigue añadiéndola.';

  @override
  String get ytdlA11yLinkField => 'Enlace de YouTube';

  @override
  String get ytdlA11yClearLink => 'Borrar enlace';

  @override
  String ytdlA11yFormat(String format) {
    return 'Formato, $format';
  }

  @override
  String ytdlA11yPutBack(String fragment) {
    return 'Restaurar $fragment';
  }

  @override
  String get ytdlA11yUndoSplit => 'Deshacer la separación por el guion';

  @override
  String get ytdlA11yUndoSplitColon =>
      'Deshacer la separación por los dos puntos';

  @override
  String ytdlA11yMoreFor(String title) {
    return 'Más opciones de $title';
  }

  @override
  String get ytdlA11yAdding => 'Añadiendo';

  @override
  String get ytdlA11yNewFolder => 'una carpeta nueva';

  @override
  String ytdlCrumbThen(String previous, String next) {
    return '$previous, luego $next';
  }

  @override
  String ytdlCrumbNew(String folder) {
    return '$folder, una carpeta nueva';
  }

  @override
  String ytdlCrumbFile(String path, String file) {
    return '$path, archivo $file';
  }

  @override
  String get ytdlCrumbEmptyBrackets => 'paréntesis vacíos';

  @override
  String ytdlCrumbWithEmptyBrackets(String folder) {
    return '$folder con paréntesis vacíos';
  }

  @override
  String ytdlA11yVarUsed(String name) {
    return '$name, en uso';
  }

  @override
  String get ytdlA11yInsertVariable => 'Insertar una variable';

  @override
  String get ytdlA11yLocked => 'Bloqueado';

  @override
  String get ytdlA11yFolderPath => 'Ruta de la carpeta';

  @override
  String ytdlA11yUpTo(String folder) {
    return 'Subir a $folder';
  }

  @override
  String get ytdlA11yCover => 'Carátula';

  @override
  String ytdlSummaryBy(String title, String artist) {
    return '$title, de $artist';
  }

  @override
  String ytdlSummaryAlbum(String album) {
    return 'álbum $album';
  }

  @override
  String get ytdlSummaryNoAlbum => 'sin álbum';

  @override
  String ytdlSummary(String details, String source, String path) {
    return '$details. $source. Se guarda en $path.';
  }

  @override
  String get ytdlErrAddOffline =>
      'Estás sin conexión — inténtalo de nuevo cuando vuelvas a conectarte.';

  @override
  String get ytdlHelpVideoRelease => 'De la fecha de publicación del vídeo';

  @override
  String get ytdlChooseLoading => 'Cargando carpetas';

  @override
  String get ytdlRowNoConnection =>
      'No empezó · el teléfono no pudo contactar con el servidor';

  @override
  String ytdlServerUnreachable(String server) {
    return 'No se pudo contactar con $server. Comprueba que esté en marcha e inténtalo de nuevo.';
  }

  @override
  String ytdlErrAddUnreachable(String server) {
    return 'No se pudo contactar con $server — comprueba que esté en marcha e inténtalo de nuevo.';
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
  String get queuePlayNext => 'Reproducir a continuación';

  @override
  String queuePlaysNext(String title) {
    return 'A continuación: $title';
  }

  @override
  String get queueRemoveFromQueue => 'Quitar de la cola';

  @override
  String queueRemovedSong(String title) {
    return 'Se quitó de la cola: $title';
  }

  @override
  String get queueUndo => 'Deshacer';

  @override
  String get queueHoldHint =>
      'Mantén pulsada una canción para ver sus opciones. Deslízala para quitarla.';

  @override
  String get discoverToastView => 'Ver';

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
  String get discoverLeadPinned => 'Fijado en esta canción';

  @override
  String discoverLeadMatchTo(int percent, String seed) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString % de coincidencia con «$seed»';
  }

  @override
  String discoverLeadMatch(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString % de coincidencia';
  }

  @override
  String get discoverLeadCopyTitle => 'Copiar título';

  @override
  String get discoverLeadPreviewLabel => 'Vista previa de 30 segundos';

  @override
  String get discoverLeadPreviewTap => 'Toca para escuchar 30 segundos';

  @override
  String get discoverLeadPreviewLookingUp => 'Buscando…';

  @override
  String get discoverLeadPreviewNone => 'No se encontró vista previa';

  @override
  String get discoverLeadPreviewBusy =>
      'Ocupado — inténtalo de nuevo en un minuto';

  @override
  String get discoverLeadPreviewUnavailable => 'No disponible ahora mismo';

  @override
  String discoverLeadPreviewProgress(String position, String length) {
    return '$position de $length';
  }

  @override
  String discoverLeadPreviewPlayA11y(String provider) {
    return 'Reproducir la vista previa de $provider';
  }

  @override
  String discoverLeadPreviewStopA11y(String provider) {
    return 'Detener la vista previa de $provider';
  }

  @override
  String discoverLeadPreviewOpenIn(String service) {
    return 'Abrir en $service';
  }

  @override
  String discoverLeadMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'coincide $percentString %';
  }

  @override
  String discoverLeadLooseMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'dudosa $percentString %';
  }

  @override
  String discoverLeadYtIdle(String query) {
    return 'Busca el vídeo más parecido a «$query» · aún no se añade nada';
  }

  @override
  String get discoverLeadYtSearch => 'Buscar en YouTube';

  @override
  String get discoverLeadYtSearchingTag => 'Buscando';

  @override
  String discoverLeadYtAsking(String query) {
    return 'Preguntando a YouTube por «$query»…';
  }

  @override
  String get discoverLeadYtStopWaiting => 'Dejar de esperar';

  @override
  String get discoverLeadYtSlowHint =>
      'YouTube puede tardar un minuto. Puedes cerrar esto — el servidor sigue buscando y recuerda la respuesta durante unas horas.';

  @override
  String discoverLeadYtFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vídeos encontrados · elige uno',
      one: '$countString vídeo encontrado',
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
      other: '$countString más',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtFewer => 'Menos';

  @override
  String get discoverLeadYtUploadsA11y => 'Vídeos de YouTube';

  @override
  String get discoverLeadYtOpenOnYoutube => 'Abrir en YouTube';

  @override
  String get discoverLeadYtAddThis => 'Añadir este';

  @override
  String get discoverLeadYtOnlyPick => 'Solo se añade el vídeo que elijas.';

  @override
  String discoverLeadYtNothing(String query) {
    return 'YouTube no tiene nada parecido a «$query»';
  }

  @override
  String get discoverLeadYtSearchAgain => 'Buscar de nuevo';

  @override
  String get discoverLeadYtBusy =>
      'YouTube está ocupado en este servidor — inténtalo de nuevo en un minuto.';

  @override
  String get discoverLeadYtCouldnt =>
      'No se pudo buscar en YouTube ahora mismo.';

  @override
  String get discoverLeadYtTimedOut =>
      'YouTube no respondió a tiempo. Puede que el servidor aún termine — vuelve a buscar en un minuto.';

  @override
  String get discoverLeadYtSomeoneElse =>
      'Otra persona de este servidor está añadiendo esto ahora mismo — inténtalo de nuevo en un momento.';

  @override
  String discoverLeadYtQueueFull(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tienes $countString en espera o en curso — deja que terminen algunos primero.',
      one:
          'Tienes $countString en espera o en curso — deja que termine primero.',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtQueueFullNoCount =>
      'Demasiados en espera — deja que terminen algunos primero.';

  @override
  String get discoverLeadYtStartFailed =>
      'No se pudo iniciar. Inténtalo de nuevo.';

  @override
  String get discoverLeadYtAlreadyAdding =>
      'Ya se está añadiendo otro vídeo de esta canción.';

  @override
  String get discoverLeadAddOff =>
      'Se acaba de desactivar la opción de añadir canciones para tu cuenta.';

  @override
  String get discoverLeadOptionOff =>
      'Esa opción se acaba de desactivar en este servidor.';

  @override
  String get discoverJobYtChecking => 'Comprobando el vídeo';

  @override
  String get discoverJobYtSearching => 'Buscando en YouTube';

  @override
  String get discoverJobYtFetching => 'Obteniendo de YouTube';

  @override
  String discoverJobYtFetchingPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Obteniendo de YouTube · $percentString %';
  }

  @override
  String get discoverJobYtTagging => 'Etiquetando';

  @override
  String get discoverJobYtFiling => 'Colocándola en tu biblioteca';

  @override
  String discoverJobYtFromChannel(String channel) {
    return 'de $channel';
  }

  @override
  String get discoverJobAddFailed => 'No se pudo añadir';

  @override
  String get discoverJobYtCancelled => 'Detenido · no se añadió nada';

  @override
  String get discoverJobYtChooseAnother => 'Elegir otro';

  @override
  String get discoverJobYtErrBroken =>
      'YouTube no funciona en este servidor ahora mismo.';

  @override
  String discoverJobYtErrNotClose(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Nada en YouTube se parecía lo suficiente (mejor coincidencia: $percentString %).';
  }

  @override
  String discoverJobYtErrNoResults(String query) {
    return 'YouTube no encontró nada para «$query».';
  }

  @override
  String get discoverJobYtErrLive => 'Ese vídeo es un directo — elige otro.';

  @override
  String discoverJobYtErrTooBig(int size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return 'Ese vídeo supera el tamaño que permite este servidor ($sizeString MB).';
  }

  @override
  String get discoverJobYtErrTooBigNoSize =>
      'Ese vídeo supera el tamaño que permite este servidor.';

  @override
  String get discoverJobYtErrUnreadable =>
      'No se pudo leer ese vídeo — elige otro.';

  @override
  String get discoverJobYtErrTooLong => 'Tardó más de 30 minutos y se detuvo.';

  @override
  String get discoverJobYtErrRefused =>
      'YouTube se negó a entregarlo — inténtalo más tarde.';

  @override
  String get discoverJobYtErrNoTitle =>
      'Esta canción no tiene artista ni título que buscar.';

  @override
  String get discoverJobYtErrNoLibrary =>
      'No hay ninguna biblioteca a la que puedas añadir archivos.';

  @override
  String get discoverJobYtErrLayout =>
      'Tu diseño de carpetas no puede ubicar esta canción.';

  @override
  String get discoverJobYtErrAccountGone =>
      'La cuenta que lo pidió ya no existe.';

  @override
  String get discoverJobYtErrOther => 'Algo salió mal.';

  @override
  String discoverToastAddingYt(String title) {
    return 'Añadiendo $title desde YouTube';
  }

  @override
  String discoverToastAddFailedYt(String reason) {
    return 'No se pudo añadir desde YouTube: $reason';
  }

  @override
  String get discoverCopiesDestChangedYt =>
      'No se pudo iniciar: cambió dónde se guardan los archivos — abre la canción y añádela de nuevo';

  @override
  String get discoverLeadYtChangeHint =>
      'Cambiar dónde se guardan las canciones añadidas';

  @override
  String get discoverCopiesDestChangedYtMoved =>
      'No se pudo iniciar: cambió dónde se guardan los archivos';

  @override
  String get discoverCopiesAddThere => 'Añadir allí';

  @override
  String get peerRecsTitle => 'Recomendaciones de pares';

  @override
  String get peerRecsAll => 'Todos';

  @override
  String get peerRecsAdding => 'Cargando…';

  @override
  String get peerRecsNoRoom => 'Sin espacio';

  @override
  String get peerRecsNoPeers => 'Aún no hay pares';

  @override
  String get peerRecsNothingNew => 'Nada nuevo';

  @override
  String get peerRecsPreviewAll => 'Escuchar todas';

  @override
  String get peerRecsCopyList => 'Copiar lista';

  @override
  String get peerRecsCopied => 'Copiado';

  @override
  String get peerRecsNoPreview => 'Sin vista previa';

  @override
  String get peerRecsPeers => 'Pares';

  @override
  String get peerRecsOffline => 'sin conexión';

  @override
  String peerRecsAddPeer(String name) {
    return 'Añadir $name';
  }

  @override
  String peerRecsPreviewTrack(String title) {
    return 'Escuchar vista previa de $title';
  }

  @override
  String peerRecsPauseTrack(String title) {
    return 'Pausar vista previa de $title';
  }

  @override
  String get peerRecsNextPreview => 'Siguiente vista previa';

  @override
  String get queueSavePlaylist => 'Guardar lista de reproducción';

  @override
  String get queueSaveEmptyBody =>
      'Añade canciones a la cola antes de guardarla.';

  @override
  String get queueSaveBlockedTitle => 'No se puede guardar esta cola';

  @override
  String get queueSaveLocalOnlyBody =>
      'La cola contiene canciones que solo están en este dispositivo (en ningún servidor). Una lista de reproducción se guarda en un servidor, así que todas las canciones de la cola deben provenir de un único servidor.';

  @override
  String queueSaveMultiServerBody(int count, String names) {
    return 'La cola mezcla canciones de $count servidores ($names). Una lista de reproducción se guarda en un servidor, así que todas las canciones deben provenir de un único servidor.';
  }

  @override
  String queueSaveServerGoneBody(String name) {
    return 'El servidor \"$name\" ya no está en tu lista de servidores. Vuelve a añadirlo para guardar su cola.';
  }

  @override
  String get queueSaveFederatedBody =>
      'Las canciones de un servidor conectado no pueden ir en una lista de reproducción — las listas se quedan en tu propio servidor.';

  @override
  String queueSaveReplaceTitle(String name) {
    return '¿Reemplazar \"$name\"?';
  }

  @override
  String queueSaveReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Las canciones de la lista se reemplazarán por las $count canciones de la cola.',
      one:
          'Las canciones de la lista se reemplazarán por la canción de la cola.',
    );
    return '$_temp0';
  }

  @override
  String get queueSaveReplace => 'Reemplazar';

  @override
  String queueSavedAs(String name) {
    return 'Cola guardada como $name';
  }

  @override
  String get queueSaveFailed => 'No se pudo guardar la lista de reproducción.';

  @override
  String get playlistRemoveSong => 'Quitar de la lista de reproducción';

  @override
  String playlistRemoved(String playlist) {
    return 'Se quitó de \"$playlist\"';
  }

  @override
  String get playlistRemoveFailed =>
      'No se pudo quitar la canción. Inténtalo de nuevo.';

  @override
  String get playlistReorder => 'Reordenar lista de reproducción';

  @override
  String get playlistReorderHint =>
      'Arrastra una canción por su asa para moverla. En el servidor no cambia nada hasta que guardes.';

  @override
  String get playlistReorderSaved => 'Nuevo orden guardado';

  @override
  String get playlistReorderChanged =>
      'La lista cambió en el servidor, así que el nuevo orden no se guardó. Ahora muestra lo que tiene el servidor: inténtalo de nuevo.';

  @override
  String get playlistReorderFailed =>
      'No se pudo guardar el nuevo orden. Tus cambios siguen aquí: toca Guardar para intentarlo de nuevo.';

  @override
  String get playlistReorderDiscard => '¿Descartar el nuevo orden?';

  @override
  String get playlistReorderDiscardAction => 'Descartar';

  @override
  String get playlistReorderKeepEditing => 'Seguir editando';

  @override
  String get playlistReorderMoveUp => 'Subir';

  @override
  String get playlistReorderMoveDown => 'Bajar';

  @override
  String playlistReorderGrip(String title) {
    return 'Arrastra para mover $title';
  }

  @override
  String get keepOffline => 'Guardar sin conexión';

  @override
  String get keepOfflineOn => 'Guardado sin conexión';

  @override
  String get keepOfflineHelp =>
      'Se descarga y se mantiene sincronizado en este dispositivo.';

  @override
  String get keepRatedTitle => 'Guardar canciones valoradas sin conexión';

  @override
  String keepRatedStars(int n) {
    return '$n estrellas o más';
  }

  @override
  String get keepRatedFiveStars => '5 estrellas';

  @override
  String get keptOfflineSection => 'También guardado sin conexión';

  @override
  String get keptOfflineNone =>
      'Nada todavía. «Guardar sin conexión» está en álbumes, artistas, listas y carpetas.';

  @override
  String get keepQualityTitle => 'Calidad de lo guardado sin conexión';

  @override
  String get keepQualityHelp =>
      'Los álbumes, artistas, listas, carpetas y canciones valoradas guardados sin conexión se almacenan con esta calidad. Las copias de biblioteca completa conservan siempre los archivos originales.';

  @override
  String get keepQualityOriginal => 'Archivos originales';

  @override
  String keepQualityTier(String codec, int kbps) {
    return '$codec · $kbps kbps';
  }

  @override
  String get browserSectionOffline => 'Sin conexión';

  @override
  String get browserBrowseOffline => 'Explorar sin conexión';

  @override
  String get browserBackOnline => 'Volver a conectar';

  @override
  String get browserOfflineReady => 'Copia local';

  @override
  String get browserOfflineNone => 'Aún sin copia';

  @override
  String get browserOfflineOn => 'Usando la copia local';

  @override
  String get browserOfflineAuto => 'Servidor inaccesible';

  @override
  String offlineHeaderStatus(int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files archivos',
      one: '$files archivo',
    );
    return '$_temp0 · $size';
  }

  @override
  String get keepFolderHelp =>
      'Esta carpeta y todo su contenido, sincronizados en este dispositivo.';
}
