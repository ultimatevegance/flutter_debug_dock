import 'package:flutter/widgets.dart';

import '../core/debug_tool.dart';
import '../l10n/dock_locale.dart';
import 'channel/channel_tool.dart';
import 'console/console_tool.dart';
import 'network/network_tool.dart';
import 'performance/performance_tool.dart';
import 'state/state_inspector_tool.dart';
import 'system/storage_tool.dart';
import 'system/system_controls_tool.dart';
import 'ui_inspector/alignment_ruler_tool.dart';
import 'ui_inspector/color_loupe_tool.dart';
import 'ui_inspector/widget_inspector_tool.dart';

/// Keep the public tool contract and English search terms stable. App-provided
/// tools own their labels, even when they reuse a built-in identifier.
extension ToolLabels on DebugTool {
  ({String title, String subtitle}) labels(BuildContext context) {
    final strings = context.dockL10n;
    final (name, hint) = switch (this) {
      ConsoleTool() => (strings.console, strings.consoleHint),
      NetworkTool() => (strings.network, strings.networkHint),
      StateInspectorTool() => (
        strings.stateInspector,
        strings.stateInspectorHint,
      ),
      PerformanceTool() => (strings.performance, strings.performanceHint),
      WidgetInspectorTool() => (strings.inspector, strings.inspectorHint),
      ColorLoupeTool() => (strings.loupe, strings.loupeHint),
      AlignmentRulerTool() => (strings.ruler, strings.rulerHint),
      ChannelTool() => (strings.channels, strings.channelsHint),
      SystemControlsTool() => (strings.systemEnv, strings.systemEnvHint),
      StorageTool() => (strings.storage, strings.storageHint),
      _ => (title, subtitle),
    };
    return (title: name, subtitle: hint);
  }
}
