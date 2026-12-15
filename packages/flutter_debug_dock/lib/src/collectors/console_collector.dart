import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../core/debug_collector.dart';
import '../core/debug_tool.dart';
import '../core/frame_safe_update.dart';
import '../core/ring_buffer.dart';

/// Severity level for entries captured by [ConsoleCollector].
enum LogLevel {
  debug('DEBUG'),
  info('INFO'),
  warning('WARN'),
  error('ERROR'),
  fatal('FATAL');

  const LogLevel(this.label);

  /// Short uppercase display label.
  final String label;

  /// Whether this level represents an error condition.
  bool get isFailure => this == LogLevel.error || this == LogLevel.fatal;
}

/// Immutable log record captured from `debugPrint`, Flutter errors, uncaught
/// platform errors, or direct [ConsoleCollector.log] calls.
@immutable
class LogEntry {
  /// Creates a [LogEntry].
  const LogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.message,
    this.tag,
    this.stackTrace,
  });

  /// Monotonic entry identifier.
  final int id;

  /// Time at which the entry was captured.
  final DateTime timestamp;

  /// Severity classification.
  final LogLevel level;

  /// Primary message text.
  final String message;

  /// Optional source or subsystem tag (for example `'FlutterError'`).
  final String? tag;

  /// Optional stack trace captured alongside errors.
  final StackTrace? stackTrace;
}

/// Captures `debugPrint`, `FlutterError.onError`, `PlatformDispatcher.onError`,
/// and programmatic logs into a bounded [RingBuffer].
class ConsoleCollector extends DebugCollector {
  /// Creates a [ConsoleCollector] retaining up to [capacity] entries.
  ConsoleCollector({this.capacity = 400})
    : _buffer = RingBuffer<LogEntry>(capacity);

  /// Maximum log entries held in memory.
  final int capacity;
  final RingBuffer<LogEntry> _buffer;

  /// Unread error/fatal count surfaced on the HUD pill and Console tool tile.
  final ValueNotifier<DebugBadge?> errorBadge =
      FrameSafeValueNotifier<DebugBadge?>(null);

  DebugPrintCallback? _previousDebugPrint;
  FlutterExceptionHandler? _previousFlutterError;
  ErrorCallback? _previousPlatformError;
  late final DebugPrintCallback _debugPrintWrapper = _onDebugPrint;
  late final FlutterExceptionHandler _flutterErrorWrapper = _onFlutterError;
  late final ErrorCallback _platformErrorWrapper = _onPlatformError;
  bool _hooksInstalled = false;
  bool _isForwardingDebugPrint = false;
  int _nextId = 1;
  int _unreadErrors = 0;

  @override
  String get id => 'console';

  /// Captured log entries in chronological order (oldest first).
  List<LogEntry> get entries => _buffer.toList();

  /// Captured log entries in reverse chronological order (newest first).
  List<LogEntry> get reversedEntries => _buffer.reversedList;

  @override
  void start() {
    super.start();
    if (_hooksInstalled) {
      return;
    }
    _hooksInstalled = true;

    _previousDebugPrint = debugPrint;
    debugPrint = _debugPrintWrapper;

    _previousFlutterError = FlutterError.onError;
    FlutterError.onError = _flutterErrorWrapper;

    _previousPlatformError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = _platformErrorWrapper;
  }

  @override
  void stop() {
    if (_hooksInstalled) {
      if (identical(debugPrint, _debugPrintWrapper)) {
        debugPrint = _previousDebugPrint ?? debugPrintThrottled;
      }
      if (identical(FlutterError.onError, _flutterErrorWrapper)) {
        FlutterError.onError = _previousFlutterError;
      }
      if (identical(
        PlatformDispatcher.instance.onError,
        _platformErrorWrapper,
      )) {
        PlatformDispatcher.instance.onError = _previousPlatformError;
      }
      _previousDebugPrint = null;
      _previousFlutterError = null;
      _previousPlatformError = null;
      _hooksInstalled = false;
    }
    super.stop();
  }

  /// Appends a log entry directly into the console buffer.
  void log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final fullMessage = error == null ? message : '$message\n$error';
    _appendEntry(
      level: level,
      message: fullMessage,
      tag: tag,
      stackTrace: stackTrace,
    );
  }

  /// Resets the unread error badge counter (called when opening ConsoleTool).
  void markErrorsRead() {
    if (_unreadErrors == 0 && errorBadge.value == null) {
      return;
    }
    _unreadErrors = 0;
    errorBadge.value = null;
  }

  @override
  void clear() {
    _buffer.clear();
    markErrorsRead();
    notifySafe();
  }

  void _onDebugPrint(String? message, {int? wrapWidth}) {
    if (_isForwardingDebugPrint) {
      return;
    }
    _isForwardingDebugPrint = true;
    try {
      final text = message ?? '';
      if (text.isNotEmpty) {
        _appendEntry(
          level: _inferLevel(text),
          message: text,
          tag: 'debugPrint',
        );
      }
      _previousDebugPrint?.call(message, wrapWidth: wrapWidth);
    } finally {
      _isForwardingDebugPrint = false;
    }
  }

  void _onFlutterError(FlutterErrorDetails details) {
    _appendEntry(
      level: LogLevel.error,
      message: details.exceptionAsString(),
      tag: details.library ?? 'FlutterError',
      stackTrace: details.stack,
    );
    _previousFlutterError?.call(details);
  }

  bool _onPlatformError(Object error, StackTrace stack) {
    _appendEntry(
      level: LogLevel.fatal,
      message: error.toString(),
      tag: 'PlatformError',
      stackTrace: stack,
    );
    return _previousPlatformError?.call(error, stack) ?? false;
  }

  LogLevel _inferLevel(String message) {
    final lower = message.toLowerCase();
    if (lower.startsWith('[error]') || lower.contains('exception:')) {
      return LogLevel.error;
    }
    if (lower.startsWith('[warn]') || lower.startsWith('warning:')) {
      return LogLevel.warning;
    }
    if (lower.startsWith('[debug]')) {
      return LogLevel.debug;
    }
    return LogLevel.info;
  }

  void _appendEntry({
    required LogLevel level,
    required String message,
    String? tag,
    StackTrace? stackTrace,
  }) {
    _buffer.add(
      LogEntry(
        id: _nextId++,
        timestamp: DateTime.now(),
        level: level,
        message: message,
        tag: tag,
        stackTrace: stackTrace,
      ),
    );
    if (level.isFailure) {
      _unreadErrors++;
      errorBadge.value = DebugBadge(count: _unreadErrors, isError: true);
    }
    notifySafe();
  }

  @override
  void dispose() {
    errorBadge.dispose();
    super.dispose();
  }
}
