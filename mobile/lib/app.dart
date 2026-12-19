import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_state.dart';
import 'router/app_router.dart';
import 'theme/worldlens_theme.dart';

class WorldLensApp extends StatefulWidget {
  const WorldLensApp({super.key});

  @override
  State<WorldLensApp> createState() => _WorldLensAppState();
}

class _WorldLensAppState extends State<WorldLensApp>
    with WidgetsBindingObserver {
  late final WorldLensAppState _appState;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appState = WorldLensAppState()
      ..load()
      ..warmupBackend();
    _router = createWorldLensRouter();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appState.locationController.handleLifecycleChange(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WorldLensStateScope(
      state: _appState,
      child: MaterialApp.router(
        title: 'WorldLens',
        debugShowCheckedModeBanner: false,
        theme: WorldLensTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: _router,
      ),
    );
  }
}
