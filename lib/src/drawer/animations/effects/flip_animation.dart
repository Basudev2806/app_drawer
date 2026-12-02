import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// 3D panel rotation around the vertical center axis.
class FlipDrawerAnimation extends DrawerAnimation {
  const FlipDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.flip;

  @override
  String get name => 'Flip';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => '3D panel rotation around the vertical axis.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? 1.0 : -1.0;
    final angle = sign * (math.pi / 2) * (1 - p);

    return Opacity(
      opacity: (p * 1.4).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0018)
          ..rotateY(angle),
        child: child,
      ),
    );
  }
}

