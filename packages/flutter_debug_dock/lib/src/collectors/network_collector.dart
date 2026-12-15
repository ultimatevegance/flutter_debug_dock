import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../core/debug_collector.dart';
import '../core/debug_tool.dart';
import '../core/frame_safe_update.dart';
import 'network_redactor.dart';

/// Lifecycle state of an intercepted HTTP call.
enum HttpTransactionState { pending, completed, failed }

/// Immutable record of an HTTP request and response or error.
@immutable
class HttpTransactionRecord {
  /// Creates an [HttpTransactionRecord].
  const HttpTransactionRecord({
    required this.id,
    required this.method,
    required this.uri,
    required this.startTime,
    required this.state,
    this.endTime,
    this.durationMs,
    this.statusCode,
    this.requestHeaders = const <String, List<String>>{},
    this.responseHeaders = const <String, List<String>>{},
    this.requestBody,
    this.responseBody,
    this.requestSizeBytes = 0,
    this.responseSizeBytes = 0,
    this.error,
    this.replayCallback,
    this.allowHttpReplay = false,
  });

  /// Unique transaction identifier.
  final String id;

  /// HTTP verb in uppercase (`GET`, `POST`, etc.).
  final String method;

  /// Full target URI.
  final Uri uri;

  /// Timestamp when request started.
  final DateTime startTime;

  /// Timestamp when response finished or failed.
  final DateTime? endTime;

  /// Elapsed duration in milliseconds.
  final int? durationMs;

  /// HTTP status code if a response was received.
  final int? statusCode;

  /// Captured request headers.
  final Map<String, List<String>> requestHeaders;

  /// Captured response headers.
  final Map<String, List<String>> responseHeaders;

  /// Formatted or UTF-8 decoded request body preview.
  final String? requestBody;

  /// Formatted or UTF-8 decoded response body preview.
  final String? responseBody;

  /// Request payload byte count.
  final int requestSizeBytes;

  /// Response payload byte count.
  final int responseSizeBytes;

  /// Error description when the request failed.
  final String? error;

  /// Current transaction lifecycle state.
  final HttpTransactionState state;

  /// Optional custom replay handler (for example from `Dio` interceptor).
  final Future<void> Function()? replayCallback;

  /// Whether an intact, replayable native HTTP request was captured.
  final bool allowHttpReplay;

  /// Replay requires a finished transaction and a reusable request.
  bool get canReplay =>
      state != HttpTransactionState.pending &&
      (replayCallback != null || allowHttpReplay);

  /// Whether this record failed or returned an HTTP 4xx/5xx status.
  bool get isFailure =>
      state == HttpTransactionState.failed ||
      (statusCode != null && statusCode! >= 400);

  /// Returns a copy with updated completion or error metadata.
  HttpTransactionRecord copyWith({
    DateTime? endTime,
    int? durationMs,
    int? statusCode,
    Map<String, List<String>>? requestHeaders,
    Map<String, List<String>>? responseHeaders,
    String? requestBody,
    String? responseBody,
    int? requestSizeBytes,
    int? responseSizeBytes,
    String? error,
    HttpTransactionState? state,
    Future<void> Function()? replayCallback,
  }) {
    return HttpTransactionRecord(
      id: id,
      method: method,
      uri: uri,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      durationMs: durationMs ?? this.durationMs,
      statusCode: statusCode ?? this.statusCode,
      requestHeaders: requestHeaders ?? this.requestHeaders,
      responseHeaders: responseHeaders ?? this.responseHeaders,
      requestBody: requestBody ?? this.requestBody,
      responseBody: responseBody ?? this.responseBody,
      requestSizeBytes: requestSizeBytes ?? this.requestSizeBytes,
      responseSizeBytes: responseSizeBytes ?? this.responseSizeBytes,
      error: error ?? this.error,
      state: state ?? this.state,
      replayCallback: replayCallback ?? this.replayCallback,
      allowHttpReplay: allowHttpReplay,
    );
  }

