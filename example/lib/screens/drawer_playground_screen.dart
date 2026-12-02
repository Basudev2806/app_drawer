import 'package:app_drawer/app_drawer.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/showcase_state.dart';

/// Interactive Drawer Playground for customizing [AppDrawer] parameters with
/// a live embedded preview, Reset, Apply, and Copy Dart Code actions.
class DrawerPlaygroundScreen extends StatefulWidget {
  const DrawerPlaygroundScreen({required this.state, super.key});

  final ShowcaseState state;

  @override
  State<DrawerPlaygroundScreen> createState() => _DrawerPlaygroundScreenState();
}

class _DrawerPlaygroundScreenState extends State<DrawerPlaygroundScreen> {
  final AppDrawerController _previewController = AppDrawerController(
    initialSelectedId: 'home',
  );

  late AppDrawerStyle _style;
  late AppDrawerDirection _direction;
  late double _width;
  late int _durationMs;
  late PlaygroundCurveOption _curve;
  late double _overlayOpacity;
  Color? _drawerBackground;
  late double _borderRadius;

  @override
  void initState() {
    super.initState();
    _syncFromState();
  }

  void _syncFromState() {
    _style = widget.state.activeStyle;
    _direction = widget.state.activeDirection;
    _width = widget.state.activeWidth;
    _durationMs = widget.state.activeDurationMs;
    _curve = widget.state.activeCurve;
    _overlayOpacity = widget.state.activeOverlayOpacity;
    _drawerBackground = widget.state.activeDrawerBackground;
    _borderRadius = widget.state.activeBorderRadius;
  }

  @override
  void dispose() {
    _previewController.dispose();
    super.dispose();
  }

