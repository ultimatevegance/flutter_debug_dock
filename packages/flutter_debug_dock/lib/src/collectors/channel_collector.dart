import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/debug_collector.dart';
import '../core/debug_tool.dart';
import '../core/frame_safe_update.dart';
import '../core/ring_buffer.dart';

/// Direction of a captured Platform Channel message.
enum ChannelDirection {
  dartToNative('Dart → Native'),
  nativeToDart('Native → Dart');

  const ChannelDirection(this.label);

  /// Human-readable direction label.
  final String label;
}

/// Immutable Platform Channel event record.
@immutable
class ChannelMessageRecord {
  /// Creates a [ChannelMessageRecord].
  const ChannelMessageRecord({
    required this.id,
    required this.channel,
    required this.method,
    required this.direction,
    required this.timestamp,
    this.arguments,
    this.result,
    this.durationMs,
    this.isError = false,
    this.errorMessage,
  });

  /// Monotonic entry ID.
  final int id;

  /// Channel name (for example `flutter/platform`).
  final String channel;

  /// Decoded method name or codec summary.
  final String method;

  /// Call direction.
  final ChannelDirection direction;

  /// Capture timestamp.
  final DateTime timestamp;

  /// Decoded arguments payload or byte summary.
  final Object? arguments;

  /// Decoded return value when completed.
  final Object? result;

  /// Round-trip duration in milliseconds.
  final int? durationMs;

  /// Whether the invocation resulted in an error envelope or exception.
  final bool isError;

  /// Error message when [isError] is true.
  final String? errorMessage;
}

/// Captures Platform Channel invocations via [traceInvoke], direct [record],
/// or automatic global interception when [DebugKitWidgetsBinding] is used.
class ChannelCollector extends DebugCollector {
  /// Creates a [ChannelCollector] holding up to [capacity] records.
  ChannelCollector({this.capacity = 250})
    : _buffer = RingBuffer<ChannelMessageRecord>(capacity);

  /// Maximum records retained.
  final int capacity;

  final RingBuffer<ChannelMessageRecord> _buffer;

  /// Unread error count badge.
  final ValueNotifier<DebugBadge?> errorBadge =
      FrameSafeValueNotifier<DebugBadge?>(null);

  int _nextId = 1;
  int _unreadErrors = 0;

  @override
  String get id => 'channel';

  /// Captured messages in chronological order.
  List<ChannelMessageRecord> get entries => _buffer.toList();

  /// Captured messages in reverse chronological order.
  List<ChannelMessageRecord> get reversedEntries => _buffer.reversedList;

