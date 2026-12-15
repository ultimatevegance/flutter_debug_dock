import 'dart:async';

import 'package:flutter/widgets.dart';

/// Custom one-tap developer shortcut shown in System Controls and searchable
/// directly from the Dock Command Bar.
@immutable
class DebugQuickAction {
  /// Creates a [DebugQuickAction].
  const DebugQuickAction({
    required this.id,
    required this.title,
    required this.icon,
    required this.onInvoke,
    this.subtitle,
  });

  /// Unique action identifier.
  final String id;

  /// Short action label.
  final String title;

  /// Optional secondary caption describing what this action triggers.
  final String? subtitle;

  /// Icon displayed beside [title].
  final IconData icon;

  /// Callback executed when the user activates this shortcut.
  final FutureOr<void> Function(BuildContext context) onInvoke;
}
