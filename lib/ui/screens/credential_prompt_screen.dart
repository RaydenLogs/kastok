import 'package:flutter/material.dart';

import '../../state/security_state.dart';
import '../widgets/credential_entry.dart';

/// Layar sandi untuk memverifikasi sandi saat ini atau membuat sandi baru (dengan konfirmasi).
/// Mengembalikan sandi yang diverifikasi/dibuat, atau `null` jika dibatalkan.
class CredentialPromptScreen extends StatefulWidget {
  const CredentialPromptScreen.verify({
    super.key,
    required this.mode,
    this.title = 'Masukkan sandi saat ini',
  }) : create = false;

  const CredentialPromptScreen.create({
    super.key,
    required this.mode,
    this.title = 'Buat sandi baru',
  }) : create = true;

  final SecurityMode mode;
  final bool create;
  final String title;

  @override
  State<CredentialPromptScreen> createState() => _CredentialPromptScreenState();
}

class _CredentialPromptScreenState extends State<CredentialPromptScreen> {
  String? _first; // Sandi langkah pertama saat membuat
  String? _notice;
  int _attempt = 0; // Mengganti key agar isian direset

  String get _modeName => switch (widget.mode) {
    SecurityMode.pin => 'PIN',
    SecurityMode.pattern => 'pola',
    SecurityMode.password => 'password',
  };

  String get _subtitle {
    if (!widget.create) return 'Masukkan $_modeName untuk melanjutkan';
    final confirming = _first != null;
    return switch (widget.mode) {
      SecurityMode.pin =>
        confirming ? 'Ulangi PIN' : 'Buat PIN $kPinLength digit',
      SecurityMode.pattern =>
        confirming
            ? 'Gambar pola yang sama sekali lagi'
            : 'Gambar pola (minimal $kMinPatternNodes titik)',
      SecurityMode.password =>
        confirming
            ? 'Ulangi password'
            : 'Buat password (minimal $kMinPasswordLength karakter)',
    };
  }

  /// Aturan minimal sandi baru; mengembalikan pesan galat atau null.
  String? _validate(String value) {
    switch (widget.mode) {
      case SecurityMode.pin:
        if (value.length != kPinLength) return 'PIN harus $kPinLength digit';
      case SecurityMode.pattern:
        if (value.split('-').length < kMinPatternNodes) {
          return 'Pola minimal $kMinPatternNodes titik';
        }
      case SecurityMode.password:
        if (value.length < kMinPasswordLength) {
          return 'Password minimal $kMinPasswordLength karakter';
        }
    }
    return null;
  }

  Future<String?> _onSubmit(String value) async {
    if (!widget.create) {
      if (SecurityState.instance.verify(value)) {
        Navigator.pop(context, value);
        return null;
      }
      return switch (widget.mode) {
        SecurityMode.pin => 'PIN salah',
        SecurityMode.pattern => 'Pola salah',
        SecurityMode.password => 'Password salah',
      };
    }

    if (_first == null) {
      final error = _validate(value);
      if (error != null) return error;
      setState(() {
        _first = value;
        _notice = null;
        _attempt++;
      });
      return null;
    }

    if (value == _first) {
      Navigator.pop(context, value);
      return null;
    }
    setState(() {
      _first = null;
      _notice = 'Tidak sama, ulangi dari awal';
      _attempt++;
    });
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SecurityPage(
      showBack: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecurityHeader(title: widget.title, subtitle: _subtitle),
              const SizedBox(height: 24),
              CredentialEntry(
                key: ValueKey('entry-$_attempt'),
                mode: widget.mode,
                message: _notice,
                submitLabel: widget.create
                    ? (_first == null ? 'Lanjut' : 'Simpan')
                    : 'Lanjut',
                onSubmit: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
