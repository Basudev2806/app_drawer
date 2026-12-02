import 'dart:math' as math;

import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Lightweight visual diagram representing each [DrawerAnimationMeta] inside
/// the Animation Gallery cards.
class StyleMiniPreview extends StatelessWidget {
  const StyleMiniPreview({required this.meta, super.key});

  final DrawerAnimationMeta meta;

  Color _accentFor(DrawerAnimationCategory category) => switch (category) {
    DrawerAnimationCategory.classic => const Color(0xFF2563EB),
    DrawerAnimationCategory.threeD => const Color(0xFF7C3AED),
    DrawerAnimationCategory.motion => const Color(0xFF059669),
    DrawerAnimationCategory.creative => const Color(0xFF0284C7),
    DrawerAnimationCategory.reveal => const Color(0xFFE11D48),
  };

  IconData _iconFor(DrawerAnimationCategory category) => switch (category) {
    DrawerAnimationCategory.classic => Icons.swap_horiz_rounded,
    DrawerAnimationCategory.threeD => Icons.view_in_ar_rounded,
    DrawerAnimationCategory.motion => Icons.animation_rounded,
    DrawerAnimationCategory.creative => Icons.auto_awesome_rounded,
    DrawerAnimationCategory.reveal => Icons.blur_circular_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final accent = _accentFor(meta.category);

    return Container(
      height: 88,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 8,
            top: 8,
            bottom: 8,
            width: 34,
            child: Container(
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _line(accent, 18),
                  const SizedBox(height: 4),
                  _line(accent.withValues(alpha: 0.6), 14),
                  const SizedBox(height: 4),
                  _line(accent.withValues(alpha: 0.6), 16),
                ],
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            bottom: 8,
            left: 46,
            child: Transform(
              alignment: Alignment.center,
              transform: _previewTransform(meta.style),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.borderColor),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(_iconFor(meta.category), size: 12, color: accent),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _line(accent.withValues(alpha: 0.5), 24),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _line(theme.borderColor, 36),
                    const SizedBox(height: 4),
                    _line(theme.borderColor, 22),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(Color color, double width) {
    return Container(
      height: 4,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Matrix4 _previewTransform(AppDrawerStyle style) {
    final m = Matrix4.identity()..setEntry(3, 2, 0.002);
    return switch (style) {
      AppDrawerStyle.tilt ||
      AppDrawerStyle.perspective => m..rotateY(-0.35),
      AppDrawerStyle.cube || AppDrawerStyle.flip => m..rotateY(-0.55),
      AppDrawerStyle.door || AppDrawerStyle.hinge => m..rotateY(-0.65),
      AppDrawerStyle.float || AppDrawerStyle.carousel =>
        m
          ..rotateZ(-0.08)
          ..rotateY(-0.25),
      AppDrawerStyle.pivot || AppDrawerStyle.rotate => m..rotateZ(0.14),
      AppDrawerStyle.stack ||
      AppDrawerStyle.depth => m..scaleByDouble(0.92, 0.92, 1, 1),
      AppDrawerStyle.fold || AppDrawerStyle.bookOpen => m..rotateY(-math.pi / 10),
      _ => m,
    };
  }
}
