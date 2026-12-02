import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Scale-based drawer entrance anchored to the drawer edge.
class ZoomDrawerAnimation extends DrawerAnimation {
  const ZoomDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.zoom;

  @override
  String get name => 'Zoom';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Scale-based drawer entrance.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final s = 0.65 + 0.35 * p;

    return Transform.scale(
      alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
      scale: s,
      child: child,
    );
  }
}

