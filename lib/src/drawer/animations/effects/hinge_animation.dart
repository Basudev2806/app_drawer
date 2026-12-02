import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer opens like a hinged panel anchored to the outer screen edge.
class HingeDrawerAnimation extends DrawerAnimation {
  const HingeDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.hinge;

  @override
  String get name => 'Hinge';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => 'Drawer opens like a hinged panel.';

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
    final angle = -sign * 1.25 * (1 - p);

    return Opacity(
      opacity: (p * 1.8).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0016)
          ..rotateY(angle),
        child: child,
      ),
    );
  }
}

