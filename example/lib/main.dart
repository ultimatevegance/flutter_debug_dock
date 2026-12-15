import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_bloc/flutter_debug_dock_bloc.dart';
import 'package:flutter_debug_dock_dio/flutter_debug_dock_dio.dart';
import 'package:flutter_debug_dock_riverpod/flutter_debug_dock_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'l10n/generated/demo_localizations.dart';
import 'state_playground.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DebugKitPlaygroundApp());
}

/// Offline showcase for Debug Dock, Dio, Bloc, Cubit and Riverpod.
class DebugKitPlaygroundApp extends StatefulWidget {
  /// Creates the example application.
  const DebugKitPlaygroundApp({super.key, this.controller});

  /// Optional controller override used by automated widget tests.
  final DebugKitController? controller;

  @override
  State<DebugKitPlaygroundApp> createState() => _DebugKitPlaygroundAppState();
}

class _DebugKitPlaygroundAppState extends State<DebugKitPlaygroundApp> {
  late Locale _locale;
  late DemoLocalizations _strings;

  List<DebugEnvOption> get _environments => <DebugEnvOption>[
    DebugEnvOption(
      name: _strings.development,
      baseUrl: 'https://dev.api.example.com',
      description: _strings.developmentHint,
    ),
    DebugEnvOption(
      name: _strings.staging,
      baseUrl: 'https://staging.api.example.com',
      description: _strings.stagingHint,
    ),
    DebugEnvOption(
      name: _strings.production,
      baseUrl: 'https://api.example.com',
      description: _strings.productionHint,
    ),
  ];

  late final DebugKitController _controller;
  late final Dio _dio;
  late final VoidCallback _detachBloc;
  late final DebugKitRiverpodObserver _riverpod;
  late final bool _ownsController;
  late final MapStorageAdapter _prefs;
  late DebugStorageAdapter _prefsStorage;
  late DebugEnvOption _currentEnv;
  String Function(DemoLocalizations) _lastActionSummary = (strings) =>
      strings.intro;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        DebugKitController(
          stateCollector: StateCollector(snapshot: demoSnapshot),
        );
    _detachBloc = DebugKitBlocObserver.install(
      collector: _controller.stateCollector,
      enabled: true,
    );
    _riverpod = DebugKitRiverpodObserver(
      collector: _controller.stateCollector,
      enabled: true,
    );
    _prefs = MapStorageAdapter(
      initialData: <String, Object?>{
        'auth_token': 'sample-token-only',
        'feature_heroui_sheet': true,
        'onboarding_step': 3,
        'user_profile': jsonEncode(<String, Object?>{
          'id': 'usr_42',
          'role': 'staff_engineer',
          'tier': 'pro',
        }),
      },
    );

