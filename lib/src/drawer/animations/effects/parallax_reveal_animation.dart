import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Different layers move at different speeds to create a parallax reveal.
class ParallaxRevealDrawerAnimation extends DrawerAnimation {
  const ParallaxRevealDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.parallaxReveal;

  @override
  String get name => 'ParallaxReveal';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Different layers move at different speeds.';

  @override
  bool get isOverlay => false;

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? -1.0 : 1.0;

    return FractionalTranslation(
      translation: Offset(sign * 0.45 * (1 - p), 0),
      child: child,
    );
  }

  @override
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
    final sign = opensFromLeft ? 1.0 : -1.0;

    return <Widget>[
      Align(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: menuWidth,
          child: Material(
            type: MaterialType.transparency,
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
      Transform.translate(
        offset: Offset(
          sign * menuWidth * 0.68 * (1 - p) * 0.0 + sign * menuWidth * p,
          0,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius * 0.5 * p),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22 * p),
                blurRadius: 24,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius * 0.5 * p),
            child: ColoredBox(
              color: contentColor,
              child: SizedBox.expand(child: content),
            ),
          ),
        ),
      ),
    ];
  }
}
