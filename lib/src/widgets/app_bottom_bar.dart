import 'package:curved_navigation_bar_pro/curved_navigation_bar_pro.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_drawer_theme.dart';

/// A navigation destination displayed in [AppBottomBar].
@immutable
class AppBottomBarItem {
  const AppBottomBarItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  /// Icon displayed when this item is inactive (and fallback when [activeIcon]
  /// is omitted).
  final IconData icon;

  /// Optional icon displayed when this item is selected.
  final IconData? activeIcon;

  /// Label displayed beneath the icon.
  final String label;
}

/// An animated curved bottom navigation bar powered by
/// `curved_navigation_bar_pro` with responsive floating dock support,
/// safe-area handling, and [AppDrawerTheme] integration.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.activeIconColor,
    this.maxWidth = 560,
    this.cornerRadius = 22,
    this.floatingBreakpoint = 900,
    this.floatingMargin = 18,
    this.floating,
    this.haptics = true,
    this.showLabel = true,
    this.useSafeArea = true,
    this.elevation = 6,
    this.animationDuration = const Duration(milliseconds: 360),
    this.animationCurve = Curves.easeInOutCubic,
    super.key,
  }) : assert(items.length > 0, 'AppBottomBar requires at least one item.'),
       assert(cornerRadius >= 0),
       assert(maxWidth > 0);

  final List<AppBottomBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? activeIconColor;
  final double maxWidth;
  final double cornerRadius;
  final double floatingBreakpoint;
  final double floatingMargin;

  /// Optional explicit override for floating dock mode. When `null`, switches
  /// to floating mode automatically when available width >= [floatingBreakpoint].
  final bool? floating;

  final bool haptics;
  final bool showLabel;
  final bool useSafeArea;
  final double elevation;
  final Duration animationDuration;
  final Curve animationCurve;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final background = backgroundColor ?? theme.primaryColor;
    final foreground =
        foregroundColor ??
        (background.computeLuminance() > 0.5
            ? const Color(0xFF0E1625)
            : const Color(0xFFFFFFFF));
    final safeIndex = currentIndex.clamp(0, items.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final width = available.isFinite && available > maxWidth
            ? maxWidth
            : available;
        final isFloating =
            floating ??
            (available.isFinite && available >= floatingBreakpoint);

        Widget bar = CurvedNavigationBarPro(
          items: <CurvedNavigationItemPro>[
            for (final item in items)
              CurvedNavigationItemPro(
                inactiveIcon: item.icon,
                activeIcon: item.activeIcon ?? item.icon,
                label: item.label,
              ),
          ],
          currentIndex: safeIndex,
          onTap: onTap,
          backgroundColor: background,
          activeColor: foreground,
          activeIconColor: activeIconColor ?? background,
          inactiveColor: foreground,
          fabColor: foreground,
          fabRadius: 28,
          fabGap: 5,
          fabSink: 18,
          notchShoulderRadius: 12,
          cornerRadius: cornerRadius,
          contentPadding: 8,
          elevation: elevation,
          shadowColor: theme.shadowColor.withValues(alpha: 0.35),
          animationDuration: animationDuration,
          animationCurve: animationCurve,
          activeTextStyle: theme.textStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: foreground,
            height: 1.2,
          ),
          inactiveTextStyle: theme.textStyle(
            fontSize: 10,
            color: foreground,
            height: 1.2,
          ),
          showLabel: showLabel,
          inactiveIconSize: 24,
          activeIconSize: 28,
          hapticFeedback: haptics
              ? CNBPHapticFeedback.selectionClick
              : CNBPHapticFeedback.none,
        );

        if (isFloating) {
          bar = ClipRRect(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(cornerRadius),
            ),
            child: bar,
          );
        }

        Widget result = Align(
          heightFactor: 1,
          child: Padding(
            padding: EdgeInsets.only(bottom: isFloating ? floatingMargin : 0),
            child: SizedBox(width: width.isFinite ? width : null, child: bar),
          ),
        );

        if (useSafeArea) {
          result = SafeArea(top: false, child: result);
        }

        return Semantics(container: true, child: result);
      },
    );
  }
}