  HttpTransactionRecord _sanitized(NetworkRedactor filter) {
    final target = filter.uri(uri);
    final headers = filter.headers(requestHeaders);
    final body = filter.body(requestBody);
    final intact =
        target == uri &&
        body == requestBody &&
        requestHeaders.entries.every(
          (e) =>
              !filter.isSensitive(e.key) && listEquals(e.value, headers[e.key]),
        );
    return HttpTransactionRecord(
      id: id,
      method: method,
      startTime: startTime,
      endTime: endTime,
      durationMs: durationMs,
      statusCode: statusCode,
      state: state,
      uri: target,
      requestHeaders: headers,
      requestBody: body,
      requestSizeBytes: requestSizeBytes,
      responseSizeBytes: responseSizeBytes,
      responseHeaders: filter.headers(responseHeaders),
      responseBody: filter.body(responseBody),
      error: error == null ? null : filter.message(error!),
      replayCallback: intact ? replayCallback : null,
      allowHttpReplay: intact && allowHttpReplay,
    );
  }

  /// Generates a POSIX shell command from the filtered request preview.
  /// Review it before sharing or executing. A preview may omit data.
  String toCurlCommand({NetworkRedactor redactor = const NetworkRedactor()}) {
    final target = redactor.uri(uri);
    final verb = method.toUpperCase();
    final safeMethod = RegExp(r'^[A-Z]+$').hasMatch(verb) ? verb : _quote(verb);
    final buffer = StringBuffer(
      'curl -X $safeMethod --url ${_quote(target.toString())}',
    );
    for (final entry in redactor.headers(requestHeaders).entries) {
      if (_skipTransportHeader(entry.key)) continue;
      final header = '${entry.key}: ${entry.value.join(', ')}';
      buffer.write(' \\\n  -H ${_quote(header)}');
    }
    final body = redactor.body(requestBody);
    if (body != null && body.isNotEmpty) {
      buffer.write(' \\\n  --data-raw ${_quote(body)}');
    }
    return buffer.toString();
  }

  static String _quote(String value) => "'${value.replaceAll("'", r"'\''")}'";
}

bool _skipTransportHeader(String name) => const {
  'host',
  'content-length',
  'transfer-encoding',
  'connection',
}.contains(name.toLowerCase());

/// Collects HTTP traffic from [DebugHttpOverrides] and external adapters such
/// as `flutter_debug_dock_dio`.
class NetworkCollector extends DebugCollector {
  /// Creates a [NetworkCollector] storing up to [capacity] transactions.
  NetworkCollector({
    this.capacity = 200,
    this.redactor = const NetworkRedactor(),
  }) {
    if (capacity < 1) throw RangeError.range(capacity, 1, null, 'capacity');
  }

  /// Filter applied before storing transactions from any source.
  final NetworkRedactor redactor;

  bool _accepting = true;

  /// Standalone collectors accept events until stopped or disposed.
  bool get isAccepting => _accepting;

  @override
  void start() {
    super.start();
    _accepting = true;
  }

  @override
  void stop() {
    _accepting = false;
    _records.removeWhere((_, r) => r.state == HttpTransactionState.pending);
    super.stop();
  }

  /// Maximum records retained.
  final int capacity;

  final _records = <String, HttpTransactionRecord>{};

  /// Unread failure badge shown on HUD pill and Network tool tile.
  final ValueNotifier<DebugBadge?> failureBadge =
      FrameSafeValueNotifier<DebugBadge?>(null);

  int _nextId = 1;
  int _unreadFailures = 0;

  @override
  String get id => 'network';

  /// Transactions in chronological order (oldest first).
  List<HttpTransactionRecord> get entries =>
      List<HttpTransactionRecord>.unmodifiable(_records.values);

  /// Transactions in reverse chronological order (newest first).
  List<HttpTransactionRecord> get reversedEntries =>
      List<HttpTransactionRecord>.unmodifiable(
        _records.values.toList(growable: false).reversed,
      );

