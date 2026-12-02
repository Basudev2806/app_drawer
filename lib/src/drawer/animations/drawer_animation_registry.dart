import '../../core/app_drawer.dart';
import 'drawer_animation.dart';
import 'effects/blur_animation.dart';
import 'effects/book_open_animation.dart';
import 'effects/bounce_animation.dart';
import 'effects/carousel_animation.dart';
import 'effects/circle_expand_animation.dart';
import 'effects/curtain_animation.dart';
import 'effects/depth_animation.dart';
import 'effects/depth_blur_animation.dart';
import 'effects/diagonal_reveal_animation.dart';
import 'effects/drop_animation.dart';
import 'effects/elastic_animation.dart';
import 'effects/flip_animation.dart';
import 'effects/glass_reveal_animation.dart';
import 'effects/hinge_animation.dart';
import 'effects/iris_animation.dart';
import 'effects/mask_reveal_animation.dart';
import 'effects/morph_animation.dart';
import 'effects/overshoot_animation.dart';
import 'effects/page_turn_animation.dart';
import 'effects/parallax_reveal_animation.dart';
import 'effects/perspective_animation.dart';
import 'effects/ripple_animation.dart';
import 'effects/rise_animation.dart';
import 'effects/rotate_animation.dart';
import 'effects/scanline_animation.dart';
import 'effects/shutter_animation.dart';
import 'effects/slide_fade_animation.dart';
import 'effects/split_reveal_animation.dart';
import 'effects/spring_animation.dart';
import 'effects/swing_animation.dart';
import 'effects/swing_bounce_animation.dart';
import 'effects/vertical_reveal_animation.dart';
import 'effects/wave_animation.dart';
import 'effects/zoom_animation.dart';
import 'effects/zoom_fade_animation.dart';

/// Central registry for all [DrawerAnimation] implementations and metadata.
///
/// New modular [DrawerAnimation] effects can be registered via [register]
/// without modifying [AppDrawer] switch statements.
class DrawerAnimationRegistry {
  DrawerAnimationRegistry._() {
    _registerBuiltInEffects();
  }

  static final DrawerAnimationRegistry instance = DrawerAnimationRegistry._();

  final Map<AppDrawerStyle, DrawerAnimation> _effects =
      <AppDrawerStyle, DrawerAnimation>{};

  static const List<DrawerAnimationMeta> _legacyMeta = <DrawerAnimationMeta>[
    DrawerAnimationMeta(
      style: AppDrawerStyle.slide,
      name: 'Slide',
      category: DrawerAnimationCategory.classic,
      description: 'Content glides aside and scales gently.',
      recommendedMinScale: 0.94,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.tilt,
      name: 'Tilt',
      category: DrawerAnimationCategory.threeD,
      description: 'Content leans back in 3D perspective.',
      recommendedMinScale: 0.84,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.cube,
      name: 'Cube',
      category: DrawerAnimationCategory.threeD,
      description: 'Menu and content rotate like cube faces.',
      recommendedMinScale: 0.94,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.door,
      name: 'Door',
      category: DrawerAnimationCategory.threeD,
      description: 'Content swings open along a side hinge.',
      recommendedMinScale: 0.9,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.float,
      name: 'Float',
      category: DrawerAnimationCategory.threeD,
      description: 'Content drifts away as a tilted card.',
      recommendedMinScale: 0.8,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.parallax,
      name: 'Parallax',
      category: DrawerAnimationCategory.motion,
      description: 'Menu glides in at a slower depth rate.',
      recommendedMinScale: 1.0,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.stack,
      name: 'Stack',
      category: DrawerAnimationCategory.motion,
      description: 'Content sits atop a layered card deck.',
      recommendedMinScale: 0.86,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.pivot,
      name: 'Pivot',
      category: DrawerAnimationCategory.threeD,
      description: 'Content swings around its bottom corner.',
      recommendedMinScale: 0.88,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.fold,
      name: 'Fold',
      category: DrawerAnimationCategory.threeD,
      description: 'Menu unfolds like a two-panel paper sheet.',
      recommendedMinScale: 1.0,
      isOverlay: false,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.glass,
      name: 'Glass',
      category: DrawerAnimationCategory.creative,
      description: 'Frosted translucent panel blurs behind.',
      recommendedMinScale: 1.0,
      isOverlay: true,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.liquid,
      name: 'Liquid',
      category: DrawerAnimationCategory.creative,
      description: 'Overlay flows in with a curved fluid edge.',
      recommendedMinScale: 1.0,
      isOverlay: true,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.reveal,
      name: 'Reveal',
      category: DrawerAnimationCategory.reveal,
      description: 'Circular reveal expands from the corner.',
      recommendedMinScale: 1.0,
      isOverlay: true,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.wipe,
      name: 'Wipe',
      category: DrawerAnimationCategory.reveal,
      description: 'Diagonal sweeping mask reveals the menu.',
      recommendedMinScale: 1.0,
      isOverlay: true,
    ),
    DrawerAnimationMeta(
      style: AppDrawerStyle.none,
      name: 'None (Classic)',
      category: DrawerAnimationCategory.classic,
      description: 'Standard overlay drawer over a dimmed scrim.',
      recommendedMinScale: 1.0,
      isOverlay: true,
    ),
  ];

