import 'dart:convert';

/// Masks common credentials in network previews. Custom keys also apply to
/// query parameters, JSON fields, form values and headers.
///
/// Names are matched case-insensitively, ignoring hyphens and underscores.
/// This is a best-effort preview filter. Arbitrary text and binary formats may
/// contain additional private data. Always review exports before sharing.
class NetworkRedactor {
  /// Creates a filter, optionally extending the built-in sensitive field names.
  const NetworkRedactor({this.extraKeys = const <String>{}});

  /// App-specific names such as `X-Internal-Key`.
  final Set<String> extraKeys;

  /// Replacement displayed instead of sensitive values.
  static const mask = '[redacted]';

  static const _keys = {
    'authorization',
    'proxyauthorization',
    'cookie',
    'setcookie',
    'apikey',
    'xapikey',
    'auth',
    'xauth',
    'accesstoken',
    'refreshtoken',
    'idtoken',
    'token',
    'authtoken',
    'xauthtoken',
    'password',
    'passwd',
    'pwd',
    'secret',
    'clientsecret',
    'session',
    'sessionid',
    'signature',
    'xamzsignature',
    'xamzsecuritytoken',
    'csrf',
    'xsrf',
    'xcsrftoken',
    'xxsrftoken',
  };
  static final _separators = RegExp('[-_]');
  static String _normalize(String key) =>
      key.trim().toLowerCase().replaceAll(_separators, '');

  /// Returns whether a header or field should be hidden.
  bool isSensitive(String name) {
    final key = _normalize(name);
    return _keys.contains(key) ||
        extraKeys.any((value) => _normalize(value) == key);
  }

  /// Removes user info and masks sensitive query parameters, preserving
  /// repeated values and the original encoding of unrelated fields.
  Uri uri(Uri value) {
    var result = value.userInfo.isEmpty ? value : value.replace(userInfo: '');
    if (value.hasQuery) {
      final query = _form(value.query, encoded: true);
      if (query != value.query) result = result.replace(query: query);
    }
    if (value.hasFragment) result = result.removeFragment();
    return result;
  }

  /// Returns a read-only snapshot with credential headers masked.
  Map<String, List<String>> headers(Map<String, List<String>> source) =>
      Map.unmodifiable({
        for (final entry in source.entries)
          entry.key: isSensitive(entry.key)
              ? const [mask]
              : List<String>.unmodifiable(entry.value.map(_headerValue)),
      });

  String _headerValue(String value) {
    if (!value.contains('://')) return value;
    final url = Uri.tryParse(value);
    return url == null ? mask : uri(url).toString();
  }

  static final _assignments = RegExp(r'\b([\w-]{1,128})\s*[:=]\s*([^&,\s?]+)');
  static final _bearer = RegExp(
    r'\b(Bearer|Basic)\s+[^\s,]+',
    caseSensitive: false,
  );
  static final _userInfo = RegExp(
    r'(https?://)[^/\s@]+@',
    caseSensitive: false,
  );

  /// Masks common credentials embedded in an error message.
  String message(String value) => value
      .replaceAllMapped(_userInfo, (m) => m[1]!)
      .replaceAllMapped(_bearer, (m) => '${m[1]} $mask')
      .replaceAllMapped(
        _assignments,
        (m) => isSensitive(m[1]!) ? '${m[1]}=$mask' : m[0]!,
      );

  /// Masks JSON and form fields before a preview is retained or copied.
  String? body(String? value) {
    if (value == null || value.isEmpty) return value;
    final trimmed = value.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      if (trimmed == mask) return value;
      var changed = false;
      try {
        final decoded = jsonDecode(
          value,
          reviver: (key, item) {
            if (key is String && isSensitive(key)) {
              changed = true;
              return mask;
            }
            return item;
          },
        );
        if (!changed) return value;
        return value.contains('\n')
            ? const JsonEncoder.withIndent('  ').convert(decoded)
            : jsonEncode(decoded);
      } catch (_) {
        // Incomplete JSON cannot be filtered reliably, including when a
        // preview ends in the middle of a credential.
        return '[incomplete JSON omitted]';
      }
    }
    if (value.contains('=')) return _form(value);
    if (value.contains(':')) {
      return value
          .split('\n')
          .map((line) {
            final separator = line.indexOf(':');
            if (separator <= 0 || !isSensitive(line.substring(0, separator))) {
              return line;
            }
            return '${line.substring(0, separator)}: $mask';
          })
          .join('\n');
    }
    return value;
  }

  String _form(String value, {bool encoded = false}) {
    return value
        .split('&')
        .map((field) {
          final index = field.indexOf('=');
          if (index < 0) return field;
          final key = field.substring(0, index);
          String decoded;
          try {
            decoded = Uri.decodeQueryComponent(key);
          } on ArgumentError {
            decoded = key;
          } on FormatException {
            decoded = key;
          }
          if (!isSensitive(decoded)) return field;
          return '$key=${encoded ? Uri.encodeQueryComponent(mask) : mask}';
        })
        .join('&');
  }
}