  String _generateCode() {
    final bgHex = _drawerBackground == null
        ? ''
        : '\n  decoration: const BoxDecoration(color: Color(0x${_drawerBackground!.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')})),';
    return '''
AppDrawer(
  style: AppDrawerStyle.${_style.name},
  direction: AppDrawerDirection.${_direction.name},
  drawerWidth: ${_width.toStringAsFixed(2)},
  animationDuration: const Duration(milliseconds: $_durationMs),
  slideCurve: ${_curve.codeName},
  borderRadius: ${_borderRadius.round()},
  shadowColor: Colors.black.withValues(alpha: ${_overlayOpacity.toStringAsFixed(2)}),$bgHex
  items: items,
  content: const HomeScreen(),
)''';
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _generateCode()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dart code copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _applyToApp() {
    widget.state.applyConfiguration(
      style: _style,
      direction: _direction,
      width: _width,
      durationMs: _durationMs,
      curve: _curve,
      overlayOpacity: _overlayOpacity,
      drawerBackground: _drawerBackground,
      borderRadius: _borderRadius,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuration applied to main app drawer'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _reset() {
    widget.state.resetConfiguration();
    setState(_syncFromState);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Drawer Playground',
                style: theme.textStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tune animation, geometry, and surface properties with a live '
                'embedded AppDrawer preview.',
                style: theme.textStyle(
                  fontSize: 14,
                  color: theme.mutedTextColor,
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;
                  final preview = _buildLivePreview(theme);
                  final controls = _buildControls(theme);

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 6, child: controls),
                        const SizedBox(width: 20),
                        Expanded(flex: 5, child: preview),
                      ],
                    );
                  }
                  return Column(
                    children: <Widget>[
                      preview,
                      const SizedBox(height: 20),
                      controls,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLivePreview(AppDrawerTheme theme) {
    final drawerBg = _drawerBackground ?? theme.drawerBackground;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Live Preview',
                    style: theme.textStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.textColor,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _previewController.toggle,
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                  label: const Text('Toggle Drawer'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 380,
                decoration: BoxDecoration(
                  border: Border.all(color: theme.borderColor),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AppDrawer(
                  controller: _previewController,
                  style: _style,
                  direction: _direction,
                  drawerWidth: _width,
                  animationDuration: Duration(milliseconds: _durationMs),
                  slideCurve: _curve.curve,
                  borderRadius: _borderRadius,
                  shadowColor: Colors.black.withValues(alpha: _overlayOpacity),
                  decoration: BoxDecoration(color: drawerBg),
                  contentColor: theme.pageBackground,
                  useSafeArea: false,
                  header: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Preview Menu',
                      style: theme.textStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                  items: const <AppDrawerItem>[
                    AppDrawerItem(
                      id: 'home',
                      label: 'Dashboard',
                      icon: Icon(Icons.dashboard_outlined),
                    ),
                    AppDrawerItem(
                      id: 'analytics',
                      label: 'Analytics',
                      icon: Icon(Icons.insights_outlined),
                    ),
                    AppDrawerItem(
                      id: 'settings',
                      label: 'Settings',
                      icon: Icon(Icons.settings_outlined),
                    ),
                  ],
                  content: Scaffold(
                    appBar: AppBar(
                      title: Text(_style.name.toUpperCase()),
                      leading: IconButton(
                        icon: const Icon(Icons.menu_rounded),
                        onPressed: _previewController.toggle,
                      ),
                    ),
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.touch_app_outlined,
                            size: 36,
                            color: theme.primaryColor,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Tap menu or swipe from edge',
                            style: theme.textStyle(
                              fontSize: 13,
                              color: theme.mutedTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(AppDrawerTheme theme) {
    final bgOptions = <Color?>[
      null,
      const Color(0xFFFFFFFF),
      const Color(0xFFF1F5F9),
      const Color(0xFF0F172A),
      const Color(0xFF1E1B4B),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Configuration',
              style: theme.textStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.textColor,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AppDrawerStyle>(
              initialValue: _style,
              decoration: const InputDecoration(
                labelText: 'Drawer Animation',
                border: OutlineInputBorder(),
              ),
              items: <DropdownMenuItem<AppDrawerStyle>>[
                for (final meta in DrawerAnimationRegistry.instance.all)
                  DropdownMenuItem<AppDrawerStyle>(
                    value: meta.style,
                    child: Text('${meta.name} (${meta.category.label})'),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _style = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: SegmentedButton<AppDrawerDirection>(
                    segments: const <ButtonSegment<AppDrawerDirection>>[
                      ButtonSegment(
                        value: AppDrawerDirection.start,
                        label: Text('Start'),
                      ),
                      ButtonSegment(
                        value: AppDrawerDirection.end,
                        label: Text('End'),
                      ),
                    ],
                    selected: <AppDrawerDirection>{_direction},
                    onSelectionChanged: (set) =>
                        setState(() => _direction = set.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<PlaygroundCurveOption>(
              initialValue: _curve,
              decoration: const InputDecoration(
                labelText: 'Animation Curve',
                border: OutlineInputBorder(),
              ),
              items: <DropdownMenuItem<PlaygroundCurveOption>>[
                for (final c in PlaygroundCurveOption.values)
                  DropdownMenuItem<PlaygroundCurveOption>(
                    value: c,
                    child: Text(c.codeName),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _curve = v);
              },
            ),
            const SizedBox(height: 14),
            _SliderControl(
              label: 'Drawer Width',
              valueText: '${(_width * 100).round()}%',
              value: _width,
              min: 0.45,
              max: 0.85,
              onChanged: (v) => setState(() => _width = v),
            ),
            _SliderControl(
              label: 'Duration',
              valueText: '${_durationMs}ms',
              value: _durationMs.toDouble(),
              min: 150,
              max: 700,
              onChanged: (v) => setState(() => _durationMs = v.round()),
            ),
            _SliderControl(
              label: 'Overlay Opacity',
              valueText: _overlayOpacity.toStringAsFixed(2),
              value: _overlayOpacity,
              min: 0.0,
              max: 0.8,
              onChanged: (v) => setState(() => _overlayOpacity = v),
            ),
            _SliderControl(
              label: 'Border Radius',
              valueText: '${_borderRadius.round()}px',
              value: _borderRadius,
              min: 0,
              max: 48,
              onChanged: (v) => setState(() => _borderRadius = v),
            ),
            const SizedBox(height: 8),
            Text(
              'Drawer Background',
              style: theme.textStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: <Widget>[
                for (final color in bgOptions)
                  ChoiceChip(
                    label: Text(color == null ? 'Theme' : ''),
                    avatar: color == null
                        ? const Icon(Icons.auto_awesome, size: 16)
                        : CircleAvatar(backgroundColor: color, radius: 8),
                    selected: _drawerBackground == color,
                    onSelected: (_) =>
                        setState(() => _drawerBackground = color),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Reset'),
                ),
                FilledButton.icon(
                  onPressed: _applyToApp,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Apply'),
                ),
                FilledButton.tonalIcon(
                  onPressed: _copyCode,
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy Dart Code'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderControl extends StatelessWidget {
  const _SliderControl({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = AppDrawerTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              label,
              style: theme.textStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.textColor,
              ),
            ),
            const Spacer(),
            Text(
              valueText,
              style: theme.textStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

