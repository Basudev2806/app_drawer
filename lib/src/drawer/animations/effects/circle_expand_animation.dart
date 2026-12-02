import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Circular expansion originating from the bottom-outer drawer edge.
class CircleExpandDrawerAnimation extends DrawerAnimation {
  const CircleExpandDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.circleExpand;

  @override
  String get name => 'CircleExpand';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Circular expansion from the drawer edge.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);

    return ClipPath(
      clipper: _EdgeCircleClipper(progress: p, opensFromLeft: opensFromLeft),
      child: child,
    );
  }
}

class _EdgeCircleClipper extends CustomClipper<Path> {
  const _EdgeCircleClipper({
    required this.progress,
    required this.opensFromLeft,
  });

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final origin = Offset(opensFromLeft ? 0 : size.width, size.height);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height);
    return Path()
      ..addOval(Rect.fromCircle(center: origin, radius: maxR * progress));
  }

  @override
  bool shouldReclip(_EdgeCircleClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

