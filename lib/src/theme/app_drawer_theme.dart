import 'package:flutter/widgets.dart';

@immutable
class AppDrawerTheme {
  const AppDrawerTheme({
    this.primaryColor = const Color(0xFF142B4D),
    this.accentColor = const Color(0xFFC9A24B),
    this.highlightColor = const Color(0xFF416CC1),
    this.pageBackground = const Color(0xFFFFFFFF),
    this.drawerBackground = const Color(0xFFFFFFFF),
    this.surfaceColor = const Color(0xFFFFFFFF),
    this.tileHoverColor = const Color(0xFFF0F4FA),
    this.selectedTileColor = const Color(0xFFF3F6FB),
    this.borderColor = const Color(0xFFE1E8F2),
    this.textColor = const Color(0xFF1B2B45),
    this.mutedTextColor = const Color(0xFF53647E),
    this.subtleTextColor = const Color(0xFF8995A5),
    this.dangerColor = const Color(0xFFDC4545),
    this.shadowColor = const Color(0xFF233B62),
    this.fontFamily,
    this.fontPackage,
    this.tileRadius = 12,
    this.panelRadius = 20,
    this.contentRadius = 28,
  });

  const AppDrawerTheme.dark()
    : primaryColor = const Color(0xFF8FB3F2),
      accentColor = const Color(0xFFE0BC6A),
      highlightColor = const Color(0xFF6C93E0),
      pageBackground = const Color(0xFF0E1625),
      drawerBackground = const Color(0xFF111B2E),
      surfaceColor = const Color(0xFF16233A),
      tileHoverColor = const Color(0xFF1C2B46),
      selectedTileColor = const Color(0xFF203050),
      borderColor = const Color(0xFF263754),
      textColor = const Color(0xFFE8EEF9),
      mutedTextColor = const Color(0xFFA9B7CF),
      subtleTextColor = const Color(0xFF7C8BA6),
      dangerColor = const Color(0xFFFF7A7A),
      shadowColor = const Color(0xFF000000),
      fontFamily = null,
      fontPackage = null,
      tileRadius = 12,
      panelRadius = 20,
      contentRadius = 28;

  final Color primaryColor;

  final Color accentColor;

  final Color highlightColor;

  final Color pageBackground;

  final Color drawerBackground;

  final Color surfaceColor;

  final Color tileHoverColor;

  final Color selectedTileColor;

  final Color borderColor;

  final Color textColor;

  final Color mutedTextColor;

  final Color subtleTextColor;

  final Color dangerColor;

  final Color shadowColor;

  final String? fontFamily;

  final String? fontPackage;

  final double tileRadius;

  final double panelRadius;

  final double contentRadius;

  Color get onPrimaryColor => primaryColor.computeLuminance() > 0.5
      ? const Color(0xFF0B1220)
      : const Color(0xFFFFFFFF);

  static AppDrawerTheme of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AppDrawerThemeScope>()
            ?.theme ??
        const AppDrawerTheme();
  }

  TextStyle textStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      package: fontPackage,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? textColor,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  AppDrawerTheme copyWith({
    Color? primaryColor,
    Color? accentColor,
    Color? highlightColor,
    Color? pageBackground,
    Color? drawerBackground,
    Color? surfaceColor,
    Color? tileHoverColor,
    Color? selectedTileColor,
    Color? borderColor,
    Color? textColor,
    Color? mutedTextColor,
    Color? subtleTextColor,
    Color? dangerColor,
    Color? shadowColor,
    String? fontFamily,
    String? fontPackage,
    double? tileRadius,
    double? panelRadius,
    double? contentRadius,
  }) {
    return AppDrawerTheme(
      primaryColor: primaryColor ?? this.primaryColor,
      accentColor: accentColor ?? this.accentColor,
      highlightColor: highlightColor ?? this.highlightColor,
      pageBackground: pageBackground ?? this.pageBackground,
      drawerBackground: drawerBackground ?? this.drawerBackground,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      tileHoverColor: tileHoverColor ?? this.tileHoverColor,
      selectedTileColor: selectedTileColor ?? this.selectedTileColor,
      borderColor: borderColor ?? this.borderColor,
      textColor: textColor ?? this.textColor,
      mutedTextColor: mutedTextColor ?? this.mutedTextColor,
      subtleTextColor: subtleTextColor ?? this.subtleTextColor,
      dangerColor: dangerColor ?? this.dangerColor,
      shadowColor: shadowColor ?? this.shadowColor,
      fontFamily: fontFamily ?? this.fontFamily,
      fontPackage: fontPackage ?? this.fontPackage,
      tileRadius: tileRadius ?? this.tileRadius,
      panelRadius: panelRadius ?? this.panelRadius,
      contentRadius: contentRadius ?? this.contentRadius,
    );
  }
}

class AppDrawerThemeScope extends InheritedWidget {
  const AppDrawerThemeScope({
    required this.theme,
    required super.child,
    super.key,
  });

  final AppDrawerTheme theme;

  @override
  bool updateShouldNotify(AppDrawerThemeScope oldWidget) =>
      !identical(theme, oldWidget.theme);
}
