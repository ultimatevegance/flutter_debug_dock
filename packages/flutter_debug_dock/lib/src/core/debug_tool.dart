import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'debug_kit_controller.dart';

/// Top-level grouping shown in the HeroUI dock filter tabs.
enum DebugToolCategory {
  all('All'),
  inspect('Inspect'),
  network('Network'),
  logs('Logs'),
  performance('Perf'),
  system('System');

  const DebugToolCategory(this.label);

  /// Display label for the category tab.
  final String label;
}

/// How a tool presents itself once launched from the dock.
enum DebugToolDisplayMode {
  /// Renders inside the draggable HeroUI dock bottom sheet.
  sheet,

  /// Hides the dock sheet and draws an interactive overlay above the host app.
  canvasOverlay,
}

/// Optional status indicator displayed on a tool card and HUD pill.
@immutable
class DebugBadge {
  /// Creates a badge showing either a numeric [count] or short [label].
  const DebugBadge({this.count, this.label, this.isError = false});

  /// Numeric unread or failure counter.
  final int? count;

  /// Optional custom string label when [count] is not used.
  final String? label;

  /// Whether this badge highlights an error or failure state.
  final bool isError;

  /// Formatted text rendered inside the badge chip.
  String get displayText {
    if (label != null) {
      return label!;
    }
    final value = count ?? 0;
    if (value > 99) {
      return '99+';
    }
    return '$value';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DebugBadge &&
            other.count == count &&
            other.label == label &&
            other.isError == isError;
  }

  @override
  int get hashCode => Object.hash(count, label, isError);
}

/// Contract implemented by every built-in or custom tool registered in DebugKit.
abstract class DebugTool {
  /// Enables subclasses with all-final fields to provide `const` constructors.
  const DebugTool();

  /// Unique identifier for this tool.
  String get id;

  /// Short tool title rendered on dock cards and headers.
  String get title;

  /// Concise one-line description shown on dock cards.
  String get subtitle;

  /// Icon representing this tool.
  IconData get icon;

  /// Category used to group this tool in the dock tabs.
  DebugToolCategory get category;

  /// Additional search keywords matched by the dock search field.
  List<String> get keywords => const <String>[];

  /// Whether this tool opens inside the dock sheet or as a full-screen
  /// interactive canvas overlay.
  DebugToolDisplayMode get displayMode => DebugToolDisplayMode.sheet;

  /// Optional live badge shown on the tool's dock tile.
  ValueListenable<DebugBadge?>? get badgeListenable => null;

  /// Invoked when the user opens this tool.
  void onOpen(DebugKitController controller) {}

  /// Invoked when the user closes this tool.
  void onClose(DebugKitController controller) {}

  /// Builds the tool body when [displayMode] is [DebugToolDisplayMode.sheet].
  Widget buildPanel(BuildContext context, DebugKitController controller) {
    return const SizedBox.shrink();
  }

  /// Builds the full-screen canvas overlay when [displayMode] is
  /// [DebugToolDisplayMode.canvasOverlay].
  Widget buildOverlay(BuildContext context, DebugKitController controller) {
    return const SizedBox.shrink();
  }
}
