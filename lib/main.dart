import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'state/app_state.dart';
import 'ui/navigation/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode = AppState.instance.themeMode;

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    // Hanya rebuild root MaterialApp jika tema benar-benar berubah.
    final nextMode = AppState.instance.themeMode;
    if (mounted && nextMode != _themeMode) {
      setState(() => _themeMode = nextMode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kastok',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: const MainNavigation(),
    );
  }
}
