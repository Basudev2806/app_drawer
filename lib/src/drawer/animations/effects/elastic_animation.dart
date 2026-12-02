import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Elastic horizontal movement with controlled settling.
class ElasticDrawerAnimation extends DrawerAnimation {
  const ElasticDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.elastic;

  @override
  String get name => 'Elastic';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.motion;

  @override
  String get description => 'Elastic movement with controlled settling.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final raw = progress.clamp(0.0, 1.0).toDouble();
    final t = Curves.elasticOut.transform(raw);
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? -1.0 : 1.0;

    return FractionalTranslation(
      translation: Offset(sign * (1 - t), 0),
      child: child,
    );
  }
}

