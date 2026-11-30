import 'dart:async';

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'state/app_state.dart';
import 'ui/navigation/main_navigation.dart';
import 'ui/screens/loading_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.splashDuration = const Duration(milliseconds: 1400),
  });

  final Duration splashDuration;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode = AppState.instance.themeMode;
  bool _isReady = false;
  String? _initError;
  Timer? _splashTimer;
  bool _minSplashDone = false;
  bool _dataReady = false;

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onStateChanged);
    _startApp();
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    AppState.instance.removeListener(_onStateChanged);
    super.dispose();
  }

  void _startApp() {
    _initError = null;
    _minSplashDone = widget.splashDuration <= Duration.zero;
    _dataReady = AppState.instance.isInitialized;

    _splashTimer?.cancel();
    if (!_minSplashDone) {
      _splashTimer = Timer(widget.splashDuration, () {
        if (!mounted) return;
        setState(() {
          _minSplashDone = true;
          _isReady = _dataReady;
        });
      });
    }

    if (_dataReady) {
      _isReady = _minSplashDone;
      return;
    }

    AppState.instance
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {
            _dataReady = true;
            _themeMode = AppState.instance.themeMode;
            _isReady = _minSplashDone;
          });
        })
        .catchError((Object _) {
          if (!mounted) return;
          setState(() {
            _initError = 'Gagal memuat data lokal. Silakan coba lagi.';
          });
        });
  }

  void _onStateChanged() {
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
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isReady
            ? const MainNavigation()
            : LoadingScreen(
                errorMessage: _initError,
                onRetry: () {
                  setState(() => _initError = null);
                  _startApp();
                },
              ),
      ),
    );
  }
}
