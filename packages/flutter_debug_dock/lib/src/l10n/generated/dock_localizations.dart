// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'dock_localizations_de.dart';
import 'dock_localizations_en.dart';
import 'dock_localizations_es.dart';
import 'dock_localizations_fr.dart';
import 'dock_localizations_ja.dart';
import 'dock_localizations_ko.dart';
import 'dock_localizations_pt.dart';
import 'dock_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DockLocalizations
/// returned by `DockLocalizations.of(context)`.
///
/// Applications need to include `DockLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/dock_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DockLocalizations.localizationsDelegates,
///   supportedLocales: DockLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the DockLocalizations.supportedLocales
/// property.
abstract class DockLocalizations {
  DockLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DockLocalizations? of(BuildContext context) {
    return Localizations.of<DockLocalizations>(context, DockLocalizations);
  }

  static const LocalizationsDelegate<DockLocalizations> delegate =
      _DockLocalizationsDelegate();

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

  /// No description provided for @backToTools.
  ///
  /// In en, this message translates to:
  /// **'Back to tools'**
  String get backToTools;

  /// No description provided for @unpinTool.
  ///
  /// In en, this message translates to:
  /// **'Unpin tool'**
  String get unpinTool;

  /// No description provided for @pinTool.
  ///
  /// In en, this message translates to:
  /// **'Pin tool'**
  String get pinTool;

  /// No description provided for @unpinNamed.
  ///
  /// In en, this message translates to:
  /// **'Unpin {name}'**
  String unpinNamed(String name);

  /// No description provided for @pinNamed.
  ///
  /// In en, this message translates to:
  /// **'Pin {name}'**
  String pinNamed(String name);

  /// No description provided for @closeDock.
  ///
  /// In en, this message translates to:
  /// **'Close Debug Dock'**
  String get closeDock;

  /// No description provided for @openDock.
  ///
  /// In en, this message translates to:
  /// **'Open Debug Dock'**
  String get openDock;

  /// No description provided for @expandDock.
  ///
  /// In en, this message translates to:
  /// **'Expand Debug Dock'**
  String get expandDock;

  /// No description provided for @collapseDock.
  ///
  /// In en, this message translates to:
  /// **'Collapse Debug Dock'**
  String get collapseDock;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle Debug Dock theme'**
  String get toggleTheme;

  /// No description provided for @hudStatus.
  ///
  /// In en, this message translates to:
  /// **'{fps} FPS, {count, plural, =1{1 unread error} other{{count} unread errors}}'**
  String hudStatus(int fps, int count);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @searchTools.
  ///
  /// In en, this message translates to:
  /// **'Search tools, keywords, or quick actions...'**
  String get searchTools;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @inspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get inspect;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @perf.
  ///
  /// In en, this message translates to:
  /// **'Perf'**
  String get perf;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @emptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No tools registered in this category.'**
  String get emptyCategory;

  /// No description provided for @noTools.
  ///
  /// In en, this message translates to:
  /// **'No tools or actions match \"{query}\".'**
  String noTools(String query);

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action \"{name}\" failed: {error}'**
  String actionFailed(String name, String error);

  /// No description provided for @layoutBounds.
  ///
  /// In en, this message translates to:
  /// **'Layout Bounds'**
  String get layoutBounds;

  /// No description provided for @slowTwice.
  ///
  /// In en, this message translates to:
  /// **'Slow 2x'**
  String get slowTwice;

  /// No description provided for @touchDots.
  ///
  /// In en, this message translates to:
  /// **'Touch Dots'**
  String get touchDots;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @dock.
  ///
  /// In en, this message translates to:
  /// **'Dock'**
  String get dock;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @switchedEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Switched environment to {name}'**
  String switchedEnvironment(String name);

  /// No description provided for @console.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get console;

  /// No description provided for @consoleHint.
  ///
  /// In en, this message translates to:
  /// **'Logs and exceptions'**
  String get consoleHint;

  /// No description provided for @networkHint.
  ///
  /// In en, this message translates to:
  /// **'HTTP, JSON and cURL'**
  String get networkHint;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @performanceHint.
  ///
  /// In en, this message translates to:
  /// **'Frame times and memory'**
  String get performanceHint;

  /// No description provided for @inspector.
  ///
  /// In en, this message translates to:
  /// **'Widget Inspector'**
  String get inspector;

  /// No description provided for @inspectorHint.
  ///
  /// In en, this message translates to:
  /// **'Bounds and spacing'**
  String get inspectorHint;

  /// No description provided for @loupe.
  ///
  /// In en, this message translates to:
  /// **'Color Loupe'**
  String get loupe;

