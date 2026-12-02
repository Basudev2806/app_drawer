import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Vertical panel reveal expanding downward from the top edge.
class VerticalRevealDrawerAnimation extends DrawerAnimation {
  const VerticalRevealDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.verticalReveal;

  @override
  String get name => 'VerticalReveal';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Vertical panel reveal from top to bottom.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: p,
        child: child,
      ),
    );
  }
}

