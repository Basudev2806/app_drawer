# app_drawer

[![Pub Version](https://img.shields.io/pub/v/app_drawer?logo=dart&color=0175C2)](https://pub.dev/packages/app_drawer)
[![Pub Points](https://img.shields.io/pub/points/app_drawer)](https://pub.dev/packages/app_drawer/score)
[![Pub Likes](https://img.shields.io/pub/likes/app_drawer)](https://pub.dev/packages/app_drawer/score)
[![Pub Downloads](https://img.shields.io/pub/dm/app_drawer)](https://pub.dev/packages/app_drawer)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![CI](https://github.com/Basudev2806/app_drawer/actions/workflows/ci.yml/badge.svg)](https://github.com/Basudev2806/app_drawer/actions/workflows/ci.yml)
[![GitHub Stars](https://img.shields.io/github/stars/Basudev2806/app_drawer)](https://github.com/Basudev2806/app_drawer/stargazers)
[![Live Demo](https://img.shields.io/badge/Live-Demo-success?logo=github)](https://basudev2806.github.io/app_drawer/)
[![Publisher](https://img.shields.io/badge/Publisher-techbanda.com-0175C2?logo=dart)](https://pub.dev/publishers/techbanda.com/packages)

A focused, production-ready Flutter navigation library featuring an **Animated App Drawer** with **49 transition effects**, an **Animated Curved Bottom Navigation Bar**, and optional **Scaffold Integration**.

---

## Table of Contents

- [Features](#features)
- [Requirements & Compatibility](#requirements--compatibility)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Drawer Animations (49 Styles)](#drawer-animations-49-styles)
- [AppDrawer API Reference](#appdrawer-api-reference)
- [AppDrawerController](#appdrawercontroller)
- [Animated Bottom Navigation Bar (AppBottomBar)](#animated-bottom-navigation-bar-appbottombar)
- [AppScaffold Integration](#appscaffold-integration)
- [Customization Examples](#customization-examples)
- [Theming](#theming)
- [Example Application](#example-application)
- [Screenshots & GIF Assets](#screenshots--gif-assets)
- [FAQ](#faq)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

---

## Features

- **Animated App Drawer (`AppDrawer`)**
  - **49 built-in transition styles** across Classic, 3D, Motion, Creative, and Reveal categories.
  - **Extensible animation architecture** via `DrawerAnimation` and `DrawerAnimationRegistry`.
  - **Left/right & RTL-aware directions** (`AppDrawerDirection.start` / `AppDrawerDirection.end`).
  - **Gesture support**: edge-swipe to open, drag-to-close, fling velocity completion, and tap-outside to close, without interfering with nested vertical `ListView`s.
  - **Rich navigation items (`AppDrawerItem`)**: icons, active icons, labels, expandable/collapsible groups (`children`), selected states, page switching, and custom `child` widgets.
  - **Programmatic control (`AppDrawerController`)**: `open()`, `close()`, `toggle()`, `isOpen`, `selectItem()`, `page`, and optional page history.
  - **Accessibility & keyboard support**: semantic labels, `Escape` key dismissal, and `MediaQuery.disableAnimationsOf` reduced-motion support.
- **Animated Bottom Navigation Bar (`AppBottomBar`)**
  - Built on `curved_navigation_bar_pro` with smooth notched FAB transitions.
  - Active/inactive icons, optional labels, responsive floating dock mode, custom colors, haptic feedback, and `SafeArea` support.
- **Optional Scaffold Integration (`AppScaffold`)**
  - Connects `AppDrawer`, `AppBar`, `body`, and `bottomNavigationBar` (including `PopScope` back-button drawer dismissal) while allowing the drawer and bottom bar to work independently.

---

## Requirements & Compatibility

- **Dart SDK:** `>=3.13.0 <4.0.0`
- **Flutter:** `>=3.47.0`
- **UI Library:** `material_ui: ^1.12.0`
- **Platforms:** Android, iOS, and Flutter Web (with responsive layout breakpoints and keyboard `Escape` support).

---

## Installation

Install using the Flutter CLI:

```bash
flutter pub add app_drawer
```

Or add it manually to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  app_drawer: ^0.1.0
  material_ui: ^1.12.0
```

Then fetch dependencies:

```bash
flutter pub get
```

Import the package in your Dart files:

```dart
import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';
```

---

## Quick Start

```dart
import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

class QuickStartPage extends StatefulWidget {
  const QuickStartPage({super.key});

  @override
  State<QuickStartPage> createState() => _QuickStartPageState();
}

class _QuickStartPageState extends State<QuickStartPage> {
  final AppDrawerController _controller = AppDrawerController(
    initialSelectedId: 'home',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDrawer(
      controller: _controller,
      style: AppDrawerStyle.cube,
      direction: AppDrawerDirection.start,
      header: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'My App',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      footer: const Padding(
        padding: EdgeInsets.all(16),
        child: Text('v0.1.0'),
      ),
      items: <AppDrawerItem>[
        AppDrawerItem(
          id: 'home',
          label: 'Home',
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home_rounded),
          onPressed: () => debugPrint('Home selected'),
        ),
        AppDrawerItem(
          id: 'settings',
          label: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          activeIcon: const Icon(Icons.settings_rounded),
          onPressed: () => debugPrint('Settings selected'),
        ),
      ],
      content: Scaffold(
        appBar: AppBar(
          title: const Text('Quick Start'),
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: _controller.toggle,
          ),
        ),
        body: Center(
          child: FilledButton(
            onPressed: _controller.open,
            child: const Text('Open Drawer'),
          ),
        ),
      ),
    );
  }
}
```

---

## Drawer Animations (49 Styles)

Select any animation directly via `AppDrawer.style` (or `AppScaffold.drawerStyle`):

```dart
AppDrawer(
  style: AppDrawerStyle.flip,
  // ...
)
```

All 49 styles are registered in `DrawerAnimationRegistry.instance` and organized into five categories (`DrawerAnimationCategory`):

### Classic

| Name | Public API Identifier | Description |
|---|---|---|
| Slide | `AppDrawerStyle.slide` | Content glides aside and scales gently. |
| None (Classic) | `AppDrawerStyle.none` | Standard overlay drawer over a dimmed scrim. |

### 3D

| Name | Public API Identifier | Description |
|---|---|---|
| Tilt | `AppDrawerStyle.tilt` | Content leans back in 3D perspective. |
| Cube | `AppDrawerStyle.cube` | Menu and content rotate like cube faces. |
| Door | `AppDrawerStyle.door` | Content swings open along a side hinge. |
| Float | `AppDrawerStyle.float` | Content drifts away as a tilted card. |
| Pivot | `AppDrawerStyle.pivot` | Content swings around its bottom corner. |
| Fold | `AppDrawerStyle.fold` | Menu unfolds like a two-panel paper sheet. |
| Flip | `AppDrawerStyle.flip` | 3D panel rotation around the vertical axis. |
| Rotate | `AppDrawerStyle.rotate` | Drawer rotates smoothly into position. |
| Swing | `AppDrawerStyle.swing` | Natural swinging movement from the drawer edge. |
| Hinge | `AppDrawerStyle.hinge` | Drawer opens like a hinged panel. |
| Perspective | `AppDrawerStyle.perspective` | Deep perspective-based 3D transformation. |
| Carousel | `AppDrawerStyle.carousel` | Drawer and main content move like carousel panels. |
| PageTurn | `AppDrawerStyle.pageTurn` | Drawer reveals with a page-turn effect. |
| BookOpen | `AppDrawerStyle.bookOpen` | Two-panel book-opening transition. |

### Motion

| Name | Public API Identifier | Description |
|---|---|---|
| Parallax | `AppDrawerStyle.parallax` | Menu glides in at a slower depth rate. |
| Stack | `AppDrawerStyle.stack` | Content sits atop a layered card deck. |
| Zoom | `AppDrawerStyle.zoom` | Scale-based drawer entrance. |
| ZoomFade | `AppDrawerStyle.zoomFade` | Combination of scale and opacity. |
| Elastic | `AppDrawerStyle.elastic` | Elastic movement with controlled settling. |
| Bounce | `AppDrawerStyle.bounce` | Subtle bouncing entrance. |
| Spring | `AppDrawerStyle.spring` | Natural spring-based movement. |
| Overshoot | `AppDrawerStyle.overshoot` | Drawer moves slightly beyond its final position. |
| Depth | `AppDrawerStyle.depth` | Multi-layer depth transformation. |
| ParallaxReveal | `AppDrawerStyle.parallaxReveal` | Different layers move at different speeds. |
| SlideFade | `AppDrawerStyle.slideFade` | Combined sliding and fading entrance. |
| Drop | `AppDrawerStyle.drop` | Drawer drops smoothly into position from above. |
| Rise | `AppDrawerStyle.rise` | Drawer rises smoothly into position from below. |
| SwingBounce | `AppDrawerStyle.swingBounce` | Swing movement followed by a subtle bounce. |

### Creative

| Name | Public API Identifier | Description |
|---|---|---|
| Glass | `AppDrawerStyle.glass` | Frosted translucent panel blurs behind. |
| Liquid | `AppDrawerStyle.liquid` | Overlay flows in with a curved fluid edge. |
| Blur | `AppDrawerStyle.blur` | Progressive background blur behind the drawer. |
| GlassReveal | `AppDrawerStyle.glassReveal` | Glass-like transparent reveal. |
| Wave | `AppDrawerStyle.wave` | Wave-shaped animated edge reveal. |
| Ripple | `AppDrawerStyle.ripple` | Expanding ripple transition. |
| Morph | `AppDrawerStyle.morph` | Drawer morphs from a compact shape into a full panel. |
| DepthBlur | `AppDrawerStyle.depthBlur` | Combined content depth and background blur. |
| Scanline | `AppDrawerStyle.scanline` | Progressive horizontal scanline reveal. |

### Reveal

| Name | Public API Identifier | Description |
|---|---|---|
| Reveal | `AppDrawerStyle.reveal` | Circular reveal expands from the corner. |
| Wipe | `AppDrawerStyle.wipe` | Diagonal sweeping mask reveals the menu. |
| Shutter | `AppDrawerStyle.shutter` | Shutter-style multi-slat panel reveal. |
| Curtain | `AppDrawerStyle.curtain` | Curtain-opening transition from center. |
| Iris | `AppDrawerStyle.iris` | Circular iris reveal from panel center. |
| MaskReveal | `AppDrawerStyle.maskReveal` | Animated geometric diamond clipping mask. |
| CircleExpand | `AppDrawerStyle.circleExpand` | Circular expansion from the drawer edge. |
| DiagonalReveal | `AppDrawerStyle.diagonalReveal` | Diagonal clipping transition from corner. |
| VerticalReveal | `AppDrawerStyle.verticalReveal` | Vertical panel reveal from top to bottom. |
| SplitReveal | `AppDrawerStyle.splitReveal` | Drawer reveals from the horizontal midline. |

---

## AppDrawer API Reference

| Property | Type | Default | Description |
|---|---|---|---|
| `header` | `Widget?` | `null` | Optional widget displayed at the top of the drawer menu. |
| `footer` | `Widget?` | `null` | Optional widget displayed at the bottom of the drawer menu. |
| `content` | `Widget?` | `null` | Main application content displayed alongside/behind the drawer. |
| `direction` | `AppDrawerDirection` | `AppDrawerDirection.start` | Side from which the drawer opens (`start` or `end`, RTL-aware). |
| `items` | `List<AppDrawerItem>` | `const <AppDrawerItem>[]` | Navigation items rendered inside the drawer. |
| `controller` | `AppDrawerController?` | `null` | Programmatic controller for open/close/toggle, items, and pages. |
| `decoration` | `BoxDecoration?` | `null` | Decoration applied to the drawer menu container (e.g. background color). |
| `drawerWidth` | `double?` | `null` (`0.66` internally) | Fraction of available width occupied by the drawer `(0.0, 1.0]`. |
| `minScale` | `double?` | `null` (style-specific) | Minimum content scale `[0.0, 1.0]` when open; defaults to style preset. |
| `borderRadius` | `double?` | `null` (`32` internally) | Corner radius applied to the animated content/panel. |
| `shadowBorderRadius` | `double?` | `null` (`44` internally) | Corner radius for the shadow layer behind the content. |
| `shadowOffset` | `double?` | `null` (`16` internally) | Horizontal offset of the shadow layer when open. |
| `scrollable` | `bool` | `true` | Whether drawer items scroll in a `ListView`. |
| `useSafeArea` | `bool` | `true` | Wraps drawer menu content in a `SafeArea`. |
| `menuPadding` | `EdgeInsets?` | `null` | Custom padding inside the drawer menu (defaults to `vertical: 16`). |
| `disableContentTap` | `bool` | `true` | Blocks content taps while open and closes drawer on tap. |
| `dragEnabled` | `bool` | `true` | Enables edge-swipe to open and drag-to-close gestures. |
| `edgeDragWidth` | `double` | `20` | Width in logical pixels of the edge-swipe trigger zone. |
| `animationDuration` | `Duration` | `Duration(milliseconds: 280)` | Duration of the open/close transition. |
| `slideCurve` | `Curve` | `Curves.easeInOutCubic` | Curve for drawer translation/progress. |
| `scaleCurve` | `Curve` | `Curves.easeInOutBack` | Curve for content scaling. |
| `onDrawerChanged` | `ValueChanged<bool>?` | `null` | Called when the drawer opens (`true`) or closes (`false`). |
| `selectedId` | `String?` | `null` | Identifier of the currently selected `AppDrawerItem`. |
| `onItemSelected` | `ValueChanged<AppDrawerItem>?` | `null` | Called when a non-group `AppDrawerItem` is tapped. |
| `collapseGroupsOnClose` | `bool` | `true` | Collapses expanded item groups when the drawer closes. |
| `semanticLabel` | `String?` | `null` (`'Navigation menu'`) | Accessibility label for the drawer container. |
| `shadowColor` | `Color` | `Color(0x80FFFFFF)` | Color of the shadow/backdrop card behind transformed content. |
| `footerPinned` | `bool` | `false` | Keeps `footer` pinned below the scrollable items list. |
| `headerPinned` | `bool` | `false` | Keeps `header` pinned above the scrollable items list. |
| `centerScrollableItems` | `bool` | `false` | Vertically centers scrollable items when they fit on screen. |
| `style` | `AppDrawerStyle` | `AppDrawerStyle.slide` | Transition animation used when opening and closing. |
| `animateItems` | `bool` | `false` | Staggers drawer item entrance animations while opening. |
| `perspective` | `double` | `0.0012` | 3D perspective matrix factor. |
| `contentColor` | `Color` | `Colors.white` | Background color behind the main content card. |
| `backdropColor` | `Color?` | `null` | Background color shown behind `AppDrawerStyle.fold`. |

---

## AppDrawerController

`AppDrawerController` extends `ChangeNotifier` and provides programmatic control over drawer visibility, items, selected item state, and optional page switching with history.

```dart
final controller = AppDrawerController(
  initialSelectedId: 'home',
  initialPage: const HomePage(),
  maintainPageHistory: true,
  items: <AppDrawerItem>[
    AppDrawerItem(
      id: 'home',
      alias: 'home',
      label: 'Home',
      page: const HomePage(),
    ),
    AppDrawerItem(
      id: 'profile',
      alias: 'profile',
      label: 'Profile',
      page: const ProfilePage(),
    ),
  ],
);

// Open, close, or toggle
controller.open();
controller.close();
controller.toggle();
final bool isOpen = controller.isOpen;

// Programmatic item & page selection
controller.selectItem('profile');
controller.selectedId = 'home';
controller.page = const HomePage();

// Page history (when maintainPageHistory is true)
if (controller.canGoBack) {
  controller.goBack();
}
controller.clearHistory();

// Mutate items dynamically
controller.addItem(const AppDrawerItem(id: 'about', label: 'About'));
controller.clearItems();

// Always dispose in State.dispose()
controller.dispose();
```

---

## Animated Bottom Navigation Bar (AppBottomBar)

`AppBottomBar` wraps `curved_navigation_bar_pro` with `AppDrawerTheme` integration, responsive floating dock mode, and `SafeArea` support.

```dart
AppBottomBar(
  currentIndex: currentIndex,
  onTap: (index) {
    setState(() {
      currentIndex = index;
    });
  },
  items: const <AppBottomBarItem>[
    AppBottomBarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    AppBottomBarItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Explore',
    ),
    AppBottomBarItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ],
)
```

### AppBottomBar Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `items` | `List<AppBottomBarItem>` | required | Destinations rendered in the bar (must be non-empty). |
| `currentIndex` | `int` | required | Active item index (clamped safely to `[0, items.length - 1]`). |
| `onTap` | `ValueChanged<int>` | required | Callback invoked with the tapped item index. |
| `backgroundColor` | `Color?` | `null` (`theme.primaryColor`) | Bar background color. |
| `foregroundColor` | `Color?` | `null` (auto-contrast) | Inactive icon, label, and active FAB background color. |
| `activeIconColor` | `Color?` | `null` (`backgroundColor`) | Color of the active icon inside the floating circle. |
| `maxWidth` | `double` | `560` | Maximum width constraint for the bar. |
| `cornerRadius` | `double` | `22` | Corner radius of the bar. |
| `floatingBreakpoint` | `double` | `900` | Width threshold above which floating dock mode activates. |
| `floatingMargin` | `double` | `18` | Bottom margin applied when in floating mode. |
| `floating` | `bool?` | `null` | Explicit override for floating mode (`null` = responsive). |
| `haptics` | `bool` | `true` | Enables selection click haptic feedback. |
| `showLabel` | `bool` | `true` | Shows or hides item labels. |
| `useSafeArea` | `bool` | `true` | Wraps the bar in `SafeArea(top: false)`. |
| `elevation` | `double` | `6` | Shadow elevation of the curved bar. |
| `animationDuration` | `Duration` | `Duration(milliseconds: 360)` | Duration of tab switch animations. |
| `animationCurve` | `Curve` | `Curves.easeInOutCubic` | Curve for tab switch animations. |

### AppBottomBarItem Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `icon` | `IconData` | required | Icon shown when inactive (and fallback when `activeIcon` is null). |
| `label` | `String` | required | Text label for the destination. |
| `activeIcon` | `IconData?` | `null` | Optional icon shown when selected. |

---

## AppScaffold Integration

`AppScaffold` connects `AppDrawer`, an optional `appBar`, `body`, and an optional `bottomNavigationBar` (with `PopScope` support to close an open drawer on back navigation). Setting `drawerEnabled: false` lets `AppScaffold` render `Scaffold` and `bottomNavigationBar` without a drawer.

```dart
AppScaffold(
  drawerController: controller,
  drawerStyle: AppDrawerStyle.slide,
  drawerDirection: AppDrawerDirection.start,
  drawerItems: drawerItems,
  drawerHeader: const MyDrawerHeader(),
  drawerFooter: const MyDrawerFooter(),
  selectedDrawerItemId: selectedId,
  onDrawerItemSelected: (item) => debugPrint(item.label),
  appBar: AppBar(
    title: const Text('AppScaffold Demo'),
    leading: IconButton(
      icon: const Icon(Icons.menu_rounded),
      onPressed: controller.toggle,
    ),
  ),
  body: pages[currentIndex],
  bottomNavigationBar: AppBottomBar(
    currentIndex: currentIndex,
    onTap: (index) => setState(() => currentIndex = index),
    items: bottomItems,
  ),
)
```

---

## Customization Examples

### Custom Header & Footer

```dart
AppDrawer(
  headerPinned: true,
  footerPinned: true,
  header: const UserAccountsDrawerHeader(
    accountName: Text('Alex Rivera'),
    accountEmail: Text('alex@example.com'),
  ),
  footer: ListTile(
    leading: const Icon(Icons.logout_rounded),
    title: const Text('Sign Out'),
    onTap: () {},
  ),
  items: items,
  content: content,
)
```

### Expandable Navigation Groups

```dart
AppDrawerItem(
  id: 'account',
  label: 'Account',
  icon: const Icon(Icons.person_outline_rounded),
  children: <AppDrawerItem>[
    AppDrawerItem(
      id: 'profile',
      label: 'Profile',
      icon: const Icon(Icons.badge_outlined),
      onPressed: () {},
    ),
    AppDrawerItem(
      id: 'security',
      label: 'Security',
      icon: const Icon(Icons.lock_outline_rounded),
      onPressed: () {},
    ),
  ],
)
```

### Right-Side Drawer, Custom Width, Duration & Curve

```dart
AppDrawer(
  style: AppDrawerStyle.perspective,
  direction: AppDrawerDirection.end,
  drawerWidth: 0.78,
  animationDuration: const Duration(milliseconds: 420),
  slideCurve: Curves.easeOutQuart,
  borderRadius: 28,
  decoration: const BoxDecoration(color: Color(0xFF0F172A)),
  items: items,
  content: content,
)
```

### Custom Bottom Bar Appearance

```dart
AppBottomBar(
  currentIndex: index,
  onTap: onTap,
  floating: true,
  cornerRadius: 26,
  backgroundColor: const Color(0xFF4338CA),
  foregroundColor: Colors.white,
  activeIconColor: const Color(0xFF4338CA),
  showLabel: true,
  items: bottomItems,
)
```

---

## Theming

Wrap your app (or subtree) in `AppDrawerThemeScope` to customize colors, typography, and corner radii for `AppDrawer`, `AppDrawerItem`, `AppBottomBar`, and `AppScaffold`:

```dart
AppDrawerThemeScope(
  theme: const AppDrawerTheme(
    primaryColor: Color(0xFF142B4D),
    accentColor: Color(0xFFC9A24B),
    drawerBackground: Color(0xFFFFFFFF),
    selectedTileColor: Color(0xFFF3F6FB),
    tileRadius: 12,
  ),
  child: child,
)
```

A dark preset (`const AppDrawerTheme.dark()`) is also provided out of the box.

---

## Example Application

A full interactive showcase app is included in `example/`.

```bash
cd example
flutter pub get
flutter run
```

The example app includes five screens accessible from the navigation drawer (and four primary tabs in `AppBottomBar`):

- **Overview** — Package introduction, live drawer trigger, metrics, and an interactive `AppBottomBar` preview.
- **Animation Gallery** — Responsive grid organized by category (**Classic**, **3D**, **Motion**, **Creative**, **Reveal**) showcasing all 49 styles with live `AppDrawer` previews.
- **Drawer Playground** — Interactive controls for style, direction, width, duration, curve, overlay opacity, background color, and border radius with an embedded live preview, **Reset**, **Apply**, and **Copy Dart Code**.
- **Bottom Navigation** — Interactive `AppBottomBar` demo with configurable item count (2–5), label toggle, floating dock toggle, color presets, and copyable code.
- **About** — Architecture and platform support summary.

---

## Screenshots & GIF Assets

Asset placeholders are prepared in `doc/screenshots/` and `doc/gifs/` (currently containing `.gitkeep` only). When capturing visuals for releases, organize them under:

```text
doc/
  screenshots/
    overview.png
    animation_gallery.png
    drawer_playground.png
    bottom_navigation.png
    dark_theme.png
  gifs/
    cube.gif
    flip.gif
    morph.gif
    bottom_bar.gif
```

---

## FAQ

- **How do I select a drawer animation?**
  Pass any `AppDrawerStyle` enum value to `AppDrawer(style: ...)` or `AppScaffold(drawerStyle: ...)`.
- **How do I open or close the drawer programmatically?**
  Pass an `AppDrawerController` to `AppDrawer.controller` (or `AppScaffold.drawerController`) and call `controller.open()`, `controller.close()`, or `controller.toggle()`. From descendant widgets, you can also call `AppDrawer.of(context)?.open()`.
- **Does `AppDrawer` support RTL layouts?**
  Yes. `AppDrawerDirection.start` opens from the left in LTR and from the right in RTL (`AppDrawerDirection.end` does the opposite). `AppDrawerItem` uses `EdgeInsetsDirectional` and `BorderDirectional`.
- **Can I use `AppBottomBar` without `AppDrawer`?**
  Yes. `AppBottomBar` works standalone in any Flutter `Scaffold.bottomNavigationBar`, or inside `AppScaffold(drawerEnabled: false, ...)`.
- **How do gestures work with scrollable content?**
  `AppDrawer` uses horizontal drag recognition (`GestureDetector`), so vertical `ListView`s inside both the drawer and main content scroll without interference.

---

## Troubleshooting

- **Missing `material_ui` import errors:** This package targets Flutter `>=3.47.0` and uses `package:material_ui/material_ui.dart` instead of deprecated `package:flutter/material.dart`. Ensure `material_ui: ^1.12.0` is in your `pubspec.yaml`.
- **Controller calls do nothing:** Ensure the `AppDrawerController` is passed to `AppDrawer.controller` (or `AppScaffold.drawerController`) and that the widget is mounted.
- **`AppBottomBar` assertion error:** `AppBottomBar` requires `items` to be non-empty (`items.isNotEmpty`).

---

## Contributing

Contributions are welcome! Before opening a pull request:

1. Run `flutter analyze` and resolve all warnings or errors.
2. Run `flutter test` in both the root package and `example/` to verify all tests pass.
3. For new drawer animations, implement a `DrawerAnimation` in `lib/src/drawer/animations/effects/`, register it in `DrawerAnimationRegistry`, and add tests in `test/`.

---

## License

Licensed under the [MIT License](LICENSE).
