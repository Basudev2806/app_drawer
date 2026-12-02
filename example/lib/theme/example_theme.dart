import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Refined light & dark themes for the `app_drawer` showcase app.
class ExampleTheme {
  ExampleTheme._();

  static const Color brandPrimaryLight = Color(0xFF1A365D);
  static const Color brandAccentLight = Color(0xFF3B82F6);
  static const Color brandPrimaryDark = Color(0xFF60A5FA);
  static const Color brandAccentDark = Color(0xFF93C5FD);

  static AppDrawerTheme drawerTheme({required bool dark}) {
    if (dark) {
      return const AppDrawerTheme.dark().copyWith(
        primaryColor: brandPrimaryDark,
        accentColor: brandAccentDark,
        highlightColor: const Color(0xFF3B82F6),
        pageBackground: const Color(0xFF0B1120),
        drawerBackground: const Color(0xFF111827),
        surfaceColor: const Color(0xFF1E293B),
        selectedTileColor: const Color(0xFF1E3A5F),
        tileHoverColor: const Color(0xFF1E293B),
        borderColor: const Color(0xFF283548),
        tileRadius: 12,
        panelRadius: 20,
        contentRadius: 28,
      );
    }
    return const AppDrawerTheme(
      primaryColor: brandPrimaryLight,
      accentColor: brandAccentLight,
      highlightColor: Color(0xFF2563EB),
      pageBackground: Color(0xFFF8FAFC),
      drawerBackground: Color(0xFFFFFFFF),
      surfaceColor: Color(0xFFFFFFFF),
      selectedTileColor: Color(0xFFEFF6FF),
      tileHoverColor: Color(0xFFF1F5F9),
      borderColor: Color(0xFFE2E8F0),
      textColor: Color(0xFF0F172A),
      mutedTextColor: Color(0xFF475569),
      subtleTextColor: Color(0xFF94A3B8),
      tileRadius: 12,
      panelRadius: 20,
      contentRadius: 28,
    );
  }

  static ThemeData materialTheme({required bool dark}) {
    final dt = drawerTheme(dark: dark);
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: dt.pageBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: dt.primaryColor,
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      cardTheme: CardThemeData(
        color: dt.surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: dt.borderColor),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dt.surfaceColor,
        foregroundColor: dt.textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
    );
  }
}

