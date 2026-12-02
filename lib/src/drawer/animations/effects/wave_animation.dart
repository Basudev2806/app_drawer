import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Sinusoidal wave-shaped edge reveal.
class WaveDrawerAnimation extends DrawerAnimation {
  const WaveDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.wave;

  @override
  String get name => 'Wave';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description => 'Wave-shaped animated edge reveal.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeInOutSine.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);

    return ClipPath(
      clipper: _WaveClipper(progress: p, opensFromLeft: opensFromLeft),
      child: child,
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final amp = w * 0.14 * math.sin(math.pi * progress);
    final baseX = opensFromLeft ? w * progress : w * (1 - progress);
    final path = Path();
    const steps = 20;

    if (opensFromLeft) {
      path.moveTo(0, 0);
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final y = h * t;
        final x = (baseX + math.sin(t * math.pi * 3 + progress * 4) * amp)
            .clamp(0.0, w);
        path.lineTo(x, y);
      }
      path.lineTo(0, h);
    } else {
      path.moveTo(w, 0);
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final y = h * t;
        final x = (baseX - math.sin(t * math.pi * 3 + progress * 4) * amp)
            .clamp(0.0, w);
        path.lineTo(x, y);
      }
      path.lineTo(w, h);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