  /// No description provided for @loupeHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a screen color'**
  String get loupeHint;

  /// No description provided for @ruler.
  ///
  /// In en, this message translates to:
  /// **'Align Ruler'**
  String get ruler;

  /// No description provided for @rulerHint.
  ///
  /// In en, this message translates to:
  /// **'Guides and grid'**
  String get rulerHint;

  /// No description provided for @channels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channels;

  /// No description provided for @channelsHint.
  ///
  /// In en, this message translates to:
  /// **'Platform calls'**
  String get channelsHint;

  /// No description provided for @systemEnv.
  ///
  /// In en, this message translates to:
  /// **'System & Env'**
  String get systemEnv;

  /// No description provided for @systemEnvHint.
  ///
  /// In en, this message translates to:
  /// **'Device and display'**
  String get systemEnvHint;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @storageHint.
  ///
  /// In en, this message translates to:
  /// **'Key values and files'**
  String get storageHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied {name}'**
  String copied(String name);

  /// No description provided for @valueCopied.
  ///
  /// In en, this message translates to:
  /// **'Value copied to clipboard'**
  String get valueCopied;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @dartToNative.
  ///
  /// In en, this message translates to:
  /// **'Dart → Native'**
  String get dartToNative;

  /// No description provided for @nativeToDart.
  ///
  /// In en, this message translates to:
  /// **'Native → Dart'**
  String get nativeToDart;

  /// No description provided for @errors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get errors;

  /// No description provided for @channelCleared.
  ///
  /// In en, this message translates to:
  /// **'Channel logs cleared'**
  String get channelCleared;

  /// No description provided for @filterChannels.
  ///
  /// In en, this message translates to:
  /// **'Filter by channel or method...'**
  String get filterChannels;

  /// No description provided for @channelFailed.
  ///
  /// In en, this message translates to:
  /// **'Channel invocation failed'**
  String get channelFailed;

  /// No description provided for @copiedError.
  ///
  /// In en, this message translates to:
  /// **'Error message copied'**
  String get copiedError;

  /// No description provided for @arguments.
  ///
  /// In en, this message translates to:
  /// **'Arguments'**
  String get arguments;

  /// No description provided for @noArguments.
  ///
  /// In en, this message translates to:
  /// **'No arguments'**
  String get noArguments;

  /// No description provided for @argumentsCopied.
  ///
  /// In en, this message translates to:
  /// **'Arguments copied'**
  String get argumentsCopied;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @resultCopied.
  ///
  /// In en, this message translates to:
  /// **'Result copied'**
  String get resultCopied;

  /// No description provided for @noChannelMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching channel calls'**
  String get noChannelMatches;

  /// No description provided for @adjustChannels.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting the direction filter or search text.'**
  String get adjustChannels;

  /// No description provided for @emptyChannels.
  ///
  /// In en, this message translates to:
  /// **'No platform channel messages yet'**
  String get emptyChannels;

  /// No description provided for @captureChannels.
  ///
  /// In en, this message translates to:
  /// **'Capture MethodChannel & BinaryMessenger calls using either approach:'**
  String get captureChannels;

  /// No description provided for @traceChannel.
  ///
  /// In en, this message translates to:
  /// **'1. Trace individual MethodChannel calls'**
  String get traceChannel;

  /// No description provided for @traceCopied.
  ///
  /// In en, this message translates to:
  /// **'traceInvoke snippet copied'**
  String get traceCopied;

  /// No description provided for @traceAll.
  ///
  /// In en, this message translates to:
  /// **'2. Auto-capture all BinaryMessenger traffic at startup'**
  String get traceAll;

  /// No description provided for @bindingCopied.
  ///
  /// In en, this message translates to:
  /// **'DebugKitWidgetsBinding snippet copied'**
  String get bindingCopied;

  /// No description provided for @debugLevel.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get debugLevel;

  /// No description provided for @infoLevel.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get infoLevel;

  /// No description provided for @warnLevel.
  ///
  /// In en, this message translates to:
  /// **'Warn'**
  String get warnLevel;

  /// No description provided for @errorLevel.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorLevel;

  /// No description provided for @fatalLevel.
  ///
  /// In en, this message translates to:
  /// **'Fatal'**
  String get fatalLevel;

  /// No description provided for @logCopied.
  ///
  /// In en, this message translates to:
  /// **'Log entry copied'**
  String get logCopied;

  /// No description provided for @logsCopied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied 1 log} other{Copied {count} logs}}'**
  String logsCopied(int count);

  /// No description provided for @consoleCleared.
  ///
  /// In en, this message translates to:
  /// **'Console logs cleared'**
  String get consoleCleared;

