import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/security_state.dart';

/// Pengaturan pertanyaan keamanan (7 pertanyaan, minimal 3 aktif) untuk memulihkan sandi.
/// Mengembalikan `true` jika berhasil disimpan.
class SecurityQuestionsScreen extends StatefulWidget {
  const SecurityQuestionsScreen({super.key});

  @override
  State<SecurityQuestionsScreen> createState() =>
      _SecurityQuestionsScreenState();
}

class _SecurityQuestionsScreenState extends State<SecurityQuestionsScreen> {
  final _sec = SecurityState.instance;
  late final Set<int> _active = {..._sec.activeQuestions};
  late final Set<int> _hadAnswer = {..._sec.activeQuestions};
  final List<TextEditingController> _controllers = List.generate(
    kSecurityQuestions.length,
    (_) => TextEditingController(),
  );
  final Map<int, String> _errors = {};
  String? _summaryError;
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();

    final errors = <int, String>{};
    final answers = <int, String>{};
    for (final index in _active) {
      final text = _controllers[index].text.trim();
      if (text.isNotEmpty) {
        if (text.length < 2) {
          errors[index] = 'Jawaban terlalu pendek';
        } else {
          answers[index] = text;
        }
      } else if (!_hadAnswer.contains(index)) {
        errors[index] = 'Jawaban wajib diisi';
      }
    }

    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
      _summaryError = _active.length < kMinSecurityQuestions
          ? 'Aktifkan minimal $kMinSecurityQuestions pertanyaan'
          : null;
    });
    if (errors.isNotEmpty || _summaryError != null) return;

    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final ok = await _sec.saveQuestions(_active, answers);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _saving = false;
        _summaryError = 'Gagal menyimpan, periksa jawaban Anda';
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final enough = _active.length >= kMinSecurityQuestions;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pertanyaan Keamanan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Aktifkan minimal $kMinSecurityQuestions dari '
                      '${kSecurityQuestions.length} pertanyaan. Jawaban dipakai '
                      'untuk membuat sandi baru jika Anda lupa sandi. '
                      'Huruf besar/kecil tidak dibedakan.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Aktif: ${_active.length} dari ${kSecurityQuestions.length}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: enough ? AppColors.textOn(context) : AppColors.danger,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < kSecurityQuestions.length; i++)
              _QuestionCard(
                question: kSecurityQuestions[i],
                active: _active.contains(i),
                hasSavedAnswer: _hadAnswer.contains(i),
                controller: _controllers[i],
                error: _errors[i],
                onToggle: (value) => setState(() {
                  value ? _active.add(i) : _active.remove(i);
                  _errors.remove(i);
                  _summaryError = null;
                }),
              ),
            if (_summaryError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  _summaryError!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.active,
    required this.hasSavedAnswer,
    required this.controller,
    required this.error,
    required this.onToggle,
  });

  final String question;
  final bool active;
  final bool hasSavedAnswer;
  final TextEditingController controller;
  final String? error;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: active ? AppColors.orange : AppColors.outlineOn(context),
          width: active ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  question,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOn(context),
                  ),
                ),
              ),
              Switch(value: active, onChanged: onToggle),
            ],
          ),
          if (active)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextField(
                controller: controller,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Jawaban',
                  helperText: hasSavedAnswer
                      ? 'Kosongkan untuk tetap memakai jawaban lama'
                      : null,
                  errorText: error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