    _configureLanguage();
    _currentEnv = _environments.first;
    _controller.addListener(_syncLanguage);
    _dio = Dio(
      BaseOptions(
        baseUrl: _currentEnv.baseUrl,
        connectTimeout: const Duration(seconds: 5),
      ),
    );
    _dio.httpClientAdapter = _PlaygroundMockAdapter();
    _dio.interceptors.add(
      DebugKitDioInterceptor(
        // The playground only sends requests to its in-memory adapter.
        enabled: true,
        collector: _controller.networkCollector,
        dio: _dio,
      ),
    );
  }

  // The playground opts in to mirroring the dock. Other hosts keep their own
  // app language and do not need any localization delegates for DebugKit.
  void _configureLanguage() {
    _locale = _controller.locale;
    _strings = lookupDemoLocalizations(_locale);
    _prefsStorage = CallbackStorageAdapter(
      name: _strings.prefs,
      onReadAll: _prefs.readAll,
      onWrite: _prefs.write,
      onDelete: _prefs.delete,
      onClear: _prefs.clear,
    );
  }

  void _syncLanguage() {
    if (_controller.locale == _locale) return;
    setState(() {
      _configureLanguage();
      _currentEnv = _environments.firstWhere(
        (env) => env.baseUrl == _currentEnv.baseUrl,
      );
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_syncLanguage);
    _detachBloc();
    _riverpod.detach();
    _dio.close(force: true);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  Future<void> _sendGetProfile() async {
    try {
      final response = await _dio.get<Map<String, Object?>>('/api/v1/profile');
      if (!mounted) {
        return;
      }
      setState(() {
        _lastActionSummary = (_) =>
            'GET /api/v1/profile -> ${response.statusCode} (${response.data?['handle']})';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(
        () =>
            _lastActionSummary = (strings) =>
                strings.requestError('GET', error.toString()),
      );
    }
  }

  Future<void> _sendPostOrder() async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        '/api/v1/orders',
        data: <String, Object?>{
          'sku': 'DK-PRO-ANNUAL',
          'quantity': 2,
          'coupon': 'HEROUI2026',
        },
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _lastActionSummary = (_) =>
            'POST /api/v1/orders -> ${response.statusCode} (${response.data?['orderId']})';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(
        () =>
            _lastActionSummary = (strings) =>
                strings.requestError('POST', error.toString()),
      );
    }
  }

  Future<void> _sendSlowRequest() async {
    final response = await _dio.get<Map<String, Object?>>('/api/v1/slow');
    if (!mounted) {
      return;
    }
    setState(() {
      _lastActionSummary = (_) => 'GET /api/v1/slow -> ${response.statusCode}';
    });
  }

  Future<void> _sendErrorRequest() async {
    try {
      await _dio.post<Object?>(
        '/api/v1/checkout',
        data: <String, Object?>{'cartId': 'cart_991'},
      );
    } on DioException catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _lastActionSummary = (strings) => strings.captured(
          'POST /api/v1/checkout -> ${err.response?.statusCode ?? 'ERR'}',
        );
      });
    }
  }

  void _emitConsoleLogs() {
    _controller.consoleCollector.log(
      'Cache warm-up completed in 14ms',
      level: LogLevel.debug,
      tag: 'Boot',
    );
    _controller.consoleCollector.log(
      'Active environment: ${_currentEnv.name}',
      level: LogLevel.info,
      tag: 'Config',
    );
    _controller.consoleCollector.log(
      'Disk cache approaching 85% threshold',
      level: LogLevel.warning,
      tag: 'Storage',
    );
    try {
      throw const FormatException(
        'Malformed feature flag payload at key "ab_test"',
      );
    } catch (err, stack) {
      _controller.consoleCollector.log(
        'Failed to parse remote config',
        level: LogLevel.error,
        tag: 'RemoteConfig',
        error: err,
        stackTrace: stack,
      );
    }
    setState(() {
      _lastActionSummary = (strings) => strings.logsEmitted;
    });
  }

  Future<void> _emitChannelEvents() async {
    const channel = MethodChannel('dev.flutter_debug_dock/playground');
    _controller.channelCollector.record(
      channel: channel.name,
      method: 'getDeviceAttestation',
      direction: ChannelDirection.dartToNative,
      arguments: <String, Object?>{'nonce': '91af-220c', 'strict': true},
      result: <String, Object?>{'verified': true, 'osBuild': '26A100'},
      durationMs: 12,
    );
    _controller.channelCollector.record(
      channel: 'dev.flutter_debug_dock/push',
      method: 'onNotificationReceived',
      direction: ChannelDirection.nativeToDart,
      arguments: <String, Object?>{'campaignId': 'spring_release', 'badge': 3},
      durationMs: 4,
    );
    setState(() {
      _lastActionSummary = (strings) => strings.channelsRecorded;
    });
  }

  void _simulateFrameJank() {
    final watch = Stopwatch()..start();
    while (watch.elapsedMilliseconds < 48) {
      // Intentional synchronous work spike for Performance Sparkline testing.
    }
    setState(() {
      _lastActionSummary = (strings) => strings.jankSimulated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DebugKit(
      controller: _controller,
      enabled: true,
      enableHttpOverrides: false,
      environments: _environments,
      initialEnvironment: _currentEnv,
      onEnvironmentChanged: (env) {
        setState(() {
          _currentEnv = env;
          _dio.options.baseUrl = env.baseUrl;
          _lastActionSummary = (strings) => strings.switched(_currentEnv.name);
        });
      },
      storageAdapters: <DebugStorageAdapter>[_prefsStorage],
      quickActions: <DebugQuickAction>[
        DebugQuickAction(
          id: 'seed_traffic',
          title: _strings.sendExamples,
          subtitle: _strings.sendExamplesHint,
          icon: Icons.bolt_rounded,
          onInvoke: (_) async {
            await _sendGetProfile();
            await _sendErrorRequest();
          },
        ),
        DebugQuickAction(
          id: 'emit_error_log',
          title: _strings.sendLog,
          subtitle: _strings.sendLogHint,
          icon: Icons.bug_report_rounded,
          onInvoke: (_) => _emitConsoleLogs(),
        ),
      ],
      child: ProviderScope(
        observers: [_riverpod],
        child: MaterialApp(
          title: _strings.lab,
          locale: _locale,
          supportedLocales: DemoLocalizations.supportedLocales,
          localizationsDelegates: const [
            DemoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF006FEE),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          home: _PlaygroundHomePage(
            statePlayground: StatePlayground(
              dio: _dio,
              controller: _controller,
            ),
            currentEnv: _currentEnv,
            lastActionSummary: _lastActionSummary(_strings),
            onLocaleChanged: _controller.setLocale,
            onGetProfile: _sendGetProfile,
            onPostOrder: _sendPostOrder,
            onSlowRequest: _sendSlowRequest,
            onErrorRequest: _sendErrorRequest,
            onEmitLogs: _emitConsoleLogs,
            onEmitChannels: _emitChannelEvents,
            onSimulateJank: _simulateFrameJank,
            onOpenDebugKit: _controller.openDock,
          ),
        ),
      ),
    );
  }
}

class _PlaygroundHomePage extends StatelessWidget {
  const _PlaygroundHomePage({
    required this.statePlayground,
    required this.currentEnv,
    required this.lastActionSummary,
    required this.onGetProfile,
    required this.onPostOrder,
    required this.onSlowRequest,
    required this.onErrorRequest,
    required this.onEmitLogs,
    required this.onEmitChannels,
    required this.onSimulateJank,
    required this.onOpenDebugKit,
    required this.onLocaleChanged,
  });

  final Widget statePlayground;
  final DebugEnvOption currentEnv;
  final String lastActionSummary;
  final VoidCallback onGetProfile;
  final VoidCallback onPostOrder;
  final VoidCallback onSlowRequest;
  final VoidCallback onErrorRequest;
  final VoidCallback onEmitLogs;
  final VoidCallback onEmitChannels;
  final VoidCallback onSimulateJank;
  final VoidCallback onOpenDebugKit;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = DemoLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(strings.lab)),
        actions: <Widget>[
          PopupMenuButton<Locale>(
            key: const Key('playground_language'),
            icon: const Icon(Icons.language_rounded),
            tooltip: strings.language,
            initialValue: Localizations.localeOf(context),
            onSelected: onLocaleChanged,
            itemBuilder: (context) => [
              for (final locale in DebugKit.supportedLocales)
                PopupMenuItem(
                  value: locale,
                  child: Text(DebugKit.languageName(locale), locale: locale),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              avatar: const Icon(Icons.developer_mode_rounded, size: 16),
              label: Text(strings.open),
              onPressed: onOpenDebugKit,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF006FEE), Color(0xFF7828C8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    strings.environment(currentEnv.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  currentEnv.baseUrl,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lastActionSummary,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _LabSection(
            title: strings.requests,
            subtitle: strings.requestsHint,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: onGetProfile,
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('GET 200 JSON'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: onPostOrder,
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: Text(strings.order),
                  ),
                  OutlinedButton.icon(
                    onPressed: onSlowRequest,
                    icon: const Icon(Icons.hourglass_bottom_rounded, size: 18),
                    label: Text(strings.slow),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    ),
                    onPressed: onErrorRequest,
                    icon: const Icon(Icons.warning_rounded, size: 18),
                    label: Text(strings.postError),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          _LabSection(
            title: strings.diagnostics,
            subtitle: strings.diagnosticsHint,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    onPressed: onEmitLogs,
                    icon: const Icon(Icons.terminal_rounded, size: 18),
                    label: Text(strings.emitLogs),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: onEmitChannels,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: Text(strings.recordCalls),
                  ),
                  OutlinedButton.icon(
                    onPressed: onSimulateJank,
                    icon: const Icon(Icons.speed_rounded, size: 18),
                    label: Text(strings.triggerJank),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          _LabSection(
            title: strings.stateTitle,
            subtitle: strings.stateHint,
            children: [statePlayground],
          ),
          const SizedBox(height: 14),
          _LabSection(
            title: strings.inspect,
            subtitle: strings.inspectHint,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 4,
                runSpacing: 10,
                children: <Widget>[
                  _ColorSwatchBox(
                    label: strings.blue,
                    color: const Color(0xFF006FEE),
                  ),
                  _ColorSwatchBox(
                    label: strings.violet,
                    color: const Color(0xFF7828C8),
                  ),
                  _ColorSwatchBox(
                    label: strings.emerald,
                    color: const Color(0xFF17C964),
                  ),
                  _ColorSwatchBox(
                    label: strings.amber,
                    color: const Color(0xFFF5A524),
                  ),
                  _ColorSwatchBox(
                    label: strings.crimson,
                    color: const Color(0xFFF31260),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(strings.boxA),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(strings.boxB),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabSection extends StatelessWidget {
  const _LabSection({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ColorSwatchBox extends StatelessWidget {
  const _ColorSwatchBox({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _PlaygroundMockAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.contains('/slow')) {
      await Future<void>.delayed(const Duration(milliseconds: 320));
      return _jsonResponse(200, <String, Object?>{
        'status': 'ok',
        'latencySimulatedMs': 320,
      });
    }
    if (options.path.contains('/orders')) {
      return _jsonResponse(201, <String, Object?>{
        'orderId': 'ORD-2026-8812',
        'accepted': true,
        'totalCents': 5990,
      });
    }
    if (options.path.contains('/checkout')) {
      return _jsonResponse(500, <String, Object?>{
        'error': 'PAYMENT_GATEWAY_TIMEOUT',
        'retryable': true,
      });
    }
    return _jsonResponse(200, <String, Object?>{
      'id': 'usr_42',
      'handle': '@hero_dev',
      'permissions': <String>['inspector', 'network', 'perf'],
      'envBaseUrl': options.baseUrl,
    });
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, Object?> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
