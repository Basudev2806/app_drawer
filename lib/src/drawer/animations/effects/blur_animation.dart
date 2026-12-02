import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Progressive background blur behind a sliding drawer panel.
class BlurDrawerAnimation extends DrawerAnimation {
  const BlurDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.blur;

  @override
  String get name => 'Blur';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description => 'Progressive background blur behind the drawer.';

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

    return FractionalTranslation(
      translation: Offset(sign * (1 - p), 0),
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
    final sigma = 10 * p + 0.001;
    final layers = super.buildLayers(
      context: context,
      menu: menu,
      content: content,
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

