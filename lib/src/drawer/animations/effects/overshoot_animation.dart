import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer slides slightly beyond its final resting position and settles back.
class OvershootDrawerAnimation extends DrawerAnimation {
  const OvershootDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.overshoot;

  @override
  String get name => 'Overshoot';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Drawer moves slightly beyond its final position.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final t = Curves.easeOutBack.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? -1.0 : 1.0;

    return FractionalTranslation(
      translation: Offset(sign * (1 - t), 0),
      child: child,
    );
  }
}

