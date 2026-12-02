import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Combined horizontal sliding and smooth opacity fade.
class SlideFadeDrawerAnimation extends DrawerAnimation {
  const SlideFadeDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.slideFade;

  @override
  String get name => 'SlideFade';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Combined sliding and fading entrance.';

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
      child: FractionalTranslation(
        translation: Offset(sign * 0.35 * (1 - p), 0),
        child: child,
      ),
    );
  }
}

