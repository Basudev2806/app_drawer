import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../state/showcase_state.dart';
import '../widgets/style_mini_preview.dart';

/// Dedicated Animation Gallery automatically displaying all animations
/// registered in [DrawerAnimationRegistry], organized by category.
class AnimationGalleryScreen extends StatelessWidget {
  const AnimationGalleryScreen({required this.state, super.key});

  final ShowcaseState state;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final registry = DrawerAnimationRegistry.instance;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Animation Gallery (${registry.all.length} Styles)',
                style: theme.textStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap any card or Try Animation button to apply the transition '
                'and open the live AppDrawer.',
                style: theme.textStyle(
                  fontSize: 14,
                  color: theme.mutedTextColor,
                ),
              ),
              const SizedBox(height: 24),
              for (final category
                  in DrawerAnimationCategory.values) ...<Widget>[
                _CategorySection(
                  category: category,
                  items: registry.byCategory(category),
                  activeStyle: state.activeStyle,
                  onPreview: state.previewStyleInDrawer,
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.items,
    required this.activeStyle,
    required this.onPreview,
  });

  final DrawerAnimationCategory category;
  final List<DrawerAnimationMeta> items;
  final AppDrawerStyle activeStyle;
  final ValueChanged<AppDrawerStyle> onPreview;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              category.label,
              style: theme.textStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.textColor,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.selectedTileColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${items.length}',
                style: theme.textStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: theme.primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 1024
                ? 4
                : width >= 600
                ? 3
                : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 256,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final meta = items[index];
                return _StyleGalleryCard(
                  meta: meta,
                  selected: meta.style == activeStyle,
                  onPreview: () => onPreview(meta.style),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _StyleGalleryCard extends StatelessWidget {
  const _StyleGalleryCard({
    required this.meta,
    required this.selected,
    required this.onPreview,
  });

  final DrawerAnimationMeta meta;
  final bool selected;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final radius = BorderRadius.circular(18);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: radius,
        border: Border.all(
          color: selected ? theme.primaryColor : theme.borderColor,
          width: selected ? 2 : 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: selected ? 0.14 : 0.05),
            blurRadius: selected ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPreview,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    StyleMiniPreview(meta: meta),
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.primaryColor
                              : theme.surfaceColor.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? theme.primaryColor
                                : theme.borderColor,
                          ),
                        ),
                        child: Text(
                          selected ? 'Active' : meta.category.label,
                          style: theme.textStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? theme.onPrimaryColor
                                : theme.mutedTextColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  meta.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: selected ? theme.primaryColor : theme.textColor,
                  ),
                ),
                const SizedBox(height: 3),
                Expanded(
                  child: Text(
                    meta.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle(
                      fontSize: 12,
                      color: theme.mutedTextColor,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: onPreview,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('Try Animation'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
