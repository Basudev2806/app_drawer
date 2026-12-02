import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Natural underdamped spring-based horizontal movement.
class SpringDrawerAnimation extends DrawerAnimation {
  const SpringDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.spring;

  @override
  String get name => 'Spring';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Natural spring-based movement.';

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
    final springOffset = p == 0 || p == 1
        ? (1 - p)
        : math.exp(-6.5 * p) * math.cos(11 * p);

    return FractionalTranslation(
      translation: Offset(sign * springOffset, 0),
      child: child,
    );
  }
}

