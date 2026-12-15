import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;

class _Tool extends DebugTool {
  const _Tool(this.id, this.title);
  @override
  final String id;
  @override
  final String title;
  @override
  String get subtitle => 'Host test';
  @override
  IconData get icon => Icons.info_outline;
  @override
  DebugToolCategory get category => DebugToolCategory.system;
}

void main() {
  test(
    'restores the original host settings while preserving newer changes',
    () {
      final paint = debugPaintSizeEnabled;
      final rainbow = debugRepaintRainbowEnabled;
      final dilation = timeDilation;
      final controller = DebugKitController();
      try {
        debugPaintSizeEnabled = true;
        debugRepaintRainbowEnabled = true;
        timeDilation = 2;
        controller.setLayoutBoundsEnabled(false);
        controller.setRepaintRainbowEnabled(false);
        controller.setSlowAnimationFactor(4);
        timeDilation = 3;
        controller.dispose();
        expect(debugPaintSizeEnabled, isTrue);
        expect(debugRepaintRainbowEnabled, isTrue);
        expect(timeDilation, 3);
      } finally {
        debugPaintSizeEnabled = paint;
        debugRepaintRainbowEnabled = rainbow;
        timeDilation = dilation;
      }
    },
  );

  testWidgets(
    'disabling restores host hooks and preserves prestarted collectors',
    (tester) async {
      final original = HttpOverrides.current;
      final controller = DebugKitController();
      addTearDown(controller.dispose);
      controller.channelCollector.start();
      final store = controller.storageAdapters.single;
      final next = MapStorageAdapter(name: 'Injected');
      Widget host(bool enabled) => DebugKit(
        enabled: enabled,
        controller: controller,
        storageAdapters: [next],
        child: const SizedBox.expand(),
      );
      await tester.pumpWidget(host(true));
      expect(controller.storageAdapters.single, same(next));
      expect(controller.networkCollector.isActive, isTrue);
      controller.setSlowAnimationFactor(3);
      controller.setLayoutBoundsEnabled(true);
      controller.setRepaintRainbowEnabled(true);
      controller.setTextScaleOverride(1.5);
      await tester.pumpWidget(host(false));
      expect(timeDilation, 1);
      expect(debugPaintSizeEnabled, isFalse);
      expect(debugRepaintRainbowEnabled, isFalse);
      expect(controller.textScaleOverride, isNull);
      expect(HttpOverrides.current, same(original));
      expect(controller.networkCollector.isActive, isFalse);
      expect(controller.channelCollector.isActive, isTrue);
      expect(controller.storageAdapters.single, same(store));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(host(true));
      expect(controller.networkCollector.isActive, isTrue);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'refreshes or removes custom tools without removing a host tool',
    (tester) async {
      final controller = DebugKitController();
      addTearDown(controller.dispose);
      const original = _Tool('host', 'Original');
      controller.registerTool(original);
      Widget host(List<DebugTool> tools) => DebugKit(
        controller: controller,
        enableHttpOverrides: false,
        customTools: tools,
        child: const SizedBox.expand(),
      );
      const first = _Tool('feature', 'First');
      const replacement = _Tool('feature', 'Replacement');
      await tester.pumpWidget(host([first, const _Tool('host', 'Other')]));
      controller.selectTool(first);
      await tester.pumpWidget(host([replacement]));
      expect(controller.activeSheetTool, isNull);
      expect(
        controller.tools.where((t) => t.id == 'feature').single,
        same(replacement),
      );
      await tester.pumpWidget(host([]));
      expect(controller.tools, isNot(contains(replacement)));
      expect(controller.tools, contains(original));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );
}
