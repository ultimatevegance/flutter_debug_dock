// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class DockLocalizationsPt extends DockLocalizations {
  DockLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get language => 'Idioma';

  @override
  String get backToTools => 'Voltar às ferramentas';

  @override
  String get unpinTool => 'Desafixar ferramenta';

  @override
  String get pinTool => 'Fixar ferramenta';

  @override
  String unpinNamed(String name) {
    return 'Desafixar $name';
  }

  @override
  String pinNamed(String name) {
    return 'Fixar $name';
  }

  @override
  String get closeDock => 'Fechar Debug Dock';

  @override
  String get openDock => 'Abrir Debug Dock';

  @override
  String get expandDock => 'Expandir Debug Dock';

  @override
  String get collapseDock => 'Recolher Debug Dock';

  @override
  String get toggleTheme => 'Alternar tema do Debug Dock';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS, erros não lidos: $count';
  }

  @override
  String get search => 'Pesquisar…';

  @override
  String get searchTools => 'Ferramentas, palavras-chave ou ações…';

  @override
  String get all => 'Tudo';

  @override
  String get inspect => 'Inspeção';

  @override
  String get network => 'Rede';

  @override
  String get logs => 'Registros';

  @override
  String get perf => 'Desempenho';

  @override
  String get system => 'Sistema';

  @override
  String get quickActions => 'Ações rápidas';

  @override
  String get emptyCategory => 'Nenhuma ferramenta nesta categoria.';

  @override
  String noTools(String query) {
    return 'Nenhuma ferramenta ou ação corresponde a “$query”.';
  }

  @override
  String actionFailed(String name, String error) {
    return 'Falha em “$name” ($error)';
  }

  @override
  String get layoutBounds => 'Limites de layout';

  @override
  String get slowTwice => 'Câmera lenta 2×';

  @override
  String get touchDots => 'Pontos de toque';

  @override
  String get action => 'Ação';

  @override
  String get dock => 'Painel';

  @override
  String get exit => 'Sair';

  @override
  String switchedEnvironment(String name) {
    return 'Ambiente alterado para $name';
  }

  @override
  String get console => 'Console';

  @override
  String get consoleHint => 'Registros e exceções';

  @override
  String get networkHint => 'HTTP, JSON e cURL';

  @override
  String get performance => 'Desempenho';

  @override
  String get performanceHint => 'Quadros e memória';

  @override
  String get inspector => 'Inspetor de widgets';

  @override
  String get inspectorHint => 'Limites e espaçamento';

  @override
  String get loupe => 'Conta-gotas';

  @override
  String get loupeHint => 'Capturar cor da tela';

  @override
  String get ruler => 'Régua';

  @override
  String get rulerHint => 'Guias e grade';

  @override
  String get channels => 'Canais';

  @override
  String get channelsHint => 'Chamadas nativas';

  @override
  String get systemEnv => 'Sistema e ambiente';

  @override
  String get systemEnvHint => 'Dispositivo e tela';

  @override
  String get storage => 'Armazenamento';

  @override
  String get storageHint => 'Chaves, valores e arquivos';

  @override
  String get cancel => 'Cancelar';

  @override
  String get copy => 'Copiar';

  @override
  String get clear => 'Limpar';

  @override
  String get resetFilters => 'Redefinir filtros';

  @override
  String copied(String name) {
    return 'Cópia de $name concluída';
  }

  @override
  String get valueCopied => 'Valor copiado para a área de transferência';

  @override
  String get none => 'Nenhum';

  @override
  String get dartToNative => 'Dart → Nativo';

  @override
  String get nativeToDart => 'Nativo → Dart';

  @override
  String get errors => 'Erros';

  @override
  String get channelCleared => 'Registros dos canais apagados';

  @override
  String get filterChannels => 'Filtrar por canal ou método…';

  @override
  String get channelFailed => 'Falha na chamada do canal';

  @override
  String get copiedError => 'Mensagem de erro copiada';

  @override
  String get arguments => 'Argumentos';

  @override
  String get noArguments => 'Sem argumentos';

  @override
  String get argumentsCopied => 'Argumentos copiados';

  @override
  String get result => 'Resultado';

  @override
  String get resultCopied => 'Resultado copiado';

  @override
  String get noChannelMatches => 'Nenhuma chamada correspondente';

  @override
  String get adjustChannels => 'Altere a direção ou o texto da pesquisa.';

  @override
  String get emptyChannels => 'Ainda não há mensagens de canal';

  @override
  String get captureChannels =>
      'Escolha como capturar chamadas de MethodChannel e BinaryMessenger.';

  @override
  String get traceChannel =>
      '1. Rastrear chamadas individuais de MethodChannel';

  @override
  String get traceCopied => 'Código de traceInvoke copiado';

  @override
  String get traceAll =>
      '2. Capturar todo o tráfego de BinaryMessenger ao iniciar';

  @override
  String get bindingCopied => 'Código de DebugKitWidgetsBinding copiado';

  @override
  String get debugLevel => 'Depuração';

  @override
  String get infoLevel => 'Info';

  @override
  String get warnLevel => 'Aviso';

  @override
  String get errorLevel => 'Erro';

  @override
  String get fatalLevel => 'Fatal';

  @override
  String get logCopied => 'Registro copiado';

  @override
  String logsCopied(int count) {
    return 'Registros copiados: $count';
  }

  @override
  String get consoleCleared => 'Registros do console apagados';

  @override
  String get regexFilter => 'Filtrar com expressão regular…';

  @override
  String get filterLogs => 'Registros, tags ou pilhas…';

  @override
  String logCount(int count, int total) {
    return '$count de $total';
  }

  @override
  String get autoScroll => 'Rolagem automática';

  @override
  String get toggleRegex => 'Alternar expressões regulares';

  @override
  String invalidRegex(String message) {
    return 'Expressão inválida ($message)';
  }

  @override
  String get hideStack => 'Ocultar pilha';

  @override
  String get stack => 'Pilha de chamadas';

  @override
  String get regexError => 'Expressão regular inválida';

  @override
  String get fixRegex =>
      'Corrija a expressão ou desative o modo .* para ver os registros.';

  @override
  String get noLogMatches => 'Nenhum registro correspondente';

  @override
  String get adjustLogs => 'Altere o nível ou a pesquisa.';

  @override
  String get emptyConsole => 'Console vazio';

  @override
  String get consoleHelp =>
      'Aqui aparecem debugPrint(), FlutterError.onError e erros de plataforma não tratados.';

  @override
  String replayed(String method, String path) {
    return '$method $path reenviada';
  }

  @override
  String get replayFailed => 'Falha no reenvio. Verifique a nova requisição.';

  @override
  String get networkCleared => 'Histórico de rede apagado';

  @override
  String get curlCopied => 'Comando cURL copiado';

  @override
  String get pending => 'Pendente';

  @override
  String get failed => 'Falha';

  @override
  String get filterNetwork => 'URL, método ou estado…';

  @override
  String get requests => 'Requisições';

  @override
  String get failures => 'Falhas';

  @override
  String get averageLatency => 'Latência média';

  @override
  String get backToList => 'Voltar às requisições';

  @override
  String get overview => 'Visão geral';

  @override
  String get headers => 'Cabeçalhos';

  @override
  String get request => 'Requisição';

  @override
  String get response => 'Resposta';

  @override
  String get copyCurl => 'Copiar cURL';

  @override
  String confirmReplay(String method, String path) {
    return 'Reenviar $method $path? Uma requisição real será enviada e poderá repetir alterações no servidor.';
  }

  @override
  String get sendAgain => 'Reenviar';

  @override
  String get replaying => 'Enviando…';

  @override
  String get replay => 'Reenviar';

  @override
  String get requestBody => 'Corpo da requisição';

  @override
  String get noRequestBody => 'Requisição sem corpo';

  @override
  String get responseBody => 'Corpo da resposta';

  @override
  String get noResponseBody => 'Resposta sem corpo';

  @override
  String get timing => 'Tempo e tamanho';

  @override
  String get inFlight => 'Em andamento';

  @override
  String get started => 'Início';

  @override
  String get finishedAt => 'Fim';

  @override
  String get completed => 'Concluída';

  @override
  String get statusDetails => 'Status e detalhes';

  @override
  String get copyUrl => 'Copiar URL';

  @override
  String get urlCopied => 'URL copiada';

  @override
  String get state => 'Estado';

  @override
  String get statusCode => 'Código HTTP';

  @override
  String get host => 'Host';

  @override
  String get path => 'Caminho';

  @override
  String queryParameters(int count) {
    return 'Parâmetros de consulta ($count)';
  }

  @override
  String get noQuery => 'Sem parâmetros de consulta';

  @override
  String get requestHeaders => 'Cabeçalhos da requisição';

  @override
  String get requestHeadersCopied => 'Cabeçalhos da requisição copiados';

  @override
  String headerCopied(String name) {
    return 'Cabeçalho $name copiado';
  }

  @override
  String get responseHeaders => 'Cabeçalhos da resposta';

  @override
  String get responseHeadersCopied => 'Cabeçalhos da resposta copiados';

  @override
  String get textFormat => 'TEXTO';

  @override
  String get copyRaw => 'Copiar original';

  @override
  String get rawCopied => 'Dados originais copiados';

  @override
  String get searchJson => 'Buscar chaves ou valores…';

  @override
  String get previousJsonMatch => 'Resultado anterior';

  @override
  String get nextJsonMatch => 'Próximo resultado';

  @override
  String get noJsonMatches => 'Nenhum resultado';

  @override
  String get expandAllJson => 'Expandir tudo';

  @override
  String get collapseAllJson => 'Recolher tudo';

  @override
  String get copyJsonKey => 'Copiar chave';

  @override
  String get copyJsonPath => 'Copiar caminho';

  @override
  String get jsonKeyCopied => 'Chave copiada';

  @override
  String get jsonPathCopied => 'Caminho copiado';

  @override
  String get jsonCopyUnavailable =>
      'Não é possível copiar este valor como JSON. Use “Copiar original”.';

  @override
  String get noNetworkMatches => 'Nenhuma requisição correspondente';

  @override
  String get emptyNetwork => 'Ainda não há tráfego HTTP';

  @override
  String get adjustNetwork => 'Altere o filtro de status ou a pesquisa.';

  @override
  String get networkHelp =>
      'Envie uma requisição com HttpClient ou seu cliente Dio conectado.';

  @override
  String get liveFps => 'FPS ao vivo';

  @override
  String get paused => 'Em pausa';

  @override
  String samples(int count) {
    return 'Amostras: $count';
  }

  @override
  String get uiThread => 'Thread de UI';

  @override
  String maxMs(String value) {
    return 'Máx. $value ms';
  }

  @override
  String get rasterThread => 'Thread raster';

  @override
  String get memoryRss => 'Memória RSS';

  @override
  String jankCount(int count) {
    return 'Engasgos: $count';
  }

  @override
  String get frameTimes => 'Tempo por quadro';

  @override
  String get raster => 'Rasterização';

  @override
  String get jank => 'Engasgos';

  @override
  String get resume => 'Retomar';

  @override
  String get pause => 'Pausar';

  @override
  String get framesPaused => 'Gravação de quadros pausada';

  @override
  String get framesResumed => 'Gravação de quadros retomada';

  @override
  String get memory => 'Memória';

  @override
  String sampled(String value) {
    return 'Memória medida: $value MB';
  }

  @override
  String get reset => 'Redefinir';

  @override
  String get statsReset => 'Estatísticas de desempenho redefinidas';

  @override
  String get performanceOverlay => 'Painel de desempenho';

  @override
  String get showGraphs => 'Mostrar gráficos de GPU e UI do Flutter';

  @override
  String get waitingFrames => 'Aguardando tempos de quadro…';

  @override
  String get memoryStore => 'Em memória';

  @override
  String get duplicateKey => 'A chave já existe. Edite-a diretamente.';

  @override
  String get emptyKey => 'A chave não pode ficar vazia.';

  @override
  String invalidValue(String type) {
    return 'Valor de tipo $type inválido.';
  }

  @override
  String savedKey(String key) {
    return '“$key” salva';
  }

  @override
  String deletedKey(String key) {
    return '“$key” excluída';
  }

  @override
  String deleteFailed(String error) {
    return 'Falha ao excluir ($error)';
  }

  @override
  String clearedStore(String name) {
    return 'Conteúdo de $name apagado';
  }

  @override
  String clearFailed(String error) {
    return 'Falha ao limpar ($error)';
  }

  @override
  String get sandbox => 'Arquivos da sandbox';

  @override
  String get filterStorage => 'Filtrar chaves ou valores…';

  @override
  String get addKey => 'Adicionar chave';

  @override
  String get refreshEntries => 'Atualizar entradas';

  @override
  String confirmClear(String name) {
    return 'Excluir todas as entradas de $name? As entradas ocultas pelo filtro também serão excluídas.';
  }

  @override
  String get deleteAll => 'Excluir tudo';

  @override
  String get clearAll => 'Limpar tudo';

  @override
  String get loadingEntries => 'Carregando entradas…';

  @override
  String emptyStore(String name) {
    return 'Nenhuma chave em $name.';
  }

  @override
  String noKeyMatches(String query) {
    return 'Nenhuma chave corresponde a “$query”.';
  }

  @override
  String get addEntry => 'Adicionar entrada';

  @override
  String editKey(String key) {
    return 'Editar “$key”';
  }

  @override
  String get keyName => 'Nome da chave';

  @override
  String get stringValue => 'Texto';

  @override
  String get integerValue => 'Inteiro (ex. 42)';

  @override
  String get decimalValue => 'Decimal (ex. 3.14)';

  @override
  String get save => 'Salvar';

  @override
  String get copyValue => 'Copiar valor';

  @override
  String copiedKey(String key) {
    return '“$key” copiada';
  }

  @override
  String confirmDelete(String key, String name) {
    return 'Excluir “$key” de $name?';
  }

  @override
  String get delete => 'Excluir';

  @override
  String get deleteKey => 'Excluir chave';

  @override
  String get noWebSandbox =>
      'Os arquivos da sandbox não estão disponíveis na web.';

  @override
  String sandboxCount(int count, int limit) {
    return 'Raiz da sandbox ($count/$limit)';
  }

  @override
  String get refreshFiles => 'Atualizar arquivos';

  @override
  String get scanning => 'Verificando pastas da sandbox…';

  @override
  String get emptySandbox => 'Nenhum arquivo encontrado.';

  @override
  String get directory => 'PASTA';

  @override
  String get visualSettings => 'Tela e animações';

  @override
  String get touchIndicators => 'Indicadores de toque';

  @override
  String get touchHelp => 'Mostrar toques e coordenadas em tempo real';

  @override
  String get boundsHelp => 'Desenhar limites dos widgets Flutter';

  @override
  String get repaint => 'Cores de repintura';

  @override
  String get repaintHelp => 'Alternar a cor da borda ao redesenhar cada camada';

  @override
  String get nativeOverlay => 'Painel de desempenho nativo';

  @override
  String get overlayHelp => 'Sobrepor barras de GPU e UI';

  @override
  String get slowAnimations => 'Desacelerar animações';

  @override
  String get textScale => 'Escala de texto do app';

  @override
  String get hostDefault => 'App';

  @override
  String get hostBrightness => 'Aparência do app';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Escuro';

  @override
  String get dockTheme => 'Tema do Debug Dock';

  @override
  String get resetFlags => 'Redefinir todas as opções';

  @override
  String get flagsReset => 'Opções de execução redefinidas';

  @override
  String get environments => 'Alternar ambiente';

  @override
  String get deviceMetrics => 'Dispositivo e tela';

  @override
  String get active => 'Ativo';

  @override
  String get run => 'Executar';

  @override
  String get browser => 'Navegador';

  @override
  String get os => 'Sistema';

  @override
  String get osVersion => 'Versão do sistema';

  @override
  String get dartVersion => 'Versão do Dart';

  @override
  String get logicalSize => 'Tamanho lógico';

  @override
  String get physicalSize => 'Tamanho físico';

  @override
  String get pixelRatio => 'Proporção de pixels (DPR)';

  @override
  String get refreshRate => 'Taxa de atualização';

  @override
  String get unknown => 'Desconhecido';

  @override
  String get viewPadding => 'Margens da tela';

  @override
  String get viewInsets => 'Áreas ocultas';

  @override
  String get leftAxis => 'E';

  @override
  String get rightAxis => 'D';

  @override
  String get topAxis => 'S';

  @override
  String get bottomAxis => 'I';

  @override
  String get gridOff => 'Sem grade';

  @override
  String gridSize(int step) {
    return 'Grade ${step}px';
  }

  @override
  String snapped(String name) {
    return 'Alinhado a $name';
  }

  @override
  String get moveDown => 'Mover cartão para baixo';

  @override
  String get moveUp => 'Mover cartão para cima';

  @override
  String get closeRuler => 'Fechar régua';

  @override
  String get snap => 'Alinhar';

  @override
  String get safeArea => 'Área segura';

  @override
  String topPadding(String value) {
    return 'Topo $value';
  }

  @override
  String bottomPadding(String value) {
    return 'Base $value';
  }

  @override
  String get hostNotReady => 'A tela do app ainda não está pronta.';

  @override
  String get hostUnavailable => 'Tela do app indisponível.';

  @override
  String get bufferUnavailable => 'Não foi possível ler o buffer de pixels.';

  @override
  String frameCaptured(int width, int height) {
    return 'Quadro de $width×$height capturado';
  }

  @override
  String get captureFailed =>
      'Falha na captura. Toque em Atualizar para tentar de novo.';

  @override
  String get capturing => 'Capturando…';

  @override
  String get pickColor => 'Toque ou arraste para capturar';

  @override
  String luminance(int percent, String tone) {
    return 'Lum. $percent% · $tone';
  }

  @override
  String get closeLoupe => 'Fechar conta-gotas';

  @override
  String get copyHex => 'Copiar HEX';

  @override
  String get copyColor => 'Copiar Color(...)';

  @override
  String get refresh => 'Atualizar';

  @override
  String get recent => 'Recentes';

  @override
  String get refCleared => 'Referência A removida';

  @override
  String pinnedRef(String name) {
    return '$name fixado como referência A';
  }

  @override
  String get tapWidget => 'Toque em um widget';

  @override
  String refName(String name) {
    return 'Ref. $name';
  }

  @override
  String get referenceA => 'REF. A';

  @override
  String get closeInspector => 'Fechar inspetor de widgets';

  @override
  String get inspectHelp =>
      'Toque ou arraste no app para inspecionar limites e espaçamentos.';

  @override
  String get size => 'TAMANHO';

  @override
  String get origin => 'ORIGEM';

  @override
  String get render => 'RENDER';

  @override
  String get clearRef => 'Limpar ref.';

  @override
  String get pinRef => 'Fixar ref.';

  @override
  String get copyType => 'Copiar tipo';

  @override
  String get chainProps => 'Hierarquia e propriedades';

  @override
  String filterAncestors(int count) {
    return 'Filtrar ancestrais ($count)…';
  }

  @override
  String get noAncestors => 'Nenhum elemento correspondente na hierarquia.';

  @override
  String get renderProps => 'Propriedades de renderização';

  @override
  String get noProps =>
      'Nenhuma propriedade de diagnóstico de renderização disponível.';

  @override
  String get property => 'propriedade';

  @override
  String get copySubtree => 'Copiar subárvore do widget';

  @override
  String get stateInspector => 'Inspetor de estado';

  @override
  String get stateInspectorHint => 'Bloc, Cubit e Riverpod';

  @override
  String get stateSearch => 'Buscar instância, evento ou tipo…';

  @override
  String get stateCreated => 'Criação';

  @override
  String get stateChanged => 'Alteração';

  @override
  String get stateEvent => 'Evento';

  @override
  String get stateDisposed => 'Descarte';

  @override
  String get stateEmpty => 'Ainda não há alterações de estado';

  @override
  String get stateConnect =>
      'Adicione um observador do Bloc ou Riverpod e interaja com o app.';

  @override
  String get stateNoResults => 'Nenhuma atividade correspondente';

  @override
  String get stateTimeline => 'Voltar à linha do tempo';

  @override
  String get stateInstance => 'Só esta instância';

  @override
  String get stateBefore => 'Antes';

  @override
  String get stateAfter => 'Depois';

  @override
  String get stateDiff => 'Alterações nos campos';

  @override
  String get stateChangedOnly => 'Só alterações';

  @override
  String get stateNoChanges => 'Os campos registrados não mudaram.';

  @override
  String get stateMetadata =>
      'Só os tipos foram registrados. Selecione os campos com StateCollector(snapshot: …) para comparar os valores.';

  @override
  String get statePartial =>
      'Prévia limitada. Alguns campos ou valores foram omitidos.';

  @override
  String get stateFailed =>
      'Não foi possível registrar os campos selecionados.';

  @override
  String get stateNoBefore => 'Não há uma captura anterior confiável.';

  @override
  String get stateCleared => 'Histórico de estados apagado';

  @override
  String get stateCopy => 'Copiar registro';

  @override
  String get stateCopied => 'Registro copiado';
}
