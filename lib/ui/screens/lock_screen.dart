import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/security_state.dart';
import '../widgets/credential_entry.dart';
import 'recovery_screen.dart';

/// Layar sandi yang tampil setelah loading dan sebelum halaman utama.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  static const _maxAttempts = 5;
  static const _lockSeconds = 30;

  int _failed = 0;
  int _remaining = 0; // Detik tersisa saat dikunci sementara
  Timer? _timer;

  SecurityMode get _mode => SecurityState.instance.mode;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startLockout() {
    _remaining = _lockSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) timer.cancel();
    });
  }

  Future<String?> _onSubmit(String value) async {
    if (_remaining > 0) return null;
    if (SecurityState.instance.verify(value)) {
      widget.onUnlocked();
      return null;
    }

    _failed++;
    if (_failed >= _maxAttempts) {
      _failed = 0;
      setState(_startLockout);
      return null;
    }
    return switch (_mode) {
      SecurityMode.pin => 'PIN salah',
      SecurityMode.pattern => 'Pola salah',
      SecurityMode.password => 'Password salah',
    };
  }

  Future<void> _forgot() async {
    final recovered = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const RecoveryScreen()),
    );
    if (recovered == true && mounted) widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (_mode) {
      SecurityMode.pin => 'Masukkan PIN untuk membuka aplikasi',
      SecurityMode.pattern => 'Gambar pola untuk membuka aplikasi',
      SecurityMode.password => 'Masukkan password untuk membuka aplikasi',
    };
    final locked = _remaining > 0;

    return PopScope(
      canPop: true,
      child: SecurityPage(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SecurityHeader(title: 'Kastok', subtitle: subtitle),
                const SizedBox(height: 24),
                CredentialEntry(
                  mode: _mode,
                  disabled: locked,
                  message: locked
                      ? 'Terlalu banyak percobaan. Coba lagi dalam $_remaining detik'
                      : null,
                  onSubmit: _onSubmit,
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: WhiteButton(
                    label: 'Lupa sandi?',
                    icon: Icons.help_outline_rounded,
                    onPressed: _forgot,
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
