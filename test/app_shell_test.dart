import 'package:app_drawer/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<AppDrawerItem> _items = <AppDrawerItem>[
  AppDrawerItem(id: 'home', label: 'Home', icon: Icon(Icons.home_rounded)),
  AppDrawerItem(
    id: 'settings',
    label: 'Settings',
    icon: Icon(Icons.settings_rounded),
  ),
];

void main() {
  testWidgets('AppScaffold integrates drawer, appBar, body, and bottom bar', (
    tester,
  ) async {
    final controller = AppDrawerController();
    addTearDown(controller.dispose);
    var tabIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return AppScaffold(
              drawerController: controller,
              drawerStyle: AppDrawerStyle.cube,
              drawerItems: _items,
              drawerHeader: const Text('Menu Header'),
              drawerFooter: const Text('Menu Footer'),
              selectedDrawerItemId: 'home',
              appBar: AppBar(
                title: const Text('Brand'),
                leading: IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: controller.toggle,
                ),
              ),
              body: Center(child: Text('Body $tabIndex')),
              bottomNavigationBar: NavigationBar(
                selectedIndex: tabIndex,
                onDestinationSelected: (i) => setState(() => tabIndex = i),
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.home),
                    label: 'HomeTab',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.search),
                    label: 'SearchTab',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Body 0'), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);
    expect(find.text('Menu Header'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);

    await tester.tap(find.text('SearchTab'));
    await tester.pumpAndSettle();
    expect(find.text('Body 1'), findsOneWidget);
  });

  testWidgets('AppScaffold works when drawerEnabled is false', (tester) async {
    var tabIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return AppScaffold(
              drawerEnabled: false,
              body: Center(child: Text('Body $tabIndex')),
              bottomNavigationBar: NavigationBar(
                selectedIndex: tabIndex,
                onDestinationSelected: (i) => setState(() => tabIndex = i),
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.home),
                    label: 'First',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.star),
                    label: 'Second',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.byType(AppDrawer), findsNothing);
    expect(find.text('Body 0'), findsOneWidget);

    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(find.text('Body 1'), findsOneWidget);
  });
}
