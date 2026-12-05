import 'package:flutter/material.dart';

import '../../state/security_state.dart';
import '../widgets/credential_entry.dart';
import 'credential_prompt_screen.dart';

/// Pemulihan sandi: jawab 3 pertanyaan keamanan, lalu buat sandi baru.
/// Mengembalikan `true` jika sandi berhasil diganti.
class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  final _sec = SecurityState.instance;
  late final List<int> _questions = _sec.recoveryQuestions;
  late final Map<int, TextEditingController> _controllers = {
    for (final index in _questions) index: TextEditingController(),
  };
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _verify() async {
    if (_busy) return;
    final answers = {
      for (final entry in _controllers.entries) entry.key: entry.value.text,
    };
    if (answers.values.any((a) => a.trim().isEmpty)) {
      setState(() => _error = 'Jawab semua pertanyaan');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });

    // Verifikasi cukup berat (hash berulang); beri kesempatan UI menggambar dulu.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final ok = _sec.verifyAnswers(answers);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _error = 'Jawaban tidak cocok';
      });
      return;
    }
    setState(() => _busy = false);

    final secret = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => CredentialPromptScreen.create(
          mode: _sec.mode,
          title: 'Buat sandi baru',
        ),
      ),
    );
    if (secret == null || !mounted) return;
    await _sec.setCredential(_sec.mode, secret);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final ink = securityInk();
    final ready = _questions.length >= kMinSecurityQuestions;

    return SecurityPage(
      showBack: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SecurityHeader(
                  icon: Icons.help_outline_rounded,
                  title: 'Lupa sandi',
                  subtitle: ready
                      ? 'Jawab pertanyaan keamanan untuk membuat sandi baru'
                      : 'Pertanyaan keamanan belum diatur, sandi tidak dapat dipulihkan',
                ),
                const SizedBox(height: 24),
                if (ready) ...[
                  for (final index in _questions) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 6),
                      child: Text(
                        kSecurityQuestions[index],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                    ),
                    TextField(
                      controller: _controllers[index],
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Jawaban',
                        hintStyle: TextStyle(color: ink.withValues(alpha: 0.5)),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  WhiteButton(
                    label: _busy ? 'Memeriksa...' : 'Verifikasi',
                    onPressed: _busy ? null : _verify,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
