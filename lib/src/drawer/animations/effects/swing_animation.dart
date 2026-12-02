import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Natural swinging movement from the drawer edge.
class SwingDrawerAnimation extends DrawerAnimation {
  const SwingDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.swing;

  @override
  String get name => 'Swing';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => 'Natural swinging movement from the drawer edge.';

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
    final swing = math.sin((1 - p) * math.pi * 0.65) * 0.55;

    return Opacity(
      opacity: (p * 1.5).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: opensFromLeft ? Alignment.topLeft : Alignment.topRight,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateY(-sign * swing)
          ..rotateZ(sign * 0.14 * (1 - p)),
        child: child,
      ),
    );
  }
}

