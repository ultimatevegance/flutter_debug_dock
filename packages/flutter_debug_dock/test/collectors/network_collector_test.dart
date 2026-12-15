import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NetworkCollector', () {
    test('rejects invalid capacity and prevents ambiguous pending IDs', () {
      expect(() => NetworkCollector(capacity: 0), throwsRangeError);
      final collector = NetworkCollector();
      addTearDown(collector.dispose);
      final uri = Uri.parse('https://example.com');
      collector.recordPending(id: 'req_1', method: 'GET', uri: uri);
      expect(collector.recordPending(method: 'POST', uri: uri), 'req_2');
      expect(
        () => collector.recordPending(id: 'req_1', method: 'GET', uri: uri),
        throwsArgumentError,
      );
    });

    test('ignores duplicate terminal events and late callbacks after stop', () {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);
      final url = Uri.parse('https://example.com');
      final id = collector.recordPending(method: 'GET', uri: url);
      collector.recordFailure(id, error: 'first failure');
      collector.recordFailure(id, error: 'second failure');
      collector.recordComplete(id, statusCode: 200);
      expect(collector.entries.single.error, 'first failure');
      expect(collector.failureBadge.value?.count, 1);
      final lateId = collector.recordPending(method: 'GET', uri: url);
      collector.stop();
      collector.recordPending(method: 'GET', uri: url);
      collector.start();
      collector.recordComplete(lateId, statusCode: 500);
      expect(collector.entries, hasLength(1));
      expect(collector.failureBadge.value?.count, 1);
    });

    test('masks credentials at capture and drops unsafe replay data', () async {
      final collector = NetworkCollector(
        redactor: const NetworkRedactor(extraKeys: {'X-App-Key'}),
      );
      addTearDown(collector.dispose);
      final id = collector.recordPending(
        method: 'POST',
        uri: Uri.parse(
          'https://user:private@example.org/?q=x&q=y&access_token=private#private',
        ),
        requestHeaders: const {
          'AUTHORIZATION': ['private'],
          'Cookie': ['private'],
          'x-app-key': ['private'],
        },
        requestBody: '{"keys":[{"clientSecret":"private"}],"valid":true}',
        replayCallback: () async =>
            fail('Sensitive request must not be replayed'),
      );
      collector.recordFailure(
        id,
        error: 'https://user:private@example.org/?token=private',
        responseHeaders: const {
          'Set-Cookie': ['private'],
        },
        responseBody: '%70assword=private&tag=ok',
      );
      final record = collector.entries.single;
      expect(record.uri.userInfo, isEmpty);
      expect(record.uri.queryParametersAll['q'], ['x', 'y']);
      expect(record.uri.queryParameters['access_token'], '[redacted]');
      expect(
        record.requestBody,
        '{"keys":[{"clientSecret":"[redacted]"}],"valid":true}',
      );
      expect(record.responseBody, '%70assword=[redacted]&tag=ok');
      expect(record.responseHeaders['Set-Cookie'], ['[redacted]']);
      expect(record.error, isNot(contains('private')));
      expect(record.toCurlCommand(), isNot(contains('private')));
      expect(record.canReplay, isFalse);
      expect(record.replayCallback, isNull);
      await expectLater(collector.replay(record), throwsStateError);
    });

    test(
      'filters direct records and quotes unusual method names as one argument',
      () {
        final collector = NetworkCollector();
        addTearDown(collector.dispose);
        final record = HttpTransactionRecord(
          id: 'a',
          method: 'T EST',
          uri: Uri.parse('https://example.com?api_key=private'),
          startTime: DateTime(2026),
          state: HttpTransactionState.completed,
          requestHeaders: const {
            'Proxy-Authorization': ['private'],
          },
          requestBody: '{"password":"private',
        );
        expect(record.toCurlCommand(), startsWith("curl -X 'T EST' --url "));
        expect(record.toCurlCommand(), isNot(contains('private')));
        collector.recordDirect(record);
        final captured = collector.entries.single;
        expect(captured.requestBody, isNot(contains('private')));
        expect(captured.uri.queryParameters['api_key'], '[redacted]');
        expect(captured.requestHeaders['Proxy-Authorization'], ['[redacted]']);
      },
    );

    test('should transition a transaction from pending to completed with timing and headers', () {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      final startTime = DateTime(2026, 1, 1, 12, 0, 0, 0);
      final endTime = DateTime(2026, 1, 1, 12, 0, 0, 150);
      final sourceHeaders = <String, List<String>>{
        'Accept': <String>['application/json'],
      };

      final txId = collector.recordPending(
        method: 'post',
        uri: Uri.parse('https://api.example.com/orders'),
        startTime: startTime,
        requestHeaders: sourceHeaders,
        requestBody: '{"sku":"A1"}',
        requestSizeBytes: 12,
      );

      // Mutating caller map after capture must not mutate the stored record.
      sourceHeaders['Accept']!.add('text/plain');
      sourceHeaders['X-Mutated'] = <String>['ignored'];

      expect(collector.entries, hasLength(1));
      final pending = collector.entries.single;
      expect(pending.id, txId);
      expect(pending.method, 'POST');
      expect(pending.state, HttpTransactionState.pending);
      expect(pending.statusCode, isNull);
      expect(pending.durationMs, isNull);
      expect(pending.isFailure, isFalse);
      expect(pending.requestHeaders['Accept'], <String>['application/json']);
      expect(pending.requestHeaders.containsKey('X-Mutated'), isFalse);

      collector.recordComplete(
        txId,
        statusCode: 201,
        responseHeaders: <String, List<String>>{
          'content-type': <String>['application/json'],
        },
        responseBody: '{"id":99}',
        responseSizeBytes: 9,
        endTime: endTime,
      );

      expect(collector.entries, hasLength(1));
      final completed = collector.entries.single;
      expect(completed.state, HttpTransactionState.completed);
      expect(completed.statusCode, 201);
      expect(completed.endTime, endTime);
      expect(completed.durationMs, 150);
      expect(completed.responseBody, '{"id":99}');
      expect(completed.responseSizeBytes, 9);
      expect(completed.responseHeaders['content-type'], <String>[
        'application/json',
      ]);
      expect(completed.isFailure, isFalse);
      expect(collector.failureBadge.value, isNull);
    });

    test(
      'should clamp negative elapsed durations to zero and ignore unknown IDs',
      () {
        final collector = NetworkCollector();
        addTearDown(collector.dispose);

        final startTime = DateTime(2026, 1, 1, 12, 0, 1);
        final earlierEndTime = DateTime(2026, 1, 1, 12, 0, 0);

        final txId = collector.recordPending(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/ping'),
          startTime: startTime,
        );

        collector.recordComplete(
          txId,
          statusCode: 200,
          endTime: earlierEndTime,
        );
        collector.recordComplete('non_existent', statusCode: 404);
        collector.recordFailure('non_existent', error: 'ignored');

        expect(collector.entries, hasLength(1));
        expect(collector.entries.single.durationMs, 0);
        expect(collector.failureBadge.value, isNull);
      },
    );

    test('should record failures, increment failureBadge, and clear badge on markFailuresRead and clear', () {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      final firstId = collector.recordPending(
        method: 'GET',
        uri: Uri.parse('https://api.example.com/fail-network'),
      );
      collector.recordFailure(
        firstId,
        error: 'SocketException: connection reset',
        durationMs: 42,
      );

      expect(collector.entries, hasLength(1));
      final failed = collector.entries.single;
      expect(failed.state, HttpTransactionState.failed);
      expect(failed.statusCode, isNull);
      expect(failed.error, 'SocketException: connection reset');
      expect(failed.durationMs, 42);
      expect(failed.isFailure, isTrue);
      expect(
        collector.failureBadge.value,
        const DebugBadge(count: 1, isError: true),
      );

      final secondId = collector.recordPending(
        method: 'GET',
        uri: Uri.parse('https://api.example.com/missing'),
      );
      collector.recordComplete(
        secondId,
        statusCode: 404,
        responseBody: '{"error":"not found"}',
        responseSizeBytes: 21,
      );

      expect(collector.entries[1].state, HttpTransactionState.completed);
      expect(collector.entries[1].isFailure, isTrue);
      expect(
        collector.failureBadge.value,
        const DebugBadge(count: 2, isError: true),
      );

      collector.markFailuresRead();
      expect(collector.failureBadge.value, isNull);
      expect(collector.entries, hasLength(2));

      final thirdId = collector.recordPending(
        method: 'POST',
        uri: Uri.parse('https://api.example.com/fail-500'),
      );
      collector.recordFailure(
        thirdId,
        error: 'Internal Server Error',
        statusCode: 500,
      );
      expect(
        collector.failureBadge.value,
        const DebugBadge(count: 1, isError: true),
      );

      collector.clear();
      expect(collector.entries, isEmpty);
      expect(collector.reversedEntries, isEmpty);
      expect(collector.failureBadge.value, isNull);
    });

    test(
      'should evict oldest transactions in FIFO order when exceeding capacity',
      () {
        final collector = NetworkCollector(capacity: 2);
        addTearDown(collector.dispose);

        final id1 = collector.recordPending(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/1'),
        );
        final id2 = collector.recordPending(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/2'),
        );
        final id3 = collector.recordPending(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/3'),
        );

        expect(id1, isNot(id2));
        expect(collector.entries.map((record) => record.id).toList(), <String>[
          id2,
          id3,
        ]);
        expect(
          collector.reversedEntries.map((record) => record.id).toList(),
          <String>[id3, id2],
        );
      },
    );

    test('should invoke custom replayCallback when replay is called', () async {
      final collector = NetworkCollector();
      addTearDown(collector.dispose);

      var replayed = false;
      final txId = collector.recordPending(
        method: 'GET',
        uri: Uri.parse('https://api.example.com/items'),
        replayCallback: () async {
          replayed = true;
        },
      );
      collector.recordComplete(txId, statusCode: 200);

      await collector.replay(collector.entries.single);
      expect(replayed, isTrue);
    });
  });

  group('HttpTransactionRecord', () {
    test('should build a curl command escaping single quotes and formatting method, headers, and body', () {
      final record = HttpTransactionRecord(
        id: 'req_1',
        method: 'post',
        uri: Uri.parse("https://api.example.com/search?q=it's"),
        startTime: DateTime(2026, 1, 1),
        state: HttpTransactionState.completed,
        statusCode: 200,
        requestHeaders: const <String, List<String>>{
          'Content-Length': <String>['123'],
          'Authorization': <String>['private'],
          'X-Note': <String>["somebody's"],
          'Accept': <String>['application/json', 'text/plain'],
        },
        requestBody: '{"note":"don\'t panic"}',
      );

      final curl = record.toCurlCommand();

      expect(
        curl,
        "curl -X POST --url 'https://api.example.com/search?q=it'\\''s' \\\n"
        "  -H 'Authorization: [redacted]' \\\n"
        "  -H 'X-Note: somebody'\\''s' \\\n"
        "  -H 'Accept: application/json, text/plain' \\\n"
        '  --data-raw \'{"note":"don\'\\\'\'t panic"}\'',
      );
      expect(curl, isNot(contains('Content-Length')));
    });

    test('should omit --data-raw in toCurlCommand when requestBody is null or empty', () {
      final record = HttpTransactionRecord(
        id: 'req_2',
        method: 'get',
        uri: Uri.parse('https://api.example.com/status'),
        startTime: DateTime(2026, 1, 1),
        state: HttpTransactionState.completed,
        statusCode: 200,
        requestBody: '',
      );

      expect(
        record.toCurlCommand(),
        "curl -X GET --url 'https://api.example.com/status'",
      );
    });
  });
}