  /// Invokes [method] on [channel] and records arguments, timing, and result
  /// without requiring a custom [WidgetsBinding].
  Future<T?> traceInvoke<T>(
    MethodChannel channel,
    String method, [
    Object? arguments,
  ]) async {
    final watch = Stopwatch()..start();
    try {
      final result = await channel.invokeMethod<T>(method, arguments);
      watch.stop();
      record(
        channel: channel.name,
        method: method,
        direction: ChannelDirection.dartToNative,
        arguments: arguments,
        result: result,
        durationMs: watch.elapsedMilliseconds,
      );
      return result;
    } catch (error) {
      watch.stop();
      record(
        channel: channel.name,
        method: method,
        direction: ChannelDirection.dartToNative,
        arguments: arguments,
        durationMs: watch.elapsedMilliseconds,
        isError: true,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }

  /// Appends a channel event directly.
  void record({
    required String channel,
    required String method,
    required ChannelDirection direction,
    Object? arguments,
    Object? result,
    int? durationMs,
    bool isError = false,
    String? errorMessage,
  }) {
    _buffer.add(
      ChannelMessageRecord(
        id: _nextId++,
        channel: channel,
        method: method,
        direction: direction,
        timestamp: DateTime.now(),
        arguments: arguments,
        result: result,
        durationMs: durationMs,
        isError: isError,
        errorMessage: errorMessage,
      ),
    );
    if (isError) {
      _unreadErrors++;
      errorBadge.value = DebugBadge(count: _unreadErrors, isError: true);
    }
    notifySafe();
  }

  /// Best-effort decoder for raw [BinaryMessenger] payloads using
  /// [StandardMethodCodec] and falling back to byte counts.
  void recordRawBinary({
    required String channel,
    required ChannelDirection direction,
    required ByteData? requestBytes,
    ByteData? replyBytes,
    int? durationMs,
  }) {
    if (!isActive) {
      return;
    }
    const codec = StandardMethodCodec();
    String methodName = 'binary';
    Object? decodedArgs;
    if (requestBytes != null) {
      try {
        final call = codec.decodeMethodCall(requestBytes);
        methodName = call.method;
        decodedArgs = call.arguments;
      } catch (_) {
        decodedArgs = '<${requestBytes.lengthInBytes} bytes>';
      }
    }

    Object? decodedResult;
    bool isError = false;
    String? errorMsg;
    if (replyBytes != null && replyBytes.lengthInBytes > 0) {
      try {
        decodedResult = codec.decodeEnvelope(replyBytes);
      } on PlatformException catch (e) {
        isError = true;
        errorMsg = '${e.code}: ${e.message}';
      } catch (_) {
        decodedResult = '<${replyBytes.lengthInBytes} bytes>';
      }
    }

    record(
      channel: channel,
      method: methodName,
      direction: direction,
      arguments: decodedArgs,
      result: decodedResult,
      durationMs: durationMs,
      isError: isError,
      errorMessage: errorMsg,
    );
  }

  /// Clears unread error count badge.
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

  @override
  void dispose() {
    errorBadge.dispose();
    super.dispose();
  }
}

/// Optional custom [WidgetsFlutterBinding] enabling automatic global
/// `BinaryMessenger` traffic capture into a [ChannelCollector].
///
/// Call `DebugKitWidgetsBinding.ensureInitialized(collector)` before `runApp()`
/// when automatic platform channel capture is desired.
class DebugKitWidgetsBinding extends WidgetsFlutterBinding {
  DebugKitWidgetsBinding._();

  static ChannelCollector? _attachedCollector;

  /// Ensures [DebugKitWidgetsBinding] is initialized and forwards captured
  /// binary messages into [collector].
  ///
  /// If another [WidgetsBinding] was already initialized (for example in
  /// widget tests), returns that existing binding without throwing.
  static WidgetsBinding ensureInitialized(ChannelCollector collector) {
    _attachedCollector = collector;
    try {
      return WidgetsBinding.instance;
    } catch (_) {
      return DebugKitWidgetsBinding._();
    }
  }

  /// Updates the active [ChannelCollector] receiving binary messenger traces.
  static void attachCollector(ChannelCollector collector) {
    _attachedCollector = collector;
  }

  @override
  BinaryMessenger createBinaryMessenger() {
    final base = super.createBinaryMessenger();
    return _InterceptingBinaryMessenger(base);
  }
}

class _InterceptingBinaryMessenger implements BinaryMessenger {
  _InterceptingBinaryMessenger(this._delegate);

  final BinaryMessenger _delegate;

  @override
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    PlatformMessageResponseCallback? callback,
  ) {
    // Forwarding required BinaryMessenger interface override.
    // ignore: deprecated_member_use
    return _delegate.handlePlatformMessage(channel, data, callback);
  }

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    final watch = Stopwatch()..start();
    final future = _delegate.send(channel, message);
    final collector = DebugKitWidgetsBinding._attachedCollector;
    if (future == null || collector == null) {
      return future;
    }
    return future.then((reply) {
      watch.stop();
      collector.recordRawBinary(
        channel: channel,
        direction: ChannelDirection.dartToNative,
        requestBytes: message,
        replyBytes: reply,
        durationMs: watch.elapsedMilliseconds,
      );
      return reply;
    });
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) {
    if (handler == null) {
      _delegate.setMessageHandler(channel, null);
      return;
    }
    _delegate.setMessageHandler(channel, (ByteData? message) async {
      final watch = Stopwatch()..start();
      final reply = await handler(message);
      watch.stop();
      DebugKitWidgetsBinding._attachedCollector?.recordRawBinary(
        channel: channel,
        direction: ChannelDirection.nativeToDart,
        requestBytes: message,
        replyBytes: reply,
        durationMs: watch.elapsedMilliseconds,
      );
      return reply;
    });
  }
}
