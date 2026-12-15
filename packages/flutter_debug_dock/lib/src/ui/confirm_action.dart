import 'package:flutter/widgets.dart';

import '../l10n/dock_locale.dart';
import '../theme/hero_theme.dart';
import 'hero_button.dart';
import 'hero_surface.dart';

/// Confirms a side effect inside the dock's overlay, independent of any host
/// Navigator. Removing the triggering widget also dismisses its prompt.
class ConfirmAction extends StatefulWidget {
  const ConfirmAction({
    super.key,
    required this.prompt,
    required this.label,
    required this.builder,
    required this.onConfirm,
    this.destructive = false,
  });

  final String prompt;
  final String label;
  final Widget Function(VoidCallback? open) builder;
  final VoidCallback? onConfirm;
  final bool destructive;

  @override
  State<ConfirmAction> createState() => _ConfirmActionState();
}

class _ConfirmActionState extends State<ConfirmAction> {
  OverlayEntry? _entry;

  void _show() {
    if (_entry != null || widget.onConfirm == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final cancel = context.dockL10n.cancel;
    final entry = OverlayEntry(
      builder: (context) => _buildPrompt(context, cancel),
    );
    _entry = entry;
    Overlay.of(context).insert(entry);
  }

  void _hide() {
    final entry = _entry;
    if (entry == null) return;
    _entry = null;
    entry.remove();
    entry.dispose();
  }

  @override
  void didUpdateWidget(ConfirmAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onConfirm == null || widget.prompt != oldWidget.prompt) {
      _hide();
    }
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(widget.onConfirm == null ? null : _show);

  Widget _buildPrompt(BuildContext context, String cancel) {
    if (!mounted) return const SizedBox.shrink();
    final theme = HeroThemeScope.of(context);
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: DefaultTextStyle(
        style: theme.bodyMd,
        child: Stack(
          children: [
            ModalBarrier(
              color: const Color(0x99000000),
              dismissible: true,
              onDismiss: _hide,
              semanticsLabel: cancel,
            ),
            SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: SingleChildScrollView(
                    child: HeroCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(widget.prompt, style: theme.bodyMd),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              HeroButton(
                                label: cancel,
                                onPressed: _hide,
                                variant: HeroButtonVariant.flat,
                              ),
                              HeroButton(
                                label: widget.label,
                                variant: widget.destructive
                                    ? HeroButtonVariant.danger
                                    : HeroButtonVariant.solid,
                                onPressed: widget.onConfirm == null
                                    ? null
                                    : () {
                                        if (_entry == null || !mounted) return;
                                        _hide();
                                        widget.onConfirm!();
                                      },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
