import 'package:app_drawer/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<AppDrawerStyle> _newStyles = <AppDrawerStyle>[
  // 3D
  AppDrawerStyle.flip,
  AppDrawerStyle.rotate,
  AppDrawerStyle.swing,
  AppDrawerStyle.hinge,
  AppDrawerStyle.perspective,
  AppDrawerStyle.carousel,
  AppDrawerStyle.pageTurn,
  AppDrawerStyle.bookOpen,
  // Motion
  AppDrawerStyle.zoom,
  AppDrawerStyle.zoomFade,
  AppDrawerStyle.elastic,
  AppDrawerStyle.bounce,
  AppDrawerStyle.spring,
  AppDrawerStyle.overshoot,
  AppDrawerStyle.depth,
  AppDrawerStyle.parallaxReveal,
  AppDrawerStyle.slideFade,
  AppDrawerStyle.drop,
  AppDrawerStyle.rise,
  AppDrawerStyle.swingBounce,
  // Creative & Reveal
  AppDrawerStyle.blur,
  AppDrawerStyle.glassReveal,
  AppDrawerStyle.shutter,
  AppDrawerStyle.curtain,
  AppDrawerStyle.iris,
  AppDrawerStyle.wave,
  AppDrawerStyle.ripple,
  AppDrawerStyle.morph,
  AppDrawerStyle.maskReveal,
  AppDrawerStyle.depthBlur,
  AppDrawerStyle.circleExpand,
  AppDrawerStyle.diagonalReveal,
  AppDrawerStyle.verticalReveal,
  AppDrawerStyle.splitReveal,
  AppDrawerStyle.scanline,
];

void main() {
  test('DrawerAnimationRegistry covers every AppDrawerStyle', () {
    final registeredStyles = DrawerAnimationRegistry.instance.all
        .map((m) => m.style)
        .toSet();
    expect(registeredStyles, AppDrawerStyle.values.toSet());
    expect(DrawerAnimationRegistry.instance.all.length, 49);
  });

  for (final style in _newStyles) {
    group('${style.name} animation', () {
      testWidgets('opens, reverses, and closes for start and end directions', (
        tester,
      ) async {
        for (final direction in AppDrawerDirection.values) {
          final controller = AppDrawerController(
            initialPage: const Center(child: Text('Body')),
            items: const <AppDrawerItem>[
              AppDrawerItem(id: 'home', label: 'Home'),
            ],
          );
          addTearDown(controller.dispose);
          final changes = <bool>[];

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: AppDrawer(
                  key: UniqueKey(),
                  controller: controller,
                  style: style,
                  direction: direction,
                  header: const Text('Header'),
                  onDrawerChanged: changes.add,
                ),
              ),
            ),
          );

          controller.open();
          await tester.pump(const Duration(milliseconds: 120));
          await tester.pumpAndSettle();
          expect(controller.isOpen, isTrue);

          controller.close();
          await tester.pump(const Duration(milliseconds: 120));
          await tester.pumpAndSettle();
          expect(controller.isOpen, isFalse);

          expect(changes, <bool>[true, false]);
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('handles drag gesture and rapid open/close + disposal', (
        tester,
      ) async {
        final controller = AppDrawerController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppDrawer(
                controller: controller,
                style: style,
                dragEnabled: true,
                edgeDragWidth: 32,
                items: const <AppDrawerItem>[AppDrawerItem(label: 'Item')],
                content: const Center(child: Text('Content')),
              ),
            ),
          ),
        );

        await tester.dragFrom(const Offset(10, 300), const Offset(350, 0));
        await tester.pumpAndSettle();
        expect(controller.isOpen, isTrue);

        controller.close();
        await tester.pump(const Duration(milliseconds: 60));
        controller.open();
        await tester.pump(const Duration(milliseconds: 60));
        controller.close();
        await tester.pump(const Duration(milliseconds: 40));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    });
  }
}

