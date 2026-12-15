import 'package:flutter/foundation.dart';

/// Represents an application environment preset selectable inside System Tools.
@immutable
class DebugEnvOption {
  /// Creates an environment preset with a [name] and [baseUrl].
  const DebugEnvOption({
    required this.name,
    required this.baseUrl,
    this.description,
    this.metadata = const <String, Object?>{},
  });

  /// Display name such as `Dev`, `Staging`, or `Production`.
  final String name;

  /// Primary API base URL or endpoint label for this environment.
  final String baseUrl;

  /// Optional secondary caption shown under the name.
  final String? description;

  /// Optional arbitrary key-value hints attached to this environment.
  final Map<String, Object?> metadata;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DebugEnvOption &&
            other.name == name &&
            other.baseUrl == baseUrl;
  }

  @override
  int get hashCode => Object.hash(name, baseUrl);
}
