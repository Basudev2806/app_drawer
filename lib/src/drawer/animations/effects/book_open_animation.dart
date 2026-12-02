import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Two-panel book-opening transition spreading from the center spine.
class BookOpenDrawerAnimation extends DrawerAnimation {
  const BookOpenDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.bookOpen;

  @override
  String get name => 'BookOpen';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => 'Two-panel book-opening transition.';

  @override
  bool get isOverlay => false;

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

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0015)
        ..rotateY(sign * (math.pi / 2) * (1 - p)),
      child: child,
    );
  }

  @override
  List<Widget> buildLayers({
    required BuildContext context,
    required Widget menu,
    required Widget content,
    required double progress,
    required double menuWidth,
    required bool opensFromLeft,
    required AppDrawerDirection direction,
    required BoxDecoration decoration,
    required Color contentColor,
    required double borderRadius,
    required double perspective,
  }) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final sign = opensFromLeft ? 1.0 : -1.0;
    final theta = (math.pi / 2) * (1 - p);

    final contentMatrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..translateByDouble(sign * menuWidth * p, 0, 0, 1)
      ..rotateY(-sign * 0.25 * p);

    return <Widget>[
      Align(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: menuWidth,
          child: Material(
            type: MaterialType.transparency,
            child: Opacity(
              opacity: (p * 1.6).clamp(0.0, 1.0).toDouble(),
              child: Transform(
                alignment: opensFromLeft
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, perspective * 1.4)
                  ..rotateY(sign * theta * 0.75),
                child: DecoratedBox(decoration: decoration, child: menu),
              ),
            ),
          ),
        ),
      ),
      Transform(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        transform: contentMatrix,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius * p),
          child: ColoredBox(
            color: contentColor,
            child: SizedBox.expand(child: content),
          ),
        ),
      ),
    ];
  }
}