  /// No description provided for @regexFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter logs with RegExp...'**
  String get regexFilter;

  /// No description provided for @filterLogs.
  ///
  /// In en, this message translates to:
  /// **'Filter logs, tags or stack traces...'**
  String get filterLogs;

  /// No description provided for @logCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total, plural, =1{1 log} other{{total} logs}}'**
  String logCount(int count, int total);

  /// No description provided for @autoScroll.
  ///
  /// In en, this message translates to:
  /// **'Auto-scroll'**
  String get autoScroll;

  /// No description provided for @toggleRegex.
  ///
  /// In en, this message translates to:
  /// **'Toggle regular expression search'**
  String get toggleRegex;

  /// No description provided for @invalidRegex.
  ///
  /// In en, this message translates to:
  /// **'Invalid regex: {message}'**
  String invalidRegex(String message);

  /// No description provided for @hideStack.
  ///
  /// In en, this message translates to:
  /// **'Hide stack trace'**
  String get hideStack;

  /// No description provided for @stack.
  ///
  /// In en, this message translates to:
  /// **'Stack trace'**
  String get stack;

  /// No description provided for @regexError.
  ///
  /// In en, this message translates to:
  /// **'Invalid regular expression'**
  String get regexError;

  /// No description provided for @fixRegex.
  ///
  /// In en, this message translates to:
  /// **'Fix the regex pattern or turn off .* mode to view logs.'**
  String get fixRegex;

  /// No description provided for @noLogMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching logs'**
  String get noLogMatches;

  /// No description provided for @adjustLogs.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting the severity chip or search query.'**
  String get adjustLogs;

  /// No description provided for @emptyConsole.
  ///
  /// In en, this message translates to:
  /// **'Console is empty'**
  String get emptyConsole;

  /// No description provided for @consoleHelp.
  ///
  /// In en, this message translates to:
  /// **'debugPrint(), FlutterError.onError, and uncaught platform errors appear here automatically.'**
  String get consoleHelp;

  /// No description provided for @replayed.
  ///
  /// In en, this message translates to:
  /// **'Replayed {method} {path}'**
  String replayed(String method, String path);

  /// No description provided for @replayFailed.
  ///
  /// In en, this message translates to:
  /// **'Replay failed. Check the new network entry.'**
  String get replayFailed;

  /// No description provided for @networkCleared.
  ///
  /// In en, this message translates to:
  /// **'Network history cleared'**
  String get networkCleared;

  /// No description provided for @curlCopied.
  ///
  /// In en, this message translates to:
  /// **'cURL command copied'**
  String get curlCopied;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @filterNetwork.
  ///
  /// In en, this message translates to:
  /// **'Filter URL, method or status...'**
  String get filterNetwork;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @failures.
  ///
  /// In en, this message translates to:
  /// **'Failures'**
  String get failures;

  /// No description provided for @averageLatency.
  ///
  /// In en, this message translates to:
  /// **'Avg Latency'**
  String get averageLatency;

  /// No description provided for @backToList.
  ///
  /// In en, this message translates to:
  /// **'Back to transaction list'**
  String get backToList;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @headers.
  ///
  /// In en, this message translates to:
  /// **'Headers'**
  String get headers;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @response.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get response;

  /// No description provided for @copyCurl.
  ///
  /// In en, this message translates to:
  /// **'Copy cURL'**
  String get copyCurl;

  /// No description provided for @confirmReplay.
  ///
  /// In en, this message translates to:
  /// **'Send {method} {path} again? This will send a real request and may repeat changes on the server.'**
  String confirmReplay(String method, String path);

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @replaying.
  ///
  /// In en, this message translates to:
  /// **'Replaying...'**
  String get replaying;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @requestBody.
  ///
  /// In en, this message translates to:
  /// **'Request Body'**
  String get requestBody;

  /// No description provided for @noRequestBody.
  ///
  /// In en, this message translates to:
  /// **'No request body'**
  String get noRequestBody;

  /// No description provided for @responseBody.
  ///
  /// In en, this message translates to:
  /// **'Response Body'**
  String get responseBody;

  /// No description provided for @noResponseBody.
  ///
  /// In en, this message translates to:
  /// **'No response body'**
  String get noResponseBody;

  /// No description provided for @timing.
  ///
  /// In en, this message translates to:
  /// **'Timing and size'**
  String get timing;

  /// No description provided for @inFlight.
  ///
  /// In en, this message translates to:
  /// **'In flight'**
  String get inFlight;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @finishedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get finishedAt;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @statusDetails.
  ///
  /// In en, this message translates to:
  /// **'Status & Details'**
  String get statusDetails;

