import 'package:flutter/widgets.dart';

import 'generated/dock_localizations.dart';

export 'generated/dock_localizations.dart'
    show DockLocalizations, lookupDockLocalizations;

const defaultDockLocale = Locale('en');

/// Treat an explicit Chinese script as more specific than the region.
Locale resolveDockLocale(Locale locale) {
  if (locale.languageCode == 'zh') {
    final traditional =
        locale.scriptCode == 'Hant' ||
        (locale.scriptCode == null &&
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
    return traditional
        ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
        : const Locale('zh');
  }
  final language = Locale(locale.languageCode);
  return DockLocalizations.supportedLocales.contains(language)
      ? language
      : defaultDockLocale;
}

/// Endonyms stay readable even when an unfamiliar language is selected.
String dockLanguageName(Locale locale) =>
    switch (resolveDockLocale(locale).toLanguageTag()) {
      'zh' => '简体中文',
      'zh-Hant' => '繁體中文',
      'ja' => '日本語',
      'fr' => 'Français',
      'de' => 'Deutsch',
      'es' => 'Español',
      'ko' => '한국어',
      'pt' => 'Português',
      _ => 'English',
    };

final _english = lookupDockLocalizations(defaultDockLocale);

extension DockStrings on BuildContext {
  // The public panel widgets may also be embedded without a DebugKit wrapper.
  DockLocalizations get dockL10n => DockLocalizations.of(this) ?? _english;
}
