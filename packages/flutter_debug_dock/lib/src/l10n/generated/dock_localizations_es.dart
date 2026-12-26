// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class DockLocalizationsEs extends DockLocalizations {
  DockLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get language => 'Idioma';

  @override
  String get backToTools => 'Volver a las herramientas';

  @override
  String get unpinTool => 'Desfijar herramienta';

  @override
  String get pinTool => 'Fijar herramienta';

  @override
  String unpinNamed(String name) {
    return 'Desfijar $name';
  }

  @override
  String pinNamed(String name) {
    return 'Fijar $name';
  }

  @override
  String get closeDock => 'Cerrar Debug Dock';

  @override
  String get openDock => 'Abrir Debug Dock';

  @override
  String get expandDock => 'Expandir Debug Dock';

  @override
  String get collapseDock => 'Contraer Debug Dock';

  @override
  String get toggleTheme => 'Cambiar tema de Debug Dock';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS, errores sin leer: $count';
  }

  @override
  String get search => 'Buscar…';

  @override
  String get searchTools => 'Herramientas, palabras o acciones…';

  @override
  String get all => 'Todo';

  @override
  String get inspect => 'Inspección';

  @override
  String get network => 'Red';

  @override
  String get logs => 'Registros';

  @override
  String get perf => 'Rendimiento';

  @override
  String get system => 'Sistema';

  @override
  String get quickActions => 'Acciones rápidas';

  @override
  String get emptyCategory => 'No hay herramientas en esta categoría.';

  @override
  String noTools(String query) {
    return 'Sin herramientas ni acciones para «$query».';
  }

  @override
  String actionFailed(String name, String error) {
    return 'Falló «$name» ($error)';
  }

  @override
  String get layoutBounds => 'Límites de diseño';

  @override
  String get slowTwice => 'Mitad de velocidad';

  @override
  String get touchDots => 'Puntos táctiles';

  @override
  String get action => 'Acción';

  @override
  String get dock => 'Panel';

  @override
  String get exit => 'Salir';

  @override
  String switchedEnvironment(String name) {
    return 'Entorno cambiado a $name';
  }

  @override
  String get console => 'Consola';

  @override
  String get consoleHint => 'Registros y excepciones';

  @override
  String get networkHint => 'HTTP, JSON y cURL';

  @override
  String get performance => 'Rendimiento';

  @override
  String get performanceHint => 'Fotogramas y memoria';

  @override
  String get inspector => 'Inspector de widgets';

  @override
  String get inspectorHint => 'Límites y espaciado';

  @override
  String get loupe => 'Cuentagotas';

  @override
  String get loupeHint => 'Tomar color de pantalla';

  @override
  String get ruler => 'Regla';

  @override
  String get rulerHint => 'Guías y cuadrícula';

  @override
  String get channels => 'Canales';

  @override
  String get channelsHint => 'Llamadas nativas';

  @override
  String get systemEnv => 'Sistema y entorno';

  @override
  String get systemEnvHint => 'Dispositivo y pantalla';

  @override
  String get storage => 'Almacenamiento';

  @override
  String get storageHint => 'Claves, valores y archivos';

  @override
  String get cancel => 'Cancelar';

  @override
  String get copy => 'Copiar';

  @override
  String get clear => 'Limpiar';

  @override
  String get resetFilters => 'Restablecer filtros';

  @override
  String copied(String name) {
    return 'Se copió $name';
  }

  @override
  String get valueCopied => 'Valor copiado al portapapeles';

  @override
  String get none => 'Ninguno';

  @override
  String get dartToNative => 'Dart → Nativo';

  @override
  String get nativeToDart => 'Nativo → Dart';

  @override
  String get errors => 'Errores';

  @override
  String get channelCleared => 'Registros de canales borrados';

  @override
  String get filterChannels => 'Filtrar por canal o método…';

  @override
  String get channelFailed => 'Falló la llamada al canal';

  @override
  String get copiedError => 'Mensaje de error copiado';

  @override
  String get arguments => 'Argumentos';

  @override
  String get noArguments => 'Sin argumentos';

  @override
  String get argumentsCopied => 'Argumentos copiados';

  @override
  String get result => 'Resultado';

  @override
  String get resultCopied => 'Resultado copiado';

  @override
  String get noChannelMatches => 'Sin llamadas coincidentes';

  @override
  String get adjustChannels => 'Cambia la dirección o el texto de búsqueda.';

  @override
  String get emptyChannels => 'Aún no hay mensajes de canal';

  @override
  String get captureChannels =>
      'Elige cómo registrar llamadas de MethodChannel y BinaryMessenger.';

  @override
  String get traceChannel =>
      '1. Rastrear llamadas individuales de MethodChannel';

  @override
  String get traceCopied => 'Código de traceInvoke copiado';

  @override
  String get traceAll =>
      '2. Capturar todo el tráfico de BinaryMessenger al iniciar';

  @override
  String get bindingCopied => 'Código de DebugKitWidgetsBinding copiado';

  @override
  String get debugLevel => 'Depuración';

  @override
  String get infoLevel => 'Info';

  @override
  String get warnLevel => 'Aviso';

  @override
  String get errorLevel => 'Error';

  @override
  String get fatalLevel => 'Fatal';

  @override
  String get logCopied => 'Registro copiado';

  @override
  String logsCopied(int count) {
    return 'Registros copiados: $count';
  }

  @override
  String get consoleCleared => 'Consola vaciada';

  @override
  String get regexFilter => 'Filtrar con expresión regular…';

  @override
  String get filterLogs => 'Registros, etiquetas o trazas…';

  @override
  String logCount(int count, int total) {
    return '$count de $total';
  }

  @override
  String get autoScroll => 'Desplazamiento automático';

  @override
  String get toggleRegex => 'Alternar expresiones regulares';

  @override
  String invalidRegex(String message) {
    return 'Expresión no válida ($message)';
  }

  @override
  String get hideStack => 'Ocultar traza';

  @override
  String get stack => 'Traza de pila';

  @override
  String get regexError => 'Expresión regular no válida';

  @override
  String get fixRegex =>
      'Corrige la expresión o desactiva el modo .* para ver los registros.';

  @override
  String get noLogMatches => 'Sin registros coincidentes';

  @override
  String get adjustLogs => 'Cambia el nivel o la búsqueda.';

  @override
  String get emptyConsole => 'Consola vacía';

  @override
  String get consoleHelp =>
      'Aquí aparecen debugPrint(), FlutterError.onError y errores de plataforma no capturados.';

  @override
  String replayed(String method, String path) {
    return 'Se reenvió $method $path';
  }

  @override
  String get replayFailed => 'No se pudo reenviar. Revisa la nueva solicitud.';

  @override
  String get networkCleared => 'Historial de red borrado';

  @override
  String get curlCopied => 'Comando cURL copiado';

  @override
  String get pending => 'Pendiente';

  @override
  String get failed => 'Fallida';

  @override
  String get filterNetwork => 'URL, método o estado…';

  @override
  String get requests => 'Solicitudes';

  @override
  String get failures => 'Fallos';

  @override
  String get averageLatency => 'Latencia media';

  @override
  String get backToList => 'Volver a las solicitudes';

  @override
  String get overview => 'Resumen';

  @override
  String get headers => 'Cabeceras';

  @override
  String get request => 'Solicitud';

  @override
  String get response => 'Respuesta';

  @override
  String get copyCurl => 'Copiar cURL';

  @override
  String confirmReplay(String method, String path) {
    return '¿Reenviar $method $path? Se enviará una solicitud real que puede repetir cambios en el servidor.';
  }

  @override
  String get sendAgain => 'Reenviar';

  @override
  String get replaying => 'Enviando…';

  @override
  String get replay => 'Reenviar';

  @override
  String get requestBody => 'Cuerpo de solicitud';

  @override
  String get noRequestBody => 'Solicitud sin cuerpo';

  @override
  String get responseBody => 'Cuerpo de respuesta';

  @override
  String get noResponseBody => 'Respuesta sin cuerpo';

  @override
  String get timing => 'Tiempo y tamaño';

  @override
  String get inFlight => 'En curso';

  @override
  String get started => 'Inicio';

  @override
  String get finishedAt => 'Fin';

  @override
  String get completed => 'Completada';

  @override
  String get statusDetails => 'Estado y detalles';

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
  String get path => 'Ruta';

  @override
  String queryParameters(int count) {
    return 'Parámetros de consulta ($count)';
  }

  @override
  String get noQuery => 'Sin parámetros de consulta';

  @override
  String get requestHeaders => 'Cabeceras de solicitud';

  @override
  String get requestHeadersCopied => 'Cabeceras de solicitud copiadas';

  @override
  String headerCopied(String name) {
    return 'Cabecera $name copiada';
  }

  @override
  String get responseHeaders => 'Cabeceras de respuesta';

  @override
  String get responseHeadersCopied => 'Cabeceras de respuesta copiadas';

  @override
  String get textFormat => 'TEXTO';

  @override
  String get copyRaw => 'Copiar original';

  @override
  String get rawCopied => 'Datos originales copiados';

  @override
  String get searchJson => 'Buscar claves o valores…';

  @override
  String get previousJsonMatch => 'Coincidencia anterior';

  @override
  String get nextJsonMatch => 'Coincidencia siguiente';

  @override
  String get noJsonMatches => 'Sin coincidencias';

  @override
  String get expandAllJson => 'Expandir todo';

  @override
  String get collapseAllJson => 'Contraer todo';

  @override
  String get copyJsonKey => 'Copiar clave';

  @override
  String get copyJsonPath => 'Copiar ruta';

  @override
  String get jsonKeyCopied => 'Clave copiada';

  @override
  String get jsonPathCopied => 'Ruta copiada';

  @override
  String get jsonCopyUnavailable =>
      'No se puede copiar este valor como JSON. Usa «Copiar original».';

  @override
  String get noNetworkMatches => 'Sin solicitudes coincidentes';

  @override
  String get emptyNetwork => 'Aún no hay tráfico HTTP';

  @override
  String get adjustNetwork => 'Cambia el filtro de estado o la búsqueda.';

  @override
  String get networkHelp =>
      'Envía una solicitud con HttpClient o con tu cliente Dio conectado.';

  @override
  String get liveFps => 'FPS en vivo';

  @override
  String get paused => 'En pausa';

  @override
  String samples(int count) {
    return 'Muestras: $count';
  }

  @override
  String get uiThread => 'Hilo de UI';

  @override
  String maxMs(String value) {
    return 'Máx. $value ms';
  }

  @override
  String get rasterThread => 'Hilo de ráster';

  @override
  String get memoryRss => 'Memoria RSS';

  @override
  String jankCount(int count) {
    return 'Saltos: $count';
  }

  @override
  String get frameTimes => 'Tiempo por fotograma';

  @override
  String get raster => 'Ráster';

  @override
  String get jank => 'Saltos';

  @override
  String get resume => 'Reanudar';

  @override
  String get pause => 'Pausar';

  @override
  String get framesPaused => 'Grabación de fotogramas en pausa';

  @override
  String get framesResumed => 'Grabación de fotogramas reanudada';

  @override
  String get memory => 'Memoria';

  @override
  String sampled(String value) {
    return 'Memoria medida: $value MB';
  }

  @override
  String get reset => 'Restablecer';

  @override
  String get statsReset => 'Estadísticas de rendimiento restablecidas';

  @override
  String get performanceOverlay => 'Panel de rendimiento';

  @override
  String get showGraphs => 'Mostrar gráficos de GPU y UI de Flutter';

  @override
  String get waitingFrames => 'Esperando datos de fotogramas…';

  @override
  String get memoryStore => 'En memoria';

  @override
  String get duplicateKey => 'La clave ya existe. Edítala directamente.';

  @override
  String get emptyKey => 'La clave no puede estar vacía.';

  @override
  String invalidValue(String type) {
    return 'Valor de tipo $type no válido.';
  }

  @override
  String savedKey(String key) {
    return 'Se guardó «$key»';
  }

  @override
  String deletedKey(String key) {
    return 'Se eliminó «$key»';
  }

  @override
  String deleteFailed(String error) {
    return 'No se pudo eliminar ($error)';
  }

  @override
  String clearedStore(String name) {
    return 'Se vació $name';
  }

  @override
  String clearFailed(String error) {
    return 'No se pudo vaciar ($error)';
  }

  @override
  String get sandbox => 'Archivos de la app';

  @override
  String get filterStorage => 'Filtrar claves o valores…';

  @override
  String get addKey => 'Añadir clave';

  @override
  String get refreshEntries => 'Actualizar entradas';

  @override
  String confirmClear(String name) {
    return '¿Eliminar todas las entradas de $name? Se borrarán también las ocultas por el filtro.';
  }

  @override
  String get deleteAll => 'Eliminar todo';

  @override
  String get clearAll => 'Vaciar todo';

  @override
  String get loadingEntries => 'Cargando entradas…';

  @override
  String emptyStore(String name) {
    return 'No hay claves en $name.';
  }

  @override
  String noKeyMatches(String query) {
    return 'No hay claves para «$query».';
  }

  @override
  String get addEntry => 'Añadir entrada';

  @override
  String editKey(String key) {
    return 'Editar «$key»';
  }

  @override
  String get keyName => 'Nombre de clave';

  @override
  String get stringValue => 'Cadena de texto';

  @override
  String get integerValue => 'Entero (p. ej. 42)';

  @override
  String get decimalValue => 'Decimal (p. ej. 3.14)';

  @override
  String get save => 'Guardar';

  @override
  String get copyValue => 'Copiar valor';

  @override
  String copiedKey(String key) {
    return 'Se copió «$key»';
  }

  @override
  String confirmDelete(String key, String name) {
    return '¿Eliminar «$key» de $name?';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteKey => 'Eliminar clave';

  @override
  String get noWebSandbox => 'No se pueden explorar estos archivos en la web.';

  @override
  String sandboxCount(int count, int limit) {
    return 'Raíz de la app ($count/$limit)';
  }

  @override
  String get refreshFiles => 'Actualizar archivos';

  @override
  String get scanning => 'Explorando directorios de la app…';

  @override
  String get emptySandbox => 'No se encontraron archivos.';

  @override
  String get directory => 'DIR';

  @override
  String get visualSettings => 'Pantalla y animación';

  @override
  String get touchIndicators => 'Indicadores táctiles';

  @override
  String get touchHelp => 'Mostrar toques y coordenadas en tiempo real';

  @override
  String get boundsHelp => 'Dibujar límites de widgets de Flutter';

  @override
  String get repaint => 'Colores de redibujado';

  @override
  String get repaintHelp => 'Cambiar el color del borde al redibujar cada capa';

  @override
  String get nativeOverlay => 'Panel de rendimiento nativo';

  @override
  String get overlayHelp => 'Superponer barras de GPU y UI';

  @override
  String get slowAnimations => 'Ralentizar animaciones';

  @override
  String get textScale => 'Escala de texto de la app';

  @override
  String get hostDefault => 'App';

  @override
  String get hostBrightness => 'Apariencia de la app';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get dockTheme => 'Tema de Debug Dock';

  @override
  String get resetFlags => 'Restablecer opciones';

  @override
  String get flagsReset => 'Opciones de ejecución restablecidas';

  @override
  String get environments => 'Cambiar entorno';

  @override
  String get deviceMetrics => 'Dispositivo y pantalla';

  @override
  String get active => 'Activo';

  @override
  String get run => 'Ejecutar';

  @override
  String get browser => 'Navegador';

  @override
  String get os => 'Sistema';

  @override
  String get osVersion => 'Versión del sistema';

  @override
  String get dartVersion => 'Versión de Dart';

  @override
  String get logicalSize => 'Tamaño lógico';

  @override
  String get physicalSize => 'Tamaño físico';

  @override
  String get pixelRatio => 'Relación de píxeles (DPR)';

  @override
  String get refreshRate => 'Frecuencia';

  @override
  String get unknown => 'Desconocido';

  @override
  String get viewPadding => 'Márgenes de vista';

  @override
  String get viewInsets => 'Áreas ocultas';

  @override
  String get leftAxis => 'I';

  @override
  String get rightAxis => 'D';

  @override
  String get topAxis => 'Arr';

  @override
  String get bottomAxis => 'Ab';

  @override
  String get gridOff => 'Sin cuadrícula';

  @override
  String gridSize(int step) {
    return 'Cuadrícula ${step}px';
  }

  @override
  String snapped(String name) {
    return 'Ajustado a $name';
  }

  @override
  String get moveDown => 'Mover tarjeta abajo';

  @override
  String get moveUp => 'Mover tarjeta arriba';

  @override
  String get closeRuler => 'Cerrar regla';

  @override
  String get snap => 'Ajustar';

  @override
  String get safeArea => 'Área segura';

  @override
  String topPadding(String value) {
    return 'Arriba $value';
  }

  @override
  String bottomPadding(String value) {
    return 'Abajo $value';
  }

  @override
  String get hostNotReady => 'La pantalla de la app aún no está lista.';

  @override
  String get hostUnavailable => 'Pantalla de la app no disponible.';

  @override
  String get bufferUnavailable => 'No se pudo leer el búfer de píxeles.';

  @override
  String frameCaptured(int width, int height) {
    return 'Captura de $width×$height realizada';
  }

  @override
  String get captureFailed =>
      'Error de captura. Pulsa Actualizar para reintentar.';

  @override
  String get capturing => 'Capturando…';

  @override
  String get pickColor => 'Toca o arrastra para tomar una muestra';

  @override
  String luminance(int percent, String tone) {
    return 'Lum. $percent % · $tone';
  }

  @override
  String get closeLoupe => 'Cerrar cuentagotas';

  @override
  String get copyHex => 'Copiar HEX';

  @override
  String get copyColor => 'Copiar Color(...)';

  @override
  String get refresh => 'Actualizar';

  @override
  String get recent => 'Recientes';

  @override
  String get refCleared => 'Referencia A eliminada';

  @override
  String pinnedRef(String name) {
    return '$name fijado como referencia A';
  }

  @override
  String get tapWidget => 'Toca un widget';

  @override
  String refName(String name) {
    return 'Ref. $name';
  }

  @override
  String get referenceA => 'REF. A';

  @override
  String get closeInspector => 'Cerrar inspector de widgets';

  @override
  String get inspectHelp =>
      'Toca o arrastra en la app para ver límites y espaciado.';

  @override
  String get size => 'TAMAÑO';

  @override
  String get origin => 'ORIGEN';

  @override
  String get render => 'RENDER';

  @override
  String get clearRef => 'Quitar ref.';

  @override
  String get pinRef => 'Fijar ref.';

  @override
  String get copyType => 'Copiar tipo';

  @override
  String get chainProps => 'Jerarquía y propiedades';

  @override
  String filterAncestors(int count) {
    return 'Filtrar ancestros ($count)…';
  }

  @override
  String get noAncestors => 'Sin elementos coincidentes en la jerarquía.';

  @override
  String get renderProps => 'Propiedades de renderizado';

  @override
  String get noProps => 'Sin propiedades de diagnóstico de renderizado.';

  @override
  String get property => 'propiedad';

  @override
  String get copySubtree => 'Copiar subárbol de widgets';

  @override
  String get stateInspector => 'Inspector de estado';

  @override
  String get stateInspectorHint => 'Bloc, Cubit y Riverpod';

  @override
  String get stateSearch => 'Buscar instancia, evento o tipo…';

  @override
  String get stateCreated => 'Creación';

  @override
  String get stateChanged => 'Cambio';

  @override
  String get stateEvent => 'Evento';

  @override
  String get stateDisposed => 'Liberación';

  @override
  String get stateEmpty => 'Aún no hay cambios de estado';

  @override
  String get stateConnect =>
      'Añade un observador de Bloc o Riverpod e interactúa con la aplicación.';

  @override
  String get stateNoResults => 'No hay registros coincidentes';

  @override
  String get stateTimeline => 'Volver al historial';

  @override
  String get stateInstance => 'Solo esta instancia';

  @override
  String get stateBefore => 'Antes';

  @override
  String get stateAfter => 'Después';

  @override
  String get stateDiff => 'Cambios de campos';

  @override
  String get stateChangedOnly => 'Solo cambios';

  @override
  String get stateNoChanges => 'Los campos registrados no cambiaron.';

  @override
  String get stateMetadata =>
      'Solo se registraron los tipos. Selecciona campos con StateCollector(snapshot: …) para comparar valores.';

  @override
  String get statePartial =>
      'Vista limitada. Se omitieron algunos campos o valores.';

  @override
  String get stateFailed =>
      'No se pudieron registrar los campos seleccionados.';

  @override
  String get stateNoBefore => 'No hay una captura anterior fiable.';

  @override
  String get stateCleared => 'Historial de estados borrado';

  @override
  String get stateCopy => 'Copiar registro';

  @override
  String get stateCopied => 'Registro copiado';
}