  /// Allocates a unique transaction ID.
  String allocateId() {
    var key = 'req_${_nextId++}';
    while (_records.containsKey(key)) {
      key = 'req_${_nextId++}';
    }
    return key;
  }

  /// Records a newly started pending request and returns its ID.
  String recordPending({
    String? id,
    required String method,
    required Uri uri,
    DateTime? startTime,
    Map<String, List<String>> requestHeaders = const <String, List<String>>{},
    String? requestBody,
    int requestSizeBytes = 0,
    bool allowHttpReplay = false,
    Future<void> Function()? replayCallback,
  }) {
    final txId = id ?? allocateId();
    if (!_accepting) return txId;
    if (_records.containsKey(txId)) {
      throw ArgumentError.value(txId, 'id', 'Duplicate transaction ID');
    }
    _insertRecord(
      HttpTransactionRecord(
        id: txId,
        method: method.toUpperCase(),
        uri: uri,
        startTime: startTime ?? DateTime.now(),
        state: HttpTransactionState.pending,
        requestHeaders: requestHeaders,
        allowHttpReplay: allowHttpReplay,
        requestBody: requestBody,
        requestSizeBytes: requestSizeBytes,
        replayCallback: replayCallback,
      ),
    );
    notifySafe();
    return txId;
  }

  /// Marks an existing pending transaction [id] as completed.
  void recordComplete(
    String id, {
    required int statusCode,
    Map<String, List<String>> responseHeaders = const <String, List<String>>{},
    String? responseBody,
    int responseSizeBytes = 0,
    int? durationMs,
    DateTime? endTime,
  }) {
    final resolvedEnd = endTime ?? DateTime.now();
    final current = _records[id];
    if (!_accepting ||
        current == null ||
        current.state != HttpTransactionState.pending) {
      return;
    }
    final elapsed =
        durationMs ?? resolvedEnd.difference(current.startTime).inMilliseconds;
    final updated = current.copyWith(
      endTime: resolvedEnd,
      durationMs: elapsed < 0 ? 0 : elapsed,
      statusCode: statusCode,
      responseHeaders: redactor.headers(responseHeaders),
      responseBody: redactor.body(responseBody),
      responseSizeBytes: responseSizeBytes,
      state: HttpTransactionState.completed,
    );
    _records[id] = updated;
    if (updated.isFailure) {
      _incrementUnreadFailure();
    }
    notifySafe();
  }

  /// Marks an existing pending transaction [id] as failed.
  void recordFailure(
    String id, {
    required String error,
    int? statusCode,
    Map<String, List<String>> responseHeaders = const <String, List<String>>{},
    String? responseBody,
    int responseSizeBytes = 0,
    int? durationMs,
    DateTime? endTime,
  }) {
    final resolvedEnd = endTime ?? DateTime.now();
    final current = _records[id];
    if (!_accepting ||
        current == null ||
        current.state != HttpTransactionState.pending) {
      return;
    }
    final elapsed =
        durationMs ?? resolvedEnd.difference(current.startTime).inMilliseconds;
    _records[id] = current.copyWith(
      endTime: resolvedEnd,
      durationMs: elapsed < 0 ? 0 : elapsed,
      statusCode: statusCode,
      responseHeaders: redactor.headers(responseHeaders),
      responseBody: redactor.body(responseBody),
      responseSizeBytes: responseSizeBytes,
      error: redactor.message(error),
      state: HttpTransactionState.failed,
    );
    _incrementUnreadFailure();
    notifySafe();
  }

  /// Inserts a complete or failed record directly.
  void recordDirect(HttpTransactionRecord record) {
    if (!_accepting) return;
    _insertRecord(record);
    if (record.isFailure) {
      _incrementUnreadFailure();
    }
    notifySafe();
  }