  void _registerBuiltInEffects() {
    for (final effect in const <DrawerAnimation>[
      // 3D
      FlipDrawerAnimation(),
      RotateDrawerAnimation(),
      SwingDrawerAnimation(),
      HingeDrawerAnimation(),
      PerspectiveDrawerAnimation(),
      CarouselDrawerAnimation(),
      PageTurnDrawerAnimation(),
      BookOpenDrawerAnimation(),

      // Motion
      ZoomDrawerAnimation(),
      ZoomFadeDrawerAnimation(),
      ElasticDrawerAnimation(),
      BounceDrawerAnimation(),
      SpringDrawerAnimation(),
      OvershootDrawerAnimation(),
      DepthDrawerAnimation(),
      ParallaxRevealDrawerAnimation(),
      SlideFadeDrawerAnimation(),
      DropDrawerAnimation(),
      RiseDrawerAnimation(),
      SwingBounceDrawerAnimation(),

      // Creative & Reveal
      BlurDrawerAnimation(),
      GlassRevealDrawerAnimation(),
      ShutterDrawerAnimation(),
      CurtainDrawerAnimation(),
      IrisDrawerAnimation(),
      WaveDrawerAnimation(),
      RippleDrawerAnimation(),
      MorphDrawerAnimation(),
      MaskRevealDrawerAnimation(),
      DepthBlurDrawerAnimation(),
      CircleExpandDrawerAnimation(),
      DiagonalRevealDrawerAnimation(),
      VerticalRevealDrawerAnimation(),
      SplitRevealDrawerAnimation(),
      ScanlineDrawerAnimation(),
    ]) {
      register(effect);
    }
  }

  /// Registers or overrides a [DrawerAnimation] implementation.
  void register(DrawerAnimation animation) {
    _effects[animation.style] = animation;
  }

  /// Resolves the modular [DrawerAnimation] for [style], or `null` if [style]
  /// uses the built-in legacy renderer.
  DrawerAnimation? resolve(AppDrawerStyle style) => _effects[style];

  /// Returns metadata for [style].
  DrawerAnimationMeta metaFor(AppDrawerStyle style) {
    final effect = _effects[style];
    if (effect != null) {
      return effect.meta;
    }
    for (final meta in _legacyMeta) {
      if (meta.style == style) {
        return meta;
      }
    }
    return _legacyMeta.first;
  }

  /// All registered animations (legacy + modular) in display order.
  List<DrawerAnimationMeta> get all {
    final list = <DrawerAnimationMeta>[..._legacyMeta];
    for (final effect in _effects.values) {
      list.add(effect.meta);
    }
    return List<DrawerAnimationMeta>.unmodifiable(list);
  }

  /// Returns all animations belonging to [category].
  List<DrawerAnimationMeta> byCategory(DrawerAnimationCategory category) {
    return all.where((m) => m.category == category).toList(growable: false);
  }
}

