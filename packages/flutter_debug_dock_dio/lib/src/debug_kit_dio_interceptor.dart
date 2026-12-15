import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show Uint8List, kDebugMode;
import 'package:flutter_debug_dock/flutter_debug_dock.dart';

/// A [Dio] [Interceptor] that captures requests, responses, and failures into
/// a [NetworkCollector] and attaches replay callbacks when [dio] is provided.
class DebugKitDioInterceptor extends Interceptor {
  /// Creates a [DebugKitDioInterceptor].
  ///
  /// When [collector] is omitted, captured traffic is sent to
  /// [DebugKitController.instance]'s `networkCollector`.
  /// When [dio] is provided, intercepted records receive a replay callback
  /// backed by `dio.fetch`.
  DebugKitDioInterceptor({
    this.enabled = kDebugMode,
    this.collector,
    this.dio,
    this.maxBodyLength = 256 * 1024,
  });

  // Each interceptor keeps its own IDs without mutating RequestOptions.extra.
  final _ids = Expando<String>('Debug Dock');

  /// Whether to capture new requests. Defaults to debug builds only.
  final bool enabled;

  static const JsonEncoder _prettyJsonEncoder = JsonEncoder.withIndent('  ');

  /// Optional target collector; defaults to [DebugKitController.instance].
  final NetworkCollector? collector;

  /// Optional [Dio] instance used to replay captured transactions.
  final Dio? dio;

  /// Maximum character length preserved for formatted request/response bodies.
  final int maxBodyLength;

  NetworkCollector get _targetCollector =>
      collector ?? DebugKitController.instance.networkCollector;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled && _targetCollector.isAccepting) {
      try {
        final body = _preview(options.data);
        _ids[options] = _targetCollector.recordPending(
          method: options.method,
          uri: options.uri,
          requestHeaders: _convertRequestHeaders(options.headers),
          requestBody: body.text,
          requestSizeBytes: body.size,
          replayCallback: body.reusable
              ? _buildReplayCallback(options, body.text)
              : null,
        );
      } catch (_) {
        // Instrumentation is best effort. Custom headers and payloads may
        // throw during conversion and must never block a real request.
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _finish(response.requestOptions, response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _finish(
      err.requestOptions,
      err.response,
      error: err.message ?? err.type.name,
    );
    handler.next(err);
  }

  void _finish(
    RequestOptions options,
    Response<dynamic>? response, {
    String? error,
  }) {
    if (!enabled) return;
    final id = _ids[options];
    if (id == null) return;
    _ids[options] = null;
    if (!_targetCollector.isAccepting) return;
    try {
      final body = _preview(
        response?.data,
        binary: options.responseType == ResponseType.bytes,
      );
      final headers = response?.headers.map ?? const <String, List<String>>{};
      if (error != null) {
        _targetCollector.recordFailure(
          id,
          error: error,
          statusCode: response?.statusCode,
          responseHeaders: headers,
          responseBody: body.text,
          responseSizeBytes: body.size,
        );
      } else {
        _targetCollector.recordComplete(
          id,
          statusCode: response?.statusCode ?? 0,
          responseHeaders: headers,
          responseBody: body.text,
          responseSizeBytes: body.size,
        );
      }
    } catch (_) {
      // A diagnostic failure must not replace the response or DioException.
    }
  }

  Future<void> Function()? _buildReplayCallback(
    RequestOptions options,
    String? preview,
  ) {
    final client = dio;
    if (client == null ||
        options.extra.keys.any(_targetCollector.redactor.isSensitive)) {
      return null;
    }
    final structured = options.data is Map || options.data is List;
    final headers = Map<String, dynamic>.from(options.headers)
      ..removeWhere(
        (name, _) => name.toLowerCase() == Headers.contentLengthHeader,
      );
    final snapshot = options.copyWith(headers: headers)
      ..cancelToken = null
      ..onReceiveProgress = null
      ..onSendProgress = null;
    // Retain a bounded JSON snapshot. Do not hold live user models, uploads,
    // cancellation handles or progress callbacks in the request history.
    if (structured) snapshot.data = null;
    return () async {
      final replay = snapshot.copyWith(
        data: structured ? jsonDecode(preview!) : snapshot.data,
      );
      await client.fetch<Object?>(replay);
    };
  }

  Map<String, List<String>> _convertRequestHeaders(
    Map<String, dynamic> headers,
  ) {
    final converted = <String, List<String>>{};
    for (final entry in headers.entries) {
      final value = entry.value;
      if (value == null) {
        continue;
      }
      if (value is List) {
        final items = value
            .where((item) => item != null)
            .map((item) => item.toString())
            .toList(growable: false);
        if (items.isNotEmpty) {
          converted[entry.key] = items;
        }
      } else {
        converted[entry.key] = <String>[value.toString()];
      }
    }
    return converted;
  }

  ({String? text, int size, bool reusable}) _preview(
    Object? data, {
    bool binary = false,
  }) {
    if (data == null) return (text: null, size: 0, reusable: true);
    if (maxBodyLength <= 0) return (text: null, size: 0, reusable: false);
    try {
      if (data is Uint8List || (binary && data is List<int>)) {
        final size = (data as List<int>).length;
        return (text: _truncate('<$size bytes>'), size: size, reusable: false);
      }
      final String formatted;
      var reusable = false;
      if (data is FormData) {
        formatted = _formatFormData(data);
      } else if (data is Stream || data is ResponseBody) {
        formatted = '<stream>';
      } else if (data is Map || data is List) {
        formatted = _prettyJsonEncoder.convert(data);
        reusable = true;
      } else if (data is String) {
        formatted = data;
        reusable = true;
      } else {
        formatted = data.toString();
      }
      final text = _truncate(formatted);
      return (
        text: text,
        size: utf8.encode(text).length,
        reusable: reusable && text.length == formatted.length,
      );
    } catch (_) {
      return (
        text: _truncate('<preview unavailable>'),
        size: 0,
        reusable: false,
      );
    }
  }

  String _formatFormData(FormData formData) {
    final buffer = StringBuffer();
    for (final field in formData.fields) {
      final value = _targetCollector.redactor.isSensitive(field.key)
          ? NetworkRedactor.mask
          : field.value;
      buffer.writeln('${field.key}: $value');
    }
    for (final fileEntry in formData.files) {
      final file = fileEntry.value;
      final filename = file.filename ?? 'unnamed';
      buffer.writeln(
        '${fileEntry.key}: <file $filename (${file.length} bytes)>',
      );
    }
    final summary = buffer.toString().trimRight();
    return summary.isEmpty ? '<empty FormData>' : summary;
  }

  String _truncate(String text) {
    if (maxBodyLength <= 0) {
      return '';
    }
    if (text.length <= maxBodyLength) {
      return text;
    }

    const suffix = '\n... (truncated)';
    final includeSuffix = maxBodyLength > suffix.length;
    final rawCutIndex = includeSuffix
        ? maxBodyLength - suffix.length
        : maxBodyLength;
    final cutIndex =
        rawCutIndex > 0 && _isHighSurrogate(text.codeUnitAt(rawCutIndex - 1))
        ? rawCutIndex - 1
        : rawCutIndex;
    final head = text.substring(0, cutIndex);
    return includeSuffix ? '$head$suffix' : head;
  }

  static bool _isHighSurrogate(int codeUnit) =>
      codeUnit >= 0xD800 && codeUnit <= 0xDBFF;
}
