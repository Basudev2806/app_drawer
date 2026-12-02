import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Expanding ripple ring with circular reveal from the outer edge.
class RippleDrawerAnimation extends DrawerAnimation {
  const RippleDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.ripple;

  @override
  String get name => 'Ripple';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.creative;

  @override
  String get description => 'Expanding ripple transition.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final opensFromLeft = drawerOpensFromLeft(context, direction);

    return Stack(
      children: <Widget>[
        ClipPath(
          clipper: _RippleClipper(progress: p, opensFromLeft: opensFromLeft),
          child: child,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _RippleRingPainter(
                progress: p,
                opensFromLeft: opensFromLeft,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RippleClipper extends CustomClipper<Path> {
  const _RippleClipper({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final origin = Offset(opensFromLeft ? 0 : size.width, size.height * 0.5);
    final maxR = math.sqrt(
      size.width * size.width + (size.height * 0.5) * (size.height * 0.5),
    );
    return Path()
      ..addOval(Rect.fromCircle(center: origin, radius: maxR * progress));
  }

  @override
  bool shouldReclip(_RippleClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

class _RippleRingPainter extends CustomPainter {
  const _RippleRingPainter({
    required this.progress,
    required this.opensFromLeft,
  });

  final double progress;
  final bool opensFromLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final origin = Offset(opensFromLeft ? 0 : size.width, size.height * 0.5);
    final maxR = math.sqrt(
      size.width * size.width + (size.height * 0.5) * (size.height * 0.5),
    );
    final alpha = (1 - progress) * 0.35;
    canvas.drawCircle(
      origin,
      maxR * progress,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
  }

  @override
  bool shouldRepaint(_RippleRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.opensFromLeft != opensFromLeft;
}

