import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Glass-like translucent reveal with frosted backdrop and gradient sheen.
class GlassRevealDrawerAnimation extends DrawerAnimation {
  const GlassRevealDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.glassReveal;

  @override
  String get name => 'GlassReveal';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description => 'Glass-like transparent reveal.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOut.transform(progress.clamp(0.0, 1.0));
    final sigma = 14 * p + 0.001;

    return Opacity(
      opacity: p,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14 * p),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35 * p),
            ),
          ),
          child: Transform.scale(scale: 0.94 + 0.06 * p, child: child),
        ),
      ),
    );
  }
}