  /// No description provided for @copyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get copyUrl;

  /// No description provided for @urlCopied.
  ///
  /// In en, this message translates to:
  /// **'URL copied'**
  String get urlCopied;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @statusCode.
  ///
  /// In en, this message translates to:
  /// **'Status Code'**
  String get statusCode;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get path;

  /// No description provided for @queryParameters.
  ///
  /// In en, this message translates to:
  /// **'Query Parameters ({count})'**
  String queryParameters(int count);

  /// No description provided for @noQuery.
  ///
  /// In en, this message translates to:
  /// **'No query parameters'**
  String get noQuery;

  /// No description provided for @requestHeaders.
  ///
  /// In en, this message translates to:
  /// **'Request Headers'**
  String get requestHeaders;

  /// No description provided for @requestHeadersCopied.
  ///
  /// In en, this message translates to:
  /// **'Request headers copied'**
  String get requestHeadersCopied;

  /// No description provided for @headerCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied header {name}'**
  String headerCopied(String name);

  /// No description provided for @responseHeaders.
  ///
  /// In en, this message translates to:
  /// **'Response Headers'**
  String get responseHeaders;

  /// No description provided for @responseHeadersCopied.
  ///
  /// In en, this message translates to:
  /// **'Response headers copied'**
  String get responseHeadersCopied;

  /// No description provided for @textFormat.
  ///
  /// In en, this message translates to:
  /// **'TEXT'**
  String get textFormat;

  /// No description provided for @copyRaw.
  ///
  /// In en, this message translates to:
  /// **'Copy Raw'**
  String get copyRaw;

  /// No description provided for @rawCopied.
  ///
  /// In en, this message translates to:
  /// **'Raw payload copied'**
  String get rawCopied;

  /// No description provided for @searchJson.
  ///
  /// In en, this message translates to:
  /// **'Search keys or values…'**
  String get searchJson;

  /// No description provided for @previousJsonMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get previousJsonMatch;

  /// No description provided for @nextJsonMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get nextJsonMatch;

  /// No description provided for @noJsonMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noJsonMatches;

  /// No description provided for @expandAllJson.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get expandAllJson;

  /// No description provided for @collapseAllJson.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get collapseAllJson;

  /// No description provided for @copyJsonKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get copyJsonKey;

  /// No description provided for @copyJsonPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyJsonPath;

  /// No description provided for @jsonKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Key copied'**
  String get jsonKeyCopied;

  /// No description provided for @jsonPathCopied.
  ///
  /// In en, this message translates to:
  /// **'Path copied'**
  String get jsonPathCopied;

  /// No description provided for @jsonCopyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cannot copy this value as JSON. Use Copy Raw.'**
  String get jsonCopyUnavailable;

  /// No description provided for @noNetworkMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching requests'**
  String get noNetworkMatches;

  /// No description provided for @emptyNetwork.
  ///
  /// In en, this message translates to:
  /// **'No HTTP traffic yet'**
  String get emptyNetwork;

  /// No description provided for @adjustNetwork.
  ///
  /// In en, this message translates to:
  /// **'Adjust the status filter tab or search query.'**
  String get adjustNetwork;

  /// No description provided for @networkHelp.
  ///
  /// In en, this message translates to:
  /// **'Make a request with HttpClient or your connected Dio client.'**
  String get networkHelp;

  /// No description provided for @liveFps.
  ///
  /// In en, this message translates to:
  /// **'Live FPS'**
  String get liveFps;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Recording paused'**
  String get paused;

  /// No description provided for @samples.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sample} other{{count} samples}}'**
  String samples(int count);

  /// No description provided for @uiThread.
  ///
  /// In en, this message translates to:
  /// **'UI Thread'**
  String get uiThread;

  /// No description provided for @maxMs.
  ///
  /// In en, this message translates to:
  /// **'Max {value} ms'**
  String maxMs(String value);

  /// No description provided for @rasterThread.
  ///
  /// In en, this message translates to:
  /// **'Raster Thread'**
  String get rasterThread;

  /// No description provided for @memoryRss.
  ///
  /// In en, this message translates to:
  /// **'Memory RSS'**
  String get memoryRss;

  /// No description provided for @jankCount.
  ///
  /// In en, this message translates to:
  /// **'Jank: {count}'**
  String jankCount(int count);

  /// No description provided for @frameTimes.
  ///
  /// In en, this message translates to:
  /// **'Frame-Time Sparkline'**
  String get frameTimes;

  /// No description provided for @raster.
  ///
  /// In en, this message translates to:
  /// **'Raster'**
  String get raster;

