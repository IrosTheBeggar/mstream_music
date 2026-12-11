// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get mainRemove => 'Remover';

  @override
  String get playlistActionFailed =>
      'Não foi possível salvar a playlist — o nome pode já estar em uso.';

  @override
  String get queueAddNext => 'Adicionar a seguir';

  @override
  String get queuePlayNow => 'Reproduzir agora';

  @override
  String get queueAddToEnd => 'Adicionar ao fim da fila';

  @override
  String get shuffle => 'Aleatório';

  @override
  String get variousArtists => 'Vários artistas';

  @override
  String get appTitle => 'mStream Music';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystemDefault => 'Padrão do sistema';

  @override
  String couldNotOpen(String url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faixas',
      one: '$count faixa',
      zero: 'Nenhuma faixa',
    );
    return '$_temp0';
  }

  @override
  String get reset => 'Redefinir';

  @override
  String get themeVelvet => 'Velvet';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get tapAddToQueue => 'Adicionar à fila';

  @override
  String get tapPlayFromHere => 'Tocar a partir daqui';

  @override
  String get tapAppendAndJump => 'Adicionar e tocar';

  @override
  String get visualizerSourceSynthesized => 'Sintetizado';

  @override
  String get visualizerSourceReal => 'Áudio real';

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String downloadProgress(String progress) {
    return 'progresso: $progress%';
  }

  @override
  String get songInfoTitle => 'Informações da música';

  @override
  String get lyricsTitle => 'Letra';

  @override
  String get lyricsEmpty => 'Nenhuma letra encontrada para esta música';

  @override
  String get lyricsError => 'Não foi possível carregar a letra';

  @override
  String get lyricsRetry => 'Tentar novamente';

  @override
  String get eqTitle => 'Equalizador';

  @override
  String get eqOnlyAndroid => 'O equalizador só está disponível no Android.';

  @override
  String get eqNeedsPlayback =>
      'O equalizador deste celular só informa as bandas quando há áudio tocando. Sua predefinição salva é aplicada assim que elas aparecem.';

  @override
  String eqInitFailed(String error) {
    return 'Não foi possível inicializar o equalizador:\n$error';
  }

  @override
  String get eqNoBands =>
      'Nenhuma banda de equalização informada pelo driver de áudio deste dispositivo.';

  @override
  String get eqPresetFlat => 'Plano';

  @override
  String get eqPresetNormal => 'Normal';

  @override
  String get eqPresetClassical => 'Clássica';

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
  String get eqSaveAsPreset => 'Salvar como predefinição';

  @override
  String get eqSavePresetTitle => 'Salvar predefinição';

  @override
  String get eqRenamePresetTitle => 'Renomear predefinição';

  @override
  String get eqPresetNameLabel => 'Nome';

  @override
  String get eqSavePresetHint =>
      'Salva neste telefone, depois das predefinições internas. Toque e segure o chip dela mais tarde para renomear ou excluir.';

  @override
  String get eqReplacePreset => 'Substituir';

  @override
  String get eqPresetNameTaken => 'Outra predefinição salva já tem esse nome.';

  @override
  String eqDeletePresetConfirm(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get eqHoldToCompare => 'Segure para comparar';

  @override
  String get eqHoldToCompareHint =>
      'Toque e segure para ouvir o som sem o equalizador.';

  @override
  String get eqOptionsTitle => 'Opções do equalizador';

  @override
  String get eqPreventClipping => 'Evitar saturação';

  @override
  String get eqPreventClippingHint =>
      'Limita os picos quando as bandas são reforçadas.';

  @override
  String get eqShowValues => 'Sempre mostrar os valores das bandas';

  @override
  String get eqShowValuesHint =>
      'Um número sobre cada banda, não só ao arrastar.';

  @override
  String get eqOutputsTitle => 'Saídas';

  @override
  String get eqOutputsRowOff => 'Desativado — uma curva para todas as saídas';

  @override
  String eqOutputsNow(String name) {
    return '$name agora';
  }

  @override
  String get eqOutputsSwitch => 'Trocar automaticamente';

  @override
  String get eqOutputsSwitchHint =>
      'Quando a saída muda, a curva dela é aplicada. Arrastar na página do equalizador edita a saída que está tocando.';

  @override
  String get eqOutputsRemembered => 'Saídas lembradas';

  @override
  String get eqOutputSpeaker => 'Alto-falante do celular';

  @override
  String get eqOutputWired => 'Fones com fio';

  @override
  String get eqOutputUsb => 'Áudio USB';

  @override
  String get eqOutputHdmi => 'HDMI';

  @override
  String get eqOutputBluetooth => 'Bluetooth';

  @override
  String get eqOutputOther => 'Outra saída';

  @override
  String get eqOutputPlayingNow => 'tocando agora';

  @override
  String eqOutputLastUsed(String date) {
    return 'último uso $date';
  }

  @override
  String get eqOutputsEmpty =>
      'As saídas aparecem aqui conforme você ouve nelas.';

  @override
  String eqOutputForgetConfirm(String name) {
    return 'Esquecer “$name”? Ela volta como uma saída nova na próxima vez que conectar.';
  }

  @override
  String get eqOutputForget => 'Esquecer';

  @override
  String eqOutputPickPreset(String name) {
    return 'Predefinição para $name';
  }

  @override
  String get eqOutputsHint =>
      'Toque em uma saída para escolher a predefinição dela. Deslize para esquecê-la.';

  @override
  String eqEnabledOnOutput(String name) {
    return 'Ligado — $name';
  }

  @override
  String get eqOutputNowPill => 'Agora';

  @override
  String get eqNeedsPlaybackTitle =>
      'Inicie uma música para configurar as bandas';

  @override
  String get eqPlayQueue => 'Tocar a fila';

  @override
  String eqPlayQueueHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count músicas',
      one: '$count música',
    );
    return 'Continua de onde você parou · $_temp0';
  }

  @override
  String get eqDisabledHint => 'Ative o equalizador para ajustar as bandas.';

  @override
  String get eqEnabledOn => 'Ligado — ganhos aplicados à reprodução';

  @override
  String get eqEnabledOff => 'Desligado — modo bypass';

  @override
  String get cancel => 'Cancelar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsSectionAppearance => 'Aparência';

  @override
  String get settingsSectionPlayback => 'Reprodução';

  @override
  String get settingsSectionBrowse => 'Biblioteca';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsTranscode => 'Transcodificar áudio';

  @override
  String get settingsTranscodeSubtitle =>
      'Transmite uma cópia transcodificada do servidor (arquivos menores, início um pouco mais lento). Desligado, toca os arquivos originais.';

  @override
  String get transcodeTitle => 'Transcodificação';

  @override
  String get transcodeCodec => 'Codec';

  @override
  String get transcodeBitrate => 'Taxa de bits';

  @override
  String get transcodeAuto => 'Padrão do servidor';

  @override
  String get transcodeUnavailable =>
      'Este servidor não tem a transcodificação ativada — as suas faixas são transmitidas na qualidade original.';

  @override
  String get transcodeReloadQueue => 'Aplicar à fila atual';

  @override
  String get transcodeReloadQueueSubtitle =>
      'Ao alterar as configurações de transcodificação — marcado: recarregar toda a fila agora (a faixa em reprodução faz buffer por instantes); desmarcado: só mudam as faixas seguintes, a atual termina sem alterações.';

  @override
  String get settingsTapBehavior => 'Ao tocar em uma música';

  @override
  String get settingsStartupPage => 'Tela inicial';

  @override
  String get tapSubtitleAddToQueue => 'Adiciona ao fim da fila';

  @override
  String get tapSubtitlePlayFromHere =>
      'Substitui a fila e toca a partir dessa música';

  @override
  String get tapSubtitleAppendAndJump => 'Adiciona ao fim da fila e toca agora';

  @override
  String get settingsVisualizerSource => 'Fonte de áudio';

  @override
  String get visualizerSourceSubtitleSynthesized => 'Não exige permissão';

  @override
  String get visualizerSourceSubtitleReal =>
      'Exige a permissão de microfone, mas nunca o usa';

  @override
  String get settingsAlbumGrid => 'Grade de álbuns';

  @override
  String get settingsFileMetadata =>
      'Informações da música no Explorador de arquivos';

  @override
  String get settingsLetterStrip => 'Barra A–Z';

  @override
  String get settingsLetterStripSide => 'Lado';

  @override
  String get settingsLetterStripLeft => 'Esquerda';

  @override
  String get settingsLetterStripRight => 'Direita';

  @override
  String get settingsReset => 'Redefinir configurações';

  @override
  String get settingsResetDone => 'Configurações redefinidas';

  @override
  String get realAudioDialogTitle => 'Usar áudio real?';

  @override
  String get realAudioDialogBody =>
      'Para reagir à música que está tocando, o visualizador lê a saída de áudio do próprio mStream, e o Android só permite isso com a permissão de microfone.';

  @override
  String get realAudioPermPermanentlyDenied =>
      'Permissão negada permanentemente. Ative-a nas configurações do sistema para usar áudio real.';

  @override
  String get realAudioPermDenied =>
      'Permissão negada. Mantendo o áudio sintetizado.';

  @override
  String get visualizerTapHint =>
      'Toque = próxima predefinição · seta de voltar (canto superior esquerdo) ou pressione e segure para sair';

  @override
  String get visualizerFailed => 'Falha ao iniciar o visualizador';

  @override
  String get visualizerBringingUp => 'Inicializando o renderizador…';

  @override
  String get visualizerReady => 'Visualizador pronto';

  @override
  String get visualizerBridgeFailed => 'Falha ao iniciar a ponte';

  @override
  String visualizerAudioSourceLine(String source) {
    return 'Fonte de áudio: $source';
  }

  @override
  String get visualizerTapToClose => 'Toque em qualquer lugar para fechar';

  @override
  String get visualizerClose => 'Fechar visualizador';

  @override
  String get visualizerPreviousPreset => 'Predefinição anterior';

  @override
  String get visualizerNextPreset => 'Próxima predefinição';

  @override
  String get visualizerUnsupported =>
      'O visualizador só é compatível com o Android no momento.';

  @override
  String get aboutTitle => 'Sobre';

  @override
  String aboutBuiltBy(String name) {
    return 'Criado por $name';
  }

  @override
  String get linkDiscordSubtitle => 'Bate-papo da comunidade';

  @override
  String get linkGithubSubtitle => 'Código-fonte do servidor mStream';

  @override
  String get linkHomepageSubtitle => 'Página do projeto';

  @override
  String get aboutAttributions => 'Créditos';

  @override
  String get aboutAttributionsSubtitle =>
      'Licença, créditos de shaders e avisos de código aberto.';

  @override
  String get aboutSponsor => 'Apoiar o mStream';

  @override
  String get ok => 'OK';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get info => 'Informações';

  @override
  String get makeDefault => 'Tornar padrão';

  @override
  String get goBack => 'Voltar';

  @override
  String get play => 'Tocar';

  @override
  String get playAll => 'Tocar tudo';

  @override
  String get rename => 'Renomear';

  @override
  String get create => 'Criar';

  @override
  String get copy => 'Copiar';

  @override
  String get done => 'Concluído';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get attributionsTitle => 'Créditos';

  @override
  String get attributionsSectionLicense => 'Licença';

  @override
  String get attributionsSectionShaders => 'Shaders do visualizador';

  @override
  String get attributionsSectionLibraries => 'Bibliotecas nativas';

  @override
  String get attributionsSectionEverythingElse => 'Tudo o mais';

  @override
  String get attributionsLicenseBody =>
      'Software livre sob a GNU General Public License v3.0. Você pode usá-lo, estudá-lo, compartilhá-lo e modificá-lo sob esses termos.';

  @override
  String get attributionsPackages => 'Licenças de pacotes de código aberto';

  @override
  String get attributionsPackagesSubtitle =>
      'Textos completos das licenças de todos os pacotes Flutter/Dart incluídos.';

  @override
  String get manageServersTitle => 'Gerenciar servidores';

  @override
  String get manageServerInfo => 'Informações do servidor';

  @override
  String get manageServerDownloadFolder => 'Pasta de download:';

  @override
  String get manageServerCopyPath => 'Copiar caminho de download';

  @override
  String get manageServerPathCopied =>
      'Caminho copiado para a área de transferência';

  @override
  String get confirmRemoveServerTitle => 'Confirmar remoção do servidor';

  @override
  String get removeSyncedFiles =>
      'Remover arquivos sincronizados do dispositivo?';

  @override
  String get playlistsTitle => 'Playlists';

  @override
  String get playlistsNew => 'Nova playlist';

  @override
  String get playlistsEmptyTitle => 'Nenhuma playlist ainda';

  @override
  String get playlistsEmptyBody =>
      'Crie uma com o botão Nova playlist e depois toque e segure uma música na fila e escolha Adicionar à playlist.';

  @override
  String get playlistNameHint => 'Nome';

  @override
  String get playlistsRename => 'Renomear playlist';

  @override
  String get playlistFallbackTitle => 'Playlist';

  @override
  String get playlistEmptyDetail =>
      'A playlist está vazia.\nAdicione faixas pela fila.';

  @override
  String get shareEmptyTitle => 'Fila vazia';

  @override
  String get shareEmptyBody => 'Adicione músicas à fila antes de compartilhar.';

  @override
  String get shareBlockedTitle => 'Não é possível compartilhar esta fila';

  @override
  String get shareLocalOnlyBody =>
      'A fila contém músicas que estão apenas neste dispositivo (não em nenhum servidor). O compartilhamento só funciona quando todas as músicas da fila vêm de um único servidor.';

  @override
  String shareMultiServerBody(int count, String names) {
    return 'A fila mistura músicas de $count servidores ($names). O compartilhamento só funciona quando todas as músicas vêm de um único servidor.';
  }

  @override
  String shareServerGoneBody(String name) {
    return 'O servidor \"$name\" não está mais na sua lista de servidores. Adicione-o novamente para compartilhar a fila dele.';
  }

  @override
  String get shareTitle => 'Compartilhar playlist';

  @override
  String shareSongCount(int count, String url) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count músicas',
      one: '$count música',
    );
    return '$_temp0 de $url';
  }

  @override
  String get shareLinkExpires => 'O link expira';

  @override
  String get shareExpireNever => 'Nunca';

  @override
  String get shareExpire1Day => 'Após 1 dia';

  @override
  String get shareExpire7Days => 'Após 7 dias';

  @override
  String get shareExpire30Days => 'Após 30 dias';

  @override
  String get shareAction => 'Compartilhar';

  @override
  String get shareDoneTitle => 'Playlist compartilhada';

  @override
  String get shareDoneBody =>
      'Qualquer pessoa com este link pode tocar a fila:';

  @override
  String get save => 'Salvar';

  @override
  String get start => 'Iniciar';

  @override
  String get addServerTitle => 'Adicionar servidor';

  @override
  String get editServerTitle => 'Editar servidor';

  @override
  String get fieldServerUrl => 'URL do servidor';

  @override
  String get fieldPublicAccess => 'Acesso público';

  @override
  String get publicAccessSubtitle =>
      'O servidor é acessível publicamente — não é preciso usuário nem senha.';

  @override
  String get fieldUsername => 'Usuário';

  @override
  String get fieldPassword => 'Senha';

  @override
  String get fieldPasswordShow => 'Mostrar senha';

  @override
  String get fieldPasswordHide => 'Ocultar senha';

  @override
  String get fieldSdCard => 'Baixar para o cartão SD';

  @override
  String get sdCardSubtitle =>
      'Salva a música baixada no cartão SD removível em vez do armazenamento interno.';

  @override
  String get testConnectionButton => 'Testar conexão';

  @override
  String get testing => 'Testando…';

  @override
  String get connecting => 'Conectando…';

  @override
  String get validatorUrlNeeded => 'A URL do servidor é necessária';

  @override
  String get validatorUrlParse => 'Não foi possível interpretar a URL';

  @override
  String get testEnterUrl => 'Informe uma URL de servidor primeiro.';

  @override
  String get testParseUrl => 'Não foi possível interpretar a URL.';

  @override
  String get testTimedOut => 'Tempo de conexão esgotado.';

  @override
  String get connectionSuccessful => 'Conexão bem-sucedida!';

  @override
  String get couldNotReachServer =>
      'Não foi possível acessar o servidor. Se ele exigir login, desative o \"Acesso público\" e adicione as credenciais.';

  @override
  String get failedToLogin => 'Falha ao fazer login';

  @override
  String testConnected(String version) {
    return 'Conectado — mStream v$version';
  }

  @override
  String testConnectFailed(String error) {
    return 'Não foi possível conectar: $error';
  }

  @override
  String get sleepTimerTitle => 'Temporizador para dormir';

  @override
  String get sleepTimerHint =>
      'Escolha uma duração para pausar a reprodução depois.';

  @override
  String get sleepTimerCustom => 'Personalizado';

  @override
  String get sleepTimerCustomHint => 'minutos (1–600)';

  @override
  String get sleepTimerCancel => 'Cancelar temporizador';

  @override
  String get sleepTimerInvalid => 'Informe um número entre 1 e 600 minutos';

  @override
  String sleepTimerPausesIn(String time) {
    return 'Pausa em $time';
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
      other: 'Temporizador definido para $minutes minutos',
      one: 'Temporizador definido para $minutes minuto',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Adicionar';

  @override
  String get autoDjTitle => 'Auto DJ';

  @override
  String autoDjSongsPerFetchValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count músicas',
      one: '$count música',
    );
    return '$_temp0';
  }

  @override
  String autoDjBpmTolerance(int bpm) {
    return '± $bpm BPM';
  }

  @override
  String get autoDjHarmonicTitle => 'Mixagem harmônica';

  @override
  String get autoDjHarmonicHint => 'Próxima música em um tom compatível';

  @override
  String get autoDjDurationRange => 'Duração';

  @override
  String get autoDjMoodTitle => 'Filtros inteligentes';

  @override
  String get autoDjGenreLoadError => 'Não foi possível carregar os gêneros';

  @override
  String get download => 'Baixar';

  @override
  String get addAll => 'Adicionar tudo';

  @override
  String get browserMoreActions => 'Mais ações';

  @override
  String get browserConfirmDeletePlaylist => 'Confirmar exclusão da playlist';

  @override
  String get browserDeleteFromPhone => 'Excluir deste celular';

  @override
  String browserDeleteConfirm(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get browserDeleteFileBody => 'O arquivo será excluído deste celular.';

  @override
  String get browserDeleteFolderBody =>
      'A pasta será excluída deste celular, com tudo o que há nela.';

  @override
  String get browserSearchHint => 'Pesquisar no banco de dados';

  @override
  String get searchCategoriesTooltip => 'O que pesquisar';

  @override
  String get searchCategoriesHeader => 'Pesquisar em';

  @override
  String get searchCategoryArtists => 'Artistas';

  @override
  String get searchCategoryAlbums => 'Álbuns';

  @override
  String get searchCategorySongs => 'Músicas';

  @override
  String get searchCategoryFiles => 'Arquivos';

  @override
  String get searchCategoryLyrics => 'Letras';

  @override
  String searchSubheaderResults(String term) {
    return 'Resultados para “$term”';
  }

  @override
  String searchSubheaderCategories(String categories) {
    return 'Pesquisando em: $categories';
  }

  @override
  String browserDownloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads iniciados',
      one: '$count download iniciado',
    );
    return '$_temp0';
  }

  @override
  String browserSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count músicas adicionadas à fila',
      one: '$count música adicionada à fila',
    );
    return '$_temp0';
  }

  @override
  String get tabBrowser => 'Navegador';

  @override
  String get tabQueue => 'Fila';

  @override
  String get drawerTagline => 'Streaming pessoal de música';

  @override
  String get mainFailedToConnect => 'Falha ao conectar ao servidor';

  @override
  String get mainQueueEmpty => 'A fila está vazia';

  @override
  String get queueEmptyDjHint =>
      'O Auto DJ está ligado e precisa de uma primeira música.';

  @override
  String get queueEmptyDjRandom => 'Música aleatória';

  @override
  String get queueEmptyDjChoose => 'Escolher uma música';

  @override
  String get mainClearQueue => 'Limpar fila';

  @override
  String get mainSync => 'Sincronizar';

  @override
  String mainQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faixas',
      one: '$count faixa',
    );
    return '$_temp0';
  }

  @override
  String get autoDjEnabled => 'Auto DJ ativado';

  @override
  String get autoDjDisabled => 'Auto DJ desativado';

  @override
  String autoDjEnabledFor(String url) {
    return 'Auto DJ ativado para $url';
  }

  @override
  String get addToPlaylistTitle => 'Adicionar à playlist';

  @override
  String get addToPlaylistEmpty =>
      'Nenhuma playlist ainda — toque em + para criar uma.';

  @override
  String addedToPlaylist(String name) {
    return 'Adicionado a $name';
  }

  @override
  String get testConnectedSignedIn => 'Conectado — login efetuado com sucesso.';

  @override
  String get testSignInFailed =>
      'Servidor acessível, mas o login falhou — verifique seu usuário e senha.';

  @override
  String get browserFileExplorer => 'Explorador de arquivos';

  @override
  String get browserLocalFiles => 'Arquivos locais';

  @override
  String get browserPlaylists => 'Playlists';

  @override
  String get browserAlbums => 'Álbuns';

  @override
  String get browserArtists => 'Artistas';

  @override
  String get browserGenres => 'Gêneros';

  @override
  String get genreSourceTags => 'Tags';

  @override
  String get genreSourceGenerated => 'Gerados';

  @override
  String get genreSourceBoth => 'Ambos';

  @override
  String get genreSourceMixed => 'Misto';

  @override
  String get genreSourceLabel => 'Origem dos gêneros';

  @override
  String get moodFilters => 'Filtros';

  @override
  String get moodValenceGroup => 'Alegre, neutro ou triste';

  @override
  String get moodEnergyGroup => 'Relaxado, neutro ou agressivo';

  @override
  String get moodVoiceGroup => 'Instrumental ou vocal';

  @override
  String get moodTagsGroup => 'Etiquetas';

  @override
  String get moodHappy => 'Alegre';

  @override
  String get moodNeutral => 'Neutro';

  @override
  String get moodSad => 'Triste';

  @override
  String get moodRelaxed => 'Relaxado';

  @override
  String get moodAggressive => 'Agressivo';

  @override
  String get moodInstrumental => 'Instrumental';

  @override
  String get moodVocals => 'Vocal';

  @override
  String get moodAcoustic => 'Acústico';

  @override
  String get moodParty => 'Festa';

  @override
  String get moodDanceable => 'Dançante';

  @override
  String get moodStrict => 'Estrito';

  @override
  String get moodStandard => 'Padrão';

  @override
  String get moodLoose => 'Flexível';

  @override
  String get moodStrictnessGroup => 'Estrito, padrão ou flexível';

  @override
  String get moodSort => 'Ordenar';

  @override
  String get moodSortRating => 'Avaliação';

  @override
  String get moodSortNewest => 'Mais recentes';

  @override
  String get moodSortMatch => 'Correspondência';

  @override
  String get browserRecent => 'Recentes';

  @override
  String get browserRated => 'Avaliadas';

  @override
  String get browserSectionLibrary => 'Biblioteca';

  @override
  String get browserSectionListen => 'Ouvir';

  @override
  String get browserSectionNetwork => 'Rede';

  @override
  String get browserSectionServer => 'Servidor';

  @override
  String get browserFederation => 'Federação';

  @override
  String get browserAutoDjOn => 'Ligado';

  @override
  String get browserAutoDjOff => 'Desligado';

  @override
  String browserSharedLibraries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bibliotecas compartilhadas',
      one: '$count biblioteca compartilhada',
    );
    return '$_temp0';
  }

  @override
  String get browserSearch => 'Pesquisar';

  @override
  String get browserWelcomeTitle => 'Bem-vindo ao mStream';

  @override
  String get browserWelcomeSubtitle => 'Toque aqui para adicionar um servidor';

  @override
  String get settingsVisualizerKnobs => 'Controles de ajuste';

  @override
  String get settingsVisualizerKnobsSubtitle => 'Apenas no ShaderToy';

  @override
  String get visualizerTuningTitle => 'Ajuste';

  @override
  String get close => 'Fechar';

  @override
  String get migMoveStopped =>
      'Movimentação interrompida — espaço insuficiente ou o local está indisponível.';

  @override
  String get migMoveComplete => 'Movimentação concluída';

  @override
  String migMoveCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Movimentação concluída — $count arquivos ignorados (sem suporte no destino)',
      one:
          'Movimentação concluída — $count arquivo ignorado (sem suporte no destino)',
    );
    return '$_temp0';
  }

  @override
  String migMoving(String progress) {
    return 'Movendo downloads… $progress — mantenha o app aberto';
  }

  @override
  String get migRetry => 'Tentar novamente';

  @override
  String get queueDownloadAll => 'Baixar tudo';

  @override
  String queueDownloadAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faixas serão baixadas para reprodução offline.',
      one: '$count faixa será baixada para reprodução offline.',
    );
    return '$_temp0';
  }

  @override
  String get mainMore => 'Mais';

  @override
  String get commonOn => 'Ligado';

  @override
  String get commonOff => 'Desligado';

  @override
  String get settingsCastQualitySubtitle4k =>
      'Exige um Chromecast 4K; o mais pesado para o celular';

  @override
  String get eqCasting =>
      'O equalizador ajusta o áudio neste dispositivo, então fica indisponível durante a transmissão. Desconecte para usá-lo.';

  @override
  String get browserNothingToDownload => 'Nada para baixar nesta lista';

  @override
  String get browserDownloadAllTitle => 'Baixar tudo';

  @override
  String browserDownloadAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos serão baixados.',
      one: '$count arquivo será baixado.',
    );
    return '$_temp0';
  }

  @override
  String get browserCloseSearch => 'Fechar pesquisa';

  @override
  String get browserSearchThisList => 'Pesquisar nesta lista';

  @override
  String get browserSearchList => 'Pesquisar na lista';

  @override
  String browserNoMatches(String query) {
    return 'Nenhum resultado para \"$query\"';
  }

  @override
  String get clear => 'Limpar';

  @override
  String get dlLocationUnavailable => 'Local de download indisponível';

  @override
  String get dlLocationUnavailableServer =>
      'Local de download indisponível para este servidor.';

  @override
  String get dlFailed => 'Um download falhou — verifique sua conexão.';

  @override
  String get dlFatSkip =>
      'Algumas faixas não podem ser salvas neste cartão — os nomes delas não são compatíveis. Em vez disso, são transmitidas.';

  @override
  String get dlServerGone => 'Esse servidor não está mais configurado.';

  @override
  String get dlStorageUnavailable =>
      'Local de armazenamento indisponível — reconecte o cartão SD ou altere o local de armazenamento deste servidor em Editar servidor.';

  @override
  String get dlCouldNotStart =>
      'Não foi possível iniciar o download — armazenamento indisponível.';

  @override
  String get storageLocationLabel => 'Local de armazenamento';

  @override
  String get storageAppLocal => 'Local do app';

  @override
  String get storagePermanent => 'Permanente';

  @override
  String get storageSdCard => 'Cartão SD';

  @override
  String get storageSdSwitchTitle => 'Salvar no cartão SD';

  @override
  String get storageSdSwitchSubtitle =>
      'Salvo na pasta do app no cartão SD — não exige permissão, mas é removido ao desinstalar o app.';

  @override
  String get storageHelpAppLocal =>
      'Salvo dentro do app. Excluído ao desinstalar ou limpar o app.';

  @override
  String get storageHelpPermanent =>
      'Salvo em uma pasta que você escolher. Permanece após desinstalar o app. Exige o \"Acesso a todos os arquivos\".';

  @override
  String get storageHelpSdCard =>
      'Salvo em uma pasta do cartão SD que você escolher. Pode ficar indisponível se o cartão for removido. Alguns dispositivos não permitem que apps gravem em cartões SD — se a seleção de pasta continuar falhando, use Permanente ou Local do app.';

  @override
  String get mirrorRootLabel => 'Pasta da cópia local (opcional)';

  @override
  String get mirrorRootHelp =>
      'Uma pasta que já contém uma cópia desta biblioteca, mantida sincronizada por outra ferramenta (Syncthing, rclone, um NAS). Os arquivos encontrados nela são reproduzidos a partir do disco. O app nunca grava nela.';

  @override
  String get libraryCopyTitle => 'Cópia da biblioteca';

  @override
  String get libraryCopyKeepSection =>
      'Manter uma cópia completa neste dispositivo';

  @override
  String get libraryCopyKeepHelp =>
      'Cada faixa é baixada na qualidade original e mantida sincronizada: arquivos novos chegam, os alterados são substituídos e os excluídos no servidor vão para uma lixeira por um tempo.';

  @override
  String get libraryCopyUnsupported =>
      'Este servidor não oferece sincronização da biblioteca. É necessário o mStream 6.27 ou mais recente.';

  @override
  String get libraryCopyNoLibraries =>
      'Nenhuma biblioteca informada ainda — abra o servidor uma vez e volte.';

  @override
  String get libraryCopyNeverSynced => 'Ainda não sincronizado';

  @override
  String libraryCopyStatus(String when, int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files arquivos',
      one: '$files arquivo',
      zero: '0 arquivos',
    );
    return 'Última sincronização $when · $_temp0 · $size';
  }

  @override
  String libraryCopySyncing(int done, int total) {
    return 'Sincronizando… $done de $total';
  }

  @override
  String get libraryCopyPreparing => 'Verificando o servidor…';

  @override
  String get libraryCopyWaitingServer =>
      'Aguardando o servidor converter alguns arquivos';

  @override
  String get libraryCopySyncNow => 'Sincronizar agora';

  @override
  String libraryCopyFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n arquivos falharam',
      one: '$n arquivo falhou',
    );
    return '$_temp0';
  }

  @override
  String get libraryCopyFailedTitle => 'Arquivos com falha';

  @override
  String libraryCopyLastRunError(String error) {
    return 'A última sincronização falhou: $error';
  }

  @override
  String get libraryCopyRetention => 'Manter os arquivos excluídos por';

  @override
  String libraryCopyRetentionDays(int n) {
    return '$n dias';
  }

  @override
  String get libraryCopyRetentionForever => 'Para sempre';

  @override
  String get libraryCopyWifiOnly => 'Somente Wi-Fi';

  @override
  String get libraryCopyDesktopNote =>
      'Sincroniza enquanto o app estiver aberto.';

  @override
  String get offlineBrowseUnavailable =>
      'Ainda não há índice da biblioteca — sincronize uma vez enquanto o servidor estiver acessível.';

  @override
  String get offlineChip => 'Cópia offline';

  @override
  String get storageChooseFolder => 'Escolher pasta';

  @override
  String get storageNoFolderChosen => 'Nenhuma pasta escolhida ainda';

  @override
  String get storageDownloadFolderLabel => 'Pasta de download';

  @override
  String get storageDownloadFolderHint => 'nome da pasta';

  @override
  String get storageBrowse => 'Procurar';

  @override
  String get storageDownloadFolderHelp =>
      'Os arquivos são baixados em um diretório \'media/<folder>\' neste dispositivo. Reutilizar a pasta de um servidor anterior mantém as músicas baixadas dele quando você readiciona um servidor perdido.';

  @override
  String get storageNoStorageAvailable => 'Nenhum armazenamento disponível';

  @override
  String get storageNoDownloadFolders =>
      'Nenhuma pasta de download existente encontrada';

  @override
  String get storageExistingFolders => 'Pastas de download existentes';

  @override
  String storageItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get storageAllFilesAccess =>
      'Conceda o \"Acesso a todos os arquivos\" para armazenar downloads permanentemente e depois escolha o modo novamente.';

  @override
  String get storageSettings => 'Configurações';

  @override
  String get storageNoVolume =>
      'Não foi possível localizar um volume de armazenamento';

  @override
  String get storageNotWritable =>
      'Essa pasta não permite gravação — escolha outra.';

  @override
  String get storageNewFolder => 'Nova pasta';

  @override
  String get storageFolderNameHint => 'Nome da pasta';

  @override
  String get storageCouldNotCreateFolder => 'Não foi possível criar a pasta';

  @override
  String get storageNoSubfolders => 'Nenhuma subpasta aqui';

  @override
  String get storageUseThisFolder => 'Usar esta pasta';

  @override
  String get storageMovedToNewFolder =>
      'Arquivos baixados movidos para a nova pasta.';

  @override
  String get storageMoveAlreadyRunning =>
      'Uma movimentação já está em andamento — deixe-a terminar primeiro.';

  @override
  String get storageMigrateTitle => 'Volume de armazenamento diferente';

  @override
  String storageMigrateBody(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Os $count arquivos baixados deste servidor ($size) estão em um volume de armazenamento diferente do novo local. Escolha o que fazer:',
      one:
          'O arquivo baixado deste servidor ($size) está em um volume de armazenamento diferente do novo local. Escolha o que fazer:',
    );
    return '$_temp0';
  }

  @override
  String storageMigrateNoSpace(String free) {
    return 'Espaço livre insuficiente no destino ($free livres). A movimentação pode falhar no meio — libere espaço primeiro.';
  }

  @override
  String get storageMigrateMove => 'Mover';

  @override
  String get storageMigrateMoveBody =>
      'Copia para o novo local em segundo plano, excluindo cada cópia antiga conforme avança. Mantenha o app aberto até concluir.';

  @override
  String get storageMigrateLeave => 'Manter onde estão';

  @override
  String get storageMigrateLeaveBody =>
      'Troca agora; os downloads antigos permanecem onde estão e são baixados novamente no novo local.';

  @override
  String get storageMigrateDelete => 'Excluir downloads antigos';

  @override
  String get storageMigrateDeleteBody =>
      'Troca agora e remove os arquivos antigos; eles serão baixados novamente no novo local.';

  @override
  String get storageMovingBackground =>
      'Movendo seus downloads em segundo plano — mantenha o app aberto.';

  @override
  String get storageChooseFolderFirst =>
      'Escolha uma pasta de download primeiro.';

  @override
  String get storageChooseSdFolderFirst =>
      'Escolha uma pasta no cartão SD primeiro. Se todas as pastas forem rejeitadas, talvez seu dispositivo não permita que apps gravem no cartão — use Permanente ou Local do app.';

  @override
  String get castPlayOn => 'Tocar em';

  @override
  String get castPlayOnTooltip => 'Tocar em…';

  @override
  String get castSearching => 'Procurando dispositivos de transmissão…';

  @override
  String get castNotSeeing =>
      'Não está vendo seu dispositivo? Verifique se ele está na mesma rede Wi-Fi.';

  @override
  String get castVisualizer => 'Transmitir o visualizador';

  @override
  String get castVisualizerSubtitle => 'Apenas Chromecast';

  @override
  String get castThisDevice => 'Este dispositivo';

  @override
  String get visualizerNoKnobs => 'Este shader não tem controles de ajuste.';

  @override
  String get nowPlaying => 'Tocando agora';

  @override
  String get settingsPlayerLayout => 'Layout de Tocando agora';

  @override
  String get playerLayoutSmall => 'Pequeno';

  @override
  String get playerLayoutMedium => 'Médio';

  @override
  String get playerLayoutLarge => 'Grande';

  @override
  String get playerLayoutXl => 'XL';

  @override
  String get queueNothingToDownloadEmpty =>
      'A fila está vazia — nada para baixar';

  @override
  String get queueNothingToDownloadSaved =>
      'Nada para baixar — as faixas já estão salvas';

  @override
  String get settingsAccentColor => 'Cor de destaque';

  @override
  String get accentThemeDefault => 'Padrão do tema';

  @override
  String get accentCustom => 'Personalizado';

  @override
  String get lanOnYourNetwork => 'Servidores na sua rede local';

  @override
  String get lanSearching => 'Procurando servidores…';

  @override
  String get lanRefresh => 'Atualizar';

  @override
  String lanServerVersion(String version) {
    return 'mStream v$version';
  }

  @override
  String lanLoginTitle(String name) {
    return 'Entrar em $name';
  }

  @override
  String get lanUnreachable =>
      'Não foi possível alcançar este servidor na rede.';

  @override
  String get lanNoCode =>
      'A Conexão rápida está ativada neste servidor, mas ele não compartilhou um código de pareamento. Entre como administrador ou peça ao operador para ativar o compartilhamento do código.';

  @override
  String get settingsResumeQueue => 'Retomar a fila ao iniciar';

  @override
  String get settingsOfflineQueue => 'Baixar a fila';

  @override
  String get settingsOfflineQueueSubtitle =>
      'A reprodução continua quando a conexão cai.';

  @override
  String get settingsOfflineQueueWifiOnly => 'Só por Wi-Fi';

  @override
  String get settingsAutoDownloadCap => 'Limite de download';

  @override
  String get settingsAutoDownloadCapUnlimited => 'Ilimitado';

  @override
  String get settingsAutoDownloadCapField => 'Músicas';

  @override
  String get settingsAutoDownloadCapDialogBody =>
      'Quantas músicas manter baixadas, contando a partir da atual. As mais antigas que ficarem de fora são excluídas conforme chegam novas.';

  @override
  String get downloadWaitingWifi => 'Aguardando Wi-Fi';

  @override
  String get settingsRatingHalf => 'Avaliações de meia estrela';

  @override
  String get settingsRatingHalfSubtitle => 'Toque e segure uma estrela';

  @override
  String get ratingTitle => 'Avaliar';

  @override
  String get ratingFailed => 'Não foi possível salvar a avaliação';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsEnable => 'Ativar registro';

  @override
  String get diagnosticsHint =>
      'Os registros ficam no seu dispositivo. Os tokens são ocultados antes de copiar ou compartilhar.';

  @override
  String get diagnosticsVerbose => 'Registro detalhado';

  @override
  String get diagnosticsVerboseHint =>
      'Também registra eventos muito frequentes, como mudanças de foco do app. Só é necessário ao diagnosticar um problema de reprodução.';

  @override
  String get diagnosticsCopy => 'Copiar';

  @override
  String get diagnosticsShare => 'Compartilhar';

  @override
  String get diagnosticsClear => 'Limpar';

  @override
  String get diagnosticsCopied =>
      'Registros copiados para a área de transferência';

  @override
  String get diagnosticsEmpty => 'Ainda não há registros';

  @override
  String get storageAppExternal => 'Externo do app';

  @override
  String get storageAppSdCard => 'Cartão SD do app';

  @override
  String get selfSignedTitle => 'Permitir certificado autoassinado';

  @override
  String get selfSignedSubtitle =>
      'Ignora a validação TLS deste servidor. Ative apenas em uma rede confiável.';

  @override
  String get importedShadersTitle => 'Shaders importados';

  @override
  String get importedShadersRescan => 'Reanalisar pasta';

  @override
  String get importedShadersDropHint =>
      'Coloque arquivos .glsl nesta pasta e depois Reanalisar:';

  @override
  String get importedShadersCopyPath => 'Copiar caminho';

  @override
  String get importedShadersReachableHint =>
      'Acessível por USB. Desinstalar o mStream exclui a pasta.';

  @override
  String get importedShadersRemove => 'Excluir';

  @override
  String get importedShadersEmptyTitle => 'Nenhum shader ainda';

  @override
  String get importedShadersEmptyBody =>
      'Copie arquivos .glsl no estilo Shadertoy para a pasta acima e depois toque em Reanalisar.';

  @override
  String get importedShadersInvalid => 'Pode não rodar: sem mainImage nem main';

  @override
  String get importedShadersImportDownloads => 'Importar .glsl de Downloads';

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
      'Nenhum arquivo .glsl novo em Downloads';

  @override
  String get importedShadersDownloadsNoPermission =>
      'É necessária a permissão de armazenamento para ler Downloads';

  @override
  String get addServerTabUrl => 'URL do servidor';

  @override
  String get addServerTabQuickConnect => 'Conexão rápida';

  @override
  String get irohPairingHeader => 'Conectar com um código de pareamento';

  @override
  String get irohPairingBody =>
      'Ative \"Remote Access\" (acesso remoto) no servidor e depois cole o código de pareamento ou escaneie o QR.';

  @override
  String get irohPairingCodeLabel => 'Código de pareamento';

  @override
  String get irohPairingCodeHint =>
      'Cole o código do painel \"Remote Access\" do servidor';

  @override
  String get irohShowPairingCode => 'Mostrar código de pareamento';

  @override
  String get irohQrBody =>
      'Escaneie com o app mStream em outro dispositivo para conectá-lo a este servidor, ou copie o código e cole lá.';

  @override
  String get irohQrCaution =>
      'Qualquer pessoa com este código pode se conectar ao seu servidor.';

  @override
  String get irohScanQr => 'Escanear QR';

  @override
  String get irohPaste => 'Colar';

  @override
  String get irohTestConnection => 'Testar conexão';

  @override
  String get irohTesting => 'Testando…';

  @override
  String get irohScannerTitle => 'Escanear QR de pareamento';

  @override
  String get irohQrAndroidOnly =>
      'A leitura de QR não está disponível neste dispositivo.';

  @override
  String get irohAndroidOnly =>
      'A Conexão rápida não está disponível neste dispositivo.';

  @override
  String get irohCameraPermission =>
      'É preciso permissão da câmera para escanear um código.';

  @override
  String get irohPasteFirst =>
      'Primeiro cole ou escaneie um código de pareamento.';

  @override
  String get irohTestFirst => 'Primeiro teste a conexão.';

  @override
  String get irohTestConnected => 'Conectado pelo túnel iroh';

  @override
  String irohTestConnectedVersion(String version) {
    return 'Conectado pelo túnel iroh — mStream v$version';
  }

  @override
  String get irohPathSuffixDirect => ' · direta';

  @override
  String get irohPathSuffixRelay => ' · via relay';

  @override
  String get irohTunnelNoAnswer =>
      'The tunnel connected, but the server closed the request without answering. On the server, check the bind address and port mStream listens on (the tunnel reaches it at 127.0.0.1), then try again.';

  @override
  String get irohTunnelTimeout =>
      'O túnel abriu, mas o servidor não respondeu a tempo.';

  @override
  String irohTunnelTestFailed(String error) {
    return 'Falha no teste do túnel: $error';
  }

  @override
  String get irohSignInHeader => 'Entrar';

  @override
  String get irohSigningIn => 'Entrando…';

  @override
  String get irohSignInSave => 'Entrar e salvar';

  @override
  String get irohSignInTimeout => 'O login expirou.';

  @override
  String irohSignInFailed(String error) {
    return 'Falha no login: $error';
  }

  @override
  String irohSignInFailedHttp(int status) {
    return 'Falha no login (HTTP $status). Verifique seu usuário e senha.';
  }

  @override
  String get irohBannerConnecting => 'Conectando ao servidor…';

  @override
  String get irohBannerReconnecting => 'Reconectando ao servidor…';

  @override
  String get irohBannerDisconnected => 'Desconectado do servidor.';

  @override
  String get irohBannerRelay => 'Conectado via relay — caminho mais lento.';

  @override
  String get irohBannerRepair =>
      'O pareamento do servidor mudou — pareie novamente para reconectar.';

  @override
  String get irohRepairAction => 'Parear novamente';

  @override
  String get irohRetry => 'Tentar novamente';

  @override
  String get irohRepairTitle => 'Parear servidor novamente';

  @override
  String get irohRepairBody =>
      'O código de pareamento deste servidor mudou (o segredo foi renovado). Cole ou escaneie o novo código do painel \"Remote Access\" do servidor.';

  @override
  String get irohRepairFailed =>
      'Não foi possível conectar com esse código — confira e tente de novo.';

  @override
  String get irohPathDirect => 'Direta';

  @override
  String get irohPathRelay => 'Relay';

  @override
  String get irohCastUnavailable =>
      'A transmissão para dispositivos externos não está disponível em servidores peer-to-peer (iroh) — a reprodução continua neste dispositivo.';

  @override
  String get irohShareUnavailable =>
      'O compartilhamento não está disponível em servidores peer-to-peer (iroh) — eles não têm uma URL pública para vincular.';

  @override
  String get discoverTitle => 'Mais como esta';

  @override
  String get discoverPageTitle => 'Descobrir';

  @override
  String discoverPageWindowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageWindowAll => 'Sempre';

  @override
  String discoverPageWidened(String window) {
    return 'Nada nos últimos $window, então estas vêm de antes.';
  }

  @override
  String get discoverPageBasedOn => 'Com base em';

  @override
  String get discoverPageBasedOnLast => 'Com base nos últimos';

  @override
  String get discoverPageBasedOnAllTime => 'Período';

  @override
  String get discoverPageMoreOptions => 'Mais opções';

  @override
  String get discoverPageNewSeeds => 'Novas músicas base';

  @override
  String get discoverPageAlbumsLibrary => 'Álbuns da sua biblioteca';

  @override
  String discoverPageAlbumsPeer(String name) {
    return 'Álbuns de $name';
  }

  @override
  String get discoverPageAlbumsPeers => 'Álbuns de servidores conectados';

  @override
  String get discoverPageSongsLibrary => 'Músicas da sua biblioteca';

  @override
  String discoverPageSongsPeer(String name) {
    return 'Músicas de $name';
  }

  @override
  String get discoverPageSongsPeers => 'Músicas de servidores conectados';

  @override
  String get discoverPageLibraryNothing =>
      'Nada novo na sua biblioteca soa como estas músicas.';

  @override
  String get discoverPagePeersQuiet =>
      'Nada dos seus servidores conectados no momento.';

  @override
  String get discoverPagePeersFailed =>
      'Não foi possível acessar seus servidores conectados.';

  @override
  String get discoverPageSaveAsPlaylist => 'Salvar como playlist';

  @override
  String get discoverPageBrowseLibrary => 'Explorar sua biblioteca';

  @override
  String get discoverPageAgoToday => 'hoje';

  @override
  String get discoverPageAgoYesterday => 'ontem';

  @override
  String discoverPageAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count meses',
      one: 'há $count mês',
    );
    return '$_temp0';
  }

  @override
  String discoverPageAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count anos',
      one: 'há $count ano',
    );
    return '$_temp0';
  }

  @override
  String get discoverPageRandomTitle =>
      'Ouça algumas músicas até o fim e esta página aprende o seu gosto';

  @override
  String get discoverPageRandomBody =>
      'Descobrir se baseia nas músicas que você ouve até o fim. Músicas puladas nunca contam. Até que haja algumas, aqui vão sugestões em torno de uma escolha aleatória da sua biblioteca.';

  @override
  String get discoverPageAnotherPick => 'Outra escolha';

  @override
  String get discoverPageChooseSong => 'Escolher uma música…';

  @override
  String get discoverPageError =>
      'Não foi possível carregar Descobrir. Verifique a conexão e tente novamente.';

  @override
  String get discoverPageRetry => 'Tentar novamente';

  @override
  String get discoverPagePickedHeader => 'Escolhidas para esta visita';

  @override
  String get discoverPageRandomHeader => 'Escolha aleatória';

  @override
  String get discoverPageDroppedHeader => 'Deixadas de fora';

  @override
  String get discoverPageDroppedNote => 'ative uma para trazê-la de volta';

  @override
  String discoverPagePlayedTimes(int count) {
    return 'tocada $count×';
  }

  @override
  String get discoverPageListenedTo => 'ouvida';

  @override
  String get discoverPageNotAnalyzed => 'ainda não analisada';

  @override
  String get discoverPageAddOwn => 'Adicione a sua';

  @override
  String get discoverPageAddOwnSub => 'uma música de que você quer mais';

  @override
  String get discoverPagePickSong => 'Escolher uma música…';

  @override
  String get discoverPagePickSongSub =>
      'pesquise na biblioteca ou escolha uma aleatória';

  @override
  String discoverPageUseThese(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usar estas $count',
      one: 'Usar esta ($count)',
    );
    return '$_temp0';
  }

  @override
  String get discoverMatchedBySound => 'Combinações por som';

  @override
  String get discoverSimilarTracks => 'Faixas semelhantes';

  @override
  String get discoverSimilarArtists => 'Artistas semelhantes';

  @override
  String get discoverFromNetwork => 'Da rede';

  @override
  String get discoverFromPeers => 'Dos seus pares';

  @override
  String get discoverQueueAll => 'Adicionar tudo à fila';

  @override
  String get discoverNewArtistsOnly => 'Apenas artistas novos';

  @override
  String get discoverNotAnalyzed =>
      'Esta música ainda não foi analisada — músicas semelhantes aparecem quando a análise de descoberta chegar a ela.';

  @override
  String get discoverScanPendingTitle => 'Ainda não há nada analisado';

  @override
  String get discoverScanPendingBody =>
      'Este servidor tem a descoberta ativada, mas ainda não analisou nenhuma música. As músicas semelhantes aparecem depois de a análise de descoberta ser executada.';

  @override
  String get discoverCheckAgain => 'Verificar novamente';

  @override
  String get discoverTurnedOff => 'A descoberta foi desativada neste servidor.';

  @override
  String get pathScanPending =>
      'Este servidor ainda não analisou nenhuma música, por isso não há nada por onde traçar um caminho. Funciona depois de a análise de descoberta ser executada.';

  @override
  String get discoverNothingFound => 'Nenhuma correspondência encontrada.';

  @override
  String get discoverNoSeed =>
      'Toque uma música para descobrir músicas semelhantes.';

  @override
  String get discoverLeadCopied => 'Copiado — vá procurar!';

  @override
  String get discoverOpenMusicBrainz => 'Abrir no MusicBrainz';

  @override
  String get discoverNetworkWarmingUp =>
      'Ainda não há dados da rede — as bibliotecas dos pares são baixadas em segundo plano quando outros servidores são detectados.';

  @override
  String get discoverNetworkNothingNew =>
      'Nada de novo para esta música — a rede não tem correspondências desconhecidas.';

  @override
  String get discoverPeersUnreachable =>
      'Seus pares não responderam — eles podem estar offline agora.';

  @override
  String get discoverPeersNothingNew =>
      'Nada de novo para esta música nos servidores dos seus pares.';

  @override
  String get autoDjSonicTitle => 'Semelhança sonora';

  @override
  String get autoDjSonicSeedLabel => 'Música semente';

  @override
  String get autoDjSonicSeedNone =>
      'Sem semente — a música em reprodução ancora a sessão.';

  @override
  String get autoDjSonicSeedBanner =>
      'Escolha a música semente — toque em uma faixa em qualquer lugar da biblioteca';

  @override
  String get autoDjSonicSeedSearchHint => 'Buscar uma música…';

  @override
  String get autoDjSonicSeedRandom => 'Música aleatória';

  @override
  String get autoDjSonicSeedRemove => 'Remover música semente';

  @override
  String get autoDjSonicSeedFailed => 'Não foi possível obter uma música';

  @override
  String get autoDjSeedNoMatch => 'Nenhuma música corresponde aos filtros';

  @override
  String get discoverFindSimilar => 'Encontrar semelhantes';

  @override
  String get discoverStartSession => 'Iniciar uma sessão sonora';

  @override
  String get discoverStartSessionSubtitle =>
      'Música sem fim que soa como esta — substitui sua fila.';

  @override
  String get discoverStartSessionSubtitleRandom =>
      'Música sem fim a partir de uma música inicial aleatória — substitui sua fila.';

  @override
  String get discoverSessionStarted =>
      'Sessão sonora iniciada — Auto DJ ativado.';

  @override
  String get autoDjSonicAnchorRolling => 'Seguir o clima';

  @override
  String get autoDjSonicAnchorLocked => 'Manter a semente';

  @override
  String get autoDjSonicAnchorRollingHint =>
      'Cada música segue o som recente da sessão — pode evoluir aos poucos.';

  @override
  String get autoDjSonicAnchorLockedHint =>
      'Cada música fica próxima da música semente durante toda a sessão.';

  @override
  String get trackAddToPlaylist => 'Adicionar à playlist';

  @override
  String get trackAddToPlaylistFailed =>
      'Não foi possível adicionar à playlist.';

  @override
  String get discoverPlayPathTo => 'Tocar um caminho até…';

  @override
  String get pathScreenTitle => 'Caminho sonoro';

  @override
  String get pathStartNotAnalyzed =>
      'A música inicial ainda não foi analisada — aguarde a análise de descoberta ou escolha outra.';

  @override
  String get pathEndNotAnalyzed =>
      'A música de destino ainda não foi analisada — aguarde a análise de descoberta ou escolha outra.';

  @override
  String get pathStartSong => 'Música inicial';

  @override
  String get pathEndSong => 'Música final';

  @override
  String get pathLength => 'Comprimento';

  @override
  String get pathRegenerate => 'Gerar novamente';

  @override
  String get pathSaveAsPlaylist => 'Salvar como playlist';

  @override
  String get pathSetupHint =>
      'Escolha uma música de início e uma de destino — a jornada entre elas se preenche sozinha.';

  @override
  String get pathNotSet => 'Não definido';

  @override
  String get pathUsePlaying => 'Usar a música em reprodução';

  @override
  String get pathSearchSong => 'Buscar';

  @override
  String get pathBrowseLibrary => 'Explorar biblioteca';

  @override
  String get pathBuild => 'Criar a jornada';

  @override
  String get pathStartOver => 'Começar de novo';

  @override
  String get pathPickBannerStart =>
      'Escolha a música de início — toque em uma faixa em qualquer lugar da biblioteca';

  @override
  String get pathPickBannerEnd =>
      'Escolha a música de destino — toque em uma faixa em qualquer lugar da biblioteca';

  @override
  String get pathNothingPlaying => 'Nada está tocando';

  @override
  String pathPickOnServer(String server) {
    return 'Escolha uma faixa em $server';
  }

  @override
  String get welcomeTranslationNote =>
      'Este idioma foi traduzido automaticamente e pode soar estranho.';

  @override
  String get welcomeTranslationCta => 'Ajude a traduzir o mStream';

  @override
  String get setupTitle => 'Configuração rápida';

  @override
  String get setupSkip => 'Pular';

  @override
  String get setupNext => 'Avançar';

  @override
  String get setupFinish => 'Concluir';

  @override
  String get setupBack => 'Voltar';

  @override
  String get setupAccentTitle => 'Escolha sua cor';

  @override
  String get setupAccentBody =>
      'A cor de destaque realça botões, controles deslizantes e os controles do player. Toque em uma para experimentar.';

  @override
  String get setupPlaybackTitle => 'Ao tocar em uma música';

  @override
  String get setupOfflineTitle => 'Mantenha sua fila disponível offline';

  @override
  String get realAudioNoMic => 'O mStream nunca usa seu microfone.';

  @override
  String get playlistEmpty => 'A playlist está vazia';

  @override
  String get trackRating => 'Avaliação';

  @override
  String albumDiscNumber(int n) {
    return 'Disco $n';
  }

  @override
  String get autoDjStartPickBanner =>
      'Escolha a primeira música — toque em uma faixa em qualquer lugar da biblioteca';

  @override
  String get autoDjStartAskShort => 'Perguntar';

  @override
  String serverVersionLabel(String version) {
    return 'Servidor v$version';
  }

  @override
  String get serverVersionUnknown => 'Versão do servidor desconhecida';

  @override
  String get serverUpdateUrgent => 'Atualize seu servidor';

  @override
  String get serverUpdateAvailable => 'Atualização de servidor disponível';

  @override
  String serverTooOldWarning(String version) {
    return 'Este servidor está na v$version. Alguns recursos exigem a v5.5 ou mais recente e ficarão indisponíveis.';
  }

  @override
  String get torrentScreenTitle => 'Adicionar torrent';

  @override
  String get torrentNoServer => 'Nenhum servidor configurado.';

  @override
  String get torrentServerLabel => 'Servidor';

  @override
  String get torrentLibraryLabel => 'Biblioteca';

  @override
  String get torrentNoLibraries => 'Nenhuma biblioteca neste servidor';

  @override
  String get torrentSourceLabel => 'Origem';

  @override
  String get torrentChooseFile => 'Escolher arquivo .torrent';

  @override
  String get torrentOr => 'ou';

  @override
  String get torrentMagnetLabel => 'Link magnet';

  @override
  String get torrentMagnetInvalid => 'Link magnet inválido';

  @override
  String torrentNotATorrent(String name) {
    return '“$name” não é um arquivo .torrent';
  }

  @override
  String get torrentOpenWith => 'Abrir em outro aplicativo';

  @override
  String get torrentOpenWithNone =>
      'Nenhum aplicativo neste dispositivo pode abrir um arquivo .torrent';

  @override
  String get torrentOpenWithFailed =>
      'Não foi possível passar o torrent para outro aplicativo';

  @override
  String get torrentIntentTitle => 'Torrent recebido';

  @override
  String get torrentIntentBody =>
      'Adicione-o a uma biblioteca no seu servidor mStream ou passe-o para outro aplicativo.';

  @override
  String get torrentIntentAdd => 'Adicionar ao mStream';

  @override
  String get torrentIntentDontAsk =>
      'Sempre adicionar ao mStream, não perguntar novamente';

  @override
  String get settingsTorrentAskTitle => 'Perguntar o que fazer com torrents';

  @override
  String get settingsTorrentDefaultTitle => 'Aplicativo padrão para torrents';

  @override
  String get settingsTorrentDefaultSub => 'Abre as configurações do Android';

  @override
  String get settingsTorrentDefaultFailed =>
      'Não foi possível abrir as configurações do Android';

  @override
  String get torrentAutoDetect => 'Detectar metadados';

  @override
  String get torrentDetecting => 'Detectando…';

  @override
  String get torrentDetectNoMetadata =>
      'Metadados insuficientes — preencha os campos manualmente';

  @override
  String get torrentDetected => 'Metadados detectados';

  @override
  String get torrentDetectGuess =>
      'Estimativa aproximada — verifique os campos';

  @override
  String get torrentMetadataLabel => 'Metadados';

  @override
  String get torrentArtistLabel => 'Artista';

  @override
  String get torrentAlbumLabel => 'Álbum';

  @override
  String get torrentYearLabel => 'Ano';

  @override
  String get torrentDestinationLabel => 'Destino';

  @override
  String get torrentPathLabel => 'Caminho na biblioteca';

  @override
  String torrentPreviewNoLibrary(String path) {
    return '‹sem biblioteca›/$path';
  }

  @override
  String get torrentPreviewContents => '‹conteúdo do torrent›';

  @override
  String get torrentRenameRoot => 'Renomear a pasta raiz do torrent';

  @override
  String get torrentRenameRootSub => 'Igualar ao nome da pasta de destino';

  @override
  String get torrentForceFresh => 'Forçar download do zero';

  @override
  String get torrentForceFreshSub => 'Não verificar arquivos já no servidor';

  @override
  String get torrentSubmit => 'Adicionar torrent';

  @override
  String get torrentSubmitting => 'Adicionando…';

  @override
  String get torrentUnavailable =>
      'Torrents não estão disponíveis neste servidor.';

  @override
  String get torrentPickLibrary => 'Escolha uma biblioteca';

  @override
  String get torrentOneSource =>
      'Adicione um link magnet ou um arquivo .torrent (apenas um)';

  @override
  String get torrentPathEmpty => 'O caminho de destino está vazio';

  @override
  String get torrentSeeded => 'Já está no disco — semeando agora';

  @override
  String get torrentAlreadyInClient => 'Já está no cliente de torrents';

  @override
  String get torrentInvalidFile => 'Arquivo torrent inválido';

  @override
  String get torrentSeedCheckFailed =>
      'Não foi possível verificar arquivos existentes — baixando do zero';

  @override
  String get torrentPartialTitle => 'Alguns arquivos já existem';

  @override
  String get torrentPartialBody =>
      'Aponte o torrent para uma cópia existente para semeá-la e baixar só o que falta.';

  @override
  String torrentPartialCount(String matched, String total) {
    return '$matched/$total arquivos aqui';
  }

  @override
  String torrentPartialMissing(String missing) {
    return ' · $missing a baixar';
  }

  @override
  String get torrentDownloadFresh => 'Baixar do zero mesmo assim';

  @override
  String get torrentMatchNoFolder =>
      'Essa correspondência não tem nome de pasta — use \'Baixar do zero mesmo assim\'';

  @override
  String torrentAdded(String name) {
    return '\"$name\" adicionado';
  }

  @override
  String torrentDuplicate(String name) {
    return '\"$name\" já está no cliente';
  }

  @override
  String serverPickerVia(String parent) {
    return 'via $parent';
  }

  @override
  String get browserFederatedReadOnly => 'Servidor somente leitura';

  @override
  String get browserFederatedReadOnlyNote =>
      'Playlists e avaliações ficam no seu próprio servidor';

  @override
  String get federatedShareUnavailable =>
      'Músicas de um servidor compartilhado não podem ser compartilhadas daqui — elas estão na biblioteca de outra pessoa.';

  @override
  String get federatedForget => 'Esquecer';

  @override
  String get federatedHide => 'Ocultar no seletor';

  @override
  String get federatedShow => 'Mostrar no seletor';

  @override
  String federatedNoLongerListed(String parent) {
    return 'Não é mais compartilhado por $parent';
  }

  @override
  String get federationTitle => 'Federação';

  @override
  String get federationStatusOn => 'Ativada · conectada ao relay';

  @override
  String get federationStatusConnecting => 'Ativada · conectando…';

  @override
  String get federationStatusOff => 'Desativada';

  @override
  String get federationStatusUnavailable => 'Indisponível nesta plataforma';

  @override
  String get federationSharedWithYou => 'Compartilhado com você';

  @override
  String get federationRequestsSection => 'Solicitações';

  @override
  String get federationYourSharedLibraries => 'Suas bibliotecas compartilhadas';

  @override
  String get federationAddPeer => 'Adicionar um par';

  @override
  String get federationShareLibrary => 'Compartilhar uma biblioteca';

  @override
  String get federationNoPeersYet =>
      'Nada foi compartilhado com este servidor ainda.';

  @override
  String get federationNoKeysYet =>
      'Ainda sem tickets — compartilhe uma biblioteca para criar um.';

  @override
  String get federationNoRequests =>
      'Ainda sem solicitações — os servidores da rede de descoberta podem encontrar você aqui.';

  @override
  String get federationClipboardTicket => 'Ticket na área de transferência';

  @override
  String federationTicketPreview(String name, String libraries) {
    return '$name · compartilha $libraries';
  }

  @override
  String federationTicketPreviewNoLibraries(String name) {
    return '$name';
  }

  @override
  String get federationUnnamedServer => 'Servidor sem nome';

  @override
  String get federationAddPeerAction => 'Adicionar par';

  @override
  String get federationPeerLive => 'ativo';

  @override
  String get federationPeerConnecting => 'conectando…';

  @override
  String get federationPeerDirectTunnel => 'túnel direto';

  @override
  String federationPeerViaParent(String parent) {
    return 'via $parent';
  }

  @override
  String federationPeerViaTunnel(String parent) {
    return 'pelo túnel de $parent';
  }

  @override
  String get federationPeerMissing => 'não é mais compartilhado';

  @override
  String get federationPeerHidden => 'oculto no seletor';

  @override
  String federationMemberNote(String server) {
    return 'Compartilhar é tarefa do administrador. Criar tickets, adicionar pares e responder a solicitações de pareamento exigem login de administrador em $server — o mesmo que abre o painel de administração.';
  }

  @override
  String get federationRestrictedNote =>
      'Este servidor só aceita chamadas de administração vindas da própria rede. Conecte-se de casa para gerenciar o compartilhamento aqui.';

  @override
  String get federationDisabledNote =>
      'A API de administração está desativada neste servidor.';

  @override
  String get federationUnsupportedNote =>
      'Este servidor é antigo demais para gerenciar a federação pelo app. Atualize o mStream.';

  @override
  String get federationLoadFailed => 'Não foi possível alcançar o servidor.';

  @override
  String get federationRetry => 'Tentar novamente';

  @override
  String get federationOffTitle =>
      'Compartilhe bibliotecas com os servidores dos seus amigos';

  @override
  String get federationOffBody =>
      'Pareie dois servidores mStream para que cada um leia a música do outro. Vocês trocam tickets — envie um por mensagem, escaneie um, cole um.';

  @override
  String get federationOffPoint1Title =>
      'Somente leitura, criptografado de ponta a ponta';

  @override
  String get federationOffPoint1Body =>
      'Playlists e avaliações nunca saem do seu servidor';

  @override
  String get federationOffPoint2Title =>
      'Sem redirecionamento de portas nem DNS';

  @override
  String get federationOffPoint2Body =>
      'O iroh encontra um caminho — direto quando pode, por relay quando precisa';

  @override
  String get federationOffPoint3Title => 'Tickets que você pode revogar';

  @override
  String get federationOffPoint3Body =>
      'Cada um é resgatado uma vez e pode ser cortado a qualquer momento';

  @override
  String get federationOffAdminOnly =>
      'Só o administrador do servidor pode ativar isso.';

  @override
  String federationOffMemberNote(String server) {
    return 'A federação está desativada em $server. O administrador pode ativá-la.';
  }

  @override
  String get federationTurnOn => 'Ativar federação';

  @override
  String get federationUnavailableNote =>
      'O componente iroh não tem build para o sistema/CPU deste servidor, então o endpoint de federação não pode ser executado aqui.';

  @override
  String get federationTurnedOn => 'A federação está ativada';

  @override
  String get federationTurnedOff => 'A federação está desativada';

  @override
  String get federationToggleFailed =>
      'Não foi possível atualizar a configuração de federação.';

  @override
  String get federationSettingsTitle => 'Configurações de federação';

  @override
  String get federationSwitchSubtitle =>
      'Peer-to-peer, criptografado de ponta a ponta. Sem redirecionamento de portas, sem DNS.';

  @override
  String get federationStatusSection => 'Status';

  @override
  String get federationConnectedRelay => 'Conectado ao relay';

  @override
  String get federationNotRunning => 'Endpoint parado';

  @override
  String get federationEndpointId => 'ID do endpoint';

  @override
  String get federationEndpointCopied => 'ID do endpoint copiado';

  @override
  String get federationPairingRequestsSection => 'Solicitações de pareamento';

  @override
  String get federationRequestsInboxTitle =>
      'Aceitar solicitações da rede de descoberta';

  @override
  String get federationRequestsInboxSubtitle =>
      'Desativado por padrão. Quando desativado, novas solicitações são recusadas no transporte; as respostas às suas próprias solicitações continuam chegando.';

  @override
  String get federationInboxFailed =>
      'Não foi possível atualizar a caixa de solicitações.';

  @override
  String get federationDefaultsSection => 'Padrões para novos tickets';

  @override
  String get federationDefaultsNote =>
      'Da configuração do servidor — cada ticket pode alterá-los';

  @override
  String get federationOffWarning =>
      'Desativar a federação derruba todas as pontes com os pares e oculta seus tickets até ela ser reativada. Os pares mantêm os tickets deles.';

  @override
  String federationRequestWantsToPair(String name) {
    return '$name quer parear';
  }

  @override
  String federationRequestToName(String name) {
    return 'Solicitação para $name';
  }

  @override
  String federationRequestOffers(String libraries) {
    return 'Oferece $libraries';
  }

  @override
  String get federationRequestOffersNothing => 'Não oferece nada';

  @override
  String federationRequestYouOffered(String libraries) {
    return 'Você ofereceu $libraries';
  }

  @override
  String get federationRequestYouOfferedNothing => 'Você não ofereceu nada';

  @override
  String get federationReqSending => 'enviando…';

  @override
  String get federationReqWaiting => 'aguardando resposta';

  @override
  String get federationReqSharingBack => 'compartilhando de volta…';

  @override
  String get federationReqNeedsAnswer => 'precisa da sua resposta';

  @override
  String get federationReqSendingTicket => 'enviando seu ticket…';

  @override
  String get federationReqWaitingShare => 'aguardando o compartilhamento deles';

  @override
  String get federationReqDeclined => 'recusada';

  @override
  String get federationReqYouDeclined => 'você recusou';

  @override
  String get federationReqInboxClosed =>
      'a caixa de entrada deles está fechada';

  @override
  String get federationReqFederated => 'federada';

  @override
  String get federationReqWithdrawn => 'retirada';

  @override
  String get federationReqExpired => 'expirada';

  @override
  String get federationAccept => 'Aceitar…';

  @override
  String get federationAcceptAndShare => 'Aceitar e compartilhar';

  @override
  String get federationDecline => 'Recusar';

  @override
  String get federationCancelRequest => 'Cancelar solicitação';

  @override
  String get federationDismiss => 'Dispensar';

  @override
  String get federationRequestTitle => 'Solicitação de pareamento';

  @override
  String federationRequestReceived(String ago) {
    return 'Recebida $ago pela rede de descoberta';
  }

  @override
  String federationRequestSent(String ago) {
    return 'Enviada $ago pela rede de descoberta';
  }

  @override
  String get federationShareBack => 'Compartilhar de volta';

  @override
  String get federationShareBackNote =>
      'Nada é trocado até você aceitar. Eles terão acesso somente leitura às bibliotecas que você marcar — pelo menos uma.';

  @override
  String get federationTheirLimits => 'Os limites deles';

  @override
  String get federationChange => 'Alterar';

  @override
  String get federationRequestIgnored =>
      'As solicitações deste servidor serão ignoradas por 7 dias';

  @override
  String get federationRequestAccepted => 'Solicitação aceita';

  @override
  String get federationRequestDeclined => 'Solicitação recusada';

  @override
  String get federationRequestCancelled => 'Solicitação retirada';

  @override
  String get federationRequestActionFailed =>
      'Não foi possível atualizar a solicitação.';

  @override
  String get federationTicketNameLabel => 'Para quem é?';

  @override
  String get federationTicketNameHint =>
      'Só você vê este nome — ele identifica o ticket na sua lista.';

  @override
  String get federationLibrariesTheyCanRead => 'Bibliotecas que eles podem ler';

  @override
  String get federationLimitsSection => 'Limites';

  @override
  String get federationExactNumbers => 'Valores exatos';

  @override
  String get federationPresets => 'Predefinições';

  @override
  String get federationLimitStreamRate => 'Taxa de streaming';

  @override
  String get federationLimitPerDay => 'Por dia';

  @override
  String get federationLimitStreams => 'Streams simultâneos';

  @override
  String get federationLimitExpires => 'Expira';

  @override
  String get federationUnlimited => 'Ilimitado';

  @override
  String get federationNever => 'Nunca';

  @override
  String federationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get federationOneYear => '1 ano';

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
    return '$n MB por dia';
  }

  @override
  String federationGbPerDay(int n) {
    return '$n GB por dia';
  }

  @override
  String federationStreamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streams',
      one: '$count stream',
    );
    return '$_temp0';
  }

  @override
  String get federationNeverExpires => 'nunca expira';

  @override
  String federationExpiresIn(String when) {
    return 'expira $when';
  }

  @override
  String get federationExpired => 'expirado';

  @override
  String federationInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count dias',
      one: 'em $count dia',
    );
    return '$_temp0';
  }

  @override
  String federationInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count horas',
      one: 'em $count hora',
    );
    return '$_temp0';
  }

  @override
  String get federationStreamRateField => 'Taxa (kbps, 0 = ilimitada)';

  @override
  String get federationPerDayField => 'Cota diária (MB, 0 = ilimitada)';

  @override
  String get federationStreamsField => 'Streams máx. (0 = ilimitado)';

  @override
  String get federationExpiresField => 'Expira em dias (0 = nunca)';

  @override
  String get federationCreateTicket => 'Criar ticket';

  @override
  String get federationMintFailed => 'Não foi possível criar o ticket.';

  @override
  String get federationNoLibraries =>
      'Este servidor não tem bibliotecas para compartilhar.';

  @override
  String get federationTicketTitle => 'Seu ticket';

  @override
  String federationTicketFor(String name) {
    return 'Ticket para $name';
  }

  @override
  String federationTicketReads(String libraries) {
    return 'Lê $libraries';
  }

  @override
  String get federationTicketQrHint =>
      'Na mesma sala? Deixe que escaneiem isto.';

  @override
  String get federationTicketWarning =>
      'Qualquer pessoa com este ticket pode ler essas bibliotecas até ele ser resgatado ou revogado. Envie-o por um canal privado — o primeiro servidor a usá-lo fica com ele.';

  @override
  String get federationCopyTicket => 'Copiar ticket';

  @override
  String get federationTicketCopied => 'Ticket copiado';

  @override
  String get federationSendByText => 'Enviar por mensagem…';

  @override
  String get federationTicketRevokeNote =>
      'Revogue-o a qualquer momento em Federação. Se reinstalarem, \"Redefinir resgate\" permite que o ticket seja resgatado novamente.';

  @override
  String get federationTicketNotRunning =>
      'O endpoint de federação não está em execução, então ainda não há ticket para enviar. Ative a federação e volte.';

  @override
  String federationShareMessage(String libraries, String ticket) {
    return 'Estou compartilhando minha biblioteca de música do mStream com você — $libraries, somente leitura. No app mStream, abra Federação → Adicionar um par e cole este ticket:\n\n$ticket\n\nEle funciona uma vez — posso revogá-lo a qualquer momento.';
  }

  @override
  String get federationShareSubject => 'Ticket de federação mStream';

  @override
  String get federationKeyClaimed => 'resgatado';

  @override
  String get federationKeyNotClaimed => 'ainda não resgatado';

  @override
  String federationKeyTodayUsage(String amount) {
    return '$amount hoje';
  }

  @override
  String federationKeyLastUsed(String ago) {
    return 'Último uso $ago';
  }

  @override
  String get federationKeyNeverUsed => 'Nunca usado';

  @override
  String federationKeyClaimedAgo(String ago) {
    return 'Resgatado $ago';
  }

  @override
  String get federationResetBinding => 'Redefinir resgate';

  @override
  String get federationResetBindingNote =>
      'Seu amigo reinstalou? Permita que o ticket seja resgatado novamente.';

  @override
  String get federationBindingReset => 'O ticket pode ser resgatado novamente';

  @override
  String get federationRevoke => 'Revogar';

  @override
  String federationRevokeConfirm(String name) {
    return 'Revogar este ticket? $name perde o acesso imediatamente.';
  }

  @override
  String get federationRevoked => 'Ticket revogado';

  @override
  String get federationSaveLimits => 'Salvar limites';

  @override
  String get federationLimitsSaved => 'Limites salvos';

  @override
  String get federationLimitsFailed => 'Não foi possível salvar os limites.';

  @override
  String get federationSend => 'Enviar';

  @override
  String get federationKeyTitle => 'Biblioteca compartilhada';

  @override
  String federationActionFailed(String error) {
    return 'Isso não funcionou: $error';
  }

  @override
  String get federationTheirTicket => 'O ticket deles';

  @override
  String get federationScanQr => 'Escanear um código QR';

  @override
  String get federationScannerTitle => 'Escanear um ticket de federação';

  @override
  String get federationPaste => 'Colar';

  @override
  String get federationTicketPasted => 'Colado da área de transferência.';

  @override
  String get federationNotATicket => 'Isso não parece um ticket de federação.';

  @override
  String get federationTicketTooNew =>
      'Este ticket vem de um mStream mais recente do que este app entende.';

  @override
  String get federationTicketExpiredNote => 'Este ticket expirou.';

  @override
  String get federationDisplayName => 'Nome de exibição';

  @override
  String get federationDisplayNameHint =>
      'Opcional — como aparece no seu seletor de servidores.';

  @override
  String federationSharesLibraries(String libraries) {
    return 'Compartilha $libraries';
  }

  @override
  String get federationSharesUnknown => 'Bibliotecas não indicadas no ticket';

  @override
  String federationValidUntil(String date) {
    return 'válido até $date';
  }

  @override
  String federationAddPeerShowsUnder(String server) {
    return 'Aparece abaixo de $server';
  }

  @override
  String federationAddPeerReadOnly(String branch, String name) {
    return 'Somente leitura · $branch $name no seletor';
  }

  @override
  String get federationAddPeerDials => 'Seu servidor se conecta a ele por iroh';

  @override
  String get federationAddPeerEncrypted =>
      'Criptografado de ponta a ponta · sem redirecionamento de portas';

  @override
  String get federationAddPeerNoTicket =>
      'Ainda sem ticket? Peça para enviarem um por mensagem.';

  @override
  String federationPeerAdded(String name) {
    return '$name adicionado';
  }

  @override
  String get federationAddPeerFailed => 'Não foi possível adicionar o par.';

  @override
  String get federationPeerAlreadyAdded =>
      'Este ticket já está adicionado como par.';

  @override
  String get federationLibrariesYouCanRead => 'Bibliotecas que você pode ler';

  @override
  String get federationDiscoverySection => 'Descoberta';

  @override
  String get federationAskPeerSimilar => 'Pedir músicas semelhantes a este par';

  @override
  String get federationAskPeerSimilarNote =>
      'Envia o que você está ouvindo — só para este par.';

  @override
  String get federationAutoDjSection => 'Auto DJ';

  @override
  String get federationAutoDjParticipates =>
      'Participa do Auto DJ multisservidor';

  @override
  String get federationAutoDjParticipatesNote =>
      'Responde com a própria biblioteca quando o DJ está ativado';

  @override
  String get federationAutoDjNotCandidate => 'Não é candidato ao Auto DJ';

  @override
  String get federationAutoDjNotCandidateNote =>
      'Precisa de um servidor capaz de responder a seleções sonoras';

  @override
  String get federationTest => 'Testar';

  @override
  String get federationTesting => 'Testando…';

  @override
  String get federationTestOk => 'Acessível';

  @override
  String federationTestFailed(String error) {
    return 'Não foi possível alcançá-lo: $error';
  }

  @override
  String federationCheckedAgo(String ago) {
    return 'Verificado $ago';
  }

  @override
  String get federationNeverTested => 'Nunca testado';

  @override
  String federationLastSeen(String ago) {
    return 'Visto pela última vez $ago';
  }

  @override
  String get federationBrowseLibrary => 'Explorar esta biblioteca';

  @override
  String get federationRemovePeer => 'Remover par';

  @override
  String federationRemovePeerConfirm(String name) {
    return 'Remover $name? As faixas na fila vindas dele param de tocar.';
  }

  @override
  String federationPeerRemoved(String name) {
    return '$name removido';
  }

  @override
  String get federationShowInPicker => 'Mostrar no seletor de servidores';

  @override
  String get federationShowInPickerNote =>
      'Pares ocultos continuam tocando o que você colocou na fila a partir deles.';

  @override
  String get federationPeerReadOnlyNote =>
      'Somente leitura — playlists e avaliações ficam no seu próprio servidor.';

  @override
  String get federationPeerLibrariesUnknown =>
      'Ainda não listadas — abra-o uma vez para carregar as bibliotecas.';

  @override
  String get federationTransportDirect => 'Túnel direto a partir deste celular';

  @override
  String get federationTransportRelay => 'Relay em espera';

  @override
  String federationTransportViaParent(String parent) {
    return 'Através de $parent';
  }

  @override
  String federationTransportViaParentTunnel(String parent) {
    return 'Através de $parent, pelo túnel dele';
  }

  @override
  String get federationDiscoveryFailed =>
      'Não foi possível atualizar a configuração de descoberta.';

  @override
  String get agoJustNow => 'agora mesmo';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count min',
      one: 'há $count min',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count h',
      one: 'há $count h',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count dias',
      one: 'há $count dia',
    );
    return '$_temp0';
  }

  @override
  String get browserP2pNetwork => 'Rede P2P';

  @override
  String get browserP2pOn => 'Ativada';

  @override
  String get browserP2pOff => 'Desativada';

  @override
  String get p2pTitle => 'Rede P2P';

  @override
  String get p2pStatusConnected => 'Conectado';

  @override
  String p2pNeighborsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vizinhos',
      one: '$count vizinho',
    );
    return '$_temp0';
  }

  @override
  String p2pAnnouncingAs(String name) {
    return 'anunciando como $name';
  }

  @override
  String get p2pStatusSearching => 'Na rede · aguardando vizinhos';

  @override
  String p2pStatusReconnecting(int n) {
    return 'Reconectando · tentativa $n';
  }

  @override
  String get p2pStatusNotJoined => 'Ainda não entrou';

  @override
  String get p2pStatusOff => 'Desativada';

  @override
  String get p2pStatusUnavailable => 'Indisponível nesta plataforma';

  @override
  String get p2pStatNeighbors => 'vizinhos na malha';

  @override
  String get p2pStatNeighborsSub => 'conexões gossip ativas';

  @override
  String get p2pStatKnown => 'servidores conhecidos';

  @override
  String p2pStatKnownSub(int hidden, int blocked) {
    return '$hidden ocultos · $blocked bloqueados';
  }

  @override
  String get p2pStatHeld => 'snapshots retidos';

  @override
  String p2pStatHeldOf(int held, int max) {
    return '$held de $max';
  }

  @override
  String p2pStatStorage(String used, String cap) {
    return '$used de $cap';
  }

  @override
  String get p2pStatTracks => 'faixas dos pares';

  @override
  String p2pStatTracksSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pesquisáveis, $count bibliotecas',
      one: 'pesquisáveis, $count biblioteca',
    );
    return '$_temp0';
  }

  @override
  String get p2pActivity => 'Atividade';

  @override
  String get p2pActivitySubtitle => 'mais recente primeiro · só em memória';

  @override
  String get p2pActivityEmpty =>
      'Ainda nada — entradas na malha, downloads de snapshots, rotações e recuperações aparecem aqui conforme acontecem.';

  @override
  String get p2pActivityNote =>
      'O histórico completo fica nos registros do servidor.';

  @override
  String get p2pFromNetwork => 'Da rede';

  @override
  String get p2pFindSimilar => 'Encontrar música semelhante na rede';

  @override
  String p2pFindSimilarSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Abre Mais como esta para a faixa em reprodução · sugestões de $count bibliotecas baixadas',
      one:
          'Abre Mais como esta para a faixa em reprodução · sugestões de $count biblioteca baixada',
    );
    return '$_temp0';
  }

  @override
  String get p2pFindSimilarNothingPlaying =>
      'Toque algo primeiro — Mais como esta segue a faixa atual';

  @override
  String get p2pNewArtistsOnlySub =>
      'Ocultar sugestões de artistas que já estão nesta biblioteca';

  @override
  String get p2pServersYouFollow => 'Servidores que você segue';

  @override
  String get p2pServersOnNetwork => 'Servidores na rede';

  @override
  String get p2pNoServersYet =>
      'Nenhum servidor detectado ainda — adicione um com o ticket de um amigo ou dê um minuto ao gossip.';

  @override
  String p2pHiddenIncompatible(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores ocultos — modelo incompatível',
      one: '$count servidor oculto — modelo incompatível',
    );
    return '$_temp0';
  }

  @override
  String get p2pShow => 'Mostrar';

  @override
  String get p2pHide => 'Ocultar';

  @override
  String get p2pBefriend => 'Adicionar um servidor amigo';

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
      other: '$count faixas',
      one: '$count faixa',
    );
    return '$_temp0';
  }

  @override
  String p2pSeedersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seeders',
      one: '$count seeder',
    );
    return '$_temp0';
  }

  @override
  String get p2pChipDownloaded => 'baixado';

  @override
  String get p2pChipUpdate => 'atualização disponível';

  @override
  String get p2pChipNotDownloaded => 'não baixado';

  @override
  String get p2pChipPinned => 'fixado';

  @override
  String get p2pChipIncompatible => 'modelo incompatível';

  @override
  String get p2pChipFederated => 'federado';

  @override
  String get p2pChipTheyAsked => 'pediram a você';

  @override
  String get p2pChipRequestSent => 'solicitação enviada';

  @override
  String get p2pSearchingTitle => 'Procurando pares';

  @override
  String get p2pSearchingBody =>
      'A malha se forma em cerca de um minuto. Esta tela se atualiza sozinha.';

  @override
  String get p2pReconnectingTitle => 'Reconectando';

  @override
  String p2pReconnectingBody(int n) {
    return 'O sidecar parou e está sendo reiniciado (tentativa $n) — nenhuma ação necessária.';
  }

  @override
  String get p2pJoinTitle => 'Recomendações das bibliotecas de outras pessoas';

  @override
  String get p2pWhatShared => 'O que é compartilhado';

  @override
  String get p2pShared1 => 'Um snapshot só com metadados';

  @override
  String get p2pShared1Sub =>
      'Artista, título, duração, impressões sonoras — nunca arquivos de áudio';

  @override
  String get p2pShared2 => 'O nome e a descrição do seu servidor';

  @override
  String get p2pShared2Sub =>
      'Visíveis para todos na rede — por padrão, a rede pública da comunidade';

  @override
  String get p2pHowYouAppear => 'Como você aparece';

  @override
  String get p2pServerName => 'Nome do servidor';

  @override
  String get p2pServerNameHint =>
      '“mStream” ao lado de outros 18.000 mStreams é a primeira coisa a mudar.';

  @override
  String get p2pDescription => 'Descrição';

  @override
  String get p2pDescriptionHint => '180 caracteres, opcional.';

  @override
  String get p2pAlsoAcceptRequests =>
      'Aceitar também solicitações de federação';

  @override
  String get p2pAlsoAcceptRequestsSub =>
      'Convites para compartilhar bibliotecas — nada é compartilhado até você aprovar cada um. Ativa a federação.';

  @override
  String get p2pJoin => 'Entrar na rede';

  @override
  String get p2pJoining => 'Entrando…';

  @override
  String get p2pJoined =>
      'Entrou na rede de descoberta — dê um minuto para a malha se formar.';

  @override
  String p2pJoinFailed(String error) {
    return 'Não foi possível entrar na rede: $error';
  }

  @override
  String p2pInboxFailed(String error) {
    return 'A descoberta está ativada, mas a caixa de solicitações não iniciou: $error';
  }

  @override
  String get p2pUnavailableNote =>
      'O binário p2p-sidecar não foi encontrado para esta plataforma e não há build para baixar — a rede está indisponível.';

  @override
  String get p2pWillDownloadNote =>
      'O sidecar ainda não está instalado; ao entrar, ele é baixado primeiro.';

  @override
  String get p2pAdminOnlyNote => 'Só o administrador do servidor pode entrar.';

  @override
  String p2pMemberOffNote(String server) {
    return 'A rede de descoberta está desativada em $server. O administrador pode entrar.';
  }

  @override
  String p2pMemberNote(String server) {
    return 'Entrar, convidar e gerenciar snapshots são tarefas do administrador. Faça login em $server como administrador para gerenciar a rede aqui.';
  }

  @override
  String get p2pSnapshotSection => 'Snapshot';

  @override
  String p2pDownloadedSize(String size) {
    return 'Baixado · $size';
  }

  @override
  String p2pSnapshotSeq(int seq) {
    return 'Snapshot $seq';
  }

  @override
  String p2pNewerAnnounced(int seq) {
    return 'há um mais recente ($seq) anunciado';
  }

  @override
  String get p2pNotDownloaded => 'Não baixado';

  @override
  String get p2pNotDownloadedSub =>
      'Baixe-o para pesquisar nele a partir de Descobrir';

  @override
  String get p2pDownload => 'Baixar';

  @override
  String get p2pUpdate => 'Atualizar';

  @override
  String get p2pDownloading => 'Baixando…';

  @override
  String get p2pDownloaded => 'Snapshot baixado';

  @override
  String p2pDownloadFailed(String error) {
    return 'Não foi possível baixar o snapshot: $error';
  }

  @override
  String get p2pPin => 'Fixar este snapshot';

  @override
  String p2pPinSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A rotação libera os snapshots menos usados após $count dias; um fixado permanece.',
      one:
          'A rotação libera os snapshots menos usados após $count dia; um fixado permanece.',
    );
    return '$_temp0';
  }

  @override
  String get p2pPinSubNoRotation =>
      'A rotação está desativada; um snapshot fixado também sobrevive à falta de espaço.';

  @override
  String get p2pRemoveSnapshot => 'Remover snapshot';

  @override
  String get p2pSnapshotRemoved => 'Snapshot removido';

  @override
  String get p2pHeldSince => 'retido desde';

  @override
  String get p2pTracksLabel => 'faixas';

  @override
  String get p2pSeedersLabel => 'seeders';

  @override
  String get p2pSeedersSub => 'servindo o snapshot';

  @override
  String get p2pFederatedWithYou => 'Federado com você';

  @override
  String get p2pFederatedWithYouSub =>
      'Abra Federação para ver o que vocês leem um do outro';

  @override
  String get p2pTheyAskedYou => 'Eles pediram para federar';

  @override
  String get p2pTheyAskedYouSub => 'Revise a solicitação em Federação';

  @override
  String get p2pRequestSentTitle => 'Solicitação enviada';

  @override
  String get p2pRequestSentSub =>
      'Aguardando resposta · acompanhe em Federação';

  @override
  String get p2pAskToFederate => 'Pedir para compartilhar bibliotecas';

  @override
  String get p2pAskToFederateSub =>
      'Envia uma solicitação pela rede — nada é trocado por enquanto';

  @override
  String get p2pOpen => 'Abrir';

  @override
  String get p2pReview => 'Revisar';

  @override
  String get p2pForget => 'Esquecer este servidor';

  @override
  String get p2pForgetSub =>
      'Offline e sem nada baixado; volta se for detectado de novo';

  @override
  String p2pForgotten(String name) {
    return '$name esquecido';
  }

  @override
  String get p2pBlockServer => 'Bloquear servidor';

  @override
  String p2pBlockConfirm(String name) {
    return 'Bloquear $name? Seus anúncios serão ignorados e seu snapshot removido.';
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
      'Modelo de embeddings incompatível — a biblioteca dele não pode alimentar a pesquisa de semelhantes deste servidor.';

  @override
  String get p2pCompatible => 'modelo compatível';

  @override
  String get p2pModelUnknown => 'modelo desconhecido';

  @override
  String get p2pNoDescription => 'Sem descrição.';

  @override
  String get p2pUnnamedServer => 'Servidor sem nome';

  @override
  String get p2pFederateTitle => 'Pedir para federar';

  @override
  String get p2pFederateNote =>
      'Envia uma solicitação pela rede de descoberta. Nenhum acesso é trocado agora — eles veem seu nome, sua mensagem e sua oferta; as bibliotecas só são compartilhadas se eles aceitarem.';

  @override
  String get p2pMessage => 'Mensagem';

  @override
  String p2pMessageHint(int n) {
    return 'Opcional · $n / 500';
  }

  @override
  String get p2pShareBackLibraries =>
      'Bibliotecas que você compartilhará de volta se eles aceitarem';

  @override
  String get p2pShareBackNote =>
      'Desmarque tudo para uma solicitação unilateral — você só leria as deles.';

  @override
  String get p2pSendRequest => 'Enviar solicitação';

  @override
  String get p2pRequestSent => 'Solicitação enviada — acompanhe em Federação';

  @override
  String p2pRequestFailed(String error) {
    return 'Não foi possível enviar a solicitação: $error';
  }

  @override
  String get p2pTheirTicket => 'O ticket deles';

  @override
  String get p2pTheirTicketHint =>
      'Um amigo encontra o dele em “Convidar um amigo” na tela Rede P2P.';

  @override
  String get p2pTicketPasted => 'Colado da área de transferência.';

  @override
  String get p2pRememberFriend => 'Lembrar este amigo';

  @override
  String get p2pRememberFriendSub =>
      'Salvo na configuração do servidor para que a amizade sobreviva a reinícios.';

  @override
  String get p2pJoinFriend => 'Entrar';

  @override
  String get p2pJoinedFriend => 'Entrou — a malha se forma em um minuto';

  @override
  String p2pJoinFriendFailed(String error) {
    return 'Não foi possível entrar: $error';
  }

  @override
  String get p2pNotATicket => 'Isso não parece um ticket de endpoint.';

  @override
  String get p2pScanQr => 'Escanear um código QR';

  @override
  String get p2pScannerTitle => 'Escanear um ticket de rede';

  @override
  String get p2pInviteFriend => 'Convidar um amigo';

  @override
  String p2pYourTicketNote(String name) {
    return 'Seu ticket — um amigo cola isto no celular dele para adicionar $name. É um endereço, não uma credencial.';
  }

  @override
  String get p2pTicketCopied => 'Ticket copiado';

  @override
  String p2pShareMessage(String ticket) {
    return 'Adicione meu servidor mStream na rede de descoberta — no app mStream, abra Rede P2P → Adicionar um servidor amigo e cole este ticket:\n\n$ticket';
  }

  @override
  String get p2pShareSubject => 'Ticket da rede de descoberta mStream';

  @override
  String get p2pTicketNotReady =>
      'O sidecar ainda não está em execução, então ainda não há ticket para compartilhar.';

  @override
  String get p2pSettingsTitle => 'Configurações de rede';

  @override
  String get p2pSwitchTitle => 'Rede de descoberta';

  @override
  String get p2pSwitchSub =>
      'Anuncia à rede um snapshot só com metadados. Desative para sair — os dados coletados permanecem locais.';

  @override
  String get p2pLeaveConfirm =>
      'Sair da rede de descoberta? Seu servidor para de anunciar e de baixar snapshots. A descoberta local continua funcionando.';

  @override
  String get p2pLeave => 'Sair';

  @override
  String get p2pLeft => 'Saiu da rede de descoberta';

  @override
  String p2pLeaveFailed(String error) {
    return 'Não foi possível sair da rede: $error';
  }

  @override
  String get p2pEditIdentity => 'Nome e descrição';

  @override
  String get p2pIdentitySaved => 'Salvo — anunciado à rede';

  @override
  String p2pSaveFailed(String error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String get p2pSnapshotsSection => 'Snapshots';

  @override
  String get p2pAutoDownload => 'Download automático de até';

  @override
  String p2pServersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores',
      one: '$count servidor',
    );
    return '$_temp0';
  }

  @override
  String get p2pStorageCap => 'Limite de armazenamento';

  @override
  String get p2pRotate => 'Rotacionar downloads';

  @override
  String get p2pForgetOffline => 'Esquecer servidores offline';

  @override
  String get p2pMeshSection => 'Malha';

  @override
  String get p2pCommunitySeeds => 'Seeds da comunidade';

  @override
  String get p2pCommunitySeedsOn =>
      'Inicialização pelos servidores seed públicos';

  @override
  String get p2pCommunitySeedsOff =>
      'Desativados — só servidores amigos; definido na configuração do servidor';

  @override
  String p2pBlockedServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores bloqueados',
      one: '$count servidor bloqueado',
      zero: 'Nenhum servidor bloqueado',
    );
    return '$_temp0';
  }

  @override
  String get p2pBlockedSub => 'Anúncios ignorados, snapshots nunca baixados';

  @override
  String get p2pBlockedTitle => 'Servidores bloqueados';

  @override
  String get p2pSaved => 'Salvo';

  @override
  String get p2pOff => 'Desativada';

  @override
  String get p2pSave => 'Salvar';

  @override
  String get p2pSearchServers => 'Procurar servidores — nome ou descrição';

  @override
  String federationInboxBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitações de federação aguardando',
      one: '$count solicitação de federação aguardando',
    );
    return '$_temp0';
  }

  @override
  String get federationInboxBannerSub => 'Toque para aceitar ou recusar';

  @override
  String federationInboxNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count solicitações de federação aguardando',
      one: 'Há uma solicitação de federação aguardando',
    );
    return '$_temp0';
  }

  @override
  String federationInboxNotificationBody(String server) {
    return 'Em $server. Abra para aceitar ou recusar.';
  }

  @override
  String get federationInboxChannelName => 'Solicitações de federação';

  @override
  String get federationInboxChannelDescription =>
      'Chegou uma solicitação para compartilhar bibliotecas em um dos seus servidores';

  @override
  String get federationNotifyTitle => 'Notificar sobre solicitações';

  @override
  String get federationNotifySubtitle =>
      'Uma notificação no celular quando chega uma solicitação com o app aberto ou tocando';

  @override
  String get autoRecentlyPlayed => 'Reproduzidas recentemente';

  @override
  String get settingsHistoryEnabled => 'Registrar reproduções';

  @override
  String get settingsHistorySend => 'Enviar reproduções aos servidores';

  @override
  String get settingsHistoryClear => 'Limpar histórico';

  @override
  String settingsHistoryClearConfirm(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Isso exclui o histórico de escuta deste celular ($size), incluindo $count reproduções ainda não sincronizadas. Os servidores mantêm o deles.',
      one:
          'Isso exclui o histórico de escuta deste celular ($size), incluindo $count reprodução ainda não sincronizada. Os servidores mantêm o deles.',
      zero:
          'Isso exclui o histórico de escuta deste celular ($size). Os servidores mantêm o deles.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryCleared => 'Histórico de escuta limpo';

  @override
  String songInfoServerPlays(num count, Object server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproduções em $server',
      one: '$count reprodução em $server',
    );
    return '$_temp0';
  }

  @override
  String songInfoDevicePlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproduções neste celular',
      one: '$count reprodução neste celular',
    );
    return '$_temp0';
  }

  @override
  String songInfoLastPlayed(Object ago) {
    return 'última vez $ago';
  }

  @override
  String get listeningTitle => 'Estatísticas de escuta';

  @override
  String get listeningScopeThisPhone => 'Este celular';

  @override
  String get listeningScopeSheetTitle => 'O que mostrar';

  @override
  String get listeningScopeSheetDevice =>
      'O que este celular reproduziu: todos os servidores, arquivos locais, offline. Fica neste dispositivo.';

  @override
  String get listeningScopeSheetServer =>
      'Suas reproduções neste servidor de todos os apps: o player web, outros celulares e este celular depois de sincronizado.';

  @override
  String get listeningScopeSheetLegacy =>
      'Ainda sem estatísticas de escuta: requer mStream 6.27 ou mais recente.';

  @override
  String listeningScopeSheetPeer(Object server) {
    return 'Contadas em $server: as faixas de um par contam onde sua conta está.';
  }

  @override
  String get listeningProvenanceDevice =>
      'O que este celular reproduziu, em todos os servidores e com arquivos locais. Fica neste dispositivo.';

  @override
  String listeningProvenanceServer(Object server) {
    return 'Suas reproduções em $server de todos os apps, incluindo faixas dos pares dele.';
  }

  @override
  String listeningProvenancePeer(Object peer, Object server) {
    return 'Suas reproduções das faixas de $peer, contadas em $server.';
  }

  @override
  String listeningProvenanceFallback(Object server) {
    return '$server não respondeu: mostrando as reproduções deste celular nele.';
  }

  @override
  String listeningProvenanceLegacy(Object server) {
    return '$server ainda não tem estatísticas de escuta (mStream 6.27+): mostrando as reproduções deste celular nele.';
  }

  @override
  String listeningUnsynced(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproduções ainda não sincronizadas',
      one: '$count reprodução ainda não sincronizada',
    );
    return '$_temp0';
  }

  @override
  String get listeningPeriodWeek => 'Esta semana';

  @override
  String get listeningPeriodMonth => 'Este mês';

  @override
  String get listeningPeriodQuarter => 'Este trimestre';

  @override
  String get listeningPeriodYear => 'Este ano';

  @override
  String get listeningPeriodAll => 'Todo o período';

  @override
  String get listeningTilePlays => 'Reproduções';

  @override
  String get listeningTileTime => 'Tempo de escuta';

  @override
  String get listeningTileTracks => 'Faixas';

  @override
  String get listeningTileSkips => 'Ignoradas';

  @override
  String get listeningTileStreak => 'Sequência';

  @override
  String get listeningTileSessions => 'Sessões';

  @override
  String listeningDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get listeningTileSubCounted => 'reproduções contadas';

  @override
  String get listeningTileSubTracks => 'faixas diferentes';

  @override
  String listeningTileSubSkips(Object pct) {
    return '$pct% dos inícios';
  }

  @override
  String listeningTileSubStreak(Object count) {
    return 'mais longa: $count';
  }

  @override
  String listeningTileSubSessions(Object duration) {
    return 'cerca de $duration cada';
  }

  @override
  String get listeningWhenYouListen => 'Quando você ouve';

  @override
  String listeningMostAround(Object hour) {
    return 'Mais por volta das $hour';
  }

  @override
  String get listeningTop => 'Top';

  @override
  String get listeningTopTracks => 'Faixas';

  @override
  String get listeningTopArtists => 'Artistas';

  @override
  String get listeningTopAlbums => 'Álbuns';

  @override
  String get listeningByPlays => 'Reproduções';

  @override
  String get listeningByTime => 'Tempo';

  @override
  String listeningPlays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reproduções',
      one: '$count reprodução',
    );
    return '$_temp0';
  }

  @override
  String listeningTracksCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faixas',
      one: '$count faixa',
    );
    return '$_temp0';
  }

  @override
  String get listeningRecent => 'Reproduções recentes';

  @override
  String get listeningLoadMore => 'Carregar mais';

  @override
  String get listeningEmptyTitle => 'Nenhuma reprodução ainda';

  @override
  String get listeningEmptyDevice =>
      'As reproduções aparecem aqui conforme você ouve. Este celular mantém o próprio registro; seu servidor mantém o seu em todos os apps.';

  @override
  String listeningEmptyServer(Object server) {
    return 'Nada foi informado a $server ainda. As reproduções deste celular chegam depois de sincronizadas.';
  }

  @override
  String get listeningEmptyPeriod => 'Nada neste período.';

  @override
  String get listeningOutcomeCompleted => 'Concluída';

  @override
  String get listeningOutcomeSkipped => 'Ignorada';

  @override
  String get listeningOutcomeStopped => 'Parada';

  @override
  String listeningOutcomeAt(Object outcome, Object position) {
    return '$outcome em $position';
  }

  @override
  String get listeningNotCounted => 'não contada';

  @override
  String listeningVia(Object peer) {
    return 'via $peer';
  }

  @override
  String listeningRepeats(Object count) {
    return '×$count';
  }

  @override
  String get listeningLocalFile => 'Arquivo local';

  @override
  String get listeningHistoryOff =>
      'O histórico de escuta está desativado. Ative-o nas configurações para registrar as reproduções neste celular.';

  @override
  String listeningError(Object message) {
    return 'Não foi possível carregar: $message';
  }

  @override
  String get listeningRetry => 'Tentar novamente';

  @override
  String get listeningToday => 'Hoje';

  @override
  String get listeningYesterday => 'Ontem';

  @override
  String get listeningPlaysPerDay => 'Reproduções por dia';

  @override
  String get listeningPlaysPerMonth => 'Reproduções por mês';

  @override
  String listeningMostOnDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais em $date: $count reproduções',
      one: 'Mais em $date: $count reprodução',
    );
    return '$_temp0';
  }

  @override
  String listeningMostInMonth(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais em $month: $count reproduções',
      one: 'Mais em $month: $count reprodução',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeWidget => 'Widget da tela inicial';

  @override
  String get settingsHomeWidgetSubtitleIos =>
      'Toque e segure na tela inicial, adicione um widget e escolha mStream Music.';

  @override
  String get homeWidgetPickSize => 'Escolha um tamanho';

  @override
  String get homeWidgetPinUnsupported =>
      'Este launcher não consegue adicionar widgets daqui. Use o seletor de widgets dele.';

  @override
  String discoverSheetPeerOnline(String name) {
    return '$name online';
  }

  @override
  String discoverSheetPeerNotAnswering(String name) {
    return '$name não está respondendo';
  }

  @override
  String discoverSheetSongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count músicas',
      one: '$count música',
    );
    return '$_temp0';
  }

  @override
  String discoverSheetAlbumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbuns',
      one: '$count álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetNotInLibrary => 'não está na sua biblioteca';

  @override
  String get discoverSheetInLibrary => 'na sua biblioteca';

  @override
  String discoverSheetYouHaveAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'você tem $count álbuns',
      one: 'você tem $count álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverSheetOpenAlbum => 'Abrir álbum';

  @override
  String get discoverSheetQueueAlbum => 'Adicionar álbum à fila';

  @override
  String get discoverSheetPlayAlbum => 'Tocar álbum';

  @override
  String get discoverSheetOpenArtist => 'Abrir artista';

  @override
  String get discoverSheetListen => 'Ouvir';

  @override
  String get discoverSheetKeepCopy => 'Guardar uma cópia';

  @override
  String get discoverSheetOpenElsewhere => 'Abrir em outro lugar';

  @override
  String discoverSheetBrowsePeer(String name) {
    return 'Navegar em $name';
  }

  @override
  String get discoverSheetDownloadToPhone => 'Baixar neste celular';

  @override
  String get discoverSheetDownloadToPhoneSub =>
      'Para ouvir offline neste aparelho';

  @override
  String discoverSheetAlbumFailed(String name) {
    return 'Não foi possível carregar este álbum de $name';
  }

  @override
  String discoverAlbumCardMore(String album) {
    return 'Mais opções para $album';
  }

  @override
  String get discoverKeepThisSong => 'Esta música';

  @override
  String get discoverKeepAlbum => 'Álbum';

  @override
  String get discoverKeepArtist => 'Artista';

  @override
  String get discoverKeepWhat => 'O que guardar';

  @override
  String discoverKeepYouHave(int count) {
    return 'você tem $count';
  }

  @override
  String discoverKeepOnlyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Só os $count álbuns que você não tem',
      one: 'Só o álbum que você não tem',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepFilesGoTo => 'Os arquivos vão para';

  @override
  String discoverKeepPathTooLong(int max) {
    return 'O caminho desta cópia passaria de $max caracteres, mais do que o servidor aceita';
  }

  @override
  String get discoverKeepFolderPerAlbum => 'uma pasta por álbum';

  @override
  String get discoverKeepChange => 'Alterar';

  @override
  String get discoverKeepChangeHint => 'Alterar onde as cópias ficam';

  @override
  String get discoverKeepAddSong => 'Adicionar música';

  @override
  String get discoverKeepAddAlbum => 'Adicionar álbum';

  @override
  String get discoverKeepAddEveryAlbum => 'Adicionar todos os álbuns';

  @override
  String discoverKeepAddAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count álbuns',
      one: 'Adicionar $count álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepAddMissing => 'Adicionar os álbuns que você não tem';

  @override
  String get discoverKeepUploadsOff =>
      'Sua conta não pode adicionar arquivos a este servidor';

  @override
  String get discoverKeepNoLibrary =>
      'Nenhuma biblioteca do seu servidor aceita novos arquivos';

  @override
  String get discoverKeepStartFailed =>
      'Não foi possível acessar seu servidor. Tente novamente.';

  @override
  String get discoverKeepDestChanged =>
      'O destino dos arquivos mudou desde que isto foi aberto. Confira o caminho acima e adicione de novo.';

  @override
  String get discoverKeepDestChangedTryAgain =>
      'O destino dos arquivos mudou desde que isto foi aberto. Confira o caminho acima e tente novamente.';

  @override
  String discoverKeepRetryAddsTo(String path) {
    return 'Tentar novamente salva em $path, seu local salvo agora';
  }

  @override
  String discoverKeepAddAgainAddsTo(String path) {
    return 'Adicionar de novo salva em $path, seu local salvo agora';
  }

  @override
  String discoverKeepConfirmTitle(int count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiar $count álbuns de $peer?',
      one: 'Copiar $count álbum de $peer?',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepConfirmEveryTitle(String artist, String peer) {
    return 'Copiar todos os álbuns de $artist de $peer?';
  }

  @override
  String discoverKeepConfirmBody(String path) {
    return 'Eles vão para o seu servidor em $path, uma pasta por álbum. Músicas que você já tem são puladas.';
  }

  @override
  String discoverKeepConfirmBodyFlat(String path) {
    return 'Eles vão para o seu servidor em $path. Músicas que você já tem são puladas.';
  }

  @override
  String discoverKeepConfirmAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiar $count álbuns',
      one: 'Copiar $count álbum',
    );
    return '$_temp0';
  }

  @override
  String get discoverKeepConfirmEveryAction => 'Copiar todos os álbuns';

  @override
  String get discoverJobQueued => 'Aguardando uma vaga livre';

  @override
  String get discoverJobQueuedSub => 'Começa sozinha';

  @override
  String get discoverJobCopying => 'Copiando';

  @override
  String get discoverJobStarting => 'Iniciando…';

  @override
  String get discoverJobStopping => 'Parando…';

  @override
  String get discoverJobInCollection => 'Na sua coleção';

  @override
  String get discoverJobOwned => 'Já é seu';

  @override
  String get discoverJobOwnedSub => 'Sua biblioteca já tem esta música';

  @override
  String get discoverJobSkipped => 'Pulado · já existe um arquivo lá';

  @override
  String discoverJobExistsSub(String path) {
    return 'Já existe um arquivo em $path · nada foi substituído';
  }

  @override
  String get discoverJobFailed => 'A cópia falhou';

  @override
  String get discoverJobFailedSub => 'A cópia não terminou';

  @override
  String get discoverJobNothingCopiedLead => 'Nada foi copiado';

  @override
  String get discoverJobNothingCopied => 'nada copiado';

  @override
  String get discoverJobStopped => 'Parado';

  @override
  String discoverJobStoppedQuota(String peer) {
    return 'O limite de transferência de $peer interrompeu a cópia';
  }

  @override
  String discoverJobStoppedBusy(String peer) {
    return '$peer está atendendo streams demais agora';
  }

  @override
  String discoverJobStoppedPeer(String peer) {
    return '$peer ficou fora do ar';
  }

  @override
  String discoverJobStoppedRefused(String peer) {
    return '$peer não permite cópias com a chave do seu servidor';
  }

  @override
  String get discoverJobCancelledNothing => 'Parado · nada foi copiado';

  @override
  String discoverJobCancelledSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Parado · $count copiadas',
      one: 'Parado · $count copiada',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobCancelledSub => 'Você cancelou';

  @override
  String get discoverJobNothingAll => 'Você já tem tudo';

  @override
  String discoverJobNothingFrom(String peer) {
    return 'Nada para copiar de $peer';
  }

  @override
  String get discoverJobOnlyGuest => 'Nada deles para copiar';

  @override
  String discoverJobOnlyGuestSub(String artist, String peer) {
    return '$artist só aparece como convidado nos álbuns de $peer';
  }

  @override
  String discoverJobFromOther(String peer) {
    return 'Copiando de $peer';
  }

  @override
  String get discoverJobDone => 'Concluído';

  @override
  String discoverJobCopiedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copiadas',
      one: '$count copiada',
    );
    return '$_temp0';
  }

  @override
  String discoverJobOwnedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count já eram suas',
      one: '$count já era sua',
    );
    return '$_temp0';
  }

  @override
  String discoverJobFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count falharam',
      one: '$count falhou',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbuns falharam',
      one: '$count álbum falhou',
    );
    return '$_temp0';
  }

  @override
  String discoverJobAlbumsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbuns deixados de fora',
      one: '$count álbum deixado de fora',
    );
    return '$_temp0';
  }

  @override
  String get discoverJobRetry => 'Tentar novamente';

  @override
  String get discoverJobAddAgain => 'Adicionar de novo';

  @override
  String get discoverJobAddToQueue => 'Adicionar à fila';

  @override
  String get discoverMarkWaiting => 'aguardando';

  @override
  String get discoverMarkCopying => 'copiando…';

  @override
  String discoverMarkCopyingCount(int done, int total) {
    return 'copiando $done de $total';
  }

  @override
  String get discoverMarkStopping => 'parando…';

  @override
  String get discoverMarkInCollection => 'na sua coleção';

  @override
  String get discoverMarkAlreadyYours => 'já é seu';

  @override
  String get discoverMarkStopped => 'parado';

  @override
  String get discoverMarkRefused => 'recusado';

  @override
  String get discoverMarkFailed => 'falhou';

  @override
  String get discoverMarkSkipped => 'pulado';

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
      other: '$count falharam',
      one: '$count falhou',
    );
    return '$_temp0';
  }

  @override
  String discoverCopiesLabel(String summary) {
    return 'Cópias: $summary';
  }

  @override
  String get discoverCopiesTitle => 'Cópias';

  @override
  String get discoverCopiesSectionCopying => 'Copiando';

  @override
  String get discoverCopiesSectionAttention => 'Paradas ou com falha';

  @override
  String get discoverCopiesSectionFinished => 'Recém-concluídas';

  @override
  String get discoverCopiesClearFinished => 'Limpar concluídas';

  @override
  String get discoverCopiesEmpty => 'Nada sendo copiado';

  @override
  String get discoverCopiesOpenDiscover => 'Abrir Descobrir';

  @override
  String get discoverCopiesLoadFailed =>
      'Não foi possível carregar suas cópias';

  @override
  String get discoverCopiesLoadFailedSub =>
      'Seu servidor não respondeu. As cópias continuam lá.';

  @override
  String get discoverCopiesLoading => 'Carregando suas cópias';

  @override
  String get discoverCopiesKindSong => 'Música';

  @override
  String get discoverCopiesKindAlbum => 'Álbum';

  @override
  String get discoverCopiesKindEvery => 'Todos os álbuns';

  @override
  String get discoverCopiesKindMissing => 'O que falta para você';

  @override
  String discoverCopiesFrom(String peer) {
    return 'de $peer';
  }

  @override
  String discoverCopiesEveryAlbumBy(String artist) {
    return 'Todos os álbuns de $artist';
  }

  @override
  String discoverCopiesMissingOf(String artist) {
    return '$artist · álbuns que você não tem';
  }

  @override
  String get discoverCopiesAlreadyFinished =>
      'Já terminou · nada para cancelar';

  @override
  String get discoverCopiesCancelFailed =>
      'Não foi possível cancelar. Tente novamente.';

  @override
  String get discoverCopiesDestChanged =>
      'Não foi possível iniciar: o destino dos arquivos mudou — tente de novo em Guardar uma cópia';

  @override
  String discoverToastCopying(String title, String peer) {
    return 'Copiando $title de $peer';
  }

  @override
  String discoverToastCopyingEvery(String artist, String peer) {
    return 'Copiando todos os álbuns de $artist de $peer';
  }

  @override
  String discoverToastCopyingMissing(String artist, String peer) {
    return 'Copiando de $peer os álbuns de $artist que você não tem';
  }

  @override
  String get discoverToastAdded => 'Adicionado à sua coleção';

  @override
  String get discoverToastAlreadyYours => 'Já está na sua biblioteca';

  @override
  String discoverToastFailed(String reason) {
    return 'A cópia falhou: $reason';
  }

  @override
  String discoverToastStopped(String reason) {
    return 'Parou antes do fim: $reason';
  }

  @override
  String get discoverToastLinkFailed => 'Não foi possível abrir esse link';

  @override
  String discoverToastSaved(String path) {
    return 'Salvo · as cópias vão para $path';
  }

  @override
  String get discoverDestTitle => 'Para onde vão as cópias';

  @override
  String get discoverDestTagDefault => 'padrão da biblioteca';

  @override
  String get discoverDestTagYours => 'seu';

  @override
  String discoverDestLandsAt(String title) {
    return '$title vai para';
  }

  @override
  String get discoverDestFixLayout =>
      'Corrija o layout para ver para onde vão os arquivos';

  @override
  String discoverDestPathTooLong(int max) {
    return 'O caminho desta música passaria de $max caracteres, mais do que o servidor aceita';
  }

  @override
  String get discoverDestLibrary => 'Biblioteca';

  @override
  String get discoverDestLayout => 'Layout';

  @override
  String get discoverDestPresetArtistAlbum => 'Artista / Álbum';

  @override
  String get discoverDestPresetServer => 'Servidor / Artista / Álbum';

  @override
  String get discoverDestPresetServerFolders => 'As mesmas pastas do servidor';

  @override
  String get discoverDestPresetLibrary => 'Layout da biblioteca';

  @override
  String get discoverDestPresetCustom => 'Personalizado';

  @override
  String get discoverDestCustomSub => 'Digite seu próprio caminho';

  @override
  String get discoverDestCustomField => 'Layout personalizado';

  @override
  String discoverDestCustomHint(String example) {
    return 'ex.: De amigos ou $example';
  }

  @override
  String get discoverDestCustomHelp =>
      'Separe as pastas com /. Variáveis organizam as cópias por artista, álbum…; um nome fixo coloca todas as cópias na mesma pasta.';

  @override
  String get discoverDestCustomEmpty =>
      'Digite um caminho para ver para onde vão os arquivos';

  @override
  String get discoverDestInsertArtist => 'Inserir artista';

  @override
  String get discoverDestInsertAlbum => 'Inserir álbum';

  @override
  String get discoverDestInsertYear => 'Inserir ano';

  @override
  String get discoverDestInsertGenre => 'Inserir gênero';

  @override
  String get discoverDestInsertAlbumArtist => 'Inserir artista do álbum';

  @override
  String get discoverDestInsertPeer => 'Inserir nome do servidor';

  @override
  String get discoverDestInsertServerFolder => 'Inserir pasta do servidor';

  @override
  String discoverDestErrUnknownVar(String name, String vars) {
    return 'Variável desconhecida $name. Use $vars.';
  }

  @override
  String discoverDestErrBraces(String example) {
    return 'Há uma chave fora do lugar — variáveis são escritas como $example.';
  }

  @override
  String discoverDestErrBaseBraces(String folder) {
    return '“$folder” é uma pasta definida em outro dispositivo, mas em um layout ela é lida como uma variável. Renomeie-a aqui ou escolha um layout.';
  }

  @override
  String get discoverDestErrAbsolute =>
      'Um layout não pode começar com / — ele começa dentro da biblioteca.';

  @override
  String get discoverDestErrTraversal =>
      'Um caminho não pode conter pastas “..”.';

  @override
  String get discoverDestErrEmpty =>
      'Isso não cria nenhuma pasta — adicione um nome ou uma variável.';

  @override
  String get discoverDestErrHome => 'Um caminho não pode conter ~ nem \$HOME.';

  @override
  String get discoverDestErrGeneric => 'Esse caminho não pode ser usado.';

  @override
  String get discoverDestErrDrive =>
      'Um caminho não pode usar uma letra de unidade como C:.';

  @override
  String discoverDestErrTooLong(int max) {
    return 'Um layout pode ter no máximo $max caracteres.';
  }

  @override
  String get discoverDestErrControl =>
      'Um caminho não pode conter tabulações nem outros caracteres de controle.';

  @override
  String discoverDestMissing(String vars) {
    return 'Sem valor para esta música, por isso fica fora do caminho: $vars';
  }

  @override
  String get discoverDestGenreSlot => 'gênero';

  @override
  String get discoverDestArtistSlot => 'artista';

  @override
  String get discoverDestYearSlot => 'ano';

  @override
  String get discoverDestServerFolderSlot => 'pasta do servidor';

  @override
  String get discoverDestAlbumArtistSlot => 'album artist';

  @override
  String discoverKeepSlotNote(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots vêm das etiquetas de cada música, então estas músicas podem ir para mais de uma pasta.',
      one:
          '$slots vem das etiquetas de cada música, então estas músicas podem ir para mais de uma pasta.',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteGenre(int count, String slots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$slots vêm das etiquetas de cada música, então estas músicas podem ir para mais de uma pasta (uma música sem gênero fica sem essa pasta).',
      one:
          '$slots vem das etiquetas de cada música, então estas músicas podem ir para mais de uma pasta (uma música sem gênero fica sem essa pasta).',
    );
    return '$_temp0';
  }

  @override
  String discoverKeepSlotNoteSong(String slots) {
    return '$slots vem das etiquetas da música (uma música sem gênero fica sem essa pasta).';
  }

  @override
  String discoverKeepSlotNoteServer(String server) {
    return '$server vem de onde cada música está no servidor, então estas músicas podem ir para mais de uma pasta.';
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
          '$slots vêm das etiquetas de cada música e $server de onde ela está no servidor, então estas músicas podem ir para mais de uma pasta.',
      one:
          '$slots vem das etiquetas de cada música e $server de onde ela está no servidor, então estas músicas podem ir para mais de uma pasta.',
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
          '$slots vêm das etiquetas de cada música e $server de onde ela está no servidor, então estas músicas podem ir para mais de uma pasta (uma música sem gênero fica sem essa pasta).',
      one:
          '$slots vem das etiquetas de cada música e $server de onde ela está no servidor, então estas músicas podem ir para mais de uma pasta (uma música sem gênero fica sem essa pasta).',
    );
    return '$_temp0';
  }

  @override
  String get discoverDestUseDefault => 'Usar o padrão da biblioteca';

  @override
  String get discoverDestSaving => 'Salvando…';

  @override
  String get discoverDestLoadFailed =>
      'Não foi possível carregar para onde vão as cópias';

  @override
  String get discoverDestLoading => 'Carregando para onde vão as cópias';

  @override
  String get discoverElsewhereExact => 'Páginas exatas';

  @override
  String get discoverElsewhereSearch => 'Pesquisar';

  @override
  String get discoverElsewhereMbRecording => 'Gravação no MusicBrainz';

  @override
  String get discoverElsewhereMbReleaseGroup =>
      'Grupo de lançamentos no MusicBrainz';

  @override
  String get discoverElsewhereMbIsrc => 'ISRC no MusicBrainz';

  @override
  String get discoverElsewhereEmpty => 'Nenhum link para esta música';

  @override
  String get discoverElsewhereEmptySub =>
      'Não tem IDs do MusicBrainz nem título ou artista para pesquisar.';

  @override
  String get discoverElsewhereFailed => 'Não foi possível buscar links agora';

  @override
  String get discoverElsewhereLoading => 'Buscando links';

  @override
  String get discoverElsewhereOpensOutside => 'Abre fora do app';

  @override
  String get visualizerMilkdropTitle => 'Visualizador Milkdrop';

  @override
  String get visualizerShadertoyTitle => 'Visualizador ShaderToy';

  @override
  String get realAudioSynthesizedNote =>
      'Sem a permissão, o visualizador usa dados sintetizados.';

  @override
  String get realAudioDontAskAgain => 'Não perguntar novamente';

  @override
  String get realAudioUseSynthesized => 'Usar dados sintetizados';

  @override
  String get realAudioUseReal => 'Usar áudio real';

  @override
  String get queueSharePlaylist => 'Compartilhar playlist';

  @override
  String get autoDjStopShort => 'Parar';

  @override
  String get autoDjPlayFrom => 'Tocar de';

  @override
  String get autoDjAllServers => 'Todos os servidores';

  @override
  String autoDjServersTakingPart(int count, int total) {
    return '$count de $total';
  }

  @override
  String get autoDjQuickSettings => 'Configurações rápidas do Auto DJ';

  @override
  String get autoDjAllSettings => 'Todas as configurações do Auto DJ';

  @override
  String autoDjServerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores',
      one: '$count servidor',
    );
    return '$_temp0';
  }

  @override
  String get autoDjFirstSong => 'Primeira música';

  @override
  String get autoDjFirstSongRandom => 'Aleatória';

  @override
  String get autoDjFirstSongChoose => 'Escolher';

  @override
  String autoDjPercent(int pct) {
    return '$pct%';
  }

  @override
  String get autoDjDrift => 'Fluir';

  @override
  String get autoDjStayClose => 'Ficar perto';

  @override
  String get autoDjGenres => 'Gêneros';

  @override
  String get autoDjGenresOnly => 'Apenas';

  @override
  String get autoDjGenresSkip => 'Pular';

  @override
  String autoDjGenresSkipValue(String genres) {
    return 'Sem $genres';
  }

  @override
  String get autoDjRating => 'Avaliação';

  @override
  String autoDjRatingValue(String stars) {
    return '$stars★+';
  }

  @override
  String get autoDjAny => 'Qualquer';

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
  String get autoDjIncludeUnknown => 'Incluir desconhecidas';

  @override
  String get autoDjLengthShortest => 'Mínimo';

  @override
  String get autoDjLengthLongest => 'Máximo';

  @override
  String get autoDjWheelHours => 'h';

  @override
  String get autoDjTempo => 'Beatmatching';

  @override
  String get autoDjSkipWords => 'Palavras a evitar';

  @override
  String get autoDjBatch => 'Lote';

  @override
  String get autoDjVaries => 'Varia';

  @override
  String autoDjMax(int count) {
    return 'máx. $count';
  }

  @override
  String autoDjNeedsServer(String version) {
    return 'Servidor $version+';
  }

  @override
  String get autoDjDiscoveryOff => 'Sem descoberta';

  @override
  String get autoDjStillScanning => 'Ainda analisando';

  @override
  String get autoDjTooStrict => 'Muito restrito';

  @override
  String get autoDjNotOnPeers => 'Não em pares';

  @override
  String get autoDjNoMoodData => 'Sem dados de clima';

  @override
  String get autoDjOtherModel => 'Outro modelo de áudio';

  @override
  String get autoDjUnreachable => 'Inacessível';

  @override
  String get autoDjRemember => 'Lembrar';

  @override
  String get autoDjGenresNone => 'Nenhum gênero';

  @override
  String get autoDjNoMatches => 'Nenhum resultado';

  @override
  String get autoDjRecentlyPlayed => 'Reproduzidas recentemente';

  @override
  String get autoDjFirstSongRecent => 'Recentes';

  @override
  String get autoDjFilters => 'Filtros';

  @override
  String get autoDjMatch => 'Afinidade';

  @override
  String get autoDjLearnFromSkips => 'Aprender com músicas puladas';

  @override
  String get autoDjLearnFromSkipsHint =>
      'Pular uma música evitará que músicas parecidas sejam escolhidas';

  @override
  String get autoDjNeedsNewerServer => 'Requer um servidor mais recente';

  @override
  String get autoDjSeeds => 'Músicas base';

  @override
  String get autoDjSeedsDriftHint =>
      'As músicas são trocadas regularmente. Fixe uma música para mantê-la.';

  @override
  String get autoDjSeedsStayCloseHint =>
      'Agora todas as músicas estão fixadas. Nenhuma música nova será adicionada.';

  @override
  String get autoDjMoreLike => 'Mais como estas';

  @override
  String get autoDjLessLike => 'Menos como estas';

  @override
  String get autoDjAddSong => 'Adicionar música';

  @override
  String get autoDjAddSongFromLibrary => 'Escolher uma música da biblioteca';

  @override
  String get autoDjSeedPickBannerMore =>
      'Escolha uma música para “Mais como estas” — toque em uma faixa em qualquer lugar da biblioteca';

  @override
  String get autoDjSeedPickBannerLess =>
      'Escolha uma música para “Menos como estas” — toque em uma faixa em qualquer lugar da biblioteca';

  @override
  String get autoDjUpNext => 'A seguir';

  @override
  String get autoDjMoreLikeThis => 'Mais como esta';

  @override
  String get autoDjLessLikeThis => 'Menos como esta';

  @override
  String autoDjSeedPin(String title) {
    return 'Fixar $title';
  }

  @override
  String autoDjSeedMenu(String title) {
    return 'Opções de $title';
  }

  @override
  String get autoDjSonicMatch => 'Grau de semelhança sonora';

  @override
  String get autoDjSearchSongs => 'Buscar músicas';

  @override
  String get autoDjSeedMode => 'Fluir ou ficar perto';

  @override
  String get autoDjClearPinsOnQueueClear =>
      'Remover as músicas fixadas ao limpar a fila';

  @override
  String get autoDjSkipped => 'Puladas';

  @override
  String get browseLoadFailed =>
      'Couldn\'t load this from the server. Check the connection and try again.';

  @override
  String get settingsSectionVisualizer => 'Visualizador';

  @override
  String get settingsOfflineQueueFooter =>
      'Vale só para downloads da fila. Músicas que você baixou sempre ficam.';

  @override
  String settingsAutoDownloadCapValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count músicas',
      one: '$count música',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoDownloadCapHint => '0 = sem limite';

  @override
  String get settingsStartupRecentHint => 'Adicionadas recentemente';

  @override
  String settingsLetterStripValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count+ itens',
      one: '$count+ item',
      zero: 'Sempre',
    );
    return '$_temp0';
  }

  @override
  String get settingsLetterStripHint =>
      'Em listas A–Z. Nas mais curtas, nomes longos quebram linha.';

  @override
  String get settingsHistoryFooter =>
      'Os servidores só fazem scrobble no Last.fm se você vinculou uma conta neles.';

  @override
  String get settingsHistoryEmpty => 'Vazio';

  @override
  String get settingsHistoryOffTitle => 'Parar de registrar reproduções?';

  @override
  String settingsHistoryOffBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Isso exclui o histórico de escuta deste celular, incluindo $count reproduções ainda não sincronizadas. Os servidores mantêm o deles.',
      one:
          'Isso exclui o histórico de escuta deste celular, incluindo $count reprodução ainda não sincronizada. Os servidores mantêm o deles.',
      zero:
          'Isso exclui o histórico de escuta deste celular. Os servidores mantêm o deles.',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistoryOffConfirm => 'Desativar';

  @override
  String get settingsHistoryClearTitle => 'Limpar histórico?';

  @override
  String get settingsResetTitle => 'Redefinir configurações?';

  @override
  String get settingsResetBody =>
      'Também redefine o Equalizador, a Transcodificação e algumas opções fora das Configurações. Servidores, downloads, histórico de escuta e predefinições salvas permanecem.';

  @override
  String get settingsResetBodyIos =>
      'Também redefine a Transcodificação e algumas opções fora das Configurações. Servidores, downloads e histórico de escuta permanecem.';

  @override
  String get ytdlTitle => 'Adicionar do YouTube';

  @override
  String ytdlHomeAdding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count em curso',
      one: '$count em curso',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prontas',
      one: '$count pronta',
    );
    return '$_temp0';
  }

  @override
  String ytdlHomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count falharam',
      one: '$count falhou',
    );
    return '$_temp0';
  }

  @override
  String get ytdlPasteHint => 'Cole um link do YouTube';

  @override
  String get ytdlPasteFromClipboard => 'Colar da área de transferência';

  @override
  String ytdlLandsIn(String path) {
    return 'Vai para $path';
  }

  @override
  String get ytdlLimits =>
      'Um vídeo por link · o servidor para em 500 MB ou após uma hora · sem transmissões ao vivo nem playlists';

  @override
  String get ytdlEmptyTitle =>
      'Cole um link para adicionar uma música à sua biblioteca.';

  @override
  String get ytdlEmptyWebApp =>
      'Músicas adicionadas pelo app web também aparecem aqui.';

  @override
  String ytdlLinkShortSent(String link) {
    return 'Link curto: enviado como $link';
  }

  @override
  String ytdlLinkSentAs(String link) {
    return 'Enviado como $link';
  }

  @override
  String get ytdlLinkNotYoutube =>
      'Isso não é um link do YouTube. Cole um de youtube.com ou youtu.be.';

  @override
  String get ytdlLinkPlaylist =>
      'Isso é uma playlist. Abra um vídeo dela e copie esse link.';

  @override
  String get ytdlLinkInPlaylist => 'Só este vídeo, não a playlist.';

  @override
  String get ytdlLinkLive =>
      'Transmissões ao vivo não podem ser salvas. Se esta já terminou, ainda pode funcionar.';

  @override
  String get ytdlLinkLiveOlder =>
      'Este servidor não recusa transmissões ao vivo. Adicione só se a transmissão já tiver terminado.';

  @override
  String get ytdlLookupReading => 'Lendo o vídeo…';

  @override
  String get ytdlLookupSlow => 'Ainda procurando — o YouTube pode ser lento.';

  @override
  String get ytdlLookupEnterYourself => 'Preencher manualmente';

  @override
  String get ytdlLookupFailed =>
      'Não foi possível ler os dados deste vídeo. Ele pode ser privado, ter restrição de idade ou estar bloqueado para o servidor.';

  @override
  String get ytdlLookupTimedOut =>
      'O servidor demorou demais — ele pode ainda estar preparando o que precisa para o YouTube. Tente novamente em um minuto.';

  @override
  String get ytdlLookupEnterDetails => 'Preencher dados';

  @override
  String get ytdlLookupNoTags =>
      'Ainda sem etiquetas, então vai para a pasta raiz da biblioteca.';

  @override
  String get ytdlLookupFailedUsingYours =>
      'Não foi possível ler os dados deste vídeo · os dados que você digitou serão usados.';

  @override
  String get ytdlLateFound => 'Dados encontrados para este vídeo';

  @override
  String get ytdlLateUseThem => 'Usá-los';

  @override
  String get ytdlLateEditsStay => 'Suas edições são mantidas.';

  @override
  String get ytdlOffline =>
      'Você está offline — a busca acontece quando a conexão voltar.';

  @override
  String get ytdlYtdlpMissing =>
      'Este servidor ainda não pode adicionar do YouTube. Peça ao administrador para configurar o yt-dlp.';

  @override
  String get ytdlCardNoAlbum => 'Sem álbum';

  @override
  String get ytdlSourceMusic => 'Etiquetas do YouTube Music';

  @override
  String get ytdlSourceSplit => 'Artista e título tirados do título do vídeo';

  @override
  String get ytdlSourceSplitAgrees =>
      'Artista e título tirados do título do vídeo · corresponde ao artista informado pelo YouTube';

  @override
  String get ytdlSourceChannel =>
      'O artista pode ser o nome do canal — confira';

  @override
  String ytdlCleanedFrom(String title) {
    return 'Limpo a partir de “$title”';
  }

  @override
  String get ytdlUndoAll => 'Desfazer tudo';

  @override
  String get ytdlEditTags => 'Editar etiquetas';

  @override
  String get ytdlFieldTitle => 'Título';

  @override
  String get ytdlHelpMusic => 'Do YouTube Music';

  @override
  String get ytdlHelpVideoTitle => 'Do título do vídeo';

  @override
  String get ytdlHelpVideoTitleCleaned => 'Do título do vídeo, limpo';

  @override
  String get ytdlHelpYoutubeArtist => 'Do campo de artista do YouTube';

  @override
  String get ytdlHelpYoutubeArtistCheck =>
      'Do campo de artista do YouTube — confira';

  @override
  String ytdlHelpYoutubeArtistStripped(String removed) {
    return 'Do campo de artista do YouTube, sem “$removed” — confira';
  }

  @override
  String get ytdlHelpEdited => 'Editado';

  @override
  String get ytdlBlankTitle =>
      'Em branco: o arquivo recebe o próprio título do vídeo.';

  @override
  String get ytdlBlankArtistMusic =>
      'Em branco: o arquivo mantém o artista do YouTube Music.';

  @override
  String ytdlBlankArtistGuess(String name) {
    return 'Em branco: o arquivo recebe o palpite de artista do próprio YouTube, muitas vezes o nome bruto do canal (aqui “$name”).';
  }

  @override
  String get ytdlBlankArtistGuessUnnamed =>
      'Em branco: o arquivo recebe o palpite de artista do próprio YouTube, muitas vezes o nome bruto do canal.';

  @override
  String get ytdlBlankAlbumSingle => 'Deixe em branco para um single';

  @override
  String get ytdlBlankAlbumKeeps =>
      'Deixar em branco mantém a etiqueta de álbum do YouTube';

  @override
  String get ytdlBlankYear =>
      'Em branco: o arquivo recebe o ano de publicação no YouTube.';

  @override
  String get ytdlYearInvalid => 'Um ano tem 4 dígitos, como 2001';

  @override
  String ytdlRestoreSplit(String separator) {
    return 'Divisão em $separator';
  }

  @override
  String ytdlOrYoutubeArtist(String name) {
    return 'Ou o artista do YouTube: $name';
  }

  @override
  String get ytdlSwap => 'Trocar artista e título';

  @override
  String get ytdlSavesTo => 'Salva em';

  @override
  String get ytdlSavesHere => 'Salva aqui';

  @override
  String get ytdlNewTag => 'nova';

  @override
  String get ytdlSampleFile => 'arquivo';

  @override
  String get ytdlSampleFileStem => 'Titulo_do_video';

  @override
  String ytdlFileAbout(String name) {
    return 'provavelmente $name';
  }

  @override
  String ytdlFileAboutLettersDropped(String name) {
    return 'provavelmente $name · letras fora de A–Z são removidas dos nomes de arquivo';
  }

  @override
  String get ytdlCheckFailed => 'Não foi possível verificar esta pasta';

  @override
  String get ytdlJustThisSong => 'Só nesta música';

  @override
  String get ytdlUndo => 'Desfazer';

  @override
  String ytdlClash(String name) {
    return 'Algo como “$name” parece já estar nesta pasta. O servidor não vai substituí-lo, então isso provavelmente vai falhar.';
  }

  @override
  String get ytdlClashChangeFormat =>
      'Alterar formato — outro formato gera outro arquivo';

  @override
  String ytdlClashOlder(String name) {
    return 'Um arquivo chamado “$name” já está nesta pasta. Este servidor reescreveria as etiquetas desse arquivo em vez de adicionar um novo.';
  }

  @override
  String get ytdlChangeFormat => 'Alterar formato';

  @override
  String get ytdlAddToLibrary => 'Adicionar à biblioteca';

  @override
  String get ytdlAddHere => 'Adicionar aqui';

  @override
  String get ytdlAddAnyway => 'Adicionar mesmo assim';

  @override
  String get ytdlAlreadyAdding => 'Já está sendo adicionado a esta pasta';

  @override
  String get ytdlFormatMenuTitle => 'Melhor áudio do vídeo, salvo como';

  @override
  String ytdlFormatRemembered(String server) {
    return 'Lembrado para $server';
  }

  @override
  String get ytdlFormatMp3Help => 'Toca em qualquer lugar';

  @override
  String get ytdlFormatM4aHelp => 'Bom para dispositivos Apple';

  @override
  String get ytdlFormatOpusHelp =>
      'Geralmente o próprio áudio do YouTube, sem recodificar';

  @override
  String get ytdlFormatFlacHelp => 'Maior, mas não melhor que o som do vídeo';

  @override
  String get ytdlFormatWavHelp => 'O maior, sem capa';

  @override
  String get ytdlErrFfmpeg =>
      'O servidor não consegue converter áudio agora. Tente novamente mais tarde ou fale com o administrador.';

  @override
  String get ytdlErrUploadsOff =>
      'Sua conta não pode adicionar arquivos a este servidor.';

  @override
  String ytdlErrLibraryGone(String library) {
    return 'Você não pode mais adicionar arquivos a “$library”. Escolha outra biblioteca.';
  }

  @override
  String ytdlErrLibraryGoneSheet(String library) {
    return 'Você não pode mais adicionar arquivos a “$library”.';
  }

  @override
  String get ytdlErrNoRoute =>
      'Este servidor não permite adicionar do YouTube.';

  @override
  String ytdlErrFormatOff(String format) {
    return 'Este servidor não salva mais em $format';
  }

  @override
  String get ytdlErrPickAnother => 'escolha outro';

  @override
  String get ytdlErrBadRequest =>
      'O servidor não aceitou algo neste link. Tente novamente.';

  @override
  String get ytdlErrServer => 'Algo deu errado no servidor.';

  @override
  String ytdlErrOther(String message) {
    return 'O servidor disse: “$message”';
  }

  @override
  String ytdlErrMkdir(String folder) {
    return 'Não foi possível criar a pasta “$folder”.';
  }

  @override
  String get ytdlSectionAdding => 'Adicionando';

  @override
  String get ytdlSectionAddingNote =>
      'Roda no servidor · não pode ser parado pelo app';

  @override
  String get ytdlSectionNeedsLook => 'Precisa de atenção';

  @override
  String get ytdlSectionAdded => 'Adicionadas';

  @override
  String ytdlRowAdding(int minutes, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Adicionando · $minutes min · $format',
      one: 'Adicionando · $minutes min · $format',
    );
    return '$_temp0';
  }

  @override
  String get ytdlRowStartUnsure => 'Iniciando… o servidor ainda não respondeu';

  @override
  String get ytdlRowNotSureStarted => 'Início não confirmado';

  @override
  String get ytdlRowNotFound => 'Não encontrada no servidor';

  @override
  String get ytdlRowClash =>
      'Falhou · parece já haver um arquivo com este nome na pasta. Nada foi substituído.';

  @override
  String get ytdlRowFailed =>
      'Falhou · o servidor não disse por quê. Causas comuns: uma transmissão ao vivo, o YouTube recusando o servidor, 500 MB ou uma hora.';

  @override
  String get ytdlRowFailedOlder =>
      'Falhou · o servidor não disse por quê. O YouTube pode ter recusado o servidor.';

  @override
  String get ytdlRowNotSureFinished =>
      'Término não confirmado · acabou enquanto o app estava inativo e o servidor não tem registro disso';

  @override
  String get ytdlRowWaiting => 'Aguardando conexão';

  @override
  String get ytdlRowFileMissing => 'Arquivo ausente';

  @override
  String get ytdlRowHide => 'Ocultar desta lista';

  @override
  String get ytdlRowChangeFormatRetry => 'Alterar formato e tentar de novo';

  @override
  String get ytdlRowShowFolder => 'Mostrar pasta';

  @override
  String get ytdlRowShowInFolder => 'Mostrar na pasta';

  @override
  String get ytdlShowEarlier => 'Mostrar anteriores';

  @override
  String get ytdlWhereTitle => 'Para onde vão as novas músicas';

  @override
  String ytdlWhereSub(String server) {
    return 'Fica neste celular para $server · as cópias de Descobrir têm configuração própria.';
  }

  @override
  String ytdlWhereLandsAt(String title) {
    return '“$title” vai para';
  }

  @override
  String get ytdlWhereLandsAtSample => 'Uma música vai para';

  @override
  String get ytdlWhereSampleNote =>
      'Mostrado com palavras de exemplo até você colar um link.';

  @override
  String ytdlWhereFileNote(String title) {
    return 'O nome do arquivo vem do título do vídeo; sua biblioteca mostra “$title”.';
  }

  @override
  String ytdlWhereAlwaysEmpty(String vars) {
    return 'Sempre vazio para músicas do YouTube, por isso fica de fora: $vars';
  }

  @override
  String get ytdlWhereSetByDiscover => 'Definida por Descobrir';

  @override
  String get ytdlLayoutTop => 'Raiz da biblioteca';

  @override
  String get ytdlLayoutTopSub => 'Sem pastas';

  @override
  String get ytdlLayoutDiscover => 'Igual a Descobrir';

  @override
  String get ytdlWhereUseForSong => 'Usar nesta música';

  @override
  String get ytdlWhereNoMkdir =>
      'Sua conta não pode criar pastas, então só funcionam pastas que já existem. A raiz da biblioteca sempre funciona.';

  @override
  String get ytdlCustomHelp =>
      'Separe as pastas com /. Não há TITLE — o nome do arquivo sempre vem do título do vídeo.';

  @override
  String ytdlErrNeverVar(String name, String vars) {
    return '$name está sempre vazio para músicas do YouTube. Use $vars.';
  }

  @override
  String get ytdlErrBadChars =>
      'Um nome de pasta não pode conter : * ? \" < > ou |.';

  @override
  String ytdlTrapEmpty(String folder) {
    return 'Nada para preencher esta pasta, então ela se chama “$folder”. Adicione um álbum e um ano ou escolha outro layout.';
  }

  @override
  String ytdlTrapNoYear(String folder) {
    return 'Esta música não tem ano, então a pasta fica “$folder”. O arquivo ainda recebe como etiqueta o ano de publicação no YouTube.';
  }

  @override
  String ytdlTrapOther(String folder) {
    return 'Uma etiqueta está vazia, então a pasta fica “$folder”. Preencha as etiquetas ou escolha outro layout.';
  }

  @override
  String get ytdlTrapAddYear => 'Adicionar um ano';

  @override
  String ytdlNoMkdirNew(String folder) {
    return '“$folder” ainda não existe e sua conta não pode criar pastas.';
  }

  @override
  String get ytdlNoMkdirUnchecked =>
      'Sua conta não pode criar pastas e não foi possível verificar esta pasta.';

  @override
  String ytdlSaveToInstead(String path) {
    return 'Salvar em $path em vez disso';
  }

  @override
  String get ytdlChooseFolderLink => 'Escolher uma pasta…';

  @override
  String get ytdlChooseTitle => 'Escolher uma pasta';

  @override
  String get ytdlChooseSub =>
      'Sua conta não pode criar pastas, então escolha uma que já exista.';

  @override
  String get ytdlChooseEmpty => 'Nenhuma pasta aqui.';

  @override
  String get ytdlExplorerEntry => 'Adicionar do YouTube aqui';

  @override
  String ytdlSheetInto(String path) {
    return 'Em $path';
  }

  @override
  String get ytdlSortSubfolders => 'Organizar em subpastas…';

  @override
  String get ytdlSubfoldersTitle => 'Organizar em subpastas';

  @override
  String get ytdlSubfoldersHere => 'A pasta em que você está';

  @override
  String get ytdlSubfoldersRightHere => 'Aqui mesmo';

  @override
  String get ytdlSubfoldersNone => 'Sem subpastas';

  @override
  String ytdlSubfoldersNew(int count, String folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pastas novas serão criadas: $folders',
      one: '$count pasta nova será criada: $folders',
    );
    return '$_temp0';
  }

  @override
  String ytdlStripAdding(String title) {
    return 'Adicionando “$title”…';
  }

  @override
  String ytdlStripAddingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionando $count vídeos…',
      one: 'Adicionando $count vídeo…',
    );
    return '$_temp0';
  }

  @override
  String get ytdlStripSeeAll => 'Ver tudo';

  @override
  String get ytdlStripDetails => 'Detalhes';

  @override
  String ytdlToastAdded(String title, String path) {
    return '“$title” adicionado a $path';
  }

  @override
  String ytdlCouldntAdd(String title) {
    return 'Não foi possível adicionar “$title”';
  }

  @override
  String ytdlToastSaved(String path) {
    return 'Salvo · as novas músicas vão para $path';
  }

  @override
  String get ytdlToastHidden => 'Ocultada. O servidor continua.';

  @override
  String get ytdlA11yLinkField => 'Link do YouTube';

  @override
  String get ytdlA11yClearLink => 'Limpar link';

  @override
  String ytdlA11yFormat(String format) {
    return 'Formato, $format';
  }

  @override
  String ytdlA11yPutBack(String fragment) {
    return 'Restaurar $fragment';
  }

  @override
  String get ytdlA11yUndoSplit => 'Desfazer a divisão no traço';

  @override
  String get ytdlA11yUndoSplitColon => 'Desfazer a divisão nos dois-pontos';

  @override
  String ytdlA11yMoreFor(String title) {
    return 'Mais opções para $title';
  }

  @override
  String get ytdlA11yAdding => 'Adicionando';

  @override
  String get ytdlA11yNewFolder => 'uma pasta nova';

  @override
  String ytdlCrumbThen(String previous, String next) {
    return '$previous, depois $next';
  }

  @override
  String ytdlCrumbNew(String folder) {
    return '$folder, uma pasta nova';
  }

  @override
  String ytdlCrumbFile(String path, String file) {
    return '$path, arquivo $file';
  }

  @override
  String get ytdlCrumbEmptyBrackets => 'parênteses vazios';

  @override
  String ytdlCrumbWithEmptyBrackets(String folder) {
    return '$folder com parênteses vazios';
  }

  @override
  String ytdlA11yVarUsed(String name) {
    return '$name, em uso';
  }

  @override
  String get ytdlA11yInsertVariable => 'Inserir uma variável';

  @override
  String get ytdlA11yLocked => 'Bloqueado';

  @override
  String get ytdlA11yFolderPath => 'Caminho da pasta';

  @override
  String ytdlA11yUpTo(String folder) {
    return 'Subir para $folder';
  }

  @override
  String get ytdlA11yCover => 'Capa';

  @override
  String ytdlSummaryBy(String title, String artist) {
    return '$title, de $artist';
  }

  @override
  String ytdlSummaryAlbum(String album) {
    return 'álbum $album';
  }

  @override
  String get ytdlSummaryNoAlbum => 'sem álbum';

  @override
  String ytdlSummary(String details, String source, String path) {
    return '$details. $source. Salva em $path.';
  }

  @override
  String get ytdlErrAddOffline =>
      'Você está offline — tente novamente quando a conexão voltar.';

  @override
  String get ytdlHelpVideoRelease => 'Da data de lançamento do vídeo';

  @override
  String get ytdlChooseLoading => 'Carregando pastas';

  @override
  String get ytdlRowNoConnection =>
      'Não começou · o celular não conseguiu acessar o servidor';

  @override
  String ytdlServerUnreachable(String server) {
    return 'Não foi possível acessar o servidor $server. Verifique se ele está em execução e tente novamente.';
  }

  @override
  String ytdlErrAddUnreachable(String server) {
    return 'Não foi possível acessar o servidor $server — verifique se ele está em execução e tente novamente.';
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
  String get queuePlayNext => 'Reproduzir a seguir';

  @override
  String queuePlaysNext(String title) {
    return 'A seguir: $title';
  }

  @override
  String get queueRemoveFromQueue => 'Remover da fila';

  @override
  String queueRemovedSong(String title) {
    return 'Removida da fila: $title';
  }

  @override
  String get queueUndo => 'Desfazer';

  @override
  String get queueHoldHint =>
      'Toque e segure uma música para ver as opções. Deslize-a para removê-la.';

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
  String get discoverLeadPinned => 'Fixado nesta música';

  @override
  String discoverLeadMatchTo(int percent, String seed) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% de correspondência com “$seed”';
  }

  @override
  String discoverLeadMatch(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% de correspondência';
  }

  @override
  String get discoverLeadCopyTitle => 'Copiar título';

  @override
  String get discoverLeadPreviewLabel => 'Prévia de 30 segundos';

  @override
  String get discoverLeadPreviewTap => 'Toque para ouvir 30 segundos';

  @override
  String get discoverLeadPreviewLookingUp => 'Buscando…';

  @override
  String get discoverLeadPreviewNone => 'Nenhuma prévia encontrada';

  @override
  String get discoverLeadPreviewBusy =>
      'Ocupado — tente novamente em um minuto';

  @override
  String get discoverLeadPreviewUnavailable => 'Indisponível no momento';

  @override
  String discoverLeadPreviewProgress(String position, String length) {
    return '$position de $length';
  }

  @override
  String discoverLeadPreviewPlayA11y(String provider) {
    return 'Tocar a prévia do $provider';
  }

  @override
  String discoverLeadPreviewStopA11y(String provider) {
    return 'Parar a prévia do $provider';
  }

  @override
  String discoverLeadPreviewOpenIn(String service) {
    return 'Abrir no $service';
  }

  @override
  String discoverLeadMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'corresp. $percentString%';
  }

  @override
  String discoverLeadLooseMatchPill(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'duvidosa $percentString%';
  }

  @override
  String discoverLeadYtIdle(String query) {
    return 'Busca o vídeo mais parecido com “$query” · nada é adicionado por enquanto';
  }

  @override
  String get discoverLeadYtSearch => 'Pesquisar no YouTube';

  @override
  String get discoverLeadYtSearchingTag => 'Buscando';

  @override
  String discoverLeadYtAsking(String query) {
    return 'Pesquisando “$query” no YouTube…';
  }

  @override
  String get discoverLeadYtStopWaiting => 'Parar de esperar';

  @override
  String get discoverLeadYtSlowHint =>
      'O YouTube pode levar um minuto. Você pode fechar isto — o servidor continua procurando e lembra a resposta por algumas horas.';

  @override
  String discoverLeadYtFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vídeos encontrados · escolha um',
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
      other: 'mais $countString',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtFewer => 'Menos';

  @override
  String get discoverLeadYtUploadsA11y => 'Vídeos do YouTube';

  @override
  String get discoverLeadYtOpenOnYoutube => 'Abrir no YouTube';

  @override
  String get discoverLeadYtAddThis => 'Adicionar este';

  @override
  String get discoverLeadYtOnlyPick =>
      'Só o vídeo que você escolher é adicionado.';

  @override
  String discoverLeadYtNothing(String query) {
    return 'O YouTube não tem nada parecido com “$query”';
  }

  @override
  String get discoverLeadYtSearchAgain => 'Pesquisar de novo';

  @override
  String get discoverLeadYtBusy =>
      'O YouTube está ocupado neste servidor — tente novamente em um minuto.';

  @override
  String get discoverLeadYtCouldnt =>
      'Não foi possível pesquisar no YouTube agora.';

  @override
  String get discoverLeadYtTimedOut =>
      'O YouTube não respondeu a tempo. O servidor ainda pode terminar — pesquise de novo em um minuto.';

  @override
  String get discoverLeadYtSomeoneElse =>
      'Outra pessoa neste servidor está adicionando isto agora — tente novamente daqui a pouco.';

  @override
  String discoverLeadYtQueueFull(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Você tem $countString aguardando ou em andamento — espere alguns terminarem primeiro.',
      one:
          'Você tem $countString aguardando ou em andamento — espere terminar primeiro.',
    );
    return '$_temp0';
  }

  @override
  String get discoverLeadYtQueueFullNoCount =>
      'Muitos aguardando — espere alguns terminarem primeiro.';

  @override
  String get discoverLeadYtStartFailed =>
      'Não foi possível iniciar. Tente novamente.';

  @override
  String get discoverLeadYtAlreadyAdding =>
      'Outro vídeo desta música já está sendo adicionado.';

  @override
  String get discoverLeadAddOff =>
      'A adição de músicas acabou de ser desativada para sua conta.';

  @override
  String get discoverLeadOptionOff =>
      'Essa opção acabou de ser desativada neste servidor.';

  @override
  String get discoverJobYtChecking => 'Verificando o vídeo';

  @override
  String get discoverJobYtSearching => 'Pesquisando no YouTube';

  @override
  String get discoverJobYtFetching => 'Obtendo do YouTube';

  @override
  String discoverJobYtFetchingPercent(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Obtendo do YouTube · $percentString%';
  }

  @override
  String get discoverJobYtTagging => 'Gravando as etiquetas';

  @override
  String get discoverJobYtFiling => 'Colocando na sua biblioteca';

  @override
  String discoverJobYtFromChannel(String channel) {
    return 'de $channel';
  }

  @override
  String get discoverJobAddFailed => 'Não foi possível adicionar';

  @override
  String get discoverJobYtCancelled => 'Parado · nada foi adicionado';

  @override
  String get discoverJobYtChooseAnother => 'Escolher outro';

  @override
  String get discoverJobYtErrBroken =>
      'O YouTube não está funcionando neste servidor agora.';

  @override
  String discoverJobYtErrNotClose(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Nada no YouTube era parecido o suficiente (melhor correspondência: $percentString%).';
  }

  @override
  String discoverJobYtErrNoResults(String query) {
    return 'O YouTube não encontrou nada para “$query”.';
  }

  @override
  String get discoverJobYtErrLive =>
      'Esse vídeo é uma transmissão ao vivo — escolha outro.';

  @override
  String discoverJobYtErrTooBig(int size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return 'Esse vídeo é maior do que este servidor permite ($sizeString MB).';
  }

  @override
  String get discoverJobYtErrTooBigNoSize =>
      'Esse vídeo é maior do que este servidor permite.';

  @override
  String get discoverJobYtErrUnreadable =>
      'Não foi possível ler esse vídeo — escolha outro.';

  @override
  String get discoverJobYtErrTooLong =>
      'Levou mais de 30 minutos e foi interrompido.';

  @override
  String get discoverJobYtErrRefused =>
      'O YouTube não liberou o vídeo — tente novamente mais tarde.';

  @override
  String get discoverJobYtErrNoTitle =>
      'Esta música não tem artista nem título para pesquisar.';

  @override
  String get discoverJobYtErrNoLibrary =>
      'Não há nenhuma biblioteca em que você possa adicionar arquivos.';

  @override
  String get discoverJobYtErrLayout =>
      'Seu layout de pastas não gera um caminho válido para esta música.';

  @override
  String get discoverJobYtErrAccountGone =>
      'A conta que pediu isto não existe mais.';

  @override
  String get discoverJobYtErrOther => 'Algo deu errado.';

  @override
  String discoverToastAddingYt(String title) {
    return 'Adicionando $title do YouTube';
  }

  @override
  String discoverToastAddFailedYt(String reason) {
    return 'Não foi possível adicionar do YouTube: $reason';
  }

  @override
  String get discoverCopiesDestChangedYt =>
      'Não foi possível iniciar: o destino dos arquivos mudou — abra a música e adicione de novo';

  @override
  String get discoverLeadYtChangeHint =>
      'Alterar onde as músicas adicionadas ficam';

  @override
  String get discoverCopiesDestChangedYtMoved =>
      'Não foi possível iniciar: o destino dos arquivos mudou';

  @override
  String get discoverCopiesAddThere => 'Adicionar lá';

  @override
  String get peerRecsTitle => 'Recomendações de pares';

  @override
  String get peerRecsAll => 'Todos';

  @override
  String get peerRecsAdding => 'Incluindo…';

  @override
  String get peerRecsNoRoom => 'Sem espaço';

  @override
  String get peerRecsNoPeers => 'Ainda sem pares';

  @override
  String get peerRecsNothingNew => 'Nada de novo';

  @override
  String get peerRecsPreviewAll => 'Ouvir todas';

  @override
  String get peerRecsCopyList => 'Copiar lista';

  @override
  String get peerRecsCopied => 'Copiado';

  @override
  String get peerRecsNoPreview => 'Sem prévia';

  @override
  String get peerRecsPeers => 'Pares';

  @override
  String get peerRecsOffline => 'offline';

  @override
  String peerRecsAddPeer(String name) {
    return 'Adicionar $name';
  }

  @override
  String peerRecsPreviewTrack(String title) {
    return 'Ouvir prévia de $title';
  }

  @override
  String peerRecsPauseTrack(String title) {
    return 'Pausar prévia de $title';
  }

  @override
  String get peerRecsNextPreview => 'Próxima prévia';

  @override
  String get queueSavePlaylist => 'Salvar playlist';

  @override
  String get queueSaveEmptyBody => 'Adicione músicas à fila antes de salvá-la.';

  @override
  String get queueSaveBlockedTitle => 'Não é possível salvar esta fila';

  @override
  String get queueSaveLocalOnlyBody =>
      'A fila contém músicas que estão apenas neste dispositivo (não em nenhum servidor). Uma playlist é salva em um servidor, então todas as músicas da fila precisam vir de um único servidor.';

  @override
  String queueSaveMultiServerBody(int count, String names) {
    return 'A fila mistura músicas de $count servidores ($names). Uma playlist é salva em um servidor, então todas as músicas precisam vir de um único servidor.';
  }

  @override
  String queueSaveServerGoneBody(String name) {
    return 'O servidor \"$name\" não está mais na sua lista de servidores. Adicione-o novamente para salvar a fila dele.';
  }

  @override
  String get queueSaveFederatedBody =>
      'Músicas de um servidor conectado não podem entrar em uma playlist — as playlists ficam no seu próprio servidor.';

  @override
  String queueSaveReplaceTitle(String name) {
    return 'Substituir \"$name\"?';
  }

  @override
  String queueSaveReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'As músicas da playlist serão substituídas pela fila ($count músicas).',
      one:
          'As músicas da playlist serão substituídas pela fila ($count música).',
    );
    return '$_temp0';
  }

  @override
  String get queueSaveReplace => 'Substituir';

  @override
  String queueSavedAs(String name) {
    return 'Fila salva como $name';
  }

  @override
  String get queueSaveFailed => 'Não foi possível salvar a playlist.';

  @override
  String get playlistRemoveSong => 'Remover da playlist';

  @override
  String playlistRemoved(String playlist) {
    return 'Removida de \"$playlist\"';
  }

  @override
  String get playlistRemoveFailed =>
      'Não foi possível remover a música. Tente de novo.';

  @override
  String get playlistReorder => 'Reordenar playlist';

  @override
  String get playlistReorderHint =>
      'Arraste uma música pela alça para movê-la. Nada muda no servidor até você salvar.';

  @override
  String get playlistReorderSaved => 'Nova ordem salva';

  @override
  String get playlistReorderChanged =>
      'A playlist mudou no servidor, então a nova ordem não foi salva. Ela agora mostra o que está no servidor — tente de novo.';

  @override
  String get playlistReorderFailed =>
      'Não foi possível salvar a nova ordem. Suas alterações continuam aqui — toque em Salvar para tentar de novo.';

  @override
  String get playlistReorderDiscard => 'Descartar a nova ordem?';

  @override
  String get playlistReorderDiscardAction => 'Descartar';

  @override
  String get playlistReorderKeepEditing => 'Continuar editando';

  @override
  String get playlistReorderMoveUp => 'Mover para cima';

  @override
  String get playlistReorderMoveDown => 'Mover para baixo';

  @override
  String playlistReorderGrip(String title) {
    return 'Arraste para mover $title';
  }

  @override
  String get keepOffline => 'Manter offline';

  @override
  String get keepOfflineOn => 'Mantido offline';

  @override
  String get keepOfflineHelp =>
      'Baixado e mantido sincronizado neste dispositivo.';

  @override
  String get keepRatedTitle => 'Manter faixas avaliadas offline';

  @override
  String keepRatedStars(int n) {
    return '$n estrelas ou mais';
  }

  @override
  String get keepRatedFiveStars => '5 estrelas';

  @override
  String get keptOfflineSection => 'Também mantido offline';

  @override
  String get keptOfflineNone =>
      'Nada ainda. \"Manter offline\" fica nos álbuns, artistas, playlists e pastas.';

  @override
  String get keepQualityTitle => 'Qualidade dos itens mantidos';

  @override
  String get keepQualityHelp =>
      'Álbuns, artistas, playlists, pastas e músicas avaliadas mantidos offline são armazenados nesta qualidade. As cópias da biblioteca inteira sempre mantêm os arquivos originais.';

  @override
  String get keepQualityOriginal => 'Arquivos originais';

  @override
  String keepQualityTier(String codec, int kbps) {
    return '$codec · $kbps kbps';
  }

  @override
  String get browserSectionOffline => 'Offline';

  @override
  String get browserBrowseOffline => 'Navegar offline';

  @override
  String get browserBackOnline => 'Voltar ao modo online';

  @override
  String get browserOfflineReady => 'Cópia local';

  @override
  String get browserOfflineNone => 'Ainda sem cópia';

  @override
  String get browserOfflineOn => 'Usando a cópia local';

  @override
  String get browserOfflineAuto => 'Servidor inacessível';

  @override
  String offlineHeaderStatus(int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files arquivos',
      one: '$files arquivo',
      zero: '0 arquivos',
    );
    return '$_temp0 · $size';
  }

  @override
  String get keepFolderHelp =>
      'Esta pasta e tudo o que ela contém, mantidos sincronizados neste dispositivo.';
}
