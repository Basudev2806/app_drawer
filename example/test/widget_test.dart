import 'package:app_drawer/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('ExampleApp navigates via AppBottomBar and AppDrawer', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsWidgets);

    // Switch to Animations tab via bottom bar.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomBar).last,
        matching: find.text('Animations'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Animation Gallery'), findsWidgets);

    // Open drawer and navigate to Bottom Navigation showcase.
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bottom Navigation').first);
    await tester.pumpAndSettle();
    expect(find.text('Bottom Navigation Showcase'), findsOneWidget);
  });
}
