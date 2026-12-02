import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Primary sections accessible from the application drawer.
enum ShowcaseSection { overview, gallery, playground, bottomNav, about }

/// Curve presets offered in the Drawer Playground.
enum PlaygroundCurveOption {
  easeInOutCubic('Curves.easeInOutCubic', Curves.easeInOutCubic),
  easeOutBack('Curves.easeOutBack', Curves.easeOutBack),
  easeInOutQuart('Curves.easeInOutQuart', Curves.easeInOutQuart),
  fastOutSlowIn('Curves.fastOutSlowIn', Curves.fastOutSlowIn);

  const PlaygroundCurveOption(this.codeName, this.curve);

  final String codeName;
  final Curve curve;
}

/// Shared application state for the `app_drawer` showcase app.
class ShowcaseState extends ChangeNotifier {
  ShowcaseState()
    : drawerController = AppDrawerController(initialSelectedId: 'overview');

  final AppDrawerController drawerController;

  ShowcaseSection _section = ShowcaseSection.overview;
  bool _darkMode = false;
  bool _rtl = false;

  // Active drawer configuration (used by the main AppDrawer).
  AppDrawerStyle _activeStyle = AppDrawerStyle.cube;
  AppDrawerDirection _activeDirection = AppDrawerDirection.start;
  double _activeWidth = 0.72;
  int _activeDurationMs = 320;
  PlaygroundCurveOption _activeCurve = PlaygroundCurveOption.easeInOutCubic;
  double _activeOverlayOpacity = 0.25;
  Color? _activeDrawerBackground;
  double _activeBorderRadius = 28;

  ShowcaseSection get section => _section;
  bool get darkMode => _darkMode;
  bool get rtl => _rtl;

  AppDrawerStyle get activeStyle => _activeStyle;
  AppDrawerDirection get activeDirection => _activeDirection;
  double get activeWidth => _activeWidth;
  int get activeDurationMs => _activeDurationMs;
  PlaygroundCurveOption get activeCurve => _activeCurve;
  double get activeOverlayOpacity => _activeOverlayOpacity;
  Color? get activeDrawerBackground => _activeDrawerBackground;
  double get activeBorderRadius => _activeBorderRadius;

  /// Maps the active [section] to the 4-tab [AppBottomBar] index, or `null`
  /// when viewing Bottom Navigation (which is drawer-only).
  int get bottomBarIndex => switch (_section) {
    ShowcaseSection.overview => 0,
    ShowcaseSection.gallery => 1,
    ShowcaseSection.playground => 2,
    ShowcaseSection.bottomNav => 0,
    ShowcaseSection.about => 3,
  };

  void selectSection(ShowcaseSection section) {
    if (_section == section) return;
    _section = section;
    drawerController.selectedId = section.name;
    notifyListeners();
  }

  void selectBottomTab(int index) {
    final target = switch (index) {
      0 => ShowcaseSection.overview,
      1 => ShowcaseSection.gallery,
      2 => ShowcaseSection.playground,
      3 => ShowcaseSection.about,
      _ => ShowcaseSection.overview,
    };
    selectSection(target);
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void toggleRtl() {
    _rtl = !_rtl;
    notifyListeners();
  }

  /// Sets [style] as active and opens the real [AppDrawer] to demonstrate it.
  void previewStyleInDrawer(AppDrawerStyle style) {
    _activeStyle = style;
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      drawerController.open();
    });
  }

  void applyConfiguration({
    required AppDrawerStyle style,
    required AppDrawerDirection direction,
    required double width,
    required int durationMs,
    required PlaygroundCurveOption curve,
    required double overlayOpacity,
    required Color? drawerBackground,
    required double borderRadius,
  }) {
    _activeStyle = style;
    _activeDirection = direction;
    _activeWidth = width;
    _activeDurationMs = durationMs;
    _activeCurve = curve;
    _activeOverlayOpacity = overlayOpacity;
    _activeDrawerBackground = drawerBackground;
    _activeBorderRadius = borderRadius;
    notifyListeners();
  }

  void resetConfiguration() {
    _activeStyle = AppDrawerStyle.cube;
    _activeDirection = AppDrawerDirection.start;
    _activeWidth = 0.72;
    _activeDurationMs = 320;
    _activeCurve = PlaygroundCurveOption.easeInOutCubic;
    _activeOverlayOpacity = 0.25;
    _activeDrawerBackground = null;
    _activeBorderRadius = 28;
    notifyListeners();
  }

  @override
  void dispose() {
    drawerController.dispose();
    super.dispose();
  }
}

