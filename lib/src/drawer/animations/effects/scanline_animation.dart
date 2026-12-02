import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Progressive horizontal scanline strips reveal.
class ScanlineDrawerAnimation extends DrawerAnimation {
  const ScanlineDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.scanline;

  @override
  String get name => 'Scanline';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description => 'Progressive horizontal scanline reveal.';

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
      clipper: _ScanlineClipper(progress: p, opensFromLeft: opensFromLeft),
      child: child,
    );
  }
}

class _ScanlineClipper extends CustomClipper<Path> {
  const _ScanlineClipper({
    required this.progress,
    required this.opensFromLeft,
  });

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    const bands = 12;
    final bandHeight = size.height / bands;
    final path = Path();

    for (var i = 0; i < bands; i++) {
      final delay = (i / bands) * 0.35;
      final local = ((progress - delay) / 0.65).clamp(0.0, 1.0);
      final w = size.width * local;
      final y = i * bandHeight;
      if (opensFromLeft) {
        path.addRect(Rect.fromLTWH(0, y, w, bandHeight + 0.5));
      } else {
        path.addRect(Rect.fromLTWH(size.width - w, y, w, bandHeight + 0.5));
      }
    }
    return path;
  }

  @override
  bool shouldReclip(_ScanlineClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

