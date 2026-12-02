import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Swing movement from the outer corner followed by a subtle bounce settle.
class SwingBounceDrawerAnimation extends DrawerAnimation {
  const SwingBounceDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.swingBounce;

  @override
  String get name => 'SwingBounce';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Swing movement followed by a subtle bounce.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final t = Curves.bounceOut.transform(p);
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? 1.0 : -1.0;
    final angle = sign * (math.pi / 4) * (1 - t);

    return Opacity(
      opacity: (p * 1.6).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: opensFromLeft ? Alignment.topLeft : Alignment.topRight,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateZ(angle),
        child: child,
      ),
    );
  }
}

