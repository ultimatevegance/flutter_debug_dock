// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DemoLocalizationsEn extends DemoLocalizations {
  DemoLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get development => 'Development';

  @override
  String get developmentHint => 'Local mock endpoints & verbose telemetry';

  @override
  String get staging => 'Staging';

  @override
  String get stagingHint => 'Pre-release QA cluster';

  @override
  String get production => 'Production';

  @override
  String get productionHint => 'Read-only production canary';

  @override
  String get prefs => 'App Prefs';

  @override
  String get intro => 'Run a sample, then tap Open Dock to inspect it.';

  @override
  String requestError(String method, String error) {
    return '$method error: $error';
  }

  @override
  String captured(String request) {
    return '$request (captured)';
  }

  @override
  String get logsEmitted => 'Emitted 4 console logs (including stack trace)';

  @override
  String get channelsRecorded => 'Recorded 2 Platform Channel events';

  @override
  String get jankSimulated => 'Simulated ~48ms frame jank spike';

  @override
  String switched(String name) {
    return 'Environment switched to $name';
  }

  @override
  String get sendExamples => 'Fire Sample Requests';

  @override
  String get sendExamplesHint => 'Dispatches 200 GET & 500 error via Dio';

  @override
  String get sendLog => 'Emit Sample Error Log';

  @override
  String get sendLogHint => 'Logs a diagnostic warning & error trace';

  @override
  String get lab => 'Debug Dock Lab';

  @override
  String get open => 'Open Dock';

  @override
  String environment(String name) {
    return 'ENV: $name';
  }

  @override
  String get requests => 'Network requests';

  @override
  String get requestsHint =>
      'Try a successful order, a slow request or a failed checkout. All samples run offline.';

  @override
  String get order => 'POST 201 Order';

  @override
  String get slow => 'Slow 320ms';

  @override
  String get postError => 'POST 500 Error';

  @override
  String get diagnostics => 'Logs, channels and slow frames';

  @override
  String get diagnosticsHint =>
      'Generate log levels, MethodChannel traces, and UI frame spikes.';

  @override
  String get emitLogs => 'Emit Console Logs';

  @override
  String get recordCalls => 'Record Channel Calls';

  @override
  String get triggerJank => 'Trigger 48ms Jank';

  @override
  String get inspect => 'Inspect colors and spacing';

  @override
  String get inspectHint =>
      'Use Color Loupe, Widget Inspector, and Align Ruler on these swatches.';

  @override
  String get blue => 'Blue';

  @override
  String get violet => 'Violet';

  @override
  String get emerald => 'Emerald';

  @override
  String get amber => 'Amber';

  @override
  String get crimson => 'Crimson';

  @override
  String get boxA => 'Target Box A\nPin me to measure';

  @override
  String get boxB => 'Target Box B\n24px gap test';

  @override
  String get stateTitle => 'State changes';

  @override
  String get stateHint =>
      'Add an item, toggle a coupon or try a failed checkout. Inspect the changes in the dock.';

  @override
  String get stateCart => 'Add item';

  @override
  String get stateCoupon => 'Toggle coupon';

  @override
  String get stateCheckout => 'Checkout';

  @override
  String get stateOpen => 'State Inspector';
}