  /// Replays [record] via its custom [HttpTransactionRecord.replayCallback]
  /// or via a `dart:io` [HttpClient] fallback.
  Future<void> replay(HttpTransactionRecord record) async {
    if (!_accepting || !record.canReplay) {
      throw StateError('No complete replayable request available');
    }
    if (record.replayCallback != null) {
      await record.replayCallback!();
      return;
    }
    final client = HttpClient();
    try {
      final request = await client.openUrl(record.method, record.uri);
      record.requestHeaders.forEach((key, values) {
        if (_skipTransportHeader(key)) {
          return;
        }
        for (final value in values) {
          request.headers.add(key, value);
        }
      });
      if (record.requestBody != null && record.requestBody!.isNotEmpty) {
        request.add(utf8.encode(record.requestBody!));
      }
      final response = await request.close();
      await response.drain<void>();
    } finally {
      client.close();
    }
  }

  /// Clears unread HTTP error badges (called when opening NetworkTool).
  void markFailuresRead() {
    if (_unreadFailures == 0 && failureBadge.value == null) {
      return;
    }
    _unreadFailures = 0;
    failureBadge.value = null;
  }

  @override
  void clear() {
    _records.clear();
    markFailuresRead();
    notifySafe();
  }

  void _insertRecord(HttpTransactionRecord record) {
    final filtered = record._sanitized(redactor);
    _records.remove(record.id);
    if (_records.length >= capacity) {
      _records.remove(_records.keys.first);
    }
    _records[record.id] = filtered;
  }

  void _incrementUnreadFailure() {
    _unreadFailures++;
    failureBadge.value = DebugBadge(count: _unreadFailures, isError: true);
  }

  @override
  void dispose() {
    _records.clear();
    failureBadge.dispose();
    super.dispose();
  }
}

/// Global [HttpOverrides] wrapper capturing standard `dart:io` [HttpClient]
/// traffic transparently while preserving any prior [HttpOverrides].
class DebugHttpOverrides extends HttpOverrides {
  /// Creates [DebugHttpOverrides] forwarding captured traffic to [collector].
  DebugHttpOverrides({required this.collector, this.previous});

  /// Target network collector.
  final NetworkCollector collector;

  /// Previously active [HttpOverrides] instance if one existed.
  final HttpOverrides? previous;

  static DebugHttpOverrides? _installedInstance;
  bool _installed = true;
  bool get _capturing => _installed && collector.isAccepting;

  // Installing in a custom zone must not leak its overrides into other zones.
  static HttpOverrides? get _global =>
      Zone.root.run(() => HttpOverrides.current);

  /// Installs [DebugHttpOverrides] globally unless already installed for
  /// [collector].
  static void install(NetworkCollector collector) {
    final existing = _installedInstance;
    if (existing != null &&
        identical(existing, _global) &&
        identical(existing.collector, collector)) {
      return;
    }
    uninstall();
    final overrides = DebugHttpOverrides(
      collector: collector,
      previous: _global,
    );
    _installedInstance = overrides;
    HttpOverrides.global = overrides;
  }

  /// Restores the prior [HttpOverrides] if [DebugHttpOverrides] is still active.
  static void uninstall({NetworkCollector? collector}) {
    final current = _installedInstance;
    if (current == null ||
        (collector != null && !identical(current.collector, collector))) {
      return;
    }
    current._installed = false;
    if (identical(_global, current)) HttpOverrides.global = current.previous;
    _installedInstance = null;
  }

  @override
  String findProxyFromEnvironment(Uri url, Map<String, String>? environment) =>
      previous?.findProxyFromEnvironment(url, environment) ??
      super.findProxyFromEnvironment(url, environment);

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final inner = previous != null
        ? previous!.createHttpClient(context)
        : super.createHttpClient(context);
    return _capturing ? _DebugHttpClient(inner, this) : inner;
  }
}

class _DebugHttpClient implements HttpClient {
  _DebugHttpClient(this._inner, this._owner);

  final HttpClient _inner;
  final DebugHttpOverrides _owner;

  @override
  Future<HttpClientRequest> open(
    String method,
    String host,
    int port,
    String path,
  ) async {
    return _wrapRequest(_inner.open(method, host, port, path));
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return _wrapRequest(_inner.openUrl(method, url), method: method, url: url);
  }

