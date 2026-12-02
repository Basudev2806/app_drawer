import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Shutter-style multi-slat horizontal panel reveal.
class ShutterDrawerAnimation extends DrawerAnimation {
  const ShutterDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.shutter;

  @override
  String get name => 'Shutter';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Shutter-style multi-slat panel reveal.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    return ClipPath(
      clipper: _ShutterClipper(progress: p, slats: 6),
      child: child,
    );
  }
}

class _ShutterClipper extends CustomClipper<Path> {
  const _ShutterClipper({required this.progress, required this.slats});

  final double progress;
  final int slats;

  @override
  Path getClip(Size size) {
    final path = Path();
    final slatWidth = size.width / slats;
    final openWidth = slatWidth * progress;
    for (var i = 0; i < slats; i++) {
      final x = i * slatWidth;
      path.addRect(Rect.fromLTWH(x, 0, openWidth, size.height));
    }
    return path;
  }

  @override
  bool shouldReclip(_ShutterClipper oldClipper) =>
      oldClipper.progress != progress;
}

