import 'package:app_drawer/app_drawer.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated showcase screen demonstrating the library's [AppBottomBar].
class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int _selectedIndex = 0;
  int _itemCount = 4;
  bool _showLabels = true;
  bool _floating = true;
  int _colorPreset = 0;

  static const List<AppBottomBarItem> _allItems = <AppBottomBarItem>[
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
      icon: Icons.favorite_border_rounded,
      activeIcon: Icons.favorite_rounded,
      label: 'Saved',
    ),
    AppBottomBarItem(
      icon: Icons.notifications_none_rounded,
      activeIcon: Icons.notifications_rounded,
      label: 'Alerts',
    ),
    AppBottomBarItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  static const List<({String name, Color bg, Color fg})> _presets =
      <({String name, Color bg, Color fg})>[
        (name: 'Navy', bg: Color(0xFF142B4D), fg: Color(0xFFFFFFFF)),
        (name: 'Indigo', bg: Color(0xFF4338CA), fg: Color(0xFFFFFFFF)),
        (name: 'Emerald', bg: Color(0xFF065F46), fg: Color(0xFFFFFFFF)),
        (name: 'Slate', bg: Color(0xFFE2E8F0), fg: Color(0xFF0F172A)),
      ];

  String _codeSnippet() {
    final preset = _presets[_colorPreset];
    return '''
AppBottomBar(
  currentIndex: currentIndex,
  onTap: (index) => setState(() => currentIndex = index),
  showLabel: $_showLabels,
  floating: $_floating,
  backgroundColor: const Color(0x${preset.bg.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')}),
  foregroundColor: const Color(0x${preset.fg.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')}),
  items: const <AppBottomBarItem>[
    AppBottomBarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    // ... $_itemCount items total
  ],
)''';
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _codeSnippet()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AppBottomBar snippet copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    final items = _allItems.take(_itemCount).toList();
    final safeIndex = _selectedIndex.clamp(0, items.length - 1);
    final preset = _presets[_colorPreset];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Bottom Navigation Showcase',
                style: theme.textStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Interactive demonstration of AppBottomBar with curved notch '
                'animations, floating dock mode, and custom colors.',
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
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.tileHoverColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              items[safeIndex].activeIcon ??
                                  items[safeIndex].icon,
                              color: theme.primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Selected: ${items[safeIndex].label} (index $safeIndex)',
                              style: theme.textStyle(
                                fontWeight: FontWeight.w700,
                                color: theme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      AppBottomBar(
                        items: items,
                        currentIndex: safeIndex,
                        onTap: (i) => setState(() => _selectedIndex = i),
                        showLabel: _showLabels,
                        floating: _floating,
                        floatingMargin: 0,
                        useSafeArea: false,
                        backgroundColor: preset.bg,
                        foregroundColor: preset.fg,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Customize AppBottomBar',
                        style: theme.textStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: theme.textColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Item Count',
                        style: theme.textStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: const <ButtonSegment<int>>[
                          ButtonSegment(value: 2, label: Text('2')),
                          ButtonSegment(value: 3, label: Text('3')),
                          ButtonSegment(value: 4, label: Text('4')),
                          ButtonSegment(value: 5, label: Text('5')),
                        ],
                        selected: <int>{_itemCount},
                        onSelectionChanged: (set) => setState(() {
                          _itemCount = set.first;
                          if (_selectedIndex >= _itemCount) {
                            _selectedIndex = _itemCount - 1;
                          }
                        }),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Show Labels'),
                        value: _showLabels,
                        onChanged: (v) => setState(() => _showLabels = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Floating Dock Appearance'),
                        value: _floating,
                        onChanged: (v) => setState(() => _floating = v),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Color Preset',
                        style: theme.textStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          for (var i = 0; i < _presets.length; i++)
                            ChoiceChip(
                              label: Text(_presets[i].name),
                              avatar: CircleAvatar(
                                backgroundColor: _presets[i].bg,
                                radius: 8,
                              ),
                              selected: _colorPreset == i,
                              onSelected: (_) =>
                                  setState(() => _colorPreset = i),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Dart Usage Example',
                              style: theme.textStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: theme.textColor,
                              ),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _copyCode,
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('Copy'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.tileHoverColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: SelectableText(
                          _codeSnippet(),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

