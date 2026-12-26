// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class DockLocalizationsDe extends DockLocalizations {
  DockLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get language => 'Sprache';

  @override
  String get backToTools => 'Zurück zu den Tools';

  @override
  String get unpinTool => 'Tool lösen';

  @override
  String get pinTool => 'Tool anheften';

  @override
  String unpinNamed(String name) {
    return '$name lösen';
  }

  @override
  String pinNamed(String name) {
    return '$name anheften';
  }

  @override
  String get closeDock => 'Debug Dock schließen';

  @override
  String get openDock => 'Debug Dock öffnen';

  @override
  String get expandDock => 'Debug Dock erweitern';

  @override
  String get collapseDock => 'Debug Dock einklappen';

  @override
  String get toggleTheme => 'Design von Debug Dock wechseln';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS, $count ungelesene Fehler';
  }

  @override
  String get search => 'Suchen…';

  @override
  String get searchTools => 'Tools, Stichwörter oder Aktionen…';

  @override
  String get all => 'Alle';

  @override
  String get inspect => 'Prüfen';

  @override
  String get network => 'Netzwerk';

  @override
  String get logs => 'Logs';

  @override
  String get perf => 'Leistung';

  @override
  String get system => 'System';

  @override
  String get quickActions => 'Schnellaktionen';

  @override
  String get emptyCategory => 'Keine Tools in dieser Kategorie.';

  @override
  String noTools(String query) {
    return 'Keine Tools oder Aktionen für „$query“.';
  }

  @override
  String actionFailed(String name, String error) {
    return '„$name“ fehlgeschlagen ($error)';
  }

  @override
  String get layoutBounds => 'Layoutgrenzen';

  @override
  String get slowTwice => '2× langsamer';

  @override
  String get touchDots => 'Berührungen';

  @override
  String get action => 'Aktion';

  @override
  String get dock => 'Dock';

  @override
  String get exit => 'Beenden';

  @override
  String switchedEnvironment(String name) {
    return 'Umgebung auf $name umgestellt';
  }

  @override
  String get console => 'Konsole';

  @override
  String get consoleHint => 'Logs und Ausnahmen';

  @override
  String get networkHint => 'HTTP, JSON und cURL';

  @override
  String get performance => 'Leistung';

  @override
  String get performanceHint => 'Framezeiten und Speicher';

  @override
  String get inspector => 'Widget-Inspektor';

  @override
  String get inspectorHint => 'Grenzen und Abstände';

  @override
  String get loupe => 'Farbpipette';

  @override
  String get loupeHint => 'Bildschirmfarbe wählen';

  @override
  String get ruler => 'Lineal';

  @override
  String get rulerHint => 'Hilfslinien und Raster';

  @override
  String get channels => 'Kanäle';

  @override
  String get channelsHint => 'Plattformaufrufe';

  @override
  String get systemEnv => 'System & Umgebung';

  @override
  String get systemEnvHint => 'Gerät und Anzeige';

  @override
  String get storage => 'Speicher';

  @override
  String get storageHint => 'Schlüssel, Werte, Dateien';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get copy => 'Kopieren';

  @override
  String get clear => 'Leeren';

  @override
  String get resetFilters => 'Filter zurücksetzen';

  @override
  String copied(String name) {
    return '$name kopiert';
  }

  @override
  String get valueCopied => 'Wert in die Zwischenablage kopiert';

  @override
  String get none => 'Keine';

  @override
  String get dartToNative => 'Dart → Nativ';

  @override
  String get nativeToDart => 'Nativ → Dart';

  @override
  String get errors => 'Fehler';

  @override
  String get channelCleared => 'Kanalprotokolle geleert';

  @override
  String get filterChannels => 'Nach Kanal oder Methode filtern…';

  @override
  String get channelFailed => 'Kanalaufruf fehlgeschlagen';

  @override
  String get copiedError => 'Fehlermeldung kopiert';

  @override
  String get arguments => 'Argumente';

  @override
  String get noArguments => 'Keine Argumente';

  @override
  String get argumentsCopied => 'Argumente kopiert';

  @override
  String get result => 'Ergebnis';

  @override
  String get resultCopied => 'Ergebnis kopiert';

  @override
  String get noChannelMatches => 'Keine passenden Kanalaufrufe';

  @override
  String get adjustChannels => 'Ändere die Richtung oder den Suchtext.';

  @override
  String get emptyChannels => 'Noch keine Plattformnachrichten';

  @override
  String get captureChannels =>
      'Wähle eine Methode, um Aufrufe von MethodChannel und BinaryMessenger zu erfassen.';

  @override
  String get traceChannel => '1. Einzelne MethodChannel-Aufrufe verfolgen';

  @override
  String get traceCopied => 'traceInvoke-Code kopiert';

  @override
  String get traceAll =>
      '2. Ab Start alle BinaryMessenger-Nachrichten erfassen';

  @override
  String get bindingCopied => 'DebugKitWidgetsBinding-Code kopiert';

  @override
  String get debugLevel => 'Debug';

  @override
  String get infoLevel => 'Info';

  @override
  String get warnLevel => 'Warnung';

  @override
  String get errorLevel => 'Fehler';

  @override
  String get fatalLevel => 'Kritisch';

  @override
  String get logCopied => 'Eintrag kopiert';

  @override
  String logsCopied(int count) {
    return 'Kopierte Einträge: $count';
  }

  @override
  String get consoleCleared => 'Konsolenprotokoll geleert';

  @override
  String get regexFilter => 'Logs per RegExp filtern…';

  @override
  String get filterLogs => 'Logs, Tags oder Stacktraces…';

  @override
  String logCount(int count, int total) {
    return '$count von $total';
  }

  @override
  String get autoScroll => 'Automatisch scrollen';

  @override
  String get toggleRegex => 'Reguläre Ausdrücke umschalten';

  @override
  String invalidRegex(String message) {
    return 'Ungültiger Ausdruck ($message)';
  }

  @override
  String get hideStack => 'Stacktrace ausblenden';

  @override
  String get stack => 'Stacktrace';

  @override
  String get regexError => 'Ungültiger regulärer Ausdruck';

  @override
  String get fixRegex =>
      'Korrigiere den Ausdruck oder deaktiviere den Modus .* für die Logansicht.';

  @override
  String get noLogMatches => 'Keine passenden Einträge';

  @override
  String get adjustLogs => 'Ändere die Logstufe oder die Suchanfrage.';

  @override
  String get emptyConsole => 'Konsole ist leer';

  @override
  String get consoleHelp =>
      'Hier erscheinen automatisch debugPrint(), FlutterError.onError und unbehandelte Plattformfehler.';

  @override
  String replayed(String method, String path) {
    return '$method $path erneut gesendet';
  }

  @override
  String get replayFailed =>
      'Erneutes Senden fehlgeschlagen. Prüfe den neuen Eintrag.';

  @override
  String get networkCleared => 'Netzwerkverlauf geleert';

  @override
  String get curlCopied => 'cURL-Befehl kopiert';

  @override
  String get pending => 'Ausstehend';

  @override
  String get failed => 'Fehler';

  @override
  String get filterNetwork => 'URL, Methode oder Status…';

  @override
  String get requests => 'Anfragen';

  @override
  String get failures => 'Fehler';

  @override
  String get averageLatency => 'Ø Latenz';

  @override
  String get backToList => 'Zurück zu den Anfragen';

  @override
  String get overview => 'Übersicht';

  @override
  String get headers => 'Header';

  @override
  String get request => 'Anfrage';

  @override
  String get response => 'Antwort';

  @override
  String get copyCurl => 'cURL kopieren';

  @override
  String confirmReplay(String method, String path) {
    return '$method $path erneut senden? Diese echte Anfrage kann Änderungen auf dem Server wiederholen.';
  }

  @override
  String get sendAgain => 'Erneut senden';

  @override
  String get replaying => 'Sende…';

  @override
  String get replay => 'Wiederholen';

  @override
  String get requestBody => 'Anfrageinhalt';

  @override
  String get noRequestBody => 'Kein Anfrageinhalt';

  @override
  String get responseBody => 'Antwortinhalt';

  @override
  String get noResponseBody => 'Kein Antwortinhalt';

  @override
  String get timing => 'Dauer und Größe';

  @override
  String get inFlight => 'Läuft';

  @override
  String get started => 'Start';

  @override
  String get finishedAt => 'Ende';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get statusDetails => 'Status und Details';

  @override
  String get copyUrl => 'URL kopieren';

  @override
  String get urlCopied => 'URL kopiert';

  @override
  String get state => 'Status';

  @override
  String get statusCode => 'Statuscode';

  @override
  String get host => 'Host';

  @override
  String get path => 'Pfad';

  @override
  String queryParameters(int count) {
    return 'Abfrageparameter ($count)';
  }

  @override
  String get noQuery => 'Keine Abfrageparameter';

  @override
  String get requestHeaders => 'Anfrageheader';

  @override
  String get requestHeadersCopied => 'Anfrageheader kopiert';

  @override
  String headerCopied(String name) {
    return 'Header $name kopiert';
  }

  @override
  String get responseHeaders => 'Antwortheader';

  @override
  String get responseHeadersCopied => 'Antwortheader kopiert';

  @override
  String get textFormat => 'TEXT';

  @override
  String get copyRaw => 'Rohdaten kopieren';

  @override
  String get rawCopied => 'Rohdaten kopiert';

  @override
  String get searchJson => 'Schlüssel oder Werte suchen…';

  @override
  String get previousJsonMatch => 'Vorheriger Treffer';

  @override
  String get nextJsonMatch => 'Nächster Treffer';

  @override
  String get noJsonMatches => 'Keine Treffer';

  @override
  String get expandAllJson => 'Alle aufklappen';

  @override
  String get collapseAllJson => 'Alle zuklappen';

  @override
  String get copyJsonKey => 'Schlüssel kopieren';

  @override
  String get copyJsonPath => 'Pfad kopieren';

  @override
  String get jsonKeyCopied => 'Schlüssel kopiert';

  @override
  String get jsonPathCopied => 'Pfad kopiert';

  @override
  String get jsonCopyUnavailable =>
      'Dieser Wert lässt sich nicht als JSON kopieren. Verwende „Rohdaten kopieren“.';

  @override
  String get noNetworkMatches => 'Keine passenden Anfragen';

  @override
  String get emptyNetwork => 'Noch kein HTTP-Verkehr';

  @override
  String get adjustNetwork => 'Ändere den Statusfilter oder die Suchanfrage.';

  @override
  String get networkHelp =>
      'Sende eine Anfrage mit HttpClient oder deinem eingebundenen Dio-Client.';

  @override
  String get liveFps => 'FPS live';

  @override
  String get paused => 'Pausiert';

  @override
  String samples(int count) {
    return 'Messwerte: $count';
  }

  @override
  String get uiThread => 'UI-Thread';

  @override
  String maxMs(String value) {
    return 'Max. $value ms';
  }

  @override
  String get rasterThread => 'Raster-Thread';

  @override
  String get memoryRss => 'RSS-Speicher';

  @override
  String jankCount(int count) {
    return 'Ruckler: $count';
  }

  @override
  String get frameTimes => 'Framezeiten';

  @override
  String get raster => 'Raster';

  @override
  String get jank => 'Ruckler';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get pause => 'Pause';

  @override
  String get framesPaused => 'Frame-Aufzeichnung pausiert';

  @override
  String get framesResumed => 'Frame-Aufzeichnung fortgesetzt';

  @override
  String get memory => 'Speicher';

  @override
  String sampled(String value) {
    return 'Speichernutzung: $value MB';
  }

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get statsReset => 'Leistungsdaten zurückgesetzt';

  @override
  String get performanceOverlay => 'Leistungsanzeige';

  @override
  String get showGraphs => 'GPU- und UI-Graphen von Flutter anzeigen';

  @override
  String get waitingFrames => 'Warte auf Framezeiten…';

  @override
  String get memoryStore => 'Im Speicher';

  @override
  String get duplicateKey =>
      'Der Schlüssel existiert bereits. Bearbeite ihn direkt.';

  @override
  String get emptyKey => 'Der Schlüssel darf nicht leer sein.';

  @override
  String invalidValue(String type) {
    return 'Ungültiger Wert für $type.';
  }

  @override
  String savedKey(String key) {
    return '„$key“ gespeichert';
  }

  @override
  String deletedKey(String key) {
    return '„$key“ gelöscht';
  }

  @override
  String deleteFailed(String error) {
    return 'Löschen fehlgeschlagen ($error)';
  }

  @override
  String clearedStore(String name) {
    return '$name geleert';
  }

  @override
  String clearFailed(String error) {
    return 'Leeren fehlgeschlagen ($error)';
  }

  @override
  String get sandbox => 'Sandbox-Dateien';

  @override
  String get filterStorage => 'Schlüssel oder Werte filtern…';

  @override
  String get addKey => 'Neuer Schlüssel';

  @override
  String get refreshEntries => 'Einträge aktualisieren';

  @override
  String confirmClear(String name) {
    return 'Alle Einträge in $name löschen? Auch die vom Filter ausgeblendeten Einträge werden gelöscht.';
  }

  @override
  String get deleteAll => 'Alle löschen';

  @override
  String get clearAll => 'Alles leeren';

  @override
  String get loadingEntries => 'Einträge werden geladen…';

  @override
  String emptyStore(String name) {
    return 'Keine Schlüssel in $name.';
  }

  @override
  String noKeyMatches(String query) {
    return 'Keine Schlüssel für „$query“.';
  }

  @override
  String get addEntry => 'Eintrag hinzufügen';

  @override
  String editKey(String key) {
    return '„$key“ bearbeiten';
  }

  @override
  String get keyName => 'Schlüsselname';

  @override
  String get stringValue => 'Zeichenfolge';

  @override
  String get integerValue => 'Ganzzahl (z. B. 42)';

  @override
  String get decimalValue => 'Dezimalzahl (z. B. 3.14)';

  @override
  String get save => 'Speichern';

  @override
  String get copyValue => 'Wert kopieren';

  @override
  String copiedKey(String key) {
    return '„$key“ kopiert';
  }

  @override
  String confirmDelete(String key, String name) {
    return '„$key“ aus $name löschen?';
  }

  @override
  String get delete => 'Löschen';

  @override
  String get deleteKey => 'Schlüssel löschen';

  @override
  String get noWebSandbox => 'Sandbox-Dateien sind im Web nicht verfügbar.';

  @override
  String sandboxCount(int count, int limit) {
    return 'Sandbox-Stammordner ($count/$limit)';
  }

  @override
  String get refreshFiles => 'Dateien aktualisieren';

  @override
  String get scanning => 'Durchsuche Sandbox-Ordner…';

  @override
  String get emptySandbox => 'Keine Sandbox-Dateien gefunden.';

  @override
  String get directory => 'ORDNER';

  @override
  String get visualSettings => 'Anzeige und Animationen';

  @override
  String get touchIndicators => 'Berührungen anzeigen';

  @override
  String get touchHelp => 'Zeigerringe und Koordinaten live anzeigen';

  @override
  String get boundsHelp => 'Grenzen der Flutter-Widgets zeichnen';

  @override
  String get repaint => 'Neuzeichnen einfärben';

  @override
  String get repaintHelp => 'Rahmenfarbe bei jedem Neuzeichnen ändern';

  @override
  String get nativeOverlay => 'Native Leistungsanzeige';

  @override
  String get overlayHelp => 'GPU- und UI-Balken einblenden';

  @override
  String get slowAnimations => 'Animationen verlangsamen';

  @override
  String get textScale => 'Textgröße der App';

  @override
  String get hostDefault => 'App';

  @override
  String get hostBrightness => 'App-Design';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get dockTheme => 'Design von Debug Dock';

  @override
  String get resetFlags => 'Alle Optionen zurücksetzen';

  @override
  String get flagsReset => 'Laufzeitoptionen zurückgesetzt';

  @override
  String get environments => 'Umgebung wechseln';

  @override
  String get deviceMetrics => 'Gerät und Anzeige';

  @override
  String get active => 'Aktiv';

  @override
  String get run => 'Starten';

  @override
  String get browser => 'Browser';

  @override
  String get os => 'System';

  @override
  String get osVersion => 'Systemversion';

  @override
  String get dartVersion => 'Dart-Version';

  @override
  String get logicalSize => 'Logische Größe';

  @override
  String get physicalSize => 'Physische Größe';

  @override
  String get pixelRatio => 'Pixeldichte (DPR)';

  @override
  String get refreshRate => 'Bildfrequenz';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get viewPadding => 'Ansichtsränder';

  @override
  String get viewInsets => 'Verdeckte Ränder';

  @override
  String get leftAxis => 'L';

  @override
  String get rightAxis => 'R';

  @override
  String get topAxis => 'O';

  @override
  String get bottomAxis => 'U';

  @override
  String get gridOff => 'Raster aus';

  @override
  String gridSize(int step) {
    return 'Raster ${step}px';
  }

  @override
  String snapped(String name) {
    return 'An $name eingerastet';
  }

  @override
  String get moveDown => 'Karte nach unten verschieben';

  @override
  String get moveUp => 'Karte nach oben verschieben';

  @override
  String get closeRuler => 'Lineal schließen';

  @override
  String get snap => 'Einrasten';

  @override
  String get safeArea => 'Sicherer Bereich';

  @override
  String topPadding(String value) {
    return 'Oben $value';
  }

  @override
  String bottomPadding(String value) {
    return 'Unten $value';
  }

  @override
  String get hostNotReady => 'App-Ansicht ist noch nicht bereit.';

  @override
  String get hostUnavailable => 'App-Ansicht nicht verfügbar.';

  @override
  String get bufferUnavailable => 'Pixelpuffer nicht lesbar.';

  @override
  String frameCaptured(int width, int height) {
    return 'Bild mit $width×$height erfasst';
  }

  @override
  String get captureFailed =>
      'Aufnahme fehlgeschlagen. Tippe zum Wiederholen auf „Aktualisieren“.';

  @override
  String get capturing => 'Aufnahme…';

  @override
  String get pickColor => 'Zum Auswählen tippen oder ziehen';

  @override
  String luminance(int percent, String tone) {
    return 'Helligkeit $percent % · $tone';
  }

  @override
  String get closeLoupe => 'Farbpipette schließen';

  @override
  String get copyHex => 'HEX kopieren';

  @override
  String get copyColor => 'Color(...) kopieren';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get recent => 'Zuletzt';

  @override
  String get refCleared => 'Referenz A entfernt';

  @override
  String pinnedRef(String name) {
    return '$name als Referenz A fixiert';
  }

  @override
  String get tapWidget => 'Widget antippen';

  @override
  String refName(String name) {
    return 'Ref. $name';
  }

  @override
  String get referenceA => 'REF. A';

  @override
  String get closeInspector => 'Widget-Inspektor schließen';

  @override
  String get inspectHelp =>
      'Tippe oder ziehe in der App, um Grenzen und Abstände zu prüfen.';

  @override
  String get size => 'GRÖSSE';

  @override
  String get origin => 'URSPRUNG';

  @override
  String get render => 'RENDERER';

  @override
  String get clearRef => 'Referenz lösen';

  @override
  String get pinRef => 'Referenz setzen';

  @override
  String get copyType => 'Typ kopieren';

  @override
  String get chainProps => 'Hierarchie und Eigenschaften';

  @override
  String filterAncestors(int count) {
    return 'Vorfahren filtern ($count)…';
  }

  @override
  String get noAncestors => 'Keine passenden übergeordneten Elemente.';

  @override
  String get renderProps => 'Render-Eigenschaften';

  @override
  String get noProps => 'Keine Diagnoseeigenschaften zum Rendern verfügbar.';

  @override
  String get property => 'Eigenschaft';

  @override
  String get copySubtree => 'Widget-Teilbaum kopieren';

  @override
  String get stateInspector => 'Zustandsinspektor';

  @override
  String get stateInspectorHint => 'Bloc, Cubit und Riverpod';

  @override
  String get stateSearch => 'Instanz, Ereignis oder Typ suchen…';

  @override
  String get stateCreated => 'Erstellt';

  @override
  String get stateChanged => 'Geändert';

  @override
  String get stateEvent => 'Ereignis';

  @override
  String get stateDisposed => 'Freigegeben';

  @override
  String get stateEmpty => 'Noch keine Zustandsänderungen';

  @override
  String get stateConnect =>
      'Füge einen Bloc- oder Riverpod-Beobachter hinzu und bediene die App.';

  @override
  String get stateNoResults => 'Keine passenden Einträge';

  @override
  String get stateTimeline => 'Zurück zur Zeitleiste';

  @override
  String get stateInstance => 'Nur diese Instanz';

  @override
  String get stateBefore => 'Vorher';

  @override
  String get stateAfter => 'Nachher';

  @override
  String get stateDiff => 'Feldänderungen';

  @override
  String get stateChangedOnly => 'Nur Änderungen';

  @override
  String get stateNoChanges => 'Die erfassten Felder sind unverändert.';

  @override
  String get stateMetadata =>
      'Nur Typen erfasst. Wähle mit StateCollector(snapshot: …) Felder für den Vergleich aus.';

  @override
  String get statePartial =>
      'Vorschau begrenzt. Einige Felder oder Werte fehlen.';

  @override
  String get stateFailed =>
      'Die ausgewählten Felder konnten nicht erfasst werden.';

  @override
  String get stateNoBefore =>
      'Kein verlässlicher vorheriger Zustand verfügbar.';

  @override
  String get stateCleared => 'Zustandsverlauf geleert';

  @override
  String get stateCopy => 'Eintrag kopieren';

  @override
  String get stateCopied => 'Eintrag kopiert';
}
