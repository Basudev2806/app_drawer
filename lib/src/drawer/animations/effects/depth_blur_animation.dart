import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Combined content depth scaling and progressive background blur.
class DepthBlurDrawerAnimation extends DrawerAnimation {
  const DepthBlurDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.depthBlur;

  @override
  String get name => 'DepthBlur';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description => 'Combined content depth and background blur.';

  @override
  double get recommendedMinScale => 0.9;

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);
    final sign = opensFromLeft ? -1.0 : 1.0;

    return Opacity(
      opacity: p,
      child: FractionalTranslation(
        translation: Offset(sign * 0.25 * (1 - p), 0),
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
    final contentScale = 1 - (1 - recommendedMinScale) * p;
    final sigma = 12 * p + 0.001;

    final layers = super.buildLayers(
      context: context,
      menu: menu,
      content: Transform.scale(
        scale: contentScale,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius * p),
          child: content,
        ),
      ),
      progress: p,
      menuWidth: menuWidth,
      opensFromLeft: opensFromLeft,
      direction: direction,
      decoration: decoration,
      contentColor: contentColor,
      borderRadius: borderRadius,
      perspective: perspective,
    );

    if (p <= 0.001) return layers;

    return <Widget>[
      layers[0],
      layers[1],
      Positioned.fill(
        child: IgnorePointer(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: const SizedBox.expand(),
          ),
        ),
      ),
      layers[2],
    ];
  }
}

