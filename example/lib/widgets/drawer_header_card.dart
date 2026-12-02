import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Premium drawer header showing the package icon, name, description, and
/// version badge.
class DrawerHeaderCard extends StatelessWidget {
  const DrawerHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              theme.primaryColor,
              Color.lerp(theme.primaryColor, theme.accentColor, 0.35)!,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: 0.24),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: theme.onPrimaryColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.onPrimaryColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    Icons.menu_open_rounded,
                    color: theme.onPrimaryColor,
                    size: 24,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.onPrimaryColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'v0.1.0',
                    style: theme.textStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: theme.onPrimaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'app_drawer',
              style: theme.textStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: theme.onPrimaryColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '14 animated drawer transitions & curved bottom navigation.',
              style: theme.textStyle(
                fontSize: 12,
                color: theme.onPrimaryColor.withValues(alpha: 0.85),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

