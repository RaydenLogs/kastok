import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/security_state.dart';
import '../widgets/app_sheet.dart';
import '../widgets/menu_row.dart';
import 'credential_prompt_screen.dart';
import 'security_questions_screen.dart';

/// Halaman Keamanan: aktif/nonaktif sandi, ubah sandi, mode sandi, dan pertanyaan keamanan.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  SecurityState get _sec => SecurityState.instance;

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Meminta sandi saat ini. Mengembalikan `true` jika benar (atau belum ada sandi).
  Future<bool> _verifyCurrent(BuildContext context) async {
    if (!_sec.hasCredential) return true;
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => CredentialPromptScreen.verify(mode: _sec.mode),
      ),
    );
    return result != null;
  }

  Future<String?> _createCredential(
    BuildContext context,
    SecurityMode mode, {
    String title = 'Buat sandi baru',
  }) {
    return Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => CredentialPromptScreen.create(mode: mode, title: title),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, bool on) async {
    if (on) {
      if (!_sec.hasCredential) {
        final secret = await _createCredential(context, _sec.mode);
        if (secret == null) return;
        await _sec.setCredential(_sec.mode, secret);
      }
      if (!_sec.questionsReady) {
        if (!context.mounted) return;
        final saved = await Navigator.push<bool>(
          context,
          MaterialPageRoute<bool>(
            builder: (_) => const SecurityQuestionsScreen(),
          ),
        );
        if (saved != true) {
          if (context.mounted) {
            _snack(
              context,
              'Atur minimal $kMinSecurityQuestions pertanyaan keamanan dulu',
            );
          }
          return;
        }
      }
      await _sec.setEnabled(true);
      if (context.mounted) _snack(context, 'Sandi diaktifkan');
    } else {
      if (!await _verifyCurrent(context)) return;
      await _sec.setEnabled(false);
      if (context.mounted) _snack(context, 'Sandi dinonaktifkan');
    }
  }

  Future<void> _changeCredential(BuildContext context) async {
    if (!await _verifyCurrent(context)) return;
    if (!context.mounted) return;
    final secret = await _createCredential(context, _sec.mode);
    if (secret == null) return;
    await _sec.setCredential(_sec.mode, secret);
    if (context.mounted) _snack(context, 'Sandi diperbarui');
  }

  Future<void> _changeMode(BuildContext context) async {
    final picked = await showAppSheet<SecurityMode>(
      context,
      (_) => const _ModeSheet(),
    );
    if (picked == null || picked == _sec.mode) return;
    if (!context.mounted) return;

    if (!_sec.hasCredential) {
      await _sec.setPreferredMode(picked);
      return;
    }
    if (!await _verifyCurrent(context)) return;
    if (!context.mounted) return;
    final secret = await _createCredential(
      context,
      picked,
      title: 'Buat ${picked.label} baru',
    );
    if (secret == null) return;
    await _sec.setCredential(picked, secret);
    if (context.mounted) _snack(context, 'Mode sandi diganti ke ${picked.label}');
  }

  Future<void> _openQuestions(BuildContext context) async {
    if (!await _verifyCurrent(context)) return;
    if (!context.mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const SecurityQuestionsScreen()),
    );
    if (saved == true && context.mounted) {
      _snack(context, 'Pertanyaan keamanan disimpan');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Keamanan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _sec,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOn(context),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.outlineOn(context)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.orangeSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_rounded,
                          size: 20,
                          color: AppColors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sandi aplikasi',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textOn(context),
                              ),
                            ),
                            Text(
                              _sec.enabled
                                  ? 'Aktif • ${_sec.mode.label}'
                                  : 'Nonaktif',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.mutedOn(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _sec.enabled,
                        onChanged: (on) => _toggle(context, on),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MenuRow(
                  icon: Icons.key_rounded,
                  label: _sec.hasCredential ? 'Ubah Sandi' : 'Buat Sandi',
                  onTap: () => _sec.hasCredential
                      ? _changeCredential(context)
                      : _toggle(context, true),
                ),
                MenuRow(
                  icon: Icons.tune_rounded,
                  label: 'Mode Sandi',
                  value: _sec.mode.label,
                  onTap: () => _changeMode(context),
                ),
                MenuRow(
                  icon: Icons.quiz_rounded,
                  label: 'Pertanyaan Keamanan',
                  value: _sec.questionCount == 0
                      ? 'Belum diatur'
                      : '${_sec.questionCount} aktif',
                  onTap: () => _openQuestions(context),
                ),
                const SizedBox(height: 16),
                Text(
                  'Sandi diminta setiap aplikasi dibuka. Jika lupa, jawab '
                  '$kMinSecurityQuestions pertanyaan keamanan untuk membuat sandi baru.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.mutedOn(context),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Pilihan mode sandi: PIN, pola, atau password.
class _ModeSheet extends StatelessWidget {
  const _ModeSheet();

  static const _icons = {
    SecurityMode.pin: Icons.dialpad_rounded,
    SecurityMode.pattern: Icons.gesture_rounded,
    SecurityMode.password: Icons.password_rounded,
  };

  static const _hints = {
    SecurityMode.pin: '$kPinLength digit angka',
    SecurityMode.pattern: 'Gambar pola di 9 titik',
    SecurityMode.password: 'Minimal $kMinPasswordLength karakter',
  };

  @override
  Widget build(BuildContext context) {
    final current = SecurityState.instance.mode;
    return AppSheet(
      title: 'Mode Sandi',
      subtitle: 'Pilih cara membuka aplikasi',
      child: Column(
        children: [
          for (final mode in SecurityMode.values)
            ListTile(
              onTap: () => Navigator.pop(context, mode),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.orangeSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(_icons[mode], size: 20, color: AppColors.orange),
              ),
              title: Text(
                mode.label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOn(context),
                ),
              ),
              subtitle: Text(_hints[mode]!),
              trailing: mode == current
                  ? Icon(Icons.check_circle_rounded, color: AppColors.orange)
                  : null,
            ),
        ],
      ),
    );
  }
}
