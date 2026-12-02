import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../state/showcase_state.dart';

/// Attractive drawer footer with quick Dark Mode & RTL switches.
class DrawerFooterCard extends StatelessWidget {
  const DrawerFooterCard({required this.state, super.key});

  final ShowcaseState state;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: _QuickToggle(
                    icon: state.darkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    label: state.darkMode ? 'Dark' : 'Light',
                    active: state.darkMode,
                    onTap: state.toggleDarkMode,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickToggle(
                    icon: Icons.format_textdirection_r_to_l_rounded,
                    label: state.rtl ? 'RTL' : 'LTR',
                    active: state.rtl,
                    onTap: state.toggleRtl,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Active style: ${state.activeStyle.name.toUpperCase()}',
              style: theme.textStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.subtleTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickToggle extends StatelessWidget {
  const _QuickToggle({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    return Material(
      color: active ? theme.selectedTileColor : theme.tileHoverColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: active ? theme.primaryColor : theme.mutedTextColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? theme.primaryColor : theme.textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

