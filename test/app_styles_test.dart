import 'package:app_drawer/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<AppDrawerController> _pump(
  WidgetTester tester,
  AppDrawerStyle style, {
  List<bool>? changes,
}) async {
  final controller = AppDrawerController(
    initialPage: const Center(child: Text('Home page')),
    items: const <AppDrawerItem>[AppDrawerItem(label: 'Entry')],
  );
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppDrawer(
          controller: controller,
          style: style,
          animateItems: true,
          header: const Text('Header'),
          footer: const Text('Footer'),
          direction: AppDrawerDirection.end,
          onDrawerChanged: changes?.add,
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  for (final style in AppDrawerStyle.values) {
    testWidgets('${style.name} opens and closes without errors', (
      tester,
    ) async {
      final changes = <bool>[];
      final controller = await _pump(tester, style, changes: changes);

      controller.open();
      await tester.pumpAndSettle();
      controller.close();
      await tester.pumpAndSettle();

      expect(changes, <bool>[true, false]);
      expect(tester.takeException(), isNull);
    });
  }

  for (final style in <AppDrawerStyle>[
    AppDrawerStyle.none,
    AppDrawerStyle.glass,
    AppDrawerStyle.reveal,
    AppDrawerStyle.liquid,
    AppDrawerStyle.wipe,
  ]) {
    testWidgets('${style.name} keeps the page in place', (tester) async {
      final controller = await _pump(tester, style);
      final before = tester.getTopLeft(find.text('Home page'));

      controller.open();
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Home page')), before);
    });

    testWidgets('${style.name} shows nothing of the menu while closed', (
      tester,
    ) async {
      final controller = await _pump(tester, style);

      expect(find.text('Header'), findsNothing);
      expect(find.text('Footer'), findsNothing);

      controller.open();
      await tester.pumpAndSettle();
      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);

      controller.close();
      await tester.pumpAndSettle();
      expect(find.text('Header'), findsNothing);
    });
  }

  for (final style in <AppDrawerStyle>[
    AppDrawerStyle.slide,
    AppDrawerStyle.parallax,
    AppDrawerStyle.stack,
    AppDrawerStyle.pivot,
    AppDrawerStyle.fold,
  ]) {
    testWidgets('${style.name} moves the page aside', (tester) async {
      final controller = await _pump(tester, style);
      final before = tester.getTopLeft(find.text('Home page'));

      controller.open();
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Home page')), isNot(before));
    });
  }
}
