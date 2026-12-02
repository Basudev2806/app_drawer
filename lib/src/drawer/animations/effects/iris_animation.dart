import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Circular iris reveal expanding from the center of the drawer.
class IrisDrawerAnimation extends DrawerAnimation {
  const IrisDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.iris;

  @override
  String get name => 'Iris';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Circular iris reveal from panel center.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    return ClipPath(
      clipper: _IrisClipper(progress: p),
      child: child,
    );
  }
}

class _IrisClipper extends CustomClipper<Path> {
  const _IrisClipper({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final maxRadius = math.sqrt(
      center.dx * center.dx + center.dy * center.dy,
    );
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: maxRadius * progress));
  }

  @override
  bool shouldReclip(_IrisClipper oldClipper) => oldClipper.progress != progress;
}

