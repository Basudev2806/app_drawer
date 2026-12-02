import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Combination of scale and opacity fade from center.
class ZoomFadeDrawerAnimation extends DrawerAnimation {
  const ZoomFadeDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.zoomFade;

  @override
  String get name => 'ZoomFade';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Combination of scale and opacity.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOut.transform(progress.clamp(0.0, 1.0));
    final s = 0.86 + 0.14 * p;

    return Opacity(
      opacity: p,
      child: Transform.scale(scale: s, child: child),
    );
  }
}

