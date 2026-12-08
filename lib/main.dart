import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'core/services/app_logger.dart';
import 'core/services/backup_service.dart';
import 'core/theme/app_theme.dart';
import 'state/app_state.dart';
import 'state/security_state.dart';
import 'ui/navigation/main_navigation.dart';
import 'ui/screens/loading_screen.dart';
import 'ui/screens/lock_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.instance.logError(
      'FlutterError',
      details.exception,
      details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.instance.logError('PlatformDispatcher', error, stack);
    return true;
  };
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.splashDuration = const Duration(seconds: 2),
  });

  /// Jeda setelah data selesai dimuat sebelum masuk ke halaman utama,
  /// agar logo di layar loading sempat terlihat jelas.
  final Duration splashDuration;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode = AppState.instance.themeMode;
  bool _isReady = false;
  bool _locked = false; // True selama layar sandi harus ditampilkan
  String? _initError;
  Timer? _splashTimer;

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
    _isReady = false;
    _splashTimer?.cancel();

    Future.wait([AppState.instance.initialize(), SecurityState.instance.load()])
        .then((_) {
          if (!mounted) return;
          setState(() {
            _themeMode = AppState.instance.themeMode;
            _locked = SecurityState.instance.enabled; // Urutan: loading > sandi > utama
          });
          _holdThenEnter();
          // Jalankan backup otomatis di latar belakang bila sudah jatuh tempo.
          unawaited(BackupService.instance.runScheduledBackupIfDue());
        })
        .catchError((Object error, StackTrace stack) {
          AppLogger.instance.logError('AppStartup', error, stack);
          if (!mounted) return;
          setState(() {
            _initError = 'Gagal memuat data lokal. Silakan coba lagi.';
          });
        });
  }

  /// Menahan layar loading selama [MyApp.splashDuration] setelah data siap.
  void _holdThenEnter() {
    if (widget.splashDuration <= Duration.zero) {
      setState(() => _isReady = true);
      return;
    }
    _splashTimer = Timer(widget.splashDuration, () {
      if (!mounted) return;
      setState(() => _isReady = true);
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
            ? (_locked
                  ? LockScreen(
                      key: const ValueKey('lock'),
                      onUnlocked: () => setState(() => _locked = false),
                    )
                  : const MainNavigation(key: ValueKey('main')))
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
