import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer drops vertically into position from the top edge.
class DropDrawerAnimation extends DrawerAnimation {
  const DropDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.drop;

  @override
  String get name => 'Drop';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Drawer drops smoothly into position from above.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));

    return Opacity(
      opacity: p,
      child: FractionalTranslation(
        translation: Offset(0, -(1 - p)),
        child: child,
      ),
    );
  }
}

