import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../core/debug_kit_controller.dart';
import '../l10n/dock_locale.dart';

// Material and Cupertino widgets in this package use the standalone UI packages.
const dockDelegates = <LocalizationsDelegate<dynamic>>[
  DockLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Reuse the shell's locale, or provide it when a public dock widget is
/// mounted directly inside a host application.
class DockBuilder extends StatelessWidget {
  const DockBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.listenable,
  });

  final DebugKitController controller;
  final WidgetBuilder builder;
  final Listenable? listenable;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: listenable ?? controller,
      builder: (context, _) {
        if (DockLocalizations.of(context) != null) return builder(context);
        return Localizations(
          locale: controller.locale,
          delegates: dockDelegates,
          child: Builder(builder: builder),
        );
      },
    );
  }
}
