// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class DemoLocalizationsDe extends DemoLocalizations {
  DemoLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get language => 'Sprache';

  @override
  String get development => 'Entwicklung';

  @override
  String get developmentHint => 'Lokale Test-APIs und ausführliche Logs';

  @override
  String get staging => 'Staging';

  @override
  String get stagingHint => 'Testumgebung vor der Freigabe';

  @override
  String get production => 'Produktion';

  @override
  String get productionHint => 'Schreibgeschützte Produktionsvorschau';

  @override
  String get prefs => 'App-Einstellungen';

  @override
  String get intro =>
      'Starte ein Beispiel und öffne das Dock, um das Ergebnis zu prüfen.';

  @override
  String requestError(String method, String error) {
    return '$method-Fehler ($error)';
  }

  @override
  String captured(String request) {
    return '$request (erfasst)';
  }

  @override
  String get logsEmitted => '4 Logeinträge mit Stacktrace ausgegeben';

  @override
  String get channelsRecorded => '2 Kanalereignisse erfasst';

  @override
  String get jankSimulated => 'Ruckler von ca. 48 ms simuliert';

  @override
  String switched(String name) {
    return 'Umgebung auf $name umgestellt';
  }

  @override
  String get sendExamples => 'Testanfragen senden';

  @override
  String get sendExamplesHint => 'GET 200 und Fehler 500 mit Dio simulieren';

  @override
  String get sendLog => 'Fehler protokollieren';

  @override
  String get sendLogHint => 'Warnung und Fehler-Stacktrace erfassen';

  @override
  String get lab => 'Debug Dock Labor';

  @override
  String get open => 'Dock öffnen';

  @override
  String environment(String name) {
    return 'Umgebung · $name';
  }

  @override
  String get requests => 'Netzwerkanfragen';

  @override
  String get requestsHint =>
      'Teste eine Bestellung, eine langsame Anfrage oder eine fehlgeschlagene Zahlung. Alle Beispiele laufen offline.';

  @override
  String get order => 'POST 201 Bestellung';

  @override
  String get slow => 'Langsam 320 ms';

  @override
  String get postError => 'POST 500 Fehler';

  @override
  String get diagnostics => 'Logs, Kanäle und langsame Frames';

  @override
  String get diagnosticsHint =>
      'Erzeuge Logmeldungen, MethodChannel-Aufrufe und verzögerte UI-Frames.';

  @override
  String get emitLogs => 'Logs erzeugen';

  @override
  String get recordCalls => 'Kanalaufrufe erfassen';

  @override
  String get triggerJank => '48 ms Ruckler erzeugen';

  @override
  String get inspect => 'Farben und Abstände prüfen';

  @override
  String get inspectHint =>
      'Probiere Farbpipette, Widget-Inspektor und Lineal an diesen Farbflächen aus.';

  @override
  String get blue => 'Blau';

  @override
  String get violet => 'Violett';

  @override
  String get emerald => 'Smaragd';

  @override
  String get amber => 'Bernstein';

  @override
  String get crimson => 'Karmin';

  @override
  String get boxA => 'Ziel A\nZum Messen fixieren';

  @override
  String get boxB => 'Ziel B\n24 px Abstand';

  @override
  String get stateTitle => 'Zustandsänderungen';

  @override
  String get stateHint =>
      'Füge einen Artikel hinzu, aktiviere einen Gutschein oder simuliere eine fehlgeschlagene Zahlung. Prüfe dann die Änderungen.';

  @override
  String get stateCart => 'Artikel hinzufügen';

  @override
  String get stateCoupon => 'Gutschein umschalten';

  @override
  String get stateCheckout => 'Zur Kasse';

  @override
  String get stateOpen => 'Zustandsinspektor';
}
