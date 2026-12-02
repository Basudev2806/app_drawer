import 'package:material_ui/material_ui.dart';

import '../../core/app_drawer.dart';

/// Categories used to organize drawer animations in [DrawerAnimationRegistry].
enum DrawerAnimationCategory {
  classic('Classic'),
  threeD('3D'),
  motion('Motion'),
  creative('Creative'),
  reveal('Reveal');

  const DrawerAnimationCategory(this.label);

  final String label;
}

/// Metadata describing a registered [AppDrawerStyle].
@immutable
class DrawerAnimationMeta {
  const DrawerAnimationMeta({
    required this.style,
    required this.name,
    required this.category,
    required this.description,
    this.recommendedMinScale = 1.0,
    this.isOverlay = true,
  });

  final AppDrawerStyle style;
  final String name;
  final DrawerAnimationCategory category;
  final String description;
  final double recommendedMinScale;
  final bool isOverlay;
}

/// Base contract for modular drawer transition effects.
///
/// Each animation effect implements [build] to transform or reveal the menu
/// [child] for a given [progress] (`0.0` closed to `1.0` open) and [direction].
/// Effects that also animate the main page content can override [buildLayers].
abstract class DrawerAnimation {
  const DrawerAnimation();

  AppDrawerStyle get style;
  String get name;
  DrawerAnimationCategory get category;
  String get description;
  double get recommendedMinScale => 1.0;
  bool get isOverlay => true;
  double get scrimOpacity => 0.34;

  DrawerAnimationMeta get meta => DrawerAnimationMeta(
    style: style,
    name: name,
    category: category,
    description: description,
    recommendedMinScale: recommendedMinScale,
    isOverlay: isOverlay,
  );

  /// Builds the animated menu panel around [child].
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  });

  /// Builds the full stack of layers (content, scrim, and menu) for [AppDrawer].
  ///
  /// By default, renders [content] stationary underneath a dimmed scrim and
  /// positions the menu panel built by [build] on the active drawer edge.
  List<Widget> buildLayers({
    required BuildContext context,
    required Widget menu,
    required Widget content,
    required double progress,
    required double menuWidth,
    required bool opensFromLeft,
    required AppDrawerDirection direction,
    required BoxDecoration decoration,
    required Color contentColor,
    required double borderRadius,
    required double perspective,
  }) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final radius = opensFromLeft
        ? BorderRadius.horizontal(right: Radius.circular(borderRadius))
        : BorderRadius.horizontal(left: Radius.circular(borderRadius));

    final panel = p <= 0.001
        ? const SizedBox.shrink()
        : Align(
            alignment: opensFromLeft
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: SizedBox(
              width: menuWidth,
              child: Material(
                type: MaterialType.transparency,
                child: ClipRRect(
                  borderRadius: radius,
                  child: DecoratedBox(
                    decoration: decoration,
                    child: build(
                      context: context,
                      child: menu,
                      progress: p,
                      direction: direction,
                    ),
                  ),
                ),
              ),
            ),
          );

    return <Widget>[
      Positioned.fill(
        child: ColoredBox(
          color: contentColor,
          child: SizedBox.expand(child: content),
        ),
      ),
      Positioned.fill(
        child: IgnorePointer(
          child: ColoredBox(
            color: const Color(0xFF000000).withValues(alpha: scrimOpacity * p),
          ),
        ),
      ),
      Positioned.fill(child: panel),
    ];
  }
}

/// Resolves whether a drawer with [direction] opens from the physical left
/// edge in [context].
bool drawerOpensFromLeft(BuildContext context, AppDrawerDirection direction) {
  final isLtr = Directionality.of(context) == TextDirection.ltr;
  return direction == AppDrawerDirection.start ? isLtr : !isLtr;
}

