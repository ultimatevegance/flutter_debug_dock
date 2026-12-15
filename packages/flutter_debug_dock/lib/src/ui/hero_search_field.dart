import 'package:material_ui/material_ui.dart'
    show Icons, InputBorder, InputDecoration, TextField;
import 'package:flutter/widgets.dart';

import '../l10n/dock_locale.dart';
import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';

/// Compact HeroUI search input with animated focus ring and optional trailing
/// action widget (such as a regex toggle).
class HeroSearchField extends StatefulWidget {
  /// Creates a [HeroSearchField].
  const HeroSearchField({
    super.key,
    required this.controller,
    this._placeholder,
    this.onChanged,
    this.trailing,
    this.autofocus = false,
  });

  /// Text controller managed by the caller.
  final TextEditingController controller;

  final String? _placeholder;

  /// Custom hint or the English default. The built-in hint follows the dock.
  String get placeholder => _placeholder ?? 'Search...';

  /// Called when the query changes.
  final ValueChanged<String>? onChanged;

  /// Optional extra trailing widget placed before the clear button.
  final Widget? trailing;

  /// Whether to request focus immediately.
  final bool autofocus;

  @override
  State<HeroSearchField> createState() => _HeroSearchFieldState();
}

class _HeroSearchFieldState extends State<HeroSearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(HeroSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  void _onFocusChanged() {
    if (_hasFocus != _focusNode.hasFocus) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    final hasText = widget.controller.text.isNotEmpty;

    return AnimatedContainer(
      duration: HeroMotion.micro,
      curve: HeroMotion.easeOut,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
        border: Border.all(
          color: _hasFocus ? colors.borderFocus : colors.divider,
          width: 1,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.search_rounded,
            size: 16,
            color: _hasFocus ? colors.primary : colors.foregroundSubtle,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              cursorColor: colors.primary,
              style: TextStyle(fontSize: 13, color: colors.foreground),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: widget._placeholder ?? context.dockL10n.search,
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: colors.foregroundSubtle,
                ),
              ),
            ),
          ),
          if (widget.trailing != null) ...<Widget>[
            const SizedBox(width: 4),
            widget.trailing!,
          ],
          if (hasText) ...<Widget>[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () {
                widget.controller.clear();
                widget.onChanged?.call('');
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: colors.content3,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 12,
                  color: colors.foregroundMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
