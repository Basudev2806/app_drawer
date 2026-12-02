import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer rotates in-plane around its top-outer corner into position.
class RotateDrawerAnimation extends DrawerAnimation {
  const RotateDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.rotate;

  @override
  String get name => 'Rotate';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => 'Drawer rotates smoothly into position.';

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
    final angle = sign * 0.45 * (1 - p);

    return Opacity(
      opacity: (p * 1.3).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: opensFromLeft ? Alignment.topLeft : Alignment.topRight,
        transform: Matrix4.identity()
          ..rotateZ(angle)
          ..scaleByDouble(0.85 + 0.15 * p, 0.85 + 0.15 * p, 1, 1),
        child: child,
      ),
    );
  }
}

