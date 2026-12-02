import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../state/showcase_state.dart';

/// Overview dashboard introducing `app_drawer` with live drawer & bottom bar
/// previews and quick navigation actions.
class OverviewScreen extends StatefulWidget {
  const OverviewScreen({required this.state, super.key});

  final ShowcaseState state;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  int _miniBarIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final state = widget.state;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _HeroSection(state: state),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 780;
                  final stats = _StatsRow(state: state);
                  final bottomPreview = _BottomBarPreviewCard(
                    currentIndex: _miniBarIndex,
                    onTap: (i) => setState(() => _miniBarIndex = i),
                    onOpenShowcase: () =>
                        state.selectSection(ShowcaseSection.bottomNav),
                  );
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 5, child: stats),
                        const SizedBox(width: 16),
                        Expanded(flex: 6, child: bottomPreview),
                      ],
                    );
                  }
                  return Column(
                    children: <Widget>[
                      stats,
                      const SizedBox(height: 16),
                      bottomPreview,
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Core Capabilities',
                style: theme.textStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 12),
              _FeatureGrid(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.state});

  final ShowcaseState state;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.primaryColor,
            Color.lerp(theme.primaryColor, theme.accentColor, 0.38)!,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: theme.onPrimaryColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'FLUTTER NAVIGATION PACKAGE • v0.1.0',
              style: theme.textStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: theme.onPrimaryColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Fluid Drawer Transitions &\nCurved Bottom Navigation',
            style: theme.textStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: theme.onPrimaryColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              'Explore 14 hardware-accelerated drawer animations, interactive '
              'drag gestures, RTL-aware layouts, and a curved notched bottom '
              'navigation bar.',
              style: theme.textStyle(
                fontSize: 14,
                color: theme.onPrimaryColor.withValues(alpha: 0.88),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.onPrimaryColor,
                  foregroundColor: theme.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                onPressed: state.drawerController.open,
                icon: const Icon(Icons.menu_open_rounded),
                label: Text(
                  'Open Live Drawer (${state.activeStyle.name})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.onPrimaryColor,
                  side: BorderSide(
                    color: theme.onPrimaryColor.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                onPressed: () => state.selectSection(ShowcaseSection.gallery),
                icon: const Icon(Icons.auto_awesome_motion_rounded),
                label: const Text('Animation Gallery'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.onPrimaryColor,
                  side: BorderSide(
                    color: theme.onPrimaryColor.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                onPressed: () =>
                    state.selectSection(ShowcaseSection.playground),
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Drawer Playground'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.state});

  final ShowcaseState state;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'At a Glance',
              style: theme.textStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: theme.textColor,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MetricTile(
                    value: '${DrawerAnimationRegistry.instance.all.length}',
                    label: 'Drawer Styles',
                    icon: Icons.animation_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    value: state.activeStyle.name.toUpperCase(),
                    label: 'Active Style',
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MetricTile(
                    value: state.rtl ? 'RTL' : 'LTR',
                    label: 'Layout Direction',
                    icon: Icons.swap_horiz_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: _MetricTile(
                    value: '3',
                    label: 'Core Widgets',
                    icon: Icons.widgets_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.tileHoverColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.primaryColor,
            ),
          ),
          Text(
            label,
            style: theme.textStyle(fontSize: 11, color: theme.mutedTextColor),
          ),
        ],
      ),
    );
  }
}

class _BottomBarPreviewCard extends StatelessWidget {
  const _BottomBarPreviewCard({
    required this.currentIndex,
    required this.onTap,
    required this.onOpenShowcase,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onOpenShowcase;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'AppBottomBar Live Preview',
                    style: theme.textStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.textColor,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onOpenShowcase,
                  child: const Text('Customize'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tap any destination to preview the curved notch animation.',
              style: theme.textStyle(fontSize: 12, color: theme.mutedTextColor),
            ),
            const SizedBox(height: 18),
            AppBottomBar(
              currentIndex: currentIndex,
              onTap: onTap,
              floating: true,
              floatingMargin: 0,
              useSafeArea: false,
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
                  icon: Icons.bookmark_border_rounded,
                  activeIcon: Icons.bookmark_rounded,
                  label: 'Saved',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    const features = <({IconData icon, String title, String desc})>[
      (
        icon: Icons.threesixty_rounded,
        title: '14 Transition Engines',
        desc: '3D Cube, Tilt, Door, Fold, Glass blur, Liquid, Reveal, Wipe & more.',
      ),
      (
        icon: Icons.swipe_rounded,
        title: 'Gesture & Scroll Safe',
        desc:
            'Edge-swipe to open and drag-to-close without fighting ListViews.',
      ),
      (
        icon: Icons.account_tree_outlined,
        title: 'Expandable Groups',
        desc: 'Built-in collapsible navigation groups and active/selected states.',
      ),
      (
        icon: Icons.palette_outlined,
        title: 'Theme & RTL Ready',
        desc: 'Full AppDrawerTheme scoping with light/dark presets and RTL support.',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        final itemWidth = (constraints.maxWidth - (cols - 1) * 14) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: <Widget>[
            for (final f in features)
              SizedBox(
                width: itemWidth,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: theme.selectedTileColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            f.icon,
                            color: theme.primaryColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          f.title,
                          style: theme.textStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: theme.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          f.desc,
                          style: theme.textStyle(
                            fontSize: 12,
                            color: theme.mutedTextColor,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
