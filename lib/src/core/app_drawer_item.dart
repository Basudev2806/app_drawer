import 'package:material_ui/material_ui.dart';

import '../theme/app_drawer_theme.dart';
import 'app_drawer.dart';

/// A navigation item displayed inside [AppDrawer].
///
/// Supports standard icon + label entries, expandable groups via [children],
/// active/selected states, page switching, or a completely custom [child].
class AppDrawerItem extends StatelessWidget {
  const AppDrawerItem({
    super.key,
    this.id,
    this.alias,
    this.label,
    this.text,
    this.icon,
    this.activeIcon,
    this.trailing,
    this.page,
    this.children = const <AppDrawerItem>[],
    this.selected,
    this.closeOnTap = true,
    this.onPressed,
    this.child,
  });

  /// Creates an [AppDrawerItem] that navigates to [page] when tapped.
  factory AppDrawerItem.withPage({
    Key? key,
    String? id,
    String? alias,
    String? label,
    Widget? text,
    Widget? icon,
    Widget? activeIcon,
    Widget? trailing,
    GestureTapCallback? onPressed,
    bool closeOnTap = true,
    required Widget page,
  }) {
    return AppDrawerItem(
      key: key,
      id: id,
      alias: alias,
      label: label,
      text: text,
      icon: icon,
      activeIcon: activeIcon,
      trailing: trailing,
      onPressed: onPressed,
      closeOnTap: closeOnTap,
      page: page,
    );
  }

  /// Optional unique identifier for selection and expansion state.
  final String? id;

  /// Optional alias used by [AppDrawerController.selectItem].
  final String? alias;

  /// Plain-text label for this navigation item.
  final String? label;

  /// Custom label widget. Used when [label] is not sufficient.
  final Widget? text;

  /// Leading icon widget displayed in default state.
  final Widget? icon;

  /// Leading icon widget displayed when this item is selected.
  final Widget? activeIcon;

  /// Optional trailing widget for non-expandable items.
  final Widget? trailing;

  /// Optional destination page widget passed to [AppDrawerControl.setPage].
  final Widget? page;

  /// Nested child items. When non-empty, this item renders as an expandable
  /// and collapsible navigation group.
  final List<AppDrawerItem> children;

  /// Optional explicit selection override. When `null`, selection is resolved
  /// from the enclosing [AppDrawer] or [AppDrawerController].
  final bool? selected;

  /// Whether tapping this item closes the drawer automatically.
  final bool closeOnTap;

  /// Callback invoked when this item is tapped.
  final GestureTapCallback? onPressed;

  /// Custom widget replacing the default tile layout.
  final Widget? child;

  /// Effective identifier used for matching selection and expansion state.
  String? get effectiveId => id ?? alias ?? label;

  /// Whether this item has nested [children] and acts as an expandable group.
  bool get isExpandable => children.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (child != null) {
      return child!;
    }

    final scope = AppDrawerScope.maybeOf(context);
    final itemId = effectiveId;

    if (isExpandable) {
      final groupId = itemId ?? hashCode.toString();
      final expanded = scope?.isExpanded(groupId) ?? false;
      return _ExpandableItemTile(
        item: this,
        expanded: expanded,
        onToggle: () => scope?.toggleExpanded(groupId),
      );
    }

    final isSelected =
        selected ?? (itemId != null && scope?.selectedId == itemId);

    return _StandardItemTile(
      item: this,
      selected: isSelected,
      onTap: page == null && onPressed == null && scope == null
          ? null
          : () {
              if (scope != null) {
                scope.activateItem(this);
              } else {
                final drawer = AppDrawer.of(context);
                if (page != null) {
                  drawer?.setPage(page!);
                }
                if (closeOnTap && (page != null || onPressed != null)) {
                  drawer?.close();
                }
                onPressed?.call();
              }
            },
    );
  }
}

class _StandardItemTile extends StatelessWidget {
  const _StandardItemTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppDrawerItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.tileRadius);
    final displayIcon = selected ? (item.activeIcon ?? item.icon) : item.icon;
    final labelWidget =
        item.text ??
        (item.label != null
            ? Text(
                item.label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle(
                  color: selected ? theme.primaryColor : theme.textColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              )
            : null);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Material(
          color: selected ? theme.selectedTileColor : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            hoverColor: theme.tileHoverColor,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: <Widget>[
                  if (displayIcon != null) ...<Widget>[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: 20,
                        color: selected
                            ? theme.primaryColor
                            : theme.mutedTextColor,
                      ),
                      child: displayIcon,
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (labelWidget != null) Expanded(child: labelWidget),
                  if (item.trailing != null) item.trailing!,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandableItemTile extends StatelessWidget {
  const _ExpandableItemTile({
    required this.item,
    required this.expanded,
    required this.onToggle,
  });

  final AppDrawerItem item;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.tileRadius);
    final labelWidget =
        item.text ??
        (item.label != null
            ? Text(
                item.label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle(
                  color: expanded ? theme.primaryColor : theme.textColor,
                  fontWeight: expanded ? FontWeight.w700 : FontWeight.w500,
                ),
              )
            : null);

    return Semantics(
      button: true,
      expanded: expanded,
      label: item.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Material(
              color: expanded ? theme.selectedTileColor : Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: onToggle,
                borderRadius: radius,
                hoverColor: theme.tileHoverColor,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: <Widget>[
                      if (item.icon != null) ...<Widget>[
                        IconTheme.merge(
                          data: IconThemeData(
                            size: 20,
                            color: expanded
                                ? theme.primaryColor
                                : theme.mutedTextColor,
                          ),
                          child: item.icon!,
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (labelWidget != null) Expanded(child: labelWidget),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeInOutCubic,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: theme.subtleTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              alignment: AlignmentDirectional.topStart,
              child: expanded
                  ? Container(
                      margin: const EdgeInsetsDirectional.only(
                        start: 24,
                        top: 4,
                        bottom: 4,
                      ),
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      decoration: BoxDecoration(
                        border: BorderDirectional(
                          start: BorderSide(
                            color: theme.accentColor,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: item.children,
                      ),
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}
