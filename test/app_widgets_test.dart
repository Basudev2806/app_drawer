import 'package:app_drawer/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('AppDrawerTheme.of falls back to defaults and honours scope', (
    tester,
  ) async {
    AppDrawerTheme? fallback;
    AppDrawerTheme? scoped;
    const custom = AppDrawerTheme(primaryColor: Color(0xFFFF0000));

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: <Widget>[
            Builder(
              builder: (c) {
                fallback = AppDrawerTheme.of(c);
                return const SizedBox();
              },
            ),
            AppDrawerThemeScope(
              theme: custom,
              child: Builder(
                builder: (c) {
                  scoped = AppDrawerTheme.of(c);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );

    expect(fallback!.primaryColor, const Color(0xFF142B4D));
    expect(scoped!.primaryColor, const Color(0xFFFF0000));
  });
}
