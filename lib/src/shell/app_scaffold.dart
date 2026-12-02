import 'package:material_ui/material_ui.dart';

import '../core/app_drawer.dart';
import '../theme/app_drawer_theme.dart';

/// Optional integration widget connecting [AppDrawer] with a Material
/// [Scaffold], optional [appBar], and optional [bottomNavigationBar].
///
/// The drawer and [bottomNavigationBar] work independently as well as together.
class AppScaffold extends StatefulWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.bottomNavigationBar,
    this.drawerEnabled = true,
    this.drawerController,
    this.drawerItems = const <AppDrawerItem>[],
    this.drawerStyle = AppDrawerStyle.slide,
    this.drawerDirection = AppDrawerDirection.start,
    this.drawerWidth,
    this.drawerAnimationDuration = const Duration(milliseconds: 280),
    this.drawerSlideCurve = Curves.easeInOutCubic,
    this.drawerScaleCurve = Curves.easeInOutBack,
    this.drawerHeader,
    this.drawerFooter,
    this.selectedDrawerItemId,
    this.onDrawerItemSelected,
    this.onDrawerChanged,
    this.dragEnabled = true,
    this.edgeDragWidth = 20,
    this.theme,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.extendBody = true,
    this.scaffoldKey,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool drawerEnabled;
  final AppDrawerController? drawerController;
  final List<AppDrawerItem> drawerItems;
  final AppDrawerStyle drawerStyle;
  final AppDrawerDirection drawerDirection;
  final double? drawerWidth;
  final Duration drawerAnimationDuration;
  final Curve drawerSlideCurve;
  final Curve drawerScaleCurve;
  final Widget? drawerHeader;
  final Widget? drawerFooter;
  final String? selectedDrawerItemId;
  final ValueChanged<AppDrawerItem>? onDrawerItemSelected;
  final ValueChanged<bool>? onDrawerChanged;
  final bool dragEnabled;
  final double edgeDragWidth;
  final AppDrawerTheme? theme;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;
  final bool extendBody;
  final GlobalKey<ScaffoldState>? scaffoldKey;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  bool _isDrawerOpen = false;
  AppDrawerControl? _drawerControl;

  void _handleDrawerChanged(bool open) {
    if (mounted) {
      setState(() => _isDrawerOpen = open);
    }
    widget.onDrawerChanged?.call(open);
  }

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = widget.theme ?? AppDrawerTheme.of(context);

    final scaffold = Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: widget.backgroundColor ?? resolvedTheme.pageBackground,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      extendBody: widget.extendBody,
      appBar: widget.appBar,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: widget.body,
    );

    if (!widget.drawerEnabled) {
      return widget.theme != null
          ? AppDrawerThemeScope(theme: resolvedTheme, child: scaffold)
          : scaffold;
    }

    Widget result = PopScope(
      canPop: !_isDrawerOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _drawerControl?.close();
        }
      },
      child: AppDrawer(
        controller: widget.drawerController,
        items: widget.drawerItems,
        style: widget.drawerStyle,
        direction: widget.drawerDirection,
        drawerWidth: widget.drawerWidth,
        animationDuration: widget.drawerAnimationDuration,
        slideCurve: widget.drawerSlideCurve,
        scaleCurve: widget.drawerScaleCurve,
        header: widget.drawerHeader,
        footer: widget.drawerFooter,
        selectedId: widget.selectedDrawerItemId,
        onItemSelected: widget.onDrawerItemSelected,
        dragEnabled: widget.dragEnabled,
        edgeDragWidth: widget.edgeDragWidth,
        decoration: BoxDecoration(color: resolvedTheme.drawerBackground),
        contentColor: resolvedTheme.pageBackground,
        backdropColor: widget.drawerStyle == AppDrawerStyle.fold
            ? resolvedTheme.accentColor
            : null,
        onDrawerChanged: _handleDrawerChanged,
        content: Builder(
          builder: (innerContext) {
            _drawerControl = AppDrawer.of(innerContext);
            return scaffold;
          },
        ),
      ),
    );

    if (widget.theme != null) {
      result = AppDrawerThemeScope(theme: resolvedTheme, child: result);
    }

    return result;
  }
}
