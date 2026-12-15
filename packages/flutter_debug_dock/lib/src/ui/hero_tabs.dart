import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../theme/hero_theme.dart';
import '../theme/hero_tokens.dart';

/// Segment descriptor for [HeroTabs].
@immutable
class HeroTabItem<T> {
  /// Creates a tab item.
  const HeroTabItem({
    required this.value,
    required this.label,
    this.badgeCount,
  });

  /// Tab selection value.
  final T value;

  /// Display label.
  final String label;

  /// Optional count displayed beside [label].
  final int? badgeCount;
}

/// Segmented pill tab bar with an animated sliding active indicator.
class HeroTabs<T> extends StatelessWidget {
  /// Creates a [HeroTabs] control.
  const HeroTabs({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    this.scrollable = false,
  });

  /// Ordered tab items.
  final List<HeroTabItem<T>> items;

  /// Currently selected value.
  final T selectedValue;

  /// Invoked when the user selects another segment.
  final ValueChanged<T> onChanged;

  /// When true, renders horizontally scrollable pill tabs instead of fixed
  /// equal-width segments.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = HeroThemeScope.of(context);
    final colors = theme.colors;

    if (scrollable || items.length > 4) {
      return SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (context, index) {
            final item = items[index];
            final selected = item.value == selectedValue;
            return GestureDetector(
              onTap: () => onChanged(item.value),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: HeroMotion.micro,
                curve: HeroMotion.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: selected ? colors.content1 : colors.content2,
                  borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
                  border: Border.all(
                    color: selected
                        ? colors.primary.withValues(alpha: 0.45)
                        : colors.divider,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: _TabLabel(item: item, selected: selected),
              ),
            );
          },
        ),
      );
    }

    final selectedIndex = items
        .indexWhere((item) => item.value == selectedValue)
        .clamp(0, items.isEmpty ? 0 : items.length - 1);

    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.content2,
        borderRadius: BorderRadius.circular(HeroTokens.radiusMd),
        border: Border.all(color: colors.divider, width: 1),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = items.isEmpty ? 1 : items.length;
          final segmentWidth = constraints.maxWidth / count;
          return Stack(
            children: <Widget>[
              AnimatedPositioned(
                duration: HeroMotion.micro,
                curve: HeroMotion.easeOut,
                left: segmentWidth * selectedIndex,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.content1,
                    borderRadius: BorderRadius.circular(
                      HeroTokens.radiusSm + 1,
                    ),
                    border: Border.all(color: colors.divider, width: 1),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: theme.isDark ? 0.28 : 0.08,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: items
                    .map((item) {
                      final selected = item.value == selectedValue;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => onChanged(item.value),
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: _TabLabel(item: item, selected: selected),
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabLabel<T> extends StatelessWidget {
  const _TabLabel({required this.item, required this.selected});

  final HeroTabItem<T> item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = HeroThemeScope.of(context).colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? colors.foreground : colors.foregroundMuted,
              ),
            ),
          ),
          if (item.badgeCount != null && item.badgeCount! > 0) ...<Widget>[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? colors.softTint(colors.primary)
                    : colors.content3,
                borderRadius: BorderRadius.circular(HeroTokens.radiusPill),
              ),
              child: Text(
                '${item.badgeCount}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? colors.primary : colors.foregroundMuted,
                  fontFeatures: HeroTokens.tabularFigures,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
