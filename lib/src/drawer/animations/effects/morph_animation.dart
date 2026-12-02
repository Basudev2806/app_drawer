import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer morphs from a compact rounded shape into the full panel.
class MorphDrawerAnimation extends DrawerAnimation {
  const MorphDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.morph;

  @override
  String get name => 'Morph';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description =>
      'Drawer morphs from a compact shape into a full panel.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);

    return ClipRRect(
      borderRadius: BorderRadius.circular(120 * (1 - p)),
      child: Opacity(
        opacity: p,
        child: Transform.scale(
          alignment: opensFromLeft
              ? Alignment.centerLeft
              : Alignment.centerRight,
          scale: 0.35 + 0.65 * p,
          child: child,
        ),
      ),
    );
  }
}
