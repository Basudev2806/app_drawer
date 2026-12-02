import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Diagonal clipping transition sweeping from the top-outer corner.
class DiagonalRevealDrawerAnimation extends DrawerAnimation {
  const DiagonalRevealDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.diagonalReveal;

  @override
  String get name => 'DiagonalReveal';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Diagonal clipping transition from corner.';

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
      clipper: _DiagonalClipper(progress: p, opensFromLeft: opensFromLeft),
      child: child,
    );
  }
}

class _DiagonalClipper extends CustomClipper<Path> {
  const _DiagonalClipper({
    required this.progress,
    required this.opensFromLeft,
  });

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final reach = progress * 2.0;

    if (opensFromLeft) {
      return Path()
        ..moveTo(0, 0)
        ..lineTo((w * reach).clamp(0.0, w * 2), 0)
        ..lineTo(0, (h * reach).clamp(0.0, h * 2))
        ..close();
    }

    return Path()
      ..moveTo(w, 0)
      ..lineTo(w - (w * reach).clamp(0.0, w * 2), 0)
      ..lineTo(w, (h * reach).clamp(0.0, h * 2))
      ..close();
  }

  @override
  bool shouldReclip(_DiagonalClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

