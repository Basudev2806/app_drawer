import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Deep perspective-based 3D transformation for both content and drawer.
class PerspectiveDrawerAnimation extends DrawerAnimation {
  const PerspectiveDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.perspective;

  @override
  String get name => 'Perspective';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description => 'Deep perspective-based 3D transformation.';

  @override
  double get recommendedMinScale => 0.82;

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

    return Opacity(
      opacity: (p * 1.5).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0022)
          ..rotateY(sign * 0.45 * (1 - p))
          ..scaleByDouble(0.86 + 0.14 * p, 0.86 + 0.14 * p, 1, 1),
        child: child,
      ),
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
    final scale = 1 - (1 - recommendedMinScale) * p;
    final dx = sign * menuWidth * 0.9 * p;

    final contentMatrix = Matrix4.identity()
      ..setEntry(3, 2, perspective * 1.8)
      ..translateByDouble(dx, 0, -140 * p, 1)
      ..rotateY(-sign * 0.35 * p)
      ..scaleByDouble(scale, scale, 1, 1);

    return <Widget>[
      Align(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: menuWidth,
          child: Material(
            type: MaterialType.transparency,
            child: DecoratedBox(
              decoration: decoration,
              child: build(
                context: context,
                child: menu,
                progress: p,
                direction: direction,
              ),
            ),
          ),
        ),
      ),
      Transform(
        alignment: opensFromLeft ? Alignment.centerRight : Alignment.centerLeft,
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

