import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_debug_dock_dio/flutter_debug_dock_dio.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _MockAdapterHandler = Future<ResponseBody> Function(
  RequestOptions options,
  List<int> requestBytes,
);

class _InMemoryHttpClientAdapter implements HttpClientAdapter {
  _InMemoryHttpClientAdapter(this._handler);

  final _MockAdapterHandler _handler;
  final List<RequestOptions> recordedRequests = <RequestOptions>[];
  final List<String> recordedRequestBodies = <String>[];
  bool isClosed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    recordedRequests.add(options);
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    recordedRequestBodies.add(utf8.decode(bytes, allowMalformed: true));
    return _handler(options, bytes);
  }

  @override
  void close({bool force = false}) {
    isClosed = true;
  }
}

void main() {
  group('DebugKitDioInterceptor', () {
    test(
      'leaves requests alone when disabled and after collector shutdown',
      () async {
        final collector = NetworkCollector();
        addTearDown(collector.dispose);
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
        addTearDown(dio.close);
        dio.httpClientAdapter = _InMemoryHttpClientAdapter(
          (options, _) async => ResponseBody.fromString('ok', 200),
        );
        dio.interceptors.add(
          DebugKitDioInterceptor(collector: collector, enabled: false),
        );
        expect((await dio.get<String>('/test')).data, 'ok');
        dio.interceptors.add(DebugKitDioInterceptor(collector: collector));
        collector.stop();
        expect((await dio.get<String>('/test')).data, 'ok');
        expect(collector.entries, isEmpty);
      },
    );

    test(
      'filters credentials without modifying the request sent to Dio',
      () async {
        final collector = NetworkCollector();
        addTearDown(collector.dispose);
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
        addTearDown(dio.close);
        final adapter = _InMemoryHttpClientAdapter(
          (options, _) async => ResponseBody.fromString(
            '{"access_token":"private"}',
            200,
            headers: {
              'content-type': ['application/json'],
            },
          ),
        );
        dio.httpClientAdapter = adapter;
        dio.interceptors.add(
          DebugKitDioInterceptor(collector: collector, dio: dio),
        );
        final response = await dio.post<Map<String, dynamic>>(
          '/login',
          options: Options(
            headers: {'Authorization': 'private'},
            extra: {'trace': 42},
          ),
          data: {'password': 'private'},
        );
        expect(adapter.recordedRequests.single.extra, {'trace': 42});
        expect(
          adapter.recordedRequests.single.headers['Authorization'],
          'private',
        );
        expect(adapter.recordedRequestBodies.single, contains('private'));
        expect(response.data!['access_token'], 'private');
        final record = collector.entries.single;
        expect(record.toCurlCommand(), isNot(contains('private')));
        expect(record.responseBody, isNot(contains('private')));
        expect(record.canReplay, isFalse);
        expect(record.replayCallback, isNull);
      },
    );

    test(
      'does not replay truncated requests or retain opt-out body previews',
      () async {
        for (final limit in [0, 4]) {
          final collector = NetworkCollector();
          addTearDown(collector.dispose);
          final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
          addTearDown(dio.close);
          dio.httpClientAdapter = _InMemoryHttpClientAdapter(
            (_, _) async => ResponseBody.fromString('result', 200),
          );
          dio.interceptors.add(
            DebugKitDioInterceptor(
              collector: collector,
              dio: dio,
              maxBodyLength: limit,
            ),
          );
          await dio.post<String>('/test', data: 'secret body');
          final entry = collector.entries.single;
          expect(entry.canReplay, isFalse);
          expect(entry.requestBody, limit == 0 ? isNull : 'secr');
          expect(entry.responseBody, limit == 0 ? isNull : 'resu');
        }
      },
    );

    test('keeps transaction IDs local to each interceptor', () async {
      final first = NetworkCollector();
      final second = NetworkCollector()..allocateId();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      addTearDown(dio.close);
      dio.httpClientAdapter = _InMemoryHttpClientAdapter(
        (_, _) async => ResponseBody.fromString('ok', 200),
      );
      dio.interceptors.add(DebugKitDioInterceptor(collector: first));
      dio.interceptors.add(DebugKitDioInterceptor(collector: second));
      await dio.get<String>('/health');
      expect(first.entries.single.statusCode, 200);
      expect(second.entries.single.statusCode, 200);
      expect(first.entries.single.id, isNot(second.entries.single.id));
    });

    test('should capture a 200 GET JSON response with headers, status, body, and duration', () async {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      final responsePayload = <String, dynamic>{
        'users': <Map<String, dynamic>>[
          <String, dynamic>{'id': 1, 'name': 'Ada Lovelace'},
        ],
        'page': 2,
      };

      final adapter = _InMemoryHttpClientAdapter((options, _) async {
        return ResponseBody.fromString(
          jsonEncode(responsePayload),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            'x-request-id': <String>['trace-200'],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        DebugKitDioInterceptor(collector: collector, dio: dio),
      );
      addTearDown(dio.close);

      final response = await dio.get<Map<String, dynamic>>(
        '/users',
        queryParameters: <String, dynamic>{'page': 2},
        options: Options(headers: <String, dynamic>{'x-client': 'debug-kit'}),
      );

      expect(response.statusCode, 200);
      expect(collector.entries, hasLength(1));

      final record = collector.entries.single;
      final expectedBody = const JsonEncoder.withIndent('  ')
          .convert(responsePayload);

      expect(record.method, 'GET');
      expect(record.uri.toString(), 'https://api.example.com/users?page=2');
      expect(record.state, HttpTransactionState.completed);
      expect(record.statusCode, 200);
      expect(record.isFailure, isFalse);
      expect(record.requestHeaders['x-client'], <String>['debug-kit']);
      expect(record.responseHeaders['x-request-id'], <String>['trace-200']);
      expect(record.responseBody, expectedBody);
      expect(record.responseSizeBytes, utf8.encode(expectedBody).length);
      expect(record.durationMs, isNotNull);
      expect(record.durationMs, greaterThanOrEqualTo(0));
      expect(record.replayCallback, isNotNull);
      expect(collector.failureBadge.value, isNull);
    });

    test('should capture a POST JSON request body and response body', () async {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      final requestPayload = <String, dynamic>{
        'title': 'Inspect payload',
        'priority': 1,
      };
      final responsePayload = <String, dynamic>{
        'id': 'item_42',
        'created': true,
      };

      final adapter = _InMemoryHttpClientAdapter((options, _) async {
        return ResponseBody.fromString(
          jsonEncode(responsePayload),
          201,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        DebugKitDioInterceptor(collector: collector, dio: dio),
      );
      addTearDown(dio.close);

      final response = await dio.post<Map<String, dynamic>>(
        '/items',
        data: requestPayload,
      );

      expect(response.statusCode, 201);
      expect(collector.entries, hasLength(1));

      final record = collector.entries.single;
      final expectedReqBody = const JsonEncoder.withIndent('  ')
          .convert(requestPayload);
      final expectedResBody = const JsonEncoder.withIndent('  ')
          .convert(responsePayload);

      expect(record.method, 'POST');
      expect(record.state, HttpTransactionState.completed);
      expect(record.statusCode, 201);
      expect(record.requestBody, expectedReqBody);
      expect(record.requestSizeBytes, utf8.encode(expectedReqBody).length);
      expect(record.responseBody, expectedResBody);
      expect(record.responseSizeBytes, utf8.encode(expectedResBody).length);
      expect(jsonDecode(adapter.recordedRequestBodies.single), requestPayload);
    });

    test('should capture a 500 DioException as failed transaction and increment failureBadge', () async {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      final errorPayload = <String, dynamic>{'error': 'internal_error'};
      final adapter = _InMemoryHttpClientAdapter((options, _) async {
        return ResponseBody.fromString(
          jsonEncode(errorPayload),
          500,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            'x-error-code': <String>['E500'],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        DebugKitDioInterceptor(collector: collector, dio: dio),
      );
      addTearDown(dio.close);

      await expectLater(
        () => dio.get<Object?>('/boom'),
        throwsA(isA<DioException>()),
      );

      expect(collector.entries, hasLength(1));
      final record = collector.entries.single;
      final expectedErrorBody = const JsonEncoder.withIndent('  ')
          .convert(errorPayload);

      expect(record.state, HttpTransactionState.failed);
      expect(record.statusCode, 500);
      expect(record.isFailure, isTrue);
      expect(record.error, isNotNull);
      expect(record.error, isNotEmpty);
      expect(record.responseHeaders['x-error-code'], <String>['E500']);
      expect(record.responseBody, expectedErrorBody);
      expect(record.responseSizeBytes, utf8.encode(expectedErrorBody).length);
      expect(
        collector.failureBadge.value,
        const DebugBadge(count: 1, isError: true),
      );
    });

    test('should execute replayCallback via collector.replay and produce a second recorded transaction', () async {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      var callCount = 0;
      final adapter = _InMemoryHttpClientAdapter((options, _) async {
        callCount++;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'attempt': callCount}),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        DebugKitDioInterceptor(collector: collector, dio: dio),
      );
      addTearDown(dio.close);

      await dio.post<Map<String, dynamic>>(
        '/replay-target',
        data: <String, dynamic>{'action': 'ping'},
        options: Options(headers: <String, dynamic>{'x-trace': 'replay-test'}),
      );

      expect(collector.entries, hasLength(1));
      final firstRecord = collector.entries.first;
      expect(firstRecord.replayCallback, isNotNull);

      await collector.replay(firstRecord);

      expect(callCount, 2);
      expect(collector.entries, hasLength(2));

      final secondRecord = collector.entries[1];
      expect(secondRecord.id, isNot(firstRecord.id));
      expect(secondRecord.method, firstRecord.method);
      expect(secondRecord.uri, firstRecord.uri);
      expect(secondRecord.requestBody, firstRecord.requestBody);
      expect(secondRecord.requestHeaders['x-trace'], <String>['replay-test']);
      expect(secondRecord.state, HttpTransactionState.completed);
      expect(secondRecord.statusCode, 200);
      expect(jsonDecode(secondRecord.responseBody!), <String, dynamic>{
        'attempt': 2,
      });
      expect(adapter.recordedRequests[0].extra, isEmpty);
      expect(adapter.recordedRequests[1].extra, isEmpty);
    });

    test(
      'should format FormData fields/files and binary byte payloads',
      () async {
        final collector = NetworkCollector();
        addTearDown(collector.dispose);

        final adapter = _InMemoryHttpClientAdapter((options, _) async {
          return ResponseBody.fromBytes(
            Uint8List.fromList(<int>[1, 2, 3, 4]),
            200,
          );
        });

        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
        dio.httpClientAdapter = adapter;
        dio.interceptors.add(
          DebugKitDioInterceptor(collector: collector, dio: dio),
        );
        addTearDown(dio.close);

        final formData = FormData.fromMap(<String, dynamic>{
          'tag': 'avatar',
          'file': MultipartFile.fromBytes(<int>[
            10,
            20,
            30,
            40,
            50,
          ], filename: 'photo.png'),
        });

        await dio.post<List<int>>(
          '/upload',
          data: formData,
          options: Options(responseType: ResponseType.bytes),
        );

        expect(collector.entries, hasLength(1));

        final uploadRecord = collector.entries.single;
        expect(uploadRecord.requestBody, contains('tag: avatar'));
        expect(uploadRecord.requestBody, contains('photo.png'));
        expect(uploadRecord.requestBody, contains('5 bytes'));
        expect(uploadRecord.responseBody, '<4 bytes>');
        expect(uploadRecord.responseSizeBytes, 4);
        expect(uploadRecord.canReplay, isFalse);
      },
    );

    test('should safely truncate bodies exceeding maxBodyLength without splitting UTF-16 surrogates', () async {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      // 'a' * 6 + '😀' (2 UTF-16 code units at indices 6 and 7) + tail.
      // With maxBodyLength = 23 and 16-char suffix ('\n... (truncated)'),
      // rawCutIndex is 7, which falls right after the high surrogate and must
      // step back to 6.
      const longText = 'aaaaaa😀bbbbbbbbbbbbbbbbbbbb';
      final adapter = _InMemoryHttpClientAdapter((options, _) async {
        return ResponseBody.fromString(longText, 200);
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        DebugKitDioInterceptor(
          collector: collector,
          dio: dio,
          maxBodyLength: 23,
        ),
      );
      addTearDown(dio.close);

      await dio.get<String>('/long-text');

      expect(collector.entries, hasLength(1));
      final textRecord = collector.entries.single;
      expect(textRecord.responseBody, 'aaaaaa\n... (truncated)');
      expect(textRecord.responseBody!.length, lessThanOrEqualTo(23));
      expect(
        textRecord.responseBody!.codeUnits.where(
          (unit) => unit >= 0xD800 && unit <= 0xDFFF,
        ),
        isEmpty,
      );
    });

    test('should omit replayCallback when dio is omitted and fall back to DebugKitController.instance.networkCollector', () async {
      final defaultCollector = DebugKitController.instance.networkCollector;
      defaultCollector.clear();
      addTearDown(defaultCollector.clear);

      final adapter = _InMemoryHttpClientAdapter((options, _) async {
        return ResponseBody.fromString('ok', 200);
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(DebugKitDioInterceptor());
      addTearDown(dio.close);

      await dio.get<String>('/health');

      expect(defaultCollector.entries, hasLength(1));
      final record = defaultCollector.entries.single;
      expect(record.method, 'GET');
      expect(record.statusCode, 200);
      expect(record.responseBody, 'ok');
      expect(record.replayCallback, isNull);
    });
  });
}
