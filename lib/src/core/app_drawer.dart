library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../drawer/animations/drawer_animation_registry.dart';
import 'app_drawer_controller.dart';
import 'app_drawer_item.dart';

export 'app_drawer_controller.dart';
export 'app_drawer_item.dart';

const double _cubeAngle = 0.85;

/// Side from which [AppDrawer] opens, resolved relative to [Directionality].
enum AppDrawerDirection {
  /// Opens from the leading edge (left in LTR, right in RTL).
  start,

  /// Opens from the trailing edge (right in LTR, left in RTL).
  end,
}

/// Transition style used when opening and closing [AppDrawer].
enum AppDrawerStyle {
  // Existing 14 styles
  slide,
  tilt,
  cube,
  door,
  float,
  parallax,
  stack,
  pivot,
  fold,
  glass,
  liquid,
  reveal,
  wipe,
  none,

  // 3D animations
  flip,
  rotate,
  swing,
  hinge,
  perspective,
  carousel,
  pageTurn,
  bookOpen,

  // Motion animations
  zoom,
  zoomFade,
  elastic,
  bounce,
  spring,
  overshoot,
  depth,
  parallaxReveal,
  slideFade,
  drop,
  rise,
  swingBounce,

  // Creative reveal animations
  blur,
  glassReveal,
  shutter,
  curtain,
  iris,
  wave,
  ripple,
  morph,
  maskReveal,
  depthBlur,
  circleExpand,
  diagonalReveal,
  verticalReveal,
  splitReveal,
  scanline,
}

extension _AppDrawerStyleDefaults on AppDrawerStyle {
  double get recommendedMinScale =>
      DrawerAnimationRegistry.instance.metaFor(this).recommendedMinScale;
}

/// Imperative control interface exposed to descendants via [AppDrawer.of].
abstract interface class AppDrawerControl {
  bool get isOpen;

  void close();

  void open();

  void setPage(Widget page);

  void toggle();
}

/// Internal scope providing selection and expansion state to [AppDrawerItem]s.
class AppDrawerScope extends InheritedWidget {
  const AppDrawerScope({
    required this.selectedId,
    required this.expandedGroupId,
    required this.toggleExpanded,
    required this.activateItem,
    required super.child,
    super.key,
  });

  final String? selectedId;
  final String? expandedGroupId;
  final ValueChanged<String> toggleExpanded;
  final ValueChanged<AppDrawerItem> activateItem;

  bool isExpanded(String id) => expandedGroupId == id;

  static AppDrawerScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppDrawerScope>();
  }

  @override
  bool updateShouldNotify(AppDrawerScope oldWidget) {
    return selectedId != oldWidget.selectedId ||
        expandedGroupId != oldWidget.expandedGroupId;
  }
}

/// An animated navigation drawer supporting 49 transition styles,
/// left/right and RTL-aware directions, drag gestures, expandable groups,
/// custom headers/footers, and programmatic control via [AppDrawerController].
class AppDrawer extends StatefulWidget {
  const AppDrawer({
    super.key,
    this.header,
    this.footer,
    this.content,
    this.direction = AppDrawerDirection.start,
    this.items = const <AppDrawerItem>[],
    this.controller,
    this.decoration,
    this.drawerWidth,
    this.minScale,
    this.borderRadius,
    this.shadowBorderRadius,
    this.shadowOffset,
    this.scrollable = true,
    this.useSafeArea = true,
    this.menuPadding,
    this.disableContentTap = true,
    this.dragEnabled = true,
    this.edgeDragWidth = 20,
    this.animationDuration = const Duration(milliseconds: 280),
    this.slideCurve = Curves.easeInOutCubic,
    this.scaleCurve = Curves.easeInOutBack,
    this.onDrawerChanged,
    this.selectedId,
    this.onItemSelected,
    this.collapseGroupsOnClose = true,
    this.semanticLabel,
    this.shadowColor = const Color(0x80FFFFFF),
    this.footerPinned = false,
    this.headerPinned = false,
    this.centerScrollableItems = false,
    this.style = AppDrawerStyle.slide,
    this.animateItems = false,
    this.perspective = 0.0012,
    this.contentColor = Colors.white,
    this.backdropColor,
  }) : assert(drawerWidth == null || drawerWidth > 0 && drawerWidth <= 1),
       assert(minScale == null || minScale >= 0 && minScale <= 1),
       assert(borderRadius == null || borderRadius >= 0),
       assert(shadowBorderRadius == null || shadowBorderRadius >= 0),
       assert(edgeDragWidth >= 0);

  final Widget? header;
  final Widget? footer;
  final Widget? content;
  final AppDrawerDirection direction;
  final BoxDecoration? decoration;
  final List<AppDrawerItem> items;
  final AppDrawerController? controller;

  /// Fraction of the screen width occupied by the drawer (0.0 to 1.0].
  final double? drawerWidth;

  /// Minimum scale applied to the main content when the drawer opens.
  /// Defaults to a style-specific value when omitted.
  final double? minScale;

