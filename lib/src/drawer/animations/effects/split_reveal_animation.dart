import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Drawer reveals through top and bottom sections opening from the midline.
class SplitRevealDrawerAnimation extends DrawerAnimation {
  const SplitRevealDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.splitReveal;

  @override
  String get name => 'SplitReveal';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Drawer reveals from the horizontal midline.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    return ClipPath(
      clipper: _SplitClipper(progress: p),
      child: child,
    );
  }
}

class _SplitClipper extends CustomClipper<Path> {
  const _SplitClipper({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final cy = size.height * 0.5;
    final halfH = cy * progress;
    return Path()
      ..addRect(Rect.fromLTRB(0, cy - halfH, size.width, cy + halfH));
  }

  @override
  bool shouldReclip(_SplitClipper oldClipper) =>
      oldClipper.progress != progress;
}