  /// No description provided for @jank.
  ///
  /// In en, this message translates to:
  /// **'Jank'**
  String get jank;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @framesPaused.
  ///
  /// In en, this message translates to:
  /// **'Frame recording paused'**
  String get framesPaused;

  /// No description provided for @framesResumed.
  ///
  /// In en, this message translates to:
  /// **'Frame recording resumed'**
  String get framesResumed;

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @sampled.
  ///
  /// In en, this message translates to:
  /// **'Memory sampled: {value} MB'**
  String sampled(String value);

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @statsReset.
  ///
  /// In en, this message translates to:
  /// **'Performance stats reset'**
  String get statsReset;

  /// No description provided for @performanceOverlay.
  ///
  /// In en, this message translates to:
  /// **'Performance Overlay'**
  String get performanceOverlay;

  /// No description provided for @showGraphs.
  ///
  /// In en, this message translates to:
  /// **'Show Flutter native GPU & UI frame graphs'**
  String get showGraphs;

  /// No description provided for @waitingFrames.
  ///
  /// In en, this message translates to:
  /// **'Waiting for frame timings...'**
  String get waitingFrames;

  /// No description provided for @memoryStore.
  ///
  /// In en, this message translates to:
  /// **'Memory Store'**
  String get memoryStore;

  /// No description provided for @duplicateKey.
  ///
  /// In en, this message translates to:
  /// **'That key already exists. Edit it directly.'**
  String get duplicateKey;

  /// No description provided for @emptyKey.
  ///
  /// In en, this message translates to:
  /// **'Key cannot be empty.'**
  String get emptyKey;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Invalid {type} value.'**
  String invalidValue(String type);

  /// No description provided for @savedKey.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{key}\"'**
  String savedKey(String key);

  /// No description provided for @deletedKey.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{key}\"'**
  String deletedKey(String key);

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String deleteFailed(String error);

  /// No description provided for @clearedStore.
  ///
  /// In en, this message translates to:
  /// **'Cleared {name}'**
  String clearedStore(String name);

  /// No description provided for @clearFailed.
  ///
  /// In en, this message translates to:
  /// **'Clear failed: {error}'**
  String clearFailed(String error);

  /// No description provided for @sandbox.
  ///
  /// In en, this message translates to:
  /// **'Sandbox Files'**
  String get sandbox;

  /// No description provided for @filterStorage.
  ///
  /// In en, this message translates to:
  /// **'Filter keys or values...'**
  String get filterStorage;

  /// No description provided for @addKey.
  ///
  /// In en, this message translates to:
  /// **'Add Key'**
  String get addKey;

  /// No description provided for @refreshEntries.
  ///
  /// In en, this message translates to:
  /// **'Refresh entries'**
  String get refreshEntries;

  /// No description provided for @confirmClear.
  ///
  /// In en, this message translates to:
  /// **'Delete all entries in {name}? This also removes entries outside the current filter.'**
  String confirmClear(String name);

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAll;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @loadingEntries.
  ///
  /// In en, this message translates to:
  /// **'Loading entries...'**
  String get loadingEntries;

  /// No description provided for @emptyStore.
  ///
  /// In en, this message translates to:
  /// **'No keys stored in {name}.'**
  String emptyStore(String name);

  /// No description provided for @noKeyMatches.
  ///
  /// In en, this message translates to:
  /// **'No keys match \"{query}\".'**
  String noKeyMatches(String query);

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add Entry'**
  String get addEntry;

  /// No description provided for @editKey.
  ///
  /// In en, this message translates to:
  /// **'Edit \"{key}\"'**
  String editKey(String key);

  /// No description provided for @keyName.
  ///
  /// In en, this message translates to:
  /// **'Key name'**
  String get keyName;

  /// No description provided for @stringValue.
  ///
  /// In en, this message translates to:
  /// **'String value'**
  String get stringValue;

  /// No description provided for @integerValue.
  ///
  /// In en, this message translates to:
  /// **'Integer (e.g. 42)'**
  String get integerValue;

  /// No description provided for @decimalValue.
  ///
  /// In en, this message translates to:
  /// **'Double (e.g. 3.14)'**
  String get decimalValue;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @copyValue.
  ///
  /// In en, this message translates to:
  /// **'Copy value'**
  String get copyValue;

