import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../state/showcase_state.dart';
import '../widgets/drawer_footer_card.dart';
import '../widgets/drawer_header_card.dart';
import 'about_screen.dart';
import 'animation_gallery_screen.dart';
import 'bottom_nav_screen.dart';
import 'drawer_playground_screen.dart';
import 'overview_screen.dart';

/// Main application shell connecting [AppDrawer], [AppBar], preserved section
/// screens, and the 4-tab [AppBottomBar].
class ShowcaseShell extends StatelessWidget {
  const ShowcaseShell({required this.state, super.key});

  final ShowcaseState state;

  String _titleFor(ShowcaseSection section) => switch (section) {
    ShowcaseSection.overview => 'Overview',
    ShowcaseSection.gallery => 'Animation Gallery',
    ShowcaseSection.playground => 'Drawer Playground',
    ShowcaseSection.bottomNav => 'Bottom Navigation',
    ShowcaseSection.about => 'About',
  };

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final drawerBg = state.activeDrawerBackground ?? theme.drawerBackground;

    return AppDrawer(
      controller: state.drawerController,
      style: state.activeStyle,
      direction: state.activeDirection,
      drawerWidth: state.activeWidth,
      animationDuration: Duration(milliseconds: state.activeDurationMs),
      slideCurve: state.activeCurve.curve,
      borderRadius: state.activeBorderRadius,
      shadowColor: Colors.black.withValues(alpha: state.activeOverlayOpacity),
      decoration: BoxDecoration(color: drawerBg),
      contentColor: theme.pageBackground,
      backdropColor: state.activeStyle == AppDrawerStyle.fold
          ? theme.accentColor
          : null,
      selectedId: state.section.name,
      headerPinned: true,
      footerPinned: true,
      header: const DrawerHeaderCard(),
      footer: DrawerFooterCard(state: state),
      items: <AppDrawerItem>[
        AppDrawerItem(
          id: ShowcaseSection.overview.name,
          label: 'Overview',
          icon: const Icon(Icons.dashboard_outlined),
          activeIcon: const Icon(Icons.dashboard_rounded),
          onPressed: () => state.selectSection(ShowcaseSection.overview),
        ),
        AppDrawerItem(
          id: ShowcaseSection.gallery.name,
          label: 'Animation Gallery',
          icon: const Icon(Icons.auto_awesome_motion_outlined),
          activeIcon: const Icon(Icons.auto_awesome_motion_rounded),
          onPressed: () => state.selectSection(ShowcaseSection.gallery),
        ),
        AppDrawerItem(
          id: ShowcaseSection.playground.name,
          label: 'Drawer Playground',
          icon: const Icon(Icons.tune_outlined),
          activeIcon: const Icon(Icons.tune_rounded),
          onPressed: () => state.selectSection(ShowcaseSection.playground),
        ),
        AppDrawerItem(
          id: ShowcaseSection.bottomNav.name,
          label: 'Bottom Navigation',
          icon: const Icon(Icons.space_dashboard_outlined),
          activeIcon: const Icon(Icons.space_dashboard_rounded),
          onPressed: () => state.selectSection(ShowcaseSection.bottomNav),
        ),
        AppDrawerItem(
          id: ShowcaseSection.about.name,
          label: 'About',
          icon: const Icon(Icons.info_outline_rounded),
          activeIcon: const Icon(Icons.info_rounded),
          onPressed: () => state.selectSection(ShowcaseSection.about),
        ),
      ],
      content: Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Text(
            _titleFor(state.section),
            style: theme.textStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.textColor,
            ),
          ),
          leading: IconButton(
            tooltip: 'Open navigation menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: state.drawerController.toggle,
          ),
          actions: <Widget>[
            IconButton(
              tooltip: 'Toggle theme',
              icon: Icon(
                state.darkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
              onPressed: state.toggleDarkMode,
            ),
            IconButton(
              tooltip: 'Toggle RTL',
              icon: const Icon(Icons.format_textdirection_r_to_l_rounded),
              onPressed: state.toggleRtl,
            ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: theme.borderColor),
          ),
        ),
        body: IndexedStack(
          index: state.section.index,
          children: <Widget>[
            OverviewScreen(state: state),
            AnimationGalleryScreen(state: state),
            DrawerPlaygroundScreen(state: state),
            const BottomNavScreen(),
            AboutScreen(state: state),
          ],
        ),
        bottomNavigationBar: AppBottomBar(
          currentIndex: state.bottomBarIndex,
          onTap: state.selectBottomTab,
          items: const <AppBottomBarItem>[
            AppBottomBarItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
            ),
            AppBottomBarItem(
              icon: Icons.auto_awesome_motion_outlined,
              activeIcon: Icons.auto_awesome_motion_rounded,
              label: 'Animations',
            ),
            AppBottomBarItem(
              icon: Icons.tune_outlined,
              activeIcon: Icons.tune_rounded,
              label: 'Playground',
            ),
            AppBottomBarItem(
              icon: Icons.info_outline_rounded,
              activeIcon: Icons.info_rounded,
              label: 'About',
            ),
          ],
        ),
      ),
    );
  }
}

