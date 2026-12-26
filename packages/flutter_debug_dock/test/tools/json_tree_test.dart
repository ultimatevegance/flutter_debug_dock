import 'dart:convert';

import 'package:flutter_debug_dock/src/tools/network/json_tree.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'search counts literal occurrences in keys and values in display order',
    () {
      final tree = JsonTree({
        'a.b': '🧭A.Ba.b',
        'acb': [true, null, 42, 'A.b'],
      })..search('a.b');
      final first = tree.visible[1];
      expect(tree.count, 4);
      expect(tree.hitsFor(first), [
        (node: first, start: 0, end: 3),
        (node: first, start: 8, end: 11),
        (node: first, start: 11, end: 14),
      ]);
      tree.move(-1);
      expect(tree.active!.node.path, 'acb[3]');
      tree.move(1);
      expect(tree.active!.node, first);
      for (final query in ['TRUE', 'null', '42']) {
        tree.search(query);
        expect(tree.count, 1);
        expect(tree.active!.node.clipboardValue, query.toLowerCase());
      }
      // Indices and container counts are not part of the JSON text.
      tree.search('[0]');
      expect(tree.active, isNull);
      tree.move(1);
      expect(tree.count, 0);
    },
  );

  test(
    'a search opens nested branches temporarily and respects manual folds',
    () {
      final tree = JsonTree({
        'data': {
          'order': {
            'payment': {'status': 'failed'},
          },
        },
        'items': ['failed'],
      });
      expect(tree.visible.map((node) => node.label), [
        '',
        'data',
        'order',
        'items',
        '[0]',
      ]);
      tree.toggle(tree.visible[1]);
      final before = tree.visible.toList();
      tree.search('failed');
      expect(tree.active!.node.path, 'data.order.payment.status');
      expect(tree.visible, contains(tree.active!.node));
      tree.toggle(tree.visible.first);
      expect(tree.visible, hasLength(1));
      tree.move(1);
      expect(tree.active!.node.path, 'items[0]');
      expect(tree.visible, contains(tree.active!.node));
      tree.search('missing');
      expect(tree.count, 0);
      tree.search('');
      expect(tree.visible, before);
      expect(tree.searching, isFalse);
      tree.expandAll(true);
      expect(tree.visible, hasLength(7));
      tree.expandAll(false);
      expect(tree.visible, hasLength(1));
    },
  );

  test(
    'paths distinguish indexes and arbitrary object keys; values round-trip',
    () {
      final payload = [
        {
          'user.name': {
            '0': {
              '': {'a"b': 'line\nbreak'},
            },
          },
          'items': [
            {'id': 42},
          ],
          '键': <String, Object?>{},
          '[0]': <Object?>[],
        },
      ];
      final tree = JsonTree(payload)..expandAll(true);
      final paths = {for (final node in tree.visible) node.path: node};
      expect(
        paths[r'[0]["user.name"]["0"][""]["a\"b"]']!.clipboardValue,
        'line\nbreak',
      );
      expect(paths['[0].items[0].id']!.clipboardValue, '42');
      expect(paths['[0]["键"]']!.clipboardValue, '{}');
      expect(paths['[0]["[0]"]']!.clipboardValue, '[]');
      expect(jsonDecode(paths['[0]']!.clipboardValue!), payload.first);
    },
  );
}
