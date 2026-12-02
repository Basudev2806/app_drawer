import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../state/showcase_state.dart';

/// About screen summarizing the `app_drawer` package architecture and
/// supported platforms.
class AboutScreen extends StatelessWidget {
  const AboutScreen({required this.state, super.key});

  final ShowcaseState state;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'About app_drawer',
                style: theme.textStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A lightweight, production-ready Flutter navigation library.',
                style: theme.textStyle(
                  fontSize: 14,
                  color: theme.mutedTextColor,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _InfoRow(
                        icon: Icons.layers_outlined,
                        title: 'Core Components',
                        subtitle:
                            'AppDrawer, AppDrawerController, AppDrawerItem, '
                            'AppBottomBar, AppScaffold, and AppDrawerTheme.',
                      ),
                      const Divider(height: 28),
                      _InfoRow(
                        icon: Icons.devices_rounded,
                        title: 'Cross-Platform',
                        subtitle:
                            'Tested and optimized for Android, iOS, and Flutter Web '
                            'with responsive breakpoints and keyboard Escape support.',
                      ),
                      const Divider(height: 28),
                      _InfoRow(
                        icon: Icons.accessibility_new_rounded,
                        title: 'Accessibility & RTL',
                        subtitle:
                            'Semantic labels, safe-area padding, and full '
                            'Directionality-aware start/end drawer placement.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () =>
                        state.selectSection(ShowcaseSection.gallery),
                    icon: const Icon(Icons.auto_awesome_motion_rounded),
                    label: const Text('Explore All 14 Animations'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        state.selectSection(ShowcaseSection.playground),
                    icon: const Icon(Icons.tune_rounded),
                    label: const Text('Open Drawer Playground'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.selectedTileColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.primaryColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.textStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textStyle(
                  fontSize: 13,
                  color: theme.mutedTextColor,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

