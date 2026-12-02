import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer reveals with a page-turn effect along the inner spine.
class PageTurnDrawerAnimation extends DrawerAnimation {
  const PageTurnDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.pageTurn;

  @override
  String get name => 'PageTurn';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => 'Drawer reveals with a page-turn effect.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? 1.0 : -1.0;

    return Opacity(
      opacity: (p * 1.5).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: opensFromLeft ? Alignment.centerRight : Alignment.centerLeft,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0018)
          ..rotateY(sign * 1.05 * (1 - p)),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: opensFromLeft
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              end: opensFromLeft
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              colors: <Color>[
                Colors.black.withValues(alpha: 0.28 * (1 - p)),
                Colors.transparent,
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

