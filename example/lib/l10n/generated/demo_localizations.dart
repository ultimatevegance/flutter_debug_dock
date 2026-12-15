// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'demo_localizations_de.dart';
import 'demo_localizations_en.dart';
import 'demo_localizations_es.dart';
import 'demo_localizations_fr.dart';
import 'demo_localizations_ja.dart';
import 'demo_localizations_ko.dart';
import 'demo_localizations_pt.dart';
import 'demo_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DemoLocalizations
/// returned by `DemoLocalizations.of(context)`.
///
/// Applications need to include `DemoLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/demo_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DemoLocalizations.localizationsDelegates,
///   supportedLocales: DemoLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the DemoLocalizations.supportedLocales
/// property.
abstract class DemoLocalizations {
  DemoLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DemoLocalizations? of(BuildContext context) {
    return Localizations.of<DemoLocalizations>(context, DemoLocalizations);
  }

  static const LocalizationsDelegate<DemoLocalizations> delegate =
      _DemoLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @development.
  ///
  /// In en, this message translates to:
  /// **'Development'**
  String get development;

  /// No description provided for @developmentHint.
  ///
  /// In en, this message translates to:
  /// **'Local mock endpoints & verbose telemetry'**
  String get developmentHint;

  /// No description provided for @staging.
  ///
  /// In en, this message translates to:
  /// **'Staging'**
  String get staging;

  /// No description provided for @stagingHint.
  ///
  /// In en, this message translates to:
  /// **'Pre-release QA cluster'**
  String get stagingHint;

  /// No description provided for @production.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get production;

  /// No description provided for @productionHint.
  ///
  /// In en, this message translates to:
  /// **'Read-only production canary'**
  String get productionHint;

  /// No description provided for @prefs.
  ///
  /// In en, this message translates to:
  /// **'App Prefs'**
  String get prefs;

  /// No description provided for @intro.
  ///
  /// In en, this message translates to:
  /// **'Run a sample, then tap Open Dock to inspect it.'**
  String get intro;

  /// No description provided for @requestError.
  ///
  /// In en, this message translates to:
  /// **'{method} error: {error}'**
  String requestError(String method, String error);

  /// No description provided for @captured.
  ///
  /// In en, this message translates to:
  /// **'{request} (captured)'**
  String captured(String request);

  /// No description provided for @logsEmitted.
  ///
  /// In en, this message translates to:
  /// **'Emitted 4 console logs (including stack trace)'**
  String get logsEmitted;

  /// No description provided for @channelsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded 2 Platform Channel events'**
  String get channelsRecorded;

  /// No description provided for @jankSimulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated ~48ms frame jank spike'**
  String get jankSimulated;

  /// No description provided for @switched.
  ///
  /// In en, this message translates to:
  /// **'Environment switched to {name}'**
  String switched(String name);

  /// No description provided for @sendExamples.
  ///
  /// In en, this message translates to:
  /// **'Fire Sample Requests'**
  String get sendExamples;

  /// No description provided for @sendExamplesHint.
  ///
  /// In en, this message translates to:
  /// **'Dispatches 200 GET & 500 error via Dio'**
  String get sendExamplesHint;

  /// No description provided for @sendLog.
  ///
  /// In en, this message translates to:
  /// **'Emit Sample Error Log'**
  String get sendLog;

  /// No description provided for @sendLogHint.
  ///
  /// In en, this message translates to:
  /// **'Logs a diagnostic warning & error trace'**
  String get sendLogHint;

  /// No description provided for @lab.
  ///
  /// In en, this message translates to:
  /// **'Debug Dock Lab'**
  String get lab;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open Dock'**
  String get open;

  /// No description provided for @environment.
  ///
  /// In en, this message translates to:
  /// **'ENV: {name}'**
  String environment(String name);

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Network requests'**
  String get requests;

  /// No description provided for @requestsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a successful order, a slow request or a failed checkout. All samples run offline.'**
  String get requestsHint;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'POST 201 Order'**
  String get order;

  /// No description provided for @slow.
  ///
  /// In en, this message translates to:
  /// **'Slow 320ms'**
  String get slow;

  /// No description provided for @postError.
  ///
  /// In en, this message translates to:
  /// **'POST 500 Error'**
  String get postError;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Logs, channels and slow frames'**
  String get diagnostics;

  /// No description provided for @diagnosticsHint.
  ///
  /// In en, this message translates to:
  /// **'Generate log levels, MethodChannel traces, and UI frame spikes.'**
  String get diagnosticsHint;

  /// No description provided for @emitLogs.
  ///
  /// In en, this message translates to:
  /// **'Emit Console Logs'**
  String get emitLogs;

  /// No description provided for @recordCalls.
  ///
  /// In en, this message translates to:
  /// **'Record Channel Calls'**
  String get recordCalls;

  /// No description provided for @triggerJank.
  ///
  /// In en, this message translates to:
  /// **'Trigger 48ms Jank'**
  String get triggerJank;

  /// No description provided for @inspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect colors and spacing'**
  String get inspect;

  /// No description provided for @inspectHint.
  ///
  /// In en, this message translates to:
  /// **'Use Color Loupe, Widget Inspector, and Align Ruler on these swatches.'**
  String get inspectHint;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @violet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get violet;

  /// No description provided for @emerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get emerald;

  /// No description provided for @amber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get amber;

  /// No description provided for @crimson.
  ///
  /// In en, this message translates to:
  /// **'Crimson'**
  String get crimson;

  /// No description provided for @boxA.
  ///
  /// In en, this message translates to:
  /// **'Target Box A\nPin me to measure'**
  String get boxA;

  /// No description provided for @boxB.
  ///
  /// In en, this message translates to:
  /// **'Target Box B\n24px gap test'**
  String get boxB;

  /// No description provided for @stateTitle.
  ///
  /// In en, this message translates to:
  /// **'State changes'**
  String get stateTitle;

  /// No description provided for @stateHint.
  ///
  /// In en, this message translates to:
  /// **'Add an item, toggle a coupon or try a failed checkout. Inspect the changes in the dock.'**
  String get stateHint;

  /// No description provided for @stateCart.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get stateCart;

  /// No description provided for @stateCoupon.
  ///
  /// In en, this message translates to:
  /// **'Toggle coupon'**
  String get stateCoupon;

  /// No description provided for @stateCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get stateCheckout;

  /// No description provided for @stateOpen.
  ///
  /// In en, this message translates to:
  /// **'State Inspector'**
  String get stateOpen;
}

class _DemoLocalizationsDelegate
    extends LocalizationsDelegate<DemoLocalizations> {
  const _DemoLocalizationsDelegate();

  @override
  Future<DemoLocalizations> load(Locale locale) {
    return SynchronousFuture<DemoLocalizations>(
      lookupDemoLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'pt',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_DemoLocalizationsDelegate old) => false;
}

DemoLocalizations lookupDemoLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return DemoLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return DemoLocalizationsDe();
    case 'en':
      return DemoLocalizationsEn();
    case 'es':
      return DemoLocalizationsEs();
    case 'fr':
      return DemoLocalizationsFr();
    case 'ja':
      return DemoLocalizationsJa();
    case 'ko':
      return DemoLocalizationsKo();
    case 'pt':
      return DemoLocalizationsPt();
    case 'zh':
      return DemoLocalizationsZh();
  }

  throw FlutterError(
    'DemoLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
