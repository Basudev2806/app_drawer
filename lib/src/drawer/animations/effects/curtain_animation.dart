import 'package:material_ui/material_ui.dart';

import '../../../core/app_drawer.dart';
import '../drawer_animation.dart';

/// Curtain-opening transition expanding from the vertical center outward.
class CurtainDrawerAnimation extends DrawerAnimation {
  const CurtainDrawerAnimation();

  @override
  AppDrawerStyle get style => AppDrawerStyle.curtain;

  @override
  String get name => 'Curtain';

  @override
  DrawerAnimationCategory get category => DrawerAnimationCategory.reveal;

  @override
  String get description => 'Curtain-opening transition from center.';

  @override
  Widget build({
    required BuildContext context,
    required Widget child,
    required double progress,
    required AppDrawerDirection direction,
  }) {
    final p = Curves.easeInOutCubic.transform(progress.clamp(0.0, 1.0));
    return ClipPath(
      clipper: _CurtainClipper(progress: p),
      child: child,
    );
  }
}

class _CurtainClipper extends CustomClipper<Path> {
  const _CurtainClipper({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final halfW = (size.width * 0.5) * progress;
    final cx = size.width * 0.5;
    return Path()
      ..addRect(Rect.fromLTRB(cx - halfW, 0, cx + halfW, size.height));
  }

  @override
  bool shouldReclip(_CurtainClipper oldClipper) =>
      oldClipper.progress != progress;
}