  @override
  Future<HttpClientRequest> get(String host, int port, String path) =>
      open('GET', host, port, path);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> post(String host, int port, String path) =>
      open('POST', host, port, path);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  Future<HttpClientRequest> put(String host, int port, String path) =>
      open('PUT', host, port, path);

  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);

  @override
  Future<HttpClientRequest> delete(String host, int port, String path) =>
      open('DELETE', host, port, path);

  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);

  @override
  Future<HttpClientRequest> patch(String host, int port, String path) =>
      open('PATCH', host, port, path);

  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);

  @override
  Future<HttpClientRequest> head(String host, int port, String path) =>
      open('HEAD', host, port, path);

  @override
  Future<HttpClientRequest> headUrl(Uri url) => openUrl('HEAD', url);

  Future<HttpClientRequest> _wrapRequest(
    Future<HttpClientRequest> future, {
    String? method,
    Uri? url,
  }) async {
    if (!_owner._capturing) return future;
    final start = DateTime.now();
    try {
      final request = await future;
      return _owner._capturing
          ? _DebugHttpClientRequest(request, _owner, start)
          : request;
    } catch (error) {
      if (url != null && method != null && _owner._capturing) {
        final collector = _owner.collector;
        final id = collector.recordPending(
          method: method,
          uri: url,
          startTime: start,
        );
        collector.recordFailure(id, error: _describe(error));
      }
      rethrow;
    }
  }

  @override
  bool get autoUncompress => _inner.autoUncompress;

  @override
  set autoUncompress(bool value) => _inner.autoUncompress = value;

  @override
  Duration? get connectionTimeout => _inner.connectionTimeout;

  @override
  set connectionTimeout(Duration? value) => _inner.connectionTimeout = value;

  @override
  Duration get idleTimeout => _inner.idleTimeout;

  @override
  set idleTimeout(Duration value) => _inner.idleTimeout = value;

  @override
  int? get maxConnectionsPerHost => _inner.maxConnectionsPerHost;

  @override
  set maxConnectionsPerHost(int? value) => _inner.maxConnectionsPerHost = value;

  @override
  String? get userAgent => _inner.userAgent;

  @override
  set userAgent(String? value) => _inner.userAgent = value;

  @override
  void addCredentials(
    Uri url,
    String realm,
    HttpClientCredentials credentials,
  ) => _inner.addCredentials(url, realm, credentials);

  @override
  void addProxyCredentials(
    String host,
    int port,
    String realm,
    HttpClientCredentials credentials,
  ) => _inner.addProxyCredentials(host, port, realm, credentials);

  @override
  set authenticate(
    Future<bool> Function(Uri url, String scheme, String? realm)? f,
  ) => _inner.authenticate = f;

  @override
  set authenticateProxy(
    Future<bool> Function(String host, int port, String scheme, String? realm)?
    f,
  ) => _inner.authenticateProxy = f;

  @override
  set badCertificateCallback(
    bool Function(X509Certificate cert, String host, int port)? callback,
  ) => _inner.badCertificateCallback = callback;

  @override
  void close({bool force = false}) => _inner.close(force: force);

  @override
  set connectionFactory(
    Future<ConnectionTask<Socket>> Function(
      Uri url,
      String? proxyHost,
      int? proxyPort,
    )?
    f,
  ) => _inner.connectionFactory = f;

  @override
  set findProxy(String Function(Uri url)? f) => _inner.findProxy = f;

  @override
  set keyLog(dynamic Function(String line)? callback) =>
      _inner.keyLog = callback;
}

String _describe(Object error) {
  try {
    return error.toString();
  } catch (_) {
    return error.runtimeType.toString();
  }
}

// Keep the full byte count but never retain an unbounded stream. Copy bytes
// because senders and consumers are allowed to reuse their buffers.
class _BodyCapture {
  static const _limit = 256 * 1024;
  final _bytes = BytesBuilder();
  int size = 0;
  bool unavailable = false;
  bool get intact => !unavailable && size <= _limit;

