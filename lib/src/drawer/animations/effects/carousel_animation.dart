import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer and main content rotate like adjacent panels on a 3D carousel.
class CarouselDrawerAnimation extends DrawerAnimation {
  const CarouselDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.carousel;

  @override
  String get name => 'Carousel';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.threeD;

  @override
  String get description =>
      'Drawer and main content move like carousel panels.';

  @override
  double get recommendedMinScale => 0.85;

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
      opacity: (p * 1.6).clamp(0.0, 1.0).toDouble(),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0016)
          ..rotateY(-sign * 0.55 * (1 - p))
          ..scaleByDouble(0.84 + 0.16 * p, 0.84 + 0.16 * p, 1, 1),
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

    final contentMatrix = Matrix4.identity()
      ..setEntry(3, 2, perspective * 1.4)
      ..translateByDouble(sign * menuWidth * 0.92 * p, 0, 0, 1)
      ..rotateY(sign * 0.42 * p)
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
        alignment: Alignment.center,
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
