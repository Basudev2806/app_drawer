import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer rises vertically into position from the bottom edge.
class RiseDrawerAnimation extends DrawerAnimation {
  const RiseDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.rise;

  @override
  String get name => 'Rise';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Drawer rises smoothly into position from below.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));

    return Opacity(
      opacity: p,
      child: FractionalTranslation(
        translation: Offset(0, 1 - p),
        child: child,
      ),
    );
  }
}

