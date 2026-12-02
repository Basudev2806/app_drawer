import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Multi-layer depth transformation where content recedes while the drawer
/// emerges into the foreground.
class DepthDrawerAnimation extends DrawerAnimation {
  const DepthDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.depth;

  @override
  String get name => 'Depth';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Multi-layer depth transformation.';

  @override
  double get recommendedMinScale => 0.88;

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? -1.0 : 1.0;

    return Opacity(
      opacity: p,
      child: Transform.scale(
        scale: 1.08 - 0.08 * p,
        child: FractionalTranslation(
          translation: Offset(sign * 0.25 * (1 - p), 0),
          child: child,
        ),
      ),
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
    final contentScale = 1 - (1 - recommendedMinScale) * p;

    final layers = super.buildLayers(
      context: context,
      menu: menu,
      content: Transform.scale(
        scale: contentScale,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius * p),
          child: content,
        ),
      ),
      progress: p,
      menuWidth: menuWidth,
      opensFromLeft: opensFromLeft,
      direction: direction,
      decoration: decoration,
      contentColor: contentColor,
      borderRadius: borderRadius,
      perspective: perspective,
    );
    return layers;
  }
}