  void add(List<int> chunk) {
    size += chunk.length;
    if (size > _limit || unavailable) {
      _bytes.clear();
    } else {
      _bytes.add(chunk);
    }
  }

  String? finish() {
    if (unavailable) return '<body unavailable>';
    if (size == 0) return null;
    if (size > _limit) return '<$size bytes omitted>';
    try {
      return utf8.decode(_bytes.takeBytes());
    } on FormatException {
      unavailable = true;
      return '<$size binary bytes>';
    }
  }
}

class _DebugHttpClientRequest implements HttpClientRequest {
  _DebugHttpClientRequest(this._inner, this._owner, this._start);

  final HttpClientRequest _inner;
  final DebugHttpOverrides _owner;
  final DateTime _start;
  final _body = _BodyCapture();
  String? _txId;
  Future<HttpClientResponse>? _result;
  bool _closed = false;

  @override
  void add(List<int> data) {
    _inner.add(data);
    if (_owner._capturing) _body.add(data);
  }

  @override
  void write(Object? object) {
    final text = '$object';
    _inner.write(text);
    if (_owner._capturing && text.isNotEmpty) {
      try {
        _body.add(_inner.encoding.encode(text));
      } catch (_) {
        // A custom request can support write() without exposing an encoding.
        _body.unavailable = true;
      }
    }
  }

  @override
  void writeAll(Iterable<dynamic> objects, [String separator = '']) {
    var first = true;
    for (final object in objects) {
      if (!first && separator.isNotEmpty) write(separator);
      first = false;
      write(object);
    }
  }

  @override
  void writeCharCode(int charCode) => write(String.fromCharCode(charCode));

  @override
  void writeln([Object? object = '']) => write('$object\n');

  @override
  Future<void> addStream(Stream<List<int>> stream) {
    return _inner.addStream(
      stream.map((chunk) {
        if (_owner._capturing) _body.add(chunk);
        return chunk;
      }),
    );
  }

  @override
  Future<HttpClientResponse> close() {
    if (_closed) return done;
    _closed = true;
    if (_owner._capturing) {
      try {
        final preview = _body.finish();
        final requestHeaders = _extractHeaders(_inner.headers);
        final type =
            requestHeaders[HttpHeaders.contentTypeHeader]
                ?.join()
                .toLowerCase() ??
            '';
        final multipart = type.startsWith('multipart/');
        _txId = _owner.collector.recordPending(
          method: _inner.method,
          uri: _inner.uri,
          startTime: _start,
          requestHeaders: requestHeaders,
          requestBody: multipart ? '<multipart body omitted>' : preview,
          requestSizeBytes: _body.size,
          allowHttpReplay:
              _body.intact &&
              !multipart &&
              _inner.cookies.isEmpty &&
              !requestHeaders.containsKey(HttpHeaders.contentEncodingHeader),
        );
      } catch (_) {
        // Third-party HttpClient implementations may not expose all metadata.
        // The original request must still be sent.
      }
    }
    final response = _inner.close();
    return _result ??= _observe(response);
  }

  @override
  Future<HttpClientResponse> get done => _result ??= _observe(_inner.done);

  Future<HttpClientResponse> _observe(Future<HttpClientResponse> future) async {
    try {
      final response = await future;
      final id = _txId;
      if (id == null || !_owner._capturing) return response;
      return _DebugHttpClientResponse(response, _owner.collector, id);
    } catch (error) {
      final id = _txId;
      if (id != null) {
        _owner.collector.recordFailure(id, error: _describe(error));
      }
      rethrow;
    }
  }

  @override
  void abort([Object? exception, StackTrace? stackTrace]) =>
      _inner.abort(exception, stackTrace);

  @override
  bool get bufferOutput => _inner.bufferOutput;

  @override
  set bufferOutput(bool value) => _inner.bufferOutput = value;

  @override
  HttpConnectionInfo? get connectionInfo => _inner.connectionInfo;

  @override
  int get contentLength => _inner.contentLength;

  @override
  set contentLength(int value) => _inner.contentLength = value;

  @override
  List<Cookie> get cookies => _inner.cookies;

