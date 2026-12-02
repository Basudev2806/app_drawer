import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Subtle bouncing entrance from the drawer edge.
class BounceDrawerAnimation extends DrawerAnimation {
  const BounceDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.bounce;

  @override
  String get name => 'Bounce';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Subtle bouncing entrance.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final t = Curves.bounceOut.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? -1.0 : 1.0;

    return FractionalTranslation(
      translation: Offset(sign * (1 - t), 0),
      child: child,
    );
  }
}

