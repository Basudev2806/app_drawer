import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Diamond-shaped animated clipping mask expanding to reveal the drawer.
class MaskRevealDrawerAnimation extends DrawerAnimation {
  const MaskRevealDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.maskReveal;

  @override
  String get name => 'MaskReveal';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Animated geometric diamond clipping mask.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    return ClipPath(
      clipper: _DiamondMaskClipper(progress: p),
      child: child,
    );
  }
}

class _DiamondMaskClipper extends CustomClipper<Path> {
  const _DiamondMaskClipper({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final rx = size.width * progress * 1.1;
    final ry = size.height * progress * 1.1;
    return Path()
      ..moveTo(cx, cy - ry)
      ..lineTo(cx + rx, cy)
      ..lineTo(cx, cy + ry)
      ..lineTo(cx - rx, cy)
      ..close();
  }

  @override
  bool shouldReclip(_DiamondMaskClipper oldClipper) =>
      oldClipper.progress != progress;
}

