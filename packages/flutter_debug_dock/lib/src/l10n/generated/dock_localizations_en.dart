// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DockLocalizationsEn extends DockLocalizations {
  DockLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get backToTools => 'Back to tools';

  @override
  String get unpinTool => 'Unpin tool';

  @override
  String get pinTool => 'Pin tool';

  @override
  String unpinNamed(String name) {
    return 'Unpin $name';
  }

  @override
  String pinNamed(String name) {
    return 'Pin $name';
  }

  @override
  String get closeDock => 'Close Debug Dock';

  @override
  String get openDock => 'Open Debug Dock';

  @override
  String get expandDock => 'Expand Debug Dock';

  @override
  String get collapseDock => 'Collapse Debug Dock';

  @override
  String get toggleTheme => 'Toggle Debug Dock theme';

  @override
  String hudStatus(int fps, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread errors',
      one: '1 unread error',
    );
    return '$fps FPS, $_temp0';
  }

  @override
  String get search => 'Search...';

  @override
  String get searchTools => 'Search tools, keywords, or quick actions...';

  @override
  String get all => 'All';

  @override
  String get inspect => 'Inspect';

  @override
  String get network => 'Network';

  @override
  String get logs => 'Logs';

  @override
  String get perf => 'Perf';

  @override
  String get system => 'System';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get emptyCategory => 'No tools registered in this category.';

  @override
  String noTools(String query) {
    return 'No tools or actions match \"$query\".';
  }

  @override
  String actionFailed(String name, String error) {
    return 'Action \"$name\" failed: $error';
  }

  @override
  String get layoutBounds => 'Layout Bounds';

  @override
  String get slowTwice => 'Slow 2x';

  @override
  String get touchDots => 'Touch Dots';

  @override
  String get action => 'Action';

  @override
  String get dock => 'Dock';

  @override
  String get exit => 'Exit';

  @override
  String switchedEnvironment(String name) {
    return 'Switched environment to $name';
  }

  @override
  String get console => 'Console';

  @override
  String get consoleHint => 'Logs and exceptions';

  @override
  String get networkHint => 'HTTP, JSON and cURL';

  @override
  String get performance => 'Performance';

  @override
  String get performanceHint => 'Frame times and memory';

  @override
  String get inspector => 'Widget Inspector';

  @override
  String get inspectorHint => 'Bounds and spacing';

  @override
  String get loupe => 'Color Loupe';

  @override
  String get loupeHint => 'Pick a screen color';

  @override
  String get ruler => 'Align Ruler';

  @override
  String get rulerHint => 'Guides and grid';

  @override
  String get channels => 'Channels';

  @override
  String get channelsHint => 'Platform calls';

  @override
  String get systemEnv => 'System & Env';

  @override
  String get systemEnvHint => 'Device and display';

  @override
  String get storage => 'Storage';

  @override
  String get storageHint => 'Key values and files';

  @override
  String get cancel => 'Cancel';

  @override
  String get copy => 'Copy';

  @override
  String get clear => 'Clear';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String copied(String name) {
    return 'Copied $name';
  }

  @override
  String get valueCopied => 'Value copied to clipboard';

  @override
  String get none => 'None';

  @override
  String get dartToNative => 'Dart → Native';

  @override
  String get nativeToDart => 'Native → Dart';

  @override
  String get errors => 'Errors';

  @override
  String get channelCleared => 'Channel logs cleared';

  @override
  String get filterChannels => 'Filter by channel or method...';

  @override
  String get channelFailed => 'Channel invocation failed';

  @override
  String get copiedError => 'Error message copied';

  @override
  String get arguments => 'Arguments';

  @override
  String get noArguments => 'No arguments';

  @override
  String get argumentsCopied => 'Arguments copied';

  @override
  String get result => 'Result';

  @override
  String get resultCopied => 'Result copied';

  @override
  String get noChannelMatches => 'No matching channel calls';

  @override
  String get adjustChannels =>
      'Try adjusting the direction filter or search text.';

  @override
  String get emptyChannels => 'No platform channel messages yet';

  @override
  String get captureChannels =>
      'Capture MethodChannel & BinaryMessenger calls using either approach:';

  @override
  String get traceChannel => '1. Trace individual MethodChannel calls';

  @override
  String get traceCopied => 'traceInvoke snippet copied';

  @override
  String get traceAll =>
      '2. Auto-capture all BinaryMessenger traffic at startup';

  @override
  String get bindingCopied => 'DebugKitWidgetsBinding snippet copied';

  @override
  String get debugLevel => 'Debug';

  @override
  String get infoLevel => 'Info';

  @override
  String get warnLevel => 'Warn';

  @override
  String get errorLevel => 'Error';

  @override
  String get fatalLevel => 'Fatal';

  @override
  String get logCopied => 'Log entry copied';

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count logs',
      one: 'Copied 1 log',
    );
    return '$_temp0';
  }

  @override
  String get consoleCleared => 'Console logs cleared';

  @override
  String get regexFilter => 'Filter logs with RegExp...';

  @override
  String get filterLogs => 'Filter logs, tags or stack traces...';

  @override
  String logCount(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total logs',
      one: '1 log',
    );
    return '$count of $_temp0';
  }

  @override
  String get autoScroll => 'Auto-scroll';

  @override
  String get toggleRegex => 'Toggle regular expression search';

  @override
  String invalidRegex(String message) {
    return 'Invalid regex: $message';
  }

  @override
  String get hideStack => 'Hide stack trace';

  @override
  String get stack => 'Stack trace';

  @override
  String get regexError => 'Invalid regular expression';

  @override
  String get fixRegex =>
      'Fix the regex pattern or turn off .* mode to view logs.';

  @override
  String get noLogMatches => 'No matching logs';

  @override
  String get adjustLogs => 'Try adjusting the severity chip or search query.';

  @override
  String get emptyConsole => 'Console is empty';

  @override
  String get consoleHelp =>
      'debugPrint(), FlutterError.onError, and uncaught platform errors appear here automatically.';

  @override
  String replayed(String method, String path) {
    return 'Replayed $method $path';
  }

  @override
  String get replayFailed => 'Replay failed. Check the new network entry.';

  @override
  String get networkCleared => 'Network history cleared';

  @override
  String get curlCopied => 'cURL command copied';

  @override
  String get pending => 'Pending';

  @override
  String get failed => 'Failed';

  @override
  String get filterNetwork => 'Filter URL, method or status...';

  @override
  String get requests => 'Requests';

  @override
  String get failures => 'Failures';

  @override
  String get averageLatency => 'Avg Latency';

  @override
  String get backToList => 'Back to transaction list';

  @override
  String get overview => 'Overview';

  @override
  String get headers => 'Headers';

  @override
  String get request => 'Request';

  @override
  String get response => 'Response';

  @override
  String get copyCurl => 'Copy cURL';

  @override
  String confirmReplay(String method, String path) {
    return 'Send $method $path again? This will send a real request and may repeat changes on the server.';
  }

  @override
  String get sendAgain => 'Send again';

  @override
  String get replaying => 'Replaying...';

  @override
  String get replay => 'Replay';

  @override
  String get requestBody => 'Request Body';

  @override
  String get noRequestBody => 'No request body';

  @override
  String get responseBody => 'Response Body';

  @override
  String get noResponseBody => 'No response body';

  @override
  String get timing => 'Timing and size';

  @override
  String get inFlight => 'In flight';

  @override
  String get started => 'Started';

  @override
  String get finishedAt => 'Completed';

  @override
  String get completed => 'Completed';

  @override
  String get statusDetails => 'Status & Details';

  @override
  String get copyUrl => 'Copy URL';

  @override
  String get urlCopied => 'URL copied';

  @override
  String get state => 'State';

  @override
  String get statusCode => 'Status Code';

  @override
  String get host => 'Host';

  @override
  String get path => 'Path';

  @override
  String queryParameters(int count) {
    return 'Query Parameters ($count)';
  }

  @override
  String get noQuery => 'No query parameters';

  @override
  String get requestHeaders => 'Request Headers';

  @override
  String get requestHeadersCopied => 'Request headers copied';

  @override
  String headerCopied(String name) {
    return 'Copied header $name';
  }

  @override
  String get responseHeaders => 'Response Headers';

  @override
  String get responseHeadersCopied => 'Response headers copied';

  @override
  String get textFormat => 'TEXT';

  @override
  String get copyRaw => 'Copy Raw';

  @override
  String get rawCopied => 'Raw payload copied';

  @override
  String get searchJson => 'Search keys or values…';

  @override
  String get previousJsonMatch => 'Previous match';

  @override
  String get nextJsonMatch => 'Next match';

  @override
  String get noJsonMatches => 'No matches';

  @override
  String get expandAllJson => 'Expand all';

  @override
  String get collapseAllJson => 'Collapse all';

  @override
  String get copyJsonKey => 'Copy key';

  @override
  String get copyJsonPath => 'Copy path';

  @override
  String get jsonKeyCopied => 'Key copied';

  @override
  String get jsonPathCopied => 'Path copied';

  @override
  String get jsonCopyUnavailable =>
      'Cannot copy this value as JSON. Use Copy Raw.';

  @override
  String get noNetworkMatches => 'No matching requests';

  @override
  String get emptyNetwork => 'No HTTP traffic yet';

  @override
  String get adjustNetwork => 'Adjust the status filter tab or search query.';

  @override
  String get networkHelp =>
      'Make a request with HttpClient or your connected Dio client.';

  @override
  String get liveFps => 'Live FPS';

  @override
  String get paused => 'Recording paused';

  @override
  String samples(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samples',
      one: '1 sample',
    );
    return '$_temp0';
  }

  @override
  String get uiThread => 'UI Thread';

  @override
  String maxMs(String value) {
    return 'Max $value ms';
  }

  @override
  String get rasterThread => 'Raster Thread';

  @override
  String get memoryRss => 'Memory RSS';

  @override
  String jankCount(int count) {
    return 'Jank: $count';
  }

  @override
  String get frameTimes => 'Frame-Time Sparkline';

  @override
  String get raster => 'Raster';

  @override
  String get jank => 'Jank';

  @override
  String get resume => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String get framesPaused => 'Frame recording paused';

  @override
  String get framesResumed => 'Frame recording resumed';

  @override
  String get memory => 'Memory';

  @override
  String sampled(String value) {
    return 'Memory sampled: $value MB';
  }

  @override
  String get reset => 'Reset';

  @override
  String get statsReset => 'Performance stats reset';

  @override
  String get performanceOverlay => 'Performance Overlay';

  @override
  String get showGraphs => 'Show Flutter native GPU & UI frame graphs';

  @override
  String get waitingFrames => 'Waiting for frame timings...';

  @override
  String get memoryStore => 'Memory Store';

  @override
  String get duplicateKey => 'That key already exists. Edit it directly.';

  @override
  String get emptyKey => 'Key cannot be empty.';

  @override
  String invalidValue(String type) {
    return 'Invalid $type value.';
  }

  @override
  String savedKey(String key) {
    return 'Saved \"$key\"';
  }

  @override
  String deletedKey(String key) {
    return 'Deleted \"$key\"';
  }

  @override
  String deleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String clearedStore(String name) {
    return 'Cleared $name';
  }

  @override
  String clearFailed(String error) {
    return 'Clear failed: $error';
  }

  @override
  String get sandbox => 'Sandbox Files';

  @override
  String get filterStorage => 'Filter keys or values...';

  @override
  String get addKey => 'Add Key';

  @override
  String get refreshEntries => 'Refresh entries';

  @override
  String confirmClear(String name) {
    return 'Delete all entries in $name? This also removes entries outside the current filter.';
  }

  @override
  String get deleteAll => 'Delete all';

  @override
  String get clearAll => 'Clear All';

  @override
  String get loadingEntries => 'Loading entries...';

  @override
  String emptyStore(String name) {
    return 'No keys stored in $name.';
  }

  @override
  String noKeyMatches(String query) {
    return 'No keys match \"$query\".';
  }

  @override
  String get addEntry => 'Add Entry';

  @override
  String editKey(String key) {
    return 'Edit \"$key\"';
  }

  @override
  String get keyName => 'Key name';

  @override
  String get stringValue => 'String value';

  @override
  String get integerValue => 'Integer (e.g. 42)';

  @override
  String get decimalValue => 'Double (e.g. 3.14)';

  @override
  String get save => 'Save';

  @override
  String get copyValue => 'Copy value';

  @override
  String copiedKey(String key) {
    return 'Copied \"$key\"';
  }

  @override
  String confirmDelete(String key, String name) {
    return 'Delete \"$key\" from $name?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get deleteKey => 'Delete key';

  @override
  String get noWebSandbox => 'Sandbox file browsing is unavailable on Web.';

  @override
  String sandboxCount(int count, int limit) {
    return 'Top-level sandbox entries ($count/$limit)';
  }

  @override
  String get refreshFiles => 'Refresh files';

  @override
  String get scanning => 'Scanning sandbox directories...';

  @override
  String get emptySandbox => 'No sandbox files found.';

  @override
  String get directory => 'DIR';

  @override
  String get visualSettings => 'Visual & Animation Toggles';

  @override
  String get touchIndicators => 'Touch Indicators';

  @override
  String get touchHelp => 'Show live pointer rings & coordinates';

  @override
  String get boundsHelp => 'Paint Flutter widget layout boxes';

  @override
  String get repaint => 'Repaint Rainbow';

  @override
  String get repaintHelp => 'Rotate border hue on each layer repaint';

  @override
  String get nativeOverlay => 'Native Perf Overlay';

  @override
  String get overlayHelp => 'Overlay GPU & UI rasterizer bars';

  @override
  String get slowAnimations => 'Slow Animations';

  @override
  String get textScale => 'Host Text Scale';

  @override
  String get hostDefault => 'Host';

  @override
  String get hostBrightness => 'Host Brightness';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get dockTheme => 'Debug Dock theme';

  @override
  String get resetFlags => 'Reset All Flags';

  @override
  String get flagsReset => 'All runtime flags reset';

  @override
  String get environments => 'Environment Switcher';

  @override
  String get deviceMetrics => 'Device & Display Metrics';

  @override
  String get active => 'Active';

  @override
  String get run => 'Run';

  @override
  String get browser => 'Browser';

  @override
  String get os => 'OS';

  @override
  String get osVersion => 'OS Version';

  @override
  String get dartVersion => 'Dart Version';

  @override
  String get logicalSize => 'Logical Size';

  @override
  String get physicalSize => 'Physical Size';

  @override
  String get pixelRatio => 'Pixel Ratio (DPR)';

  @override
  String get refreshRate => 'Refresh Rate';

  @override
  String get unknown => 'Unknown';

  @override
  String get viewPadding => 'View Padding';

  @override
  String get viewInsets => 'View Insets';

  @override
  String get leftAxis => 'L';

  @override
  String get rightAxis => 'R';

  @override
  String get topAxis => 'T';

  @override
  String get bottomAxis => 'B';

  @override
  String get gridOff => 'Grid: Off';

  @override
  String gridSize(int step) {
    return 'Grid: ${step}px';
  }

  @override
  String snapped(String name) {
    return 'Snap: $name';
  }

  @override
  String get moveDown => 'Move card to bottom';

  @override
  String get moveUp => 'Move card to top';

  @override
  String get closeRuler => 'Close Align Ruler';

  @override
  String get snap => 'Snap';

  @override
  String get safeArea => 'SafeArea';

  @override
  String topPadding(String value) {
    return 'Top $value';
  }

  @override
  String bottomPadding(String value) {
    return 'Bottom $value';
  }

  @override
  String get hostNotReady => 'Host boundary not ready yet.';

  @override
  String get hostUnavailable => 'Host boundary unavailable.';

  @override
  String get bufferUnavailable => 'Unable to read pixel buffer.';

  @override
  String frameCaptured(int width, int height) {
    return 'Captured $width×$height frame';
  }

  @override
  String get captureFailed => 'Frame capture failed. Tap Refresh to retry.';

  @override
  String get capturing => 'Capturing...';

  @override
  String get pickColor => 'Tap or drag to sample';

  @override
  String luminance(int percent, String tone) {
    return 'Lum $percent% · $tone';
  }

  @override
  String get closeLoupe => 'Close Color Loupe';

  @override
  String get copyHex => 'Copy HEX';

  @override
  String get copyColor => 'Copy Color(...)';

  @override
  String get refresh => 'Refresh';

  @override
  String get recent => 'Recent';

  @override
  String get refCleared => 'Reference A cleared';

  @override
  String pinnedRef(String name) {
    return 'Pinned $name as Ref A';
  }

  @override
  String get tapWidget => 'Tap host widget';

  @override
  String refName(String name) {
    return 'Ref: $name';
  }

  @override
  String get referenceA => 'REF A';

  @override
  String get closeInspector => 'Close Widget Inspector';

  @override
  String get inspectHelp =>
      'Tap or drag across the app to inspect layout bounds & spacing.';

  @override
  String get size => 'SIZE';

  @override
  String get origin => 'ORIGIN';

  @override
  String get render => 'RENDER';

  @override
  String get clearRef => 'Clear Ref';

  @override
  String get pinRef => 'Pin Ref';

  @override
  String get copyType => 'Copy Type';

  @override
  String get chainProps => 'Build Chain & Props';

  @override
  String filterAncestors(int count) {
    return 'Filter ancestor chain ($count)...';
  }

  @override
  String get noAncestors => 'No matching elements in ancestor chain.';

  @override
  String get renderProps => 'Render Props';

  @override
  String get noProps => 'No diagnostic render properties exposed.';

  @override
  String get property => 'property';

  @override
  String get copySubtree => 'Copy widget subtree';

  @override
  String get stateInspector => 'State Inspector';

  @override
  String get stateInspectorHint => 'Bloc, Cubit and Riverpod';

  @override
  String get stateSearch => 'Search instances, events or types…';

  @override
  String get stateCreated => 'Created';

  @override
  String get stateChanged => 'Changed';

  @override
  String get stateEvent => 'Event';

  @override
  String get stateDisposed => 'Disposed';

  @override
  String get stateEmpty => 'No state changes yet';

  @override
  String get stateConnect =>
      'Add a Bloc or Riverpod observer, then interact with your app.';

  @override
  String get stateNoResults => 'No matching activity';

  @override
  String get stateTimeline => 'Back to timeline';

  @override
  String get stateInstance => 'Only this instance';

  @override
  String get stateBefore => 'Before';

  @override
  String get stateAfter => 'After';

  @override
  String get stateDiff => 'Field changes';

  @override
  String get stateChangedOnly => 'Changes only';

  @override
  String get stateNoChanges => 'No changes in the captured fields.';

  @override
  String get stateMetadata =>
      'Only types recorded. Select fields with StateCollector(snapshot: …) to compare values.';

  @override
  String get statePartial =>
      'Preview limited. Some fields or values were omitted.';

  @override
  String get stateFailed => 'Could not capture the selected fields.';

  @override
  String get stateNoBefore => 'No reliable earlier snapshot is available.';

  @override
  String get stateCleared => 'State history cleared';

  @override
  String get stateCopy => 'Copy record';

  @override
  String get stateCopied => 'Record copied';
}