  /// No description provided for @copiedKey.
  ///
  /// In en, this message translates to:
  /// **'Copied \"{key}\"'**
  String copiedKey(String key);

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{key}\" from {name}?'**
  String confirmDelete(String key, String name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteKey.
  ///
  /// In en, this message translates to:
  /// **'Delete key'**
  String get deleteKey;

  /// No description provided for @noWebSandbox.
  ///
  /// In en, this message translates to:
  /// **'Sandbox file browsing is unavailable on Web.'**
  String get noWebSandbox;

  /// No description provided for @sandboxCount.
  ///
  /// In en, this message translates to:
  /// **'Top-level sandbox entries ({count}/{limit})'**
  String sandboxCount(int count, int limit);

  /// No description provided for @refreshFiles.
  ///
  /// In en, this message translates to:
  /// **'Refresh files'**
  String get refreshFiles;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning sandbox directories...'**
  String get scanning;

  /// No description provided for @emptySandbox.
  ///
  /// In en, this message translates to:
  /// **'No sandbox files found.'**
  String get emptySandbox;

  /// No description provided for @directory.
  ///
  /// In en, this message translates to:
  /// **'DIR'**
  String get directory;

  /// No description provided for @visualSettings.
  ///
  /// In en, this message translates to:
  /// **'Visual & Animation Toggles'**
  String get visualSettings;

  /// No description provided for @touchIndicators.
  ///
  /// In en, this message translates to:
  /// **'Touch Indicators'**
  String get touchIndicators;

  /// No description provided for @touchHelp.
  ///
  /// In en, this message translates to:
  /// **'Show live pointer rings & coordinates'**
  String get touchHelp;

  /// No description provided for @boundsHelp.
  ///
  /// In en, this message translates to:
  /// **'Paint Flutter widget layout boxes'**
  String get boundsHelp;

  /// No description provided for @repaint.
  ///
  /// In en, this message translates to:
  /// **'Repaint Rainbow'**
  String get repaint;

  /// No description provided for @repaintHelp.
  ///
  /// In en, this message translates to:
  /// **'Rotate border hue on each layer repaint'**
  String get repaintHelp;

  /// No description provided for @nativeOverlay.
  ///
  /// In en, this message translates to:
  /// **'Native Perf Overlay'**
  String get nativeOverlay;

  /// No description provided for @overlayHelp.
  ///
  /// In en, this message translates to:
  /// **'Overlay GPU & UI rasterizer bars'**
  String get overlayHelp;

  /// No description provided for @slowAnimations.
  ///
  /// In en, this message translates to:
  /// **'Slow Animations'**
  String get slowAnimations;

  /// No description provided for @textScale.
  ///
  /// In en, this message translates to:
  /// **'Host Text Scale'**
  String get textScale;

  /// No description provided for @hostDefault.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get hostDefault;

  /// No description provided for @hostBrightness.
  ///
  /// In en, this message translates to:
  /// **'Host Brightness'**
  String get hostBrightness;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @dockTheme.
  ///
  /// In en, this message translates to:
  /// **'Debug Dock theme'**
  String get dockTheme;

  /// No description provided for @resetFlags.
  ///
  /// In en, this message translates to:
  /// **'Reset All Flags'**
  String get resetFlags;

  /// No description provided for @flagsReset.
  ///
  /// In en, this message translates to:
  /// **'All runtime flags reset'**
  String get flagsReset;

  /// No description provided for @environments.
  ///
  /// In en, this message translates to:
  /// **'Environment Switcher'**
  String get environments;

  /// No description provided for @deviceMetrics.
  ///
  /// In en, this message translates to:
  /// **'Device & Display Metrics'**
  String get deviceMetrics;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @run.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get run;

  /// No description provided for @browser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get browser;

  /// No description provided for @os.
  ///
  /// In en, this message translates to:
  /// **'OS'**
  String get os;

  /// No description provided for @osVersion.
  ///
  /// In en, this message translates to:
  /// **'OS Version'**
  String get osVersion;

  /// No description provided for @dartVersion.
  ///
  /// In en, this message translates to:
  /// **'Dart Version'**
  String get dartVersion;

  /// No description provided for @logicalSize.
  ///
  /// In en, this message translates to:
  /// **'Logical Size'**
  String get logicalSize;

  /// No description provided for @physicalSize.
  ///
  /// In en, this message translates to:
  /// **'Physical Size'**
  String get physicalSize;

  /// No description provided for @pixelRatio.
  ///
  /// In en, this message translates to:
  /// **'Pixel Ratio (DPR)'**
  String get pixelRatio;

  /// No description provided for @refreshRate.
  ///
  /// In en, this message translates to:
  /// **'Refresh Rate'**
  String get refreshRate;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @viewPadding.
  ///
  /// In en, this message translates to:
  /// **'View Padding'**
  String get viewPadding;

  /// No description provided for @viewInsets.
  ///
  /// In en, this message translates to:
  /// **'View Insets'**
  String get viewInsets;

  /// No description provided for @leftAxis.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get leftAxis;

  /// No description provided for @rightAxis.
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get rightAxis;

  /// No description provided for @topAxis.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get topAxis;

  /// No description provided for @bottomAxis.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get bottomAxis;

  /// No description provided for @gridOff.
  ///
  /// In en, this message translates to:
  /// **'Grid: Off'**
  String get gridOff;

  /// No description provided for @gridSize.
  ///
  /// In en, this message translates to:
  /// **'Grid: {step}px'**
  String gridSize(int step);

  /// No description provided for @snapped.
  ///
  /// In en, this message translates to:
  /// **'Snap: {name}'**
  String snapped(String name);

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move card to bottom'**
  String get moveDown;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move card to top'**
  String get moveUp;

  /// No description provided for @closeRuler.
  ///
  /// In en, this message translates to:
  /// **'Close Align Ruler'**
  String get closeRuler;

  /// No description provided for @snap.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get snap;

  /// No description provided for @safeArea.
  ///
  /// In en, this message translates to:
  /// **'SafeArea'**
  String get safeArea;

  /// No description provided for @topPadding.
  ///
  /// In en, this message translates to:
  /// **'Top {value}'**
  String topPadding(String value);

  /// No description provided for @bottomPadding.
  ///
  /// In en, this message translates to:
  /// **'Bottom {value}'**
  String bottomPadding(String value);

  /// No description provided for @hostNotReady.
  ///
  /// In en, this message translates to:
  /// **'Host boundary not ready yet.'**
  String get hostNotReady;

  /// No description provided for @hostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Host boundary unavailable.'**
  String get hostUnavailable;

  /// No description provided for @bufferUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to read pixel buffer.'**
  String get bufferUnavailable;

  /// No description provided for @frameCaptured.
  ///
  /// In en, this message translates to:
  /// **'Captured {width}×{height} frame'**
  String frameCaptured(int width, int height);

  /// No description provided for @captureFailed.
  ///
  /// In en, this message translates to:
  /// **'Frame capture failed. Tap Refresh to retry.'**
  String get captureFailed;

  /// No description provided for @capturing.
  ///
  /// In en, this message translates to:
  /// **'Capturing...'**
  String get capturing;

  /// No description provided for @pickColor.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag to sample'**
  String get pickColor;

  /// No description provided for @luminance.
  ///
  /// In en, this message translates to:
  /// **'Lum {percent}% · {tone}'**
  String luminance(int percent, String tone);

  /// No description provided for @closeLoupe.
  ///
  /// In en, this message translates to:
  /// **'Close Color Loupe'**
  String get closeLoupe;

  /// No description provided for @copyHex.
  ///
  /// In en, this message translates to:
  /// **'Copy HEX'**
  String get copyHex;

  /// No description provided for @copyColor.
  ///
  /// In en, this message translates to:
  /// **'Copy Color(...)'**
  String get copyColor;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @refCleared.
  ///
  /// In en, this message translates to:
  /// **'Reference A cleared'**
  String get refCleared;

  /// No description provided for @pinnedRef.
  ///
  /// In en, this message translates to:
  /// **'Pinned {name} as Ref A'**
  String pinnedRef(String name);

  /// No description provided for @tapWidget.
  ///
  /// In en, this message translates to:
  /// **'Tap host widget'**
  String get tapWidget;

  /// No description provided for @refName.
  ///
  /// In en, this message translates to:
  /// **'Ref: {name}'**
  String refName(String name);

  /// No description provided for @referenceA.
  ///
  /// In en, this message translates to:
  /// **'REF A'**
  String get referenceA;

  /// No description provided for @closeInspector.
  ///
  /// In en, this message translates to:
  /// **'Close Widget Inspector'**
  String get closeInspector;

  /// No description provided for @inspectHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag across the app to inspect layout bounds & spacing.'**
  String get inspectHelp;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'SIZE'**
  String get size;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'ORIGIN'**
  String get origin;

  /// No description provided for @render.
  ///
  /// In en, this message translates to:
  /// **'RENDER'**
  String get render;

  /// No description provided for @clearRef.
  ///
  /// In en, this message translates to:
  /// **'Clear Ref'**
  String get clearRef;

  /// No description provided for @pinRef.
  ///
  /// In en, this message translates to:
  /// **'Pin Ref'**
  String get pinRef;

  /// No description provided for @copyType.
  ///
  /// In en, this message translates to:
  /// **'Copy Type'**
  String get copyType;

  /// No description provided for @chainProps.
  ///
  /// In en, this message translates to:
  /// **'Build Chain & Props'**
  String get chainProps;

  /// No description provided for @filterAncestors.
  ///
  /// In en, this message translates to:
  /// **'Filter ancestor chain ({count})...'**
  String filterAncestors(int count);

  /// No description provided for @noAncestors.
  ///
  /// In en, this message translates to:
  /// **'No matching elements in ancestor chain.'**
  String get noAncestors;

  /// No description provided for @renderProps.
  ///
  /// In en, this message translates to:
  /// **'Render Props'**
  String get renderProps;

  /// No description provided for @noProps.
  ///
  /// In en, this message translates to:
  /// **'No diagnostic render properties exposed.'**
  String get noProps;

  /// No description provided for @property.
  ///
  /// In en, this message translates to:
  /// **'property'**
  String get property;

  /// No description provided for @copySubtree.
  ///
  /// In en, this message translates to:
  /// **'Copy widget subtree'**
  String get copySubtree;

  /// No description provided for @stateInspector.
  ///
  /// In en, this message translates to:
  /// **'State Inspector'**
  String get stateInspector;

  /// No description provided for @stateInspectorHint.
  ///
  /// In en, this message translates to:
  /// **'Bloc, Cubit and Riverpod'**
  String get stateInspectorHint;

  /// No description provided for @stateSearch.
  ///
  /// In en, this message translates to:
  /// **'Search instances, events or types…'**
  String get stateSearch;

  /// No description provided for @stateCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get stateCreated;

  /// No description provided for @stateChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get stateChanged;

  /// No description provided for @stateEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get stateEvent;

  /// No description provided for @stateDisposed.
  ///
  /// In en, this message translates to:
  /// **'Disposed'**
  String get stateDisposed;

  /// No description provided for @stateEmpty.
  ///
  /// In en, this message translates to:
  /// **'No state changes yet'**
  String get stateEmpty;

  /// No description provided for @stateConnect.
  ///
  /// In en, this message translates to:
  /// **'Add a Bloc or Riverpod observer, then interact with your app.'**
  String get stateConnect;

  /// No description provided for @stateNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching activity'**
  String get stateNoResults;

  /// No description provided for @stateTimeline.
  ///
  /// In en, this message translates to:
  /// **'Back to timeline'**
  String get stateTimeline;

  /// No description provided for @stateInstance.
  ///
  /// In en, this message translates to:
  /// **'Only this instance'**
  String get stateInstance;

  /// No description provided for @stateBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get stateBefore;

  /// No description provided for @stateAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get stateAfter;

  /// No description provided for @stateDiff.
  ///
  /// In en, this message translates to:
  /// **'Field changes'**
  String get stateDiff;

  /// No description provided for @stateChangedOnly.
  ///
  /// In en, this message translates to:
  /// **'Changes only'**
  String get stateChangedOnly;

  /// No description provided for @stateNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes in the captured fields.'**
  String get stateNoChanges;

  /// No description provided for @stateMetadata.
  ///
  /// In en, this message translates to:
  /// **'Only types recorded. Select fields with StateCollector(snapshot: …) to compare values.'**
  String get stateMetadata;

  /// No description provided for @statePartial.
  ///
  /// In en, this message translates to:
  /// **'Preview limited. Some fields or values were omitted.'**
  String get statePartial;

  /// No description provided for @stateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not capture the selected fields.'**
  String get stateFailed;

  /// No description provided for @stateNoBefore.
  ///
  /// In en, this message translates to:
  /// **'No reliable earlier snapshot is available.'**
  String get stateNoBefore;

  /// No description provided for @stateCleared.
  ///
  /// In en, this message translates to:
  /// **'State history cleared'**
  String get stateCleared;

  /// No description provided for @stateCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy record'**
  String get stateCopy;

  /// No description provided for @stateCopied.
  ///
  /// In en, this message translates to:
  /// **'Record copied'**
  String get stateCopied;
}

class _DockLocalizationsDelegate
    extends LocalizationsDelegate<DockLocalizations> {
  const _DockLocalizationsDelegate();

  @override
  Future<DockLocalizations> load(Locale locale) {
    return SynchronousFuture<DockLocalizations>(
      lookupDockLocalizations(locale),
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
  bool shouldReload(_DockLocalizationsDelegate old) => false;
}

DockLocalizations lookupDockLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return DockLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return DockLocalizationsDe();
    case 'en':
      return DockLocalizationsEn();
    case 'es':
      return DockLocalizationsEs();
    case 'fr':
      return DockLocalizationsFr();
    case 'ja':
      return DockLocalizationsJa();
    case 'ko':
      return DockLocalizationsKo();
    case 'pt':
      return DockLocalizationsPt();
    case 'zh':
      return DockLocalizationsZh();
  }

  throw FlutterError(
    'DockLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
