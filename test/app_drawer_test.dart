import 'package:app_drawer/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppDrawerController', () {
    test('selectItem matches items and nested children', () {
      const pageA = Text('Page A');
      const pageChild = Text('Page Child');
      final controller = AppDrawerController(
        initialPage: const Text('Home'),
        items: <AppDrawerItem>[
          const AppDrawerItem(id: 'a', alias: 'a', label: 'A', page: pageA),
          const AppDrawerItem(
            id: 'group',
            label: 'Group',
            children: <AppDrawerItem>[
              AppDrawerItem(id: 'sub', label: 'Sub', page: pageChild),
            ],
          ),
        ],
      );
      addTearDown(controller.dispose);

      expect(controller.selectItem('missing'), isFalse);

      expect(controller.selectItem('a'), isTrue);
      expect(controller.page, same(pageA));
      expect(controller.selectedId, 'a');

      expect(controller.selectItem('sub'), isTrue);
      expect(controller.page, same(pageChild));
      expect(controller.selectedId, 'sub');
    });

    test('goBack restores previous page when maintainPageHistory is true', () {
      const home = Text('Home');
      final controller = AppDrawerController(
        initialPage: home,
        maintainPageHistory: true,
      );
      addTearDown(controller.dispose);

      controller.page = const Text('Other');
      expect(controller.canGoBack, isTrue);
      expect(controller.goBack(), isTrue);
      expect(controller.page, same(home));
      expect(controller.canGoBack, isFalse);
    });

    test('addItem, removeItem, and clearItems update items list', () {
      final controller = AppDrawerController();
      addTearDown(controller.dispose);

      const item = AppDrawerItem(id: '1', label: 'One');
      controller.addItem(item);
      expect(controller.items.length, 1);

      expect(controller.removeItem(item), isTrue);
      expect(controller.items, isEmpty);

      controller.addItem(item);
      controller.clearItems();
      expect(controller.items, isEmpty);
    });
  });

  group('AppDrawer', () {
    testWidgets('opens, closes, and toggles through controller', (
      tester,
    ) async {
      final controller = AppDrawerController(
        initialPage: const Center(child: Text('Home page')),
        items: const <AppDrawerItem>[AppDrawerItem(label: 'Menu entry')],
      );
      addTearDown(controller.dispose);

      final changes = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDrawer(
              controller: controller,
              onDrawerChanged: changes.add,
            ),
          ),
        ),
      );

      expect(find.text('Home page'), findsOneWidget);
      expect(controller.isOpen, isFalse);

      controller.open();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      controller.toggle();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);

      controller.toggle();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      controller.close();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);

      expect(changes, <bool>[true, false, true, false]);
    });

    testWidgets('supports start and end directions in LTR and RTL', (
      tester,
    ) async {
      Future<Offset> openOffset({
        required TextDirection textDirection,
        required AppDrawerDirection direction,
      }) async {
        final controller = AppDrawerController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: textDirection,
              child: Scaffold(
                body: AppDrawer(
                  key: UniqueKey(),
                  controller: controller,
                  direction: direction,
                  style: AppDrawerStyle.slide,
                  content: const Center(child: Text('Content')),
                ),
              ),
            ),
          ),
        );
        final before = tester.getTopLeft(find.text('Content')).dx;
        controller.open();
        await tester.pumpAndSettle();
        final after = tester.getTopLeft(find.text('Content')).dx;
        return Offset(before, after);
      }

      final ltrStart = await openOffset(
        textDirection: TextDirection.ltr,
        direction: AppDrawerDirection.start,
      );
      expect(ltrStart.dy, greaterThan(ltrStart.dx));

      final ltrEnd = await openOffset(
        textDirection: TextDirection.ltr,
        direction: AppDrawerDirection.end,
      );
      expect(ltrEnd.dy, lessThan(ltrEnd.dx));

      final rtlStart = await openOffset(
        textDirection: TextDirection.rtl,
        direction: AppDrawerDirection.start,
      );
      expect(rtlStart.dy, lessThan(rtlStart.dx));

      final rtlEnd = await openOffset(
        textDirection: TextDirection.rtl,
        direction: AppDrawerDirection.end,
      );
      expect(rtlEnd.dy, greaterThan(rtlEnd.dx));
    });

    testWidgets('opens via edge swipe and closes via drag', (tester) async {
      final controller = AppDrawerController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDrawer(
              controller: controller,
              direction: AppDrawerDirection.start,
              dragEnabled: true,
              edgeDragWidth: 32,
              content: const Center(child: Text('Home')),
            ),
          ),
        ),
      );

      await tester.dragFrom(const Offset(10, 300), const Offset(350, 0));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.dragFrom(const Offset(600, 300), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
    });

    testWidgets('does not hijack vertical scroll in nested ListView', (
      tester,
    ) async {
      final controller = AppDrawerController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDrawer(
              controller: controller,
              dragEnabled: true,
              content: ListView.builder(
                key: const Key('content-list'),
                itemCount: 30,
                itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
              ),
            ),
          ),
        ),
      );

      await tester.drag(
        find.byKey(const Key('content-list')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(find.text('Row 0'), findsNothing);
    });

    testWidgets('supports expandable groups and selected item state', (
      tester,
    ) async {
      final controller = AppDrawerController(initialSelectedId: 'home');
      addTearDown(controller.dispose);
      AppDrawerItem? tappedItem;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDrawer(
              controller: controller,
              onItemSelected: (item) => tappedItem = item,
              items: const <AppDrawerItem>[
                AppDrawerItem(
                  id: 'home',
                  label: 'Home',
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                ),
                AppDrawerItem(
                  id: 'services',
                  label: 'Services',
                  icon: Icon(Icons.layers_outlined),
                  children: <AppDrawerItem>[
                    AppDrawerItem(id: 'billing', label: 'Billing'),
                    AppDrawerItem(id: 'support', label: 'Support'),
                  ],
                ),
              ],
              content: const Center(child: Text('Body')),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.text('Billing'), findsNothing);

      await tester.tap(find.text('Services'));
      await tester.pumpAndSettle();
      expect(find.text('Billing'), findsOneWidget);
      expect(find.text('Support'), findsOneWidget);

      await tester.tap(find.text('Billing'));
      await tester.pumpAndSettle();

      expect(tappedItem?.id, 'billing');
      expect(controller.selectedId, 'billing');
      expect(controller.isOpen, isFalse);
    });

    testWidgets('handles rapid open/close and disposal cleanly', (
      tester,
    ) async {
      final controller = AppDrawerController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDrawer(
              controller: controller,
              content: const Center(child: Text('Body')),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump(const Duration(milliseconds: 50));
      controller.close();
      await tester.pump(const Duration(milliseconds: 50));
      controller.open();
      await tester.pump(const Duration(milliseconds: 50));

      // Dispose widget tree mid-animation.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'fold style works inside a constrained container without overflow',
      (tester) async {
        final controller = AppDrawerController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 300,
                  child: AppDrawer(
                    controller: controller,
                    style: AppDrawerStyle.fold,
                    drawerWidth: 0.72,
                    items: const <AppDrawerItem>[AppDrawerItem(label: 'Home')],
                    content: const Center(child: Text('Embedded')),
                  ),
                ),
              ),
            ),
          ),
        );

        controller.open();
        await tester.pump(const Duration(milliseconds: 140));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
