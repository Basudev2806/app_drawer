import 'package:app_drawer/app_drawer.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/showcase_shell.dart';
import 'state/showcase_state.dart';
import 'theme/example_theme.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final ShowcaseState _state = ShowcaseState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final drawerTheme = ExampleTheme.drawerTheme(dark: _state.darkMode);
        return MaterialApp(
          title: 'app_drawer Showcase',
          debugShowCheckedModeBanner: false,
          theme: ExampleTheme.materialTheme(dark: _state.darkMode),
          builder: (context, child) => AppDrawerThemeScope(
            theme: drawerTheme,
            child: Directionality(
              textDirection: _state.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
          ),
          home: ShowcaseShell(state: _state),
        );
      },
    );
  }
}