  @override
  Encoding get encoding => _inner.encoding;

  @override
  set encoding(Encoding value) => _inner.encoding = value;

  @override
  Future<void> flush() => _inner.flush();

  @override
  bool get followRedirects => _inner.followRedirects;

  @override
  set followRedirects(bool value) => _inner.followRedirects = value;

  @override
  HttpHeaders get headers => _inner.headers;

  @override
  int get maxRedirects => _inner.maxRedirects;

  @override
  set maxRedirects(int value) => _inner.maxRedirects = value;

  @override
  String get method => _inner.method;

  @override
  bool get persistentConnection => _inner.persistentConnection;

  @override
  set persistentConnection(bool value) => _inner.persistentConnection = value;

  @override
  Uri get uri => _inner.uri;

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _inner.addError(error, stackTrace);
}

class _DebugHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _DebugHttpClientResponse(this._inner, this._collector, this._txId);

  final HttpClientResponse _inner;
  final NetworkCollector _collector;
  final String _txId;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final body = _BodyCapture();
    var finished = false;
    void finish([Object? error]) {
      if (finished) return;
      finished = true;
      if (!_collector.isAccepting) return;
      try {
        final headers = _extractHeaders(_inner.headers);
        if (error == null) {
          _collector.recordComplete(
            _txId,
            statusCode: _inner.statusCode,
            responseHeaders: headers,
            responseBody: body.finish(),
            responseSizeBytes: body.size,
          );
        } else {
          _collector.recordFailure(
            _txId,
            statusCode: _inner.statusCode,
            error: _describe(error),
            responseHeaders: headers,
            responseSizeBytes: body.size,
          );
        }
      } catch (_) {
        _collector.recordFailure(_txId, error: 'Response metadata unavailable');
      }
    }

    // Observe upstream independently of downstream subscription callbacks.
    // drain(), asFuture() and onData() can all replace those callbacks.
    late StreamSubscription<List<int>> upstream;
    late final StreamController<List<int>> events;
    events = StreamController<List<int>>(
      sync: true,
      onListen: () {
        upstream = _inner.listen(
          (chunk) {
            if (_collector.isAccepting) body.add(chunk);
            events.add(chunk);
          },
          onError: (Object error, StackTrace stack) {
            finish(error);
            events.addError(error, stack);
          },
          onDone: () {
            finish();
            events.close();
          },
        );
      },
      onPause: () => upstream.pause(),
      onResume: () => upstream.resume(),
      onCancel: () {
        if (events.isClosed) return null;
        finish('Response stream cancelled');
        return upstream.cancel();
      },
    );
    return events.stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  X509Certificate? get certificate => _inner.certificate;

  @override
  HttpClientResponseCompressionState get compressionState =>
      _inner.compressionState;

  @override
  HttpConnectionInfo? get connectionInfo => _inner.connectionInfo;

  @override
  int get contentLength => _inner.contentLength;

  @override
  List<Cookie> get cookies => _inner.cookies;

  @override
  Future<Socket> detachSocket() async {
    final socket = await _inner.detachSocket();
    _collector.recordComplete(
      _txId,
      statusCode: statusCode,
      responseHeaders: _extractHeaders(headers),
    );
    return socket;
  }

  @override
  HttpHeaders get headers => _inner.headers;

  @override
  bool get isRedirect => _inner.isRedirect;

  @override
  bool get persistentConnection => _inner.persistentConnection;

  @override
  String get reasonPhrase => _inner.reasonPhrase;

  @override
  Future<HttpClientResponse> redirect([
    String? method,
    Uri? url,
    bool? followLoops,
  ]) => _inner.redirect(method, url, followLoops);

  @override
  List<RedirectInfo> get redirects => _inner.redirects;

  @override
  int get statusCode => _inner.statusCode;
}

Map<String, List<String>> _extractHeaders(HttpHeaders headers) {
  final map = <String, List<String>>{};
  headers.forEach((name, values) {
    map[name] = List<String>.unmodifiable(values);
  });
  return map;
}