  final double? borderRadius;
  final double? shadowBorderRadius;
  final double? shadowOffset;
  final bool scrollable;
  final bool useSafeArea;
  final EdgeInsets? menuPadding;
  final bool disableContentTap;
  final bool dragEnabled;
  final double edgeDragWidth;
  final Duration animationDuration;
  final Curve slideCurve;
  final Curve scaleCurve;
  final ValueChanged<bool>? onDrawerChanged;
  final String? selectedId;
  final ValueChanged<AppDrawerItem>? onItemSelected;
  final bool collapseGroupsOnClose;
  final String? semanticLabel;
  final Color shadowColor;
  final bool footerPinned;
  final bool headerPinned;
  final AppDrawerStyle style;
  final bool animateItems;
  final double perspective;
  final Color contentColor;
  final Color? backdropColor;
  final bool centerScrollableItems;

  static AppDrawerControl? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_AppDrawerInherited>()
        ?.control;
  }

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with SingleTickerProviderStateMixin
    implements AppDrawerControl {
  static const double _defaultDrawerWidth = 0.66;
  static const double _defaultBorderRadius = 32;
  static const double _defaultShadowBorderRadius = 44;
  static const double _defaultShadowOffset = 16;
  static const double _flingVelocityThreshold = 300;

  bool _menuOpened = false;
  bool _isDraggingMenu = false;
  double _dragStartValue = 0;
  double _dragAccumulatedDelta = 0;
  String? _expandedGroupId;
  String? _localSelectedId;

  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<BorderRadius?> _radiusAnimation;
  late AnimationController _animationController;

  double get _drawerWidth => widget.drawerWidth ?? _defaultDrawerWidth;

  double get _minScale => widget.minScale ?? widget.style.recommendedMinScale;

  double get _borderRadius => widget.borderRadius ?? _defaultBorderRadius;

  double get _shadowBorderRadius =>
      widget.shadowBorderRadius ?? _defaultShadowBorderRadius;

  double get _shadowOffset => widget.shadowOffset ?? _defaultShadowOffset;

  double get _translationProgress =>
      _isDraggingMenu ? _animationController.value : _slideAnimation.value;

  String? get _effectiveSelectedId =>
      widget.selectedId ?? widget.controller?.selectedId ?? _localSelectedId;

  @override
  bool get isOpen => _menuOpened;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _configureAnimations();
    _attachController(widget.controller);
  }

  @override
  void didUpdateWidget(AppDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController(oldWidget.controller);
      _attachController(widget.controller);
    }
    if (oldWidget.animationDuration != widget.animationDuration) {
      _animationController.duration = widget.animationDuration;
    }
    if (oldWidget.minScale != widget.minScale ||
        oldWidget.style != widget.style ||
        oldWidget.borderRadius != widget.borderRadius ||
        oldWidget.slideCurve != widget.slideCurve ||
        oldWidget.scaleCurve != widget.scaleCurve) {
      _configureAnimations();
    }
  }

  void _configureAnimations() {
    _slideAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: widget.slideCurve),
    );
    _scaleAnimation = Tween<double>(begin: 1, end: _minScale).animate(
      CurvedAnimation(parent: _animationController, curve: widget.scaleCurve),
    );
    _radiusAnimation =
        BorderRadiusTween(
          begin: BorderRadius.zero,
          end: BorderRadius.circular(_borderRadius),
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.ease),
        );
  }

  void _attachController(AppDrawerController? controller) {
    if (controller == null) {
      return;
    }
    controller
      ..addListener(_handleControllerChanged)
      ..attach(
        open: open,
        close: close,
        toggle: toggle,
        isOpen: () => _menuOpened,
      );
  }

  void _detachController(AppDrawerController? controller) {
    if (controller == null) {
      return;
    }
    controller
      ..removeListener(_handleControllerChanged)
      ..detach();
  }

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void open() {
    if (!mounted) {
      return;
    }
    if (_menuOpened && !_isDraggingMenu) {
      return;
    }
    final changed = !_menuOpened;
    setState(() {
      _menuOpened = true;
      _isDraggingMenu = false;
    });
    if (changed) {
      widget.onDrawerChanged?.call(true);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _animationController.value = 1;
    } else {
      _animationController.forward();
    }
  }

  @override
  void close() {
    if (!mounted) {
      return;
    }
    if (!_menuOpened && !_isDraggingMenu) {
      return;
    }
    final changed = _menuOpened;
    setState(() {
      _menuOpened = false;
      _isDraggingMenu = false;
      if (widget.collapseGroupsOnClose) {
        _expandedGroupId = null;
      }
    });
    if (changed) {
      widget.onDrawerChanged?.call(false);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _animationController.value = 0;
    } else {
      _animationController.reverse();
    }
  }

  @override
  void toggle() => _menuOpened ? close() : open();

  @override
  void setPage(Widget page) {
    widget.controller?.page = page;
  }

  void _toggleExpanded(String groupId) {
    setState(() {
      _expandedGroupId = _expandedGroupId == groupId ? null : groupId;
    });
  }

  void _activateItem(AppDrawerItem item) {
    final id = item.effectiveId;
    if (id != null) {
      _localSelectedId = id;
      widget.controller?.selectedId = id;
    }
    if (item.page != null) {
      setPage(item.page!);
    }
    widget.onItemSelected?.call(item);
    item.onPressed?.call();
    if (item.closeOnTap) {
      close();
    } else if (mounted) {
      setState(() {});
    }
  }

  void _handleDragStart(
    DragStartDetails details,
    double screenWidth,
    bool opensFromLeft,
  ) {
    if (!widget.dragEnabled) {
      return;
    }
    final dx = details.localPosition.dx;
    final atEdge = opensFromLeft
        ? dx <= widget.edgeDragWidth
        : dx >= screenWidth - widget.edgeDragWidth;

    if (!_menuOpened && !atEdge) {
      return;
    }

    setState(() {
      _isDraggingMenu = true;
      _dragStartValue = _animationController.value;
      _dragAccumulatedDelta = 0;
    });
  }

  void _handleDragUpdate(
    DragUpdateDetails details,
    double drawerPixelWidth,
    bool opensFromLeft,
  ) {
    if (!_isDraggingMenu || drawerPixelWidth <= 0) {
      return;
    }
    final delta = details.primaryDelta ?? 0;
    _dragAccumulatedDelta += opensFromLeft ? delta : -delta;
    final nextValue =
        (_dragStartValue + _dragAccumulatedDelta / drawerPixelWidth)
            .clamp(0.0, 1.0)
            .toDouble();
    _animationController.value = nextValue;
  }

  void _handleDragEnd(DragEndDetails details, bool opensFromLeft) {
    if (!_isDraggingMenu) {
      return;
    }
    final velocity = details.primaryVelocity ?? 0;
    final directionalVelocity = opensFromLeft ? velocity : -velocity;
    if (directionalVelocity > _flingVelocityThreshold) {
      open();
    } else if (directionalVelocity < -_flingVelocityThreshold) {
      close();
    } else if (_animationController.value >= 0.4) {
      open();
    } else {
      close();
    }
  }

  void _handleDragCancel() {
    if (!_isDraggingMenu) {
      return;
    }
    if (_animationController.value >= 0.4) {
      open();
    } else {
      close();
    }
  }

  List<AppDrawerItem> _getDrawerItems() {
    final controllerItems = widget.controller?.items;
    if (controllerItems != null && controllerItems.isNotEmpty) {
      return controllerItems;
    }
    return widget.items;
  }

  bool _opensFromLeft(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return widget.direction == AppDrawerDirection.start ? isLtr : !isLtr;
  }

  bool get _isOverlay => switch (widget.style) {
    AppDrawerStyle.none ||
    AppDrawerStyle.glass ||
    AppDrawerStyle.reveal ||
    AppDrawerStyle.liquid ||
    AppDrawerStyle.wipe => true,
    _ => false,
  };

  Alignment _contentAlignment(bool opensFromLeft) {
    switch (widget.style) {
      case AppDrawerStyle.slide:
      case AppDrawerStyle.parallax:
      case AppDrawerStyle.stack:
      case AppDrawerStyle.none:
      case AppDrawerStyle.glass:
      case AppDrawerStyle.reveal:
      case AppDrawerStyle.liquid:
      case AppDrawerStyle.wipe:
      case AppDrawerStyle.fold:
        return Alignment.center;
      case AppDrawerStyle.pivot:
        return opensFromLeft ? Alignment.bottomLeft : Alignment.bottomRight;
      case AppDrawerStyle.tilt:
      case AppDrawerStyle.cube:
      case AppDrawerStyle.door:
      case AppDrawerStyle.float:
        return opensFromLeft ? Alignment.centerLeft : Alignment.centerRight;
      default:
        return Alignment.center;
    }
  }

  Matrix4 _contentMatrix({
    required double progress,
    required double scale,
    required double drawerPixelWidth,
    required double sign,
  }) {
    final p = progress;
    if (widget.style == AppDrawerStyle.fold) {
      return Matrix4.translationValues(
        sign * _foldWidth(drawerPixelWidth, p, widget.perspective),
        0,
        0,
      );
    }

    final dx = sign * drawerPixelWidth * p;

    if (widget.style == AppDrawerStyle.slide ||
        widget.style == AppDrawerStyle.parallax ||
        widget.style == AppDrawerStyle.stack ||
        _isOverlay) {
      return Matrix4.identity()
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(dx, 0, 0, 1);
    }

    if (widget.style == AppDrawerStyle.pivot) {
      return Matrix4.translationValues(dx * 0.8, 0, 0)
          .multiplied(Matrix4.rotationZ(sign * 0.24 * p))
          .multiplied(Matrix4.diagonal3Values(scale, scale, 1));
    }

    final hinge = -sign;

    final rotation = Matrix4.identity();
    switch (widget.style) {
      case AppDrawerStyle.slide:
      case AppDrawerStyle.parallax:
      case AppDrawerStyle.stack:
      case AppDrawerStyle.pivot:
      case AppDrawerStyle.none:
      case AppDrawerStyle.glass:
      case AppDrawerStyle.reveal:
      case AppDrawerStyle.liquid:
      case AppDrawerStyle.wipe:
      case AppDrawerStyle.fold:
        break;
      case AppDrawerStyle.tilt:
        rotation.rotateY(hinge * 0.5 * p);
      case AppDrawerStyle.cube:
        rotation.rotateY(hinge * _cubeAngle * p);
      case AppDrawerStyle.door:
        rotation.rotateY(hinge * 0.9 * p);
      case AppDrawerStyle.float:
        rotation
          ..rotateZ(hinge * 0.06 * p)
          ..rotateY(hinge * 0.3 * p);
      default:
        break;
    }

    final perspective = Matrix4.identity()..setEntry(3, 2, widget.perspective);

    return Matrix4.translationValues(dx, 0, 0)
        .multiplied(perspective)
        .multiplied(rotation)
        .multiplied(Matrix4.diagonal3Values(scale, scale, 1));
  }

  Widget get _page =>
      widget.controller?.page ?? widget.content ?? const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    final opensFromLeft = _opensFromLeft(context);
    final pageChild = _page;

    return _AppDrawerInherited(
      control: this,
      child: AppDrawerScope(
        selectedId: _effectiveSelectedId,
        expandedGroupId: _expandedGroupId,
        toggleExpanded: _toggleExpanded,
        activateItem: _activateItem,
        child: CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            if (_menuOpened)
              const SingleActivator(LogicalKeyboardKey.escape): close,
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width;
              final drawerPixelWidth = availableWidth * _drawerWidth;

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: widget.dragEnabled
                    ? (d) => _handleDragStart(d, availableWidth, opensFromLeft)
                    : null,
                onHorizontalDragUpdate: widget.dragEnabled
                    ? (d) =>
                          _handleDragUpdate(d, drawerPixelWidth, opensFromLeft)
                    : null,
                onHorizontalDragEnd: widget.dragEnabled
                    ? (d) => _handleDragEnd(d, opensFromLeft)
                    : null,
                onHorizontalDragCancel: widget.dragEnabled
                    ? _handleDragCancel
                    : null,
                child: AnimatedBuilder(
                  animation: _animationController,
                  child: pageChild,
                  builder: (context, cachedPage) {
                    final modular = DrawerAnimationRegistry.instance.resolve(
                      widget.style,
                    );
                    if (modular != null) {
                      return Stack(
                        children: modular.buildLayers(
                          context: context,
                          menu: _buildModularMenu(opensFromLeft),
                          content: _wrapContentTap(child: cachedPage!),
                          progress: _translationProgress,
                          menuWidth: drawerPixelWidth,
                          opensFromLeft: opensFromLeft,
                          direction: widget.direction,
                          decoration:
                              widget.decoration ??
                              const BoxDecoration(color: Color(0xFFFFFFFF)),
                          contentColor: widget.contentColor,
                          borderRadius: math.min(_borderRadius, 24.0),
                          perspective: widget.perspective,
                        ),
                      );
                    }
                    return Stack(
                      children: _isOverlay
                          ? _overlayLayers(
                              opensFromLeft,
                              drawerPixelWidth,
                              cachedPage!,
                            )
                          : _transformLayers(
                              opensFromLeft,
                              drawerPixelWidth,
                              cachedPage!,
                            ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildModularMenu(bool opensFromLeft) {
    Widget inner = Padding(
      padding: widget.menuPadding ?? const EdgeInsets.symmetric(vertical: 16),
      child: _AppDrawerMenuContent(
        animateItems: widget.animateItems,
        centerScrollableItems: widget.centerScrollableItems,
        footerPinned: widget.footerPinned,
        headerPinned: widget.headerPinned,
        header: widget.header,
        footer: widget.footer,
        items: _getDrawerItems(),
        opensFromLeft: opensFromLeft,
        progress: _translationProgress,
        scrollable: widget.scrollable,
      ),
    );
    if (widget.useSafeArea) {
      inner = SafeArea(child: inner);
    }
    return RepaintBoundary(
      child: ExcludeSemantics(
        excluding: _animationController.value == 0,
        child: IgnorePointer(
          ignoring: !_menuOpened && !_isDraggingMenu,
          child: Semantics(
            container: true,
            label: widget.semanticLabel ?? 'Navigation menu',
            child: inner,
          ),
        ),
      ),
    );
  }

  Widget _buildMenu(bool opensFromLeft, double drawerPixelWidth) {
    return ExcludeSemantics(
      excluding: _animationController.value == 0,
      child: IgnorePointer(
        ignoring: !_menuOpened && !_isDraggingMenu,
        child: Semantics(
          container: true,
          label: widget.semanticLabel ?? 'Navigation menu',
          child: _AppDrawerMenu(
            animateItems:
                widget.animateItems && widget.style != AppDrawerStyle.none,
            perspective: widget.perspective,
            progress: _isOverlay || widget.style == AppDrawerStyle.fold
                ? _translationProgress
                : _animationController.value,
            backdropColor: widget.backdropColor,
            scale: _scaleAnimation.value,
            panelRadius: math.min(_borderRadius, 24.0),
            style: widget.style,
            centerScrollableItems: widget.centerScrollableItems,
            decoration: widget.decoration,
            footer: widget.footer,
            footerPinned: widget.footerPinned,
            headerPinned: widget.headerPinned,
            header: widget.header,
            items: _getDrawerItems(),
            opensFromLeft: opensFromLeft,
            useSafeArea: widget.useSafeArea,
            padding: widget.menuPadding,
            scrollable: widget.scrollable,
            widthFactor: _drawerWidth,
            menuWidth: drawerPixelWidth,
          ),
        ),
      ),
    );
  }

  Widget _ghostCard(
    int depth,
    double progress,
    double drawerPixelWidth,
    double sign,
  ) {
    final shrink = 1 - 0.06 * depth * progress;
    final matrix =
        Matrix4.translationValues(sign * 24.0 * depth * progress, 0, 0)
            .multiplied(
              _contentMatrix(
                progress: progress,
                scale: _scaleAnimation.value,
                drawerPixelWidth: drawerPixelWidth,
                sign: sign,
              ),
            )
            .multiplied(Matrix4.diagonal3Values(shrink, shrink, 1));
    final shade = Color.alphaBlend(
      const Color(0xFF000000).withValues(alpha: 0.07 * depth),
      widget.contentColor,
    );

    return IgnorePointer(
      child: Transform(
        alignment: Alignment.center,
        transform: matrix,
        child: ClipRRect(
          borderRadius: _radiusAnimation.value ?? BorderRadius.zero,
          child: ColoredBox(color: shade, child: const SizedBox.expand()),
        ),
      ),
    );
  }

  Widget _wrapContentTap({required Widget child}) {
    final absorbing = _menuOpened && widget.disableContentTap;
    final blocked = AbsorbPointer(absorbing: absorbing, child: child);
    if (!absorbing) {
      return blocked;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: close,
      child: blocked,
    );
  }

  List<Widget> _transformLayers(
    bool opensFromLeft,
    double drawerPixelWidth,
    Widget cachedPage,
  ) {
    final progress = _translationProgress;
    final sign = opensFromLeft ? 1.0 : -1.0;
    final isCube = widget.style == AppDrawerStyle.cube;
    final raised =
        widget.style == AppDrawerStyle.parallax ||
        widget.style == AppDrawerStyle.stack ||
        widget.style == AppDrawerStyle.pivot ||
        widget.style == AppDrawerStyle.fold;
    final radius = _radiusAnimation.value ?? BorderRadius.zero;

    Widget pageCard = ClipRRect(
      borderRadius: radius,
      child: ColoredBox(
        color: widget.contentColor,
        child: SizedBox.expand(
          child: isCube
              ? Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    cachedPage,
                    IgnorePointer(
                      child: ColoredBox(
                        color: const Color(0xFF000000)
                            .withValues(alpha: 0.22 * progress),
                      ),
                    ),
                  ],
                )
              : cachedPage,
        ),
      ),
    );
    if (raised) {
      pageCard = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.28 * progress),
              blurRadius: 28,
            ),
          ],
        ),
        child: pageCard,
      );
    }

    return <Widget>[
      _buildMenu(opensFromLeft, drawerPixelWidth),
      if (widget.style == AppDrawerStyle.stack)
        for (var depth = 2; depth >= 1; depth--)
          _ghostCard(depth, progress, drawerPixelWidth, sign),
      Transform(
        alignment: _contentAlignment(opensFromLeft),
        transform: _contentMatrix(
          progress: progress,
          scale: _scaleAnimation.value,
          drawerPixelWidth: drawerPixelWidth,
          sign: sign,
        ),
        child: _wrapContentTap(
          child: Stack(
            children: <Widget>[
              Column(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: widget.shadowColor,
                        borderRadius: BorderRadius.circular(
                          _shadowBorderRadius,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: opensFromLeft
                    ? EdgeInsets.only(left: progress * _shadowOffset)
                    : EdgeInsets.only(right: progress * _shadowOffset),
                child: pageCard,
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _overlayLayers(
    bool opensFromLeft,
    double drawerPixelWidth,
    Widget cachedPage,
  ) {
    final p = _translationProgress;
    final content = ColoredBox(
      color: widget.contentColor,
      child: SizedBox.expand(child: cachedPage),
    );
    final scrimAlpha = switch (widget.style) {
      AppDrawerStyle.glass => 0.16,
      AppDrawerStyle.reveal => 0.32,
      AppDrawerStyle.liquid => 0.3,
      AppDrawerStyle.wipe => 0.3,
      _ => 0.4,
    };

    return <Widget>[
      Positioned.fill(child: _wrapContentTap(child: content)),
      Positioned.fill(
        child: IgnorePointer(
          child: ColoredBox(
            color: const Color(0xFF000000).withValues(alpha: scrimAlpha * p),
          ),
        ),
      ),
      Positioned.fill(child: _buildMenu(opensFromLeft, drawerPixelWidth)),
    ];
  }

  @override
  void dispose() {
    _detachController(widget.controller);
    _animationController.dispose();
    super.dispose();
  }
}

class _AppDrawerInherited extends InheritedWidget {
  const _AppDrawerInherited({required this.control, required super.child});

  final AppDrawerControl control;

  @override
  bool updateShouldNotify(_AppDrawerInherited oldWidget) => false;
}

class _AppDrawerMenu extends StatelessWidget {
  const _AppDrawerMenu({
    required this.animateItems,
    required this.centerScrollableItems,
    required this.footerPinned,
    required this.headerPinned,
    required this.items,
    required this.opensFromLeft,
    required this.perspective,
    required this.panelRadius,
    required this.progress,
    required this.scale,
    required this.scrollable,
    required this.style,
    required this.useSafeArea,
    required this.widthFactor,
    required this.menuWidth,
    this.header,
    this.footer,
    this.decoration,
    this.padding,
    this.backdropColor,
  });

  final Color? backdropColor;
  final Widget? header;
  final Widget? footer;
  final List<AppDrawerItem> items;
  final BoxDecoration? decoration;
  final bool animateItems;
  final bool centerScrollableItems;
  final bool footerPinned;
  final bool headerPinned;
  final bool opensFromLeft;
  final double perspective;
  final double panelRadius;
  final double progress;
  final double scale;
  final bool scrollable;
  final AppDrawerStyle style;
  final bool useSafeArea;
  final double widthFactor;
  final double menuWidth;
  final EdgeInsets? padding;

  double get _sign => opensFromLeft ? 1 : -1;

  Alignment get _innerEdge =>
      opensFromLeft ? Alignment.centerRight : Alignment.centerLeft;

  List<Widget> _rows() {
    if (!animateItems) return items;
    final n = items.length;
    return <Widget>[for (var i = 0; i < n; i++) _stagger(items[i], i, n)];
  }

  Widget _stagger(Widget child, int i, int n) {
    final begin = n <= 1 ? 0.0 : 0.3 * i / (n - 1);
    final local = Curves.easeOutCubic.transform(
      ((progress - begin) / 0.7).clamp(0.0, 1.0).toDouble(),
    );
    return Opacity(
      opacity: local,
      child: Transform.translate(
        offset: Offset(-_sign * 48 * (1 - local), 0),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateX((1 - local) * 0.6),
          child: child,
        ),
      ),
    );
  }

  bool get _overlay =>
      style == AppDrawerStyle.none ||
      style == AppDrawerStyle.glass ||
      style == AppDrawerStyle.reveal ||
      style == AppDrawerStyle.liquid ||
      style == AppDrawerStyle.wipe;

  Widget _wrapPanel(Widget panel, double menuWidth) {
    if (style == AppDrawerStyle.slide || style == AppDrawerStyle.stack) {
      return panel;
    }

    final p = progress;
    final inv = 1 - p;

    if (style == AppDrawerStyle.parallax) {
      return Transform.translate(
        offset: Offset(-_sign * menuWidth * 0.35 * inv, 0),
        child: panel,
      );
    }

    if (style == AppDrawerStyle.cube) {
      final m = Matrix4.translationValues(-_sign * menuWidth * inv, 0, 0)
          .multiplied(Matrix4.identity()..setEntry(3, 2, perspective))
          .multiplied(Matrix4.identity()..rotateY(_sign * _cubeAngle * inv))
          .multiplied(Matrix4.diagonal3Values(scale, scale, 1));
      return Opacity(
        opacity: (p * 3).clamp(0.0, 1.0).toDouble(),
        child: Transform(
          alignment: _innerEdge,
          transform: m,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              color: const Color(0xFF000000).withValues(alpha: 0.28 * inv),
            ),
            child: panel,
          ),
        ),
      );
    }

    final m = Matrix4.identity()..setEntry(3, 2, perspective);
    var alignment = Alignment.center;
    if (style == AppDrawerStyle.tilt ||
        style == AppDrawerStyle.float ||
        style == AppDrawerStyle.pivot) {
      m
        ..translateByDouble(-_sign * menuWidth * 0.3 * inv, 0, 0, 1)
        ..scaleByDouble(0.9 + 0.1 * p, 0.9 + 0.1 * p, 1, 1);
    } else if (style == AppDrawerStyle.door) {
      alignment = _innerEdge;
      m
        ..translateByDouble(-_sign * menuWidth * 0.15 * inv, 0, 0, 1)
        ..rotateY(_sign * inv * 0.5)
        ..scaleByDouble(0.92 + 0.08 * p, 0.92 + 0.08 * p, 1, 1);
    }

    return Opacity(
      opacity: (p * 1.6).clamp(0.0, 1.0).toDouble(),
      child: Transform(alignment: alignment, transform: m, child: panel),
    );
  }

  Widget _getMenu(List<Widget> rows) {
    if (scrollable) {
      if (headerPinned) {
        return Column(
          children: <Widget>[
            ?header,
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  ...rows,
                  if (!footerPinned && footer != null) footer!,
                ],
              ),
            ),
            if (footerPinned && footer != null) footer!,
          ],
        );
      }
      if (centerScrollableItems) {
        return Column(
          children: <Widget>[
            ?header,
            Expanded(
              child: Center(
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: rows,
                ),
              ),
            ),
            ?footer,
          ],
        );
      }
      if (footerPinned) {
        return Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                children: <Widget>[
                  ?header,
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: rows,
                  ),
                ],
              ),
            ),
            ?footer,
          ],
        );
      }
      return ListView(
        children: <Widget>[
          ?header,
          Column(mainAxisAlignment: MainAxisAlignment.center, children: rows),
          ?footer,
        ],
      );
    }
    return Column(
      children: <Widget>[
        ?header,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: rows,
          ),
        ),
        ?footer,
      ],
    );
  }

  Widget _foldPanel(
    BuildContext context,
    Widget content,
    double menuWidth,
    double p,
    BoxDecoration base,
  ) {
    if (p >= 0.999) {
      return SizedBox(
        width: menuWidth,
        child: DecoratedBox(decoration: base, child: content),
      );
    }

    final segment = menuWidth / 2;
    final theta = (math.pi / 2) * (1 - p);
    final depth = 1 + perspective * segment * math.sin(theta);

    final boxWidth = segment * math.cos(theta) / depth;

    Widget half({required bool left}) {
      final pivot = left ? Alignment.centerLeft : Alignment.centerRight;
      return SizedBox(
        width: boxWidth,
        child: OverflowBox(
          minWidth: segment,
          maxWidth: segment,
          alignment: pivot,
          child: Transform(
            alignment: pivot,
            transform: Matrix4.identity()
              ..setEntry(3, 2, perspective)
              ..rotateY(left ? -theta : theta),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: const Color(0xFF000000)
                    .withValues(alpha: (left ? 0.08 : 0.3) * (1 - p)),
              ),
              child: ClipRect(
                child: Align(
                  alignment: pivot,
                  widthFactor: 0.5,
                  child: PrimaryScrollController.none(
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context)
                          .copyWith(scrollbars: false),
                      child: SizedBox(
                        width: menuWidth,
                        child: DecoratedBox(decoration: base, child: content),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[half(left: true), half(left: false)],
    );
  }

  Widget _overlayPanel(BuildContext context, Widget content, double menuWidth) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final r = Radius.circular(panelRadius);
    final radius = opensFromLeft
        ? BorderRadius.only(topRight: r, bottomRight: r)
        : BorderRadius.only(topLeft: r, bottomLeft: r);
    final base = decoration ?? const BoxDecoration(color: Color(0xFFFFFFFF));
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);

    if (style == AppDrawerStyle.glass) {
      final tint = base.color ?? white;
      final dark = tint.computeLuminance() < 0.4;
      final sheen = Color.alphaBlend(
        white.withValues(alpha: dark ? 0.12 : 0.45),
        tint,
      );
      final cardRadius = BorderRadius.circular(panelRadius + 4);

      return Padding(
        padding: const EdgeInsets.all(12),
        child: Transform.translate(
          offset: Offset(-_sign * menuWidth * (1 - p), 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: cardRadius,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: black.withValues(alpha: 0.22 * p),
                  blurRadius: 36,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: cardRadius,
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: 18 * p + 0.001,
                  sigmaY: 18 * p + 0.001,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: cardRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        sheen.withValues(alpha: (dark ? 0.72 : 0.7) * p),
                        tint.withValues(alpha: (dark ? 0.6 : 0.5) * p),
                      ],
                    ),
                    border: Border.all(
                      color: white.withValues(alpha: (dark ? 0.16 : 0.55) * p),
                    ),
                  ),
                  child: Opacity(
                    opacity: Curves.easeIn.transform(p),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (style == AppDrawerStyle.wipe) {
      return Stack(
        children: <Widget>[
          ClipPath(
            clipper: _WipeClipper(progress: p, opensFromLeft: opensFromLeft),
            child: DecoratedBox(
              decoration: base,
              child: Transform.translate(
                offset: Offset(-_sign * menuWidth * 0.08 * (1 - p), 0),
                child: content,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WipeEdgePainter(
                  progress: p,
                  opensFromLeft: opensFromLeft,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (style == AppDrawerStyle.liquid) {
      return ClipPath(
        clipper: _LiquidClipper(progress: p, opensFromLeft: opensFromLeft),
        child: DecoratedBox(
          decoration: base,
          child: Transform.translate(
            offset: Offset(-_sign * menuWidth * 0.12 * (1 - p), 0),
            child: content,
          ),
        ),
      );
    }

    if (style == AppDrawerStyle.reveal) {
      final t = Curves.easeOutCubic.transform(p);
      return ClipPath(
        clipper: _CircleRevealClipper(
          center: Offset(opensFromLeft ? 36 : menuWidth - 36, 40),
          progress: t,
        ),
        child: DecoratedBox(
          decoration: base.copyWith(borderRadius: radius),
          child: content,
        ),
      );
    }

    return Transform.translate(
      offset: Offset(-_sign * menuWidth * (1 - p), 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: <BoxShadow>[
            BoxShadow(color: black.withValues(alpha: 0.25 * p), blurRadius: 24),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: DecoratedBox(decoration: base, child: content),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget inner = Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 16),
      child: _getMenu(_rows()),
    );
    if (useSafeArea) {
      inner = SafeArea(child: inner);
    }

    if (_overlay) {
      if (progress <= 0.001) {
        return const SizedBox.shrink();
      }
      return Align(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: menuWidth,
          child: Material(
            type: MaterialType.transparency,
            child: _overlayPanel(context, inner, menuWidth),
          ),
        ),
      );
    }

    if (style == AppDrawerStyle.fold) {
      return Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color:
                backdropColor ?? decoration?.color ?? const Color(0xFF000000),
          ),
          child: Align(
            alignment: opensFromLeft
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: _foldPanel(
              context,
              inner,
              menuWidth,
              progress.clamp(0.0, 1.0).toDouble(),
              decoration ?? const BoxDecoration(color: Color(0xFFFFFFFF)),
            ),
          ),
        ),
      );
    }

    final panel = FractionallySizedBox(widthFactor: widthFactor, child: inner);

    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: decoration ?? const BoxDecoration(),
        child: Align(
          alignment: opensFromLeft
              ? Alignment.centerLeft
              : Alignment.centerRight,
          child: _wrapPanel(panel, menuWidth),
        ),
      ),
    );
  }
}

class _CircleRevealClipper extends CustomClipper<Path> {
  const _CircleRevealClipper({required this.center, required this.progress});

  final Offset center;
  final double progress;

  @override
  Path getClip(Size size) {
    final dx = math.max(center.dx, size.width - center.dx);
    final dy = math.max(center.dy, size.height - center.dy);
    final maxRadius = math.sqrt(dx * dx + dy * dy);
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: maxRadius * progress));
  }

  @override
  bool shouldReclip(_CircleRevealClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.center != center;
}

class _LiquidClipper extends CustomClipper<Path> {
  const _LiquidClipper({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final edge = w * (1 - progress);
    final bulge = w * 0.45 * math.sin(math.pi * progress);

    final path = Path()
      ..moveTo(w, 0)
      ..lineTo(edge, 0)
      ..quadraticBezierTo(edge - 2 * bulge, h * 0.5, edge, h)
      ..lineTo(w, h)
      ..close();

    if (!opensFromLeft) {
      return path;
    }
    final mirror = Matrix4.identity()
      ..translateByDouble(w, 0, 0, 1)
      ..scaleByDouble(-1, 1, 1, 1);
    return path.transform(mirror.storage);
  }

  @override
  bool shouldReclip(_LiquidClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

({double top, double bottom}) _wipeEdge(double w, double h, double progress) {
  final skew = math.min(h * 0.3, w);
  final top = (w + skew) * (1 - progress);
  return (top: top, bottom: top - skew);
}

Matrix4 _mirrorX(double w) => Matrix4.identity()
  ..translateByDouble(w, 0, 0, 1)
  ..scaleByDouble(-1, 1, 1, 1);

class _WipeClipper extends CustomClipper<Path> {
  const _WipeClipper({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final edge = _wipeEdge(size.width, size.height, progress);
    final path = Path()
      ..moveTo(edge.top, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(edge.bottom, size.height)
      ..close();
    return opensFromLeft ? path.transform(_mirrorX(size.width).storage) : path;
  }

  @override
  bool shouldReclip(_WipeClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

class _WipeEdgePainter extends CustomPainter {
  const _WipeEdgePainter({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) {
      return;
    }
    final edge = _wipeEdge(size.width, size.height, progress);
    var a = Offset(edge.top, 0);
    var b = Offset(edge.bottom, size.height);
    if (opensFromLeft) {
      a = Offset(size.width - a.dx, a.dy);
      b = Offset(size.width - b.dx, b.dy);
    }
    final fade = math.sin(math.pi * progress);
    canvas
      ..drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.18 * fade)
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.7 * fade)
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_WipeEdgePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.opensFromLeft != opensFromLeft;
}

double _foldWidth(double menuWidth, double progress, double perspective) {
  final segment = menuWidth / 2;
  final theta = (math.pi / 2) * (1 - progress.clamp(0.0, 1.0).toDouble());
  final depth = 1 + perspective * segment * math.sin(theta);
  return 2 * segment * math.cos(theta) / depth;
}

class _AppDrawerMenuContent extends StatelessWidget {
  const _AppDrawerMenuContent({
    required this.animateItems,
    required this.centerScrollableItems,
    required this.footerPinned,
    required this.headerPinned,
    required this.items,
    required this.opensFromLeft,
    required this.progress,
    required this.scrollable,
    this.header,
    this.footer,
  });

  final Widget? header;
  final Widget? footer;
  final List<AppDrawerItem> items;
  final bool animateItems;
  final bool centerScrollableItems;
  final bool footerPinned;
  final bool headerPinned;
  final bool opensFromLeft;
  final double progress;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final sign = opensFromLeft ? 1.0 : -1.0;
    final rows = !animateItems
        ? items
        : <Widget>[
            for (var i = 0; i < items.length; i++)
              Opacity(
                opacity: Curves.easeOutCubic.transform(
                  ((progress -
                              (items.length <= 1
                                  ? 0.0
                                  : 0.3 * i / (items.length - 1))) /
                          0.7)
                      .clamp(0.0, 1.0),
                ),
                child: Transform.translate(
                  offset: Offset(
                    -sign *
                        48 *
                        (1 -
                            Curves.easeOutCubic.transform(
                              ((progress -
                                          (items.length <= 1
                                              ? 0.0
                                              : 0.3 * i / (items.length - 1))) /
                                      0.7)
                                  .clamp(0.0, 1.0),
                            )),
                    0,
                  ),
                  child: items[i],
                ),
              ),
          ];

    if (scrollable) {
      if (headerPinned) {
        return Column(
          children: <Widget>[
            ?header,
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  ...rows,
                  if (!footerPinned && footer != null) footer!,
                ],
              ),
            ),
            if (footerPinned && footer != null) footer!,
          ],
        );
      }
      if (centerScrollableItems) {
        return Column(
          children: <Widget>[
            ?header,
            Expanded(
              child: Center(
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: rows,
                ),
              ),
            ),
            ?footer,
          ],
        );
      }
      if (footerPinned) {
        return Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                children: <Widget>[
                  ?header,
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: rows,
                  ),
                ],
              ),
            ),
            ?footer,
          ],
        );
      }
      return ListView(
        children: <Widget>[
          ?header,
          Column(mainAxisAlignment: MainAxisAlignment.center, children: rows),
          ?footer,
        ],
      );
    }

    return Column(
      children: <Widget>[
        ?header,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: rows,
          ),
        ),
        ?footer,
      ],
    );
  }
}
