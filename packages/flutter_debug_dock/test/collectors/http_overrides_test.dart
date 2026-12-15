import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';

class _HostOverrides extends HttpOverrides {
  @override
  String findProxyFromEnvironment(Uri url, Map<String, String>? environment) =>
      'DIRECT';
}

void main() {
  group('DebugHttpOverrides', () {
    late HttpServer server;
    late NetworkCollector collector;
    late HttpClient client;
    late Uri url;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      url = Uri.parse('http://127.0.0.1:${server.port}/echo');
      collector = NetworkCollector();
      client = DebugHttpOverrides(collector: collector).createHttpClient(null)
        ..findProxy = (_) => 'DIRECT';
    });

    tearDown(() async {
      client.close(force: true);
      await server.close(force: true);
      collector.dispose();
    });

    test(
      'preserves a single-pass upload, UTF-8 and drain completion',
      () async {
        var passes = 0;
        Iterable<String> fields() sync* {
          passes++;
          yield 'hello';
          yield '你好';
        }

        final received = Completer<String>();
        server.listen((req) async {
          received.complete(await utf8.decoder.bind(req).join());
          req.response.headers.contentType = ContentType.json;
          req.response.write('{"token":"secret","ok":true}');
          await req.response.close();
        });

        final req = await client.postUrl(url);
        req.headers.contentType = ContentType.text;
        req.writeAll(fields(), '|');
        req.writeCharCode(0x1f4e6);
        req.writeln(null);
        final done = req.done;
        final response = await req.close();
        expect(await done, same(response));
        expect(await req.close(), same(response));
        await response.drain<void>();
        expect(passes, 1);
        const text = 'hello|你好📦null\n';
        expect(await received.future, text);
        final record = collector.entries.single;
        expect(record.requestBody, text);
        expect(record.requestSizeBytes, utf8.encode(text).length);
        expect(record.responseBody, '{"token":"[redacted]","ok":true}');
        expect(record.statusCode, 200);
        expect(record.canReplay, isTrue);
      },
    );

    test('preserves large responses, omits oversized previews and prevents partial replay', () async {
      final bytes = List.filled(300000, 65);
      server.listen((req) async {
        await req.drain<void>();
        req.response.add(bytes);
        await req.response.close();
      });
      final req = await client.postUrl(url);
      await req.addStream(Stream.value(bytes));
      final response = await req.close();
      final count = await response.fold<int>(
        0,
        (total, chunk) => total + chunk.length,
      );
      expect(count, bytes.length);
      final entry = collector.entries.single;
      expect(entry.canReplay, isFalse);
      expect(entry.responseBody, '<300000 bytes omitted>');
      expect(entry.responseSizeBytes, count);
      expect(entry.requestSizeBytes, count);
    });

    test(
      'forwards cancellation and permits pausing without losing bytes',
      () async {
        final sent = Completer<HttpResponse>();
        server.listen((req) async {
          sent.complete(req.response);
          req.response.bufferOutput = false;
          req.response.write('first');
          await req.response.flush();
        });
        final response = await (await client.getUrl(url)).close();
        final chunk = Completer<List<int>>();
        final sub = response.listen(chunk.complete);
        sub.pause();
        sub.resume();
        expect(utf8.decode(await chunk.future), 'first');
        final cancel = sub.cancel();
        await (await sent.future).close();
        await cancel;
        expect(collector.entries.single.error, contains('cancelled'));
      },
    );

    test(
      'does not promote a zone override to global or replace a newer hook',
      () {
        final original = Zone.root.run(() => HttpOverrides.current);
        addTearDown(() {
          DebugHttpOverrides.uninstall();
          HttpOverrides.global = original;
        });
        final host = _HostOverrides();
        HttpOverrides.global = host;
        HttpOverrides.runWithHttpOverrides(() {
          DebugHttpOverrides.install(collector);
          expect(HttpOverrides.current, isNot(isA<DebugHttpOverrides>()));
          DebugHttpOverrides.uninstall();
        }, _HostOverrides());
        expect(HttpOverrides.current, same(host));
        DebugHttpOverrides.install(collector);
        expect(
          HttpOverrides.current!.findProxyFromEnvironment(url, null),
          'DIRECT',
        );
        final newer = _HostOverrides();
        HttpOverrides.global = newer;
        DebugHttpOverrides.uninstall();
        expect(HttpOverrides.current, same(newer));
      },
    );

    test('cached clients stop observing on uninstall', () async {
      final original = HttpOverrides.current;
      addTearDown(DebugHttpOverrides.uninstall);
      DebugHttpOverrides.install(collector);
      final cached = HttpClient()..findProxy = (_) => 'DIRECT';
      addTearDown(() => cached.close(force: true));
      DebugHttpOverrides.uninstall();
      expect(HttpOverrides.current, same(original));
      server.listen((req) => req.response.close());
      await (await (await cached.getUrl(url)).close()).drain<void>();
      expect(collector.entries, isEmpty);
    });
  });
}
