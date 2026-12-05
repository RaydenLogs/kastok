import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/sha256.dart';

/// Jenis sandi yang dapat dipakai untuk mengunci aplikasi.
enum SecurityMode {
  pin('PIN'),
  pattern('Pola'),
  password('Password');

  const SecurityMode(this.label);
  final String label;
}

const kPinLength = 6;
const kMinPatternNodes = 4;
const kMinPasswordLength = 6;
const kMinSecurityQuestions = 3;

/// Tujuh pertanyaan pribadi untuk memulihkan sandi. Minimal 3 harus diaktifkan.
const kSecurityQuestions = <String>[
  'Siapa nama panggilan masa kecilmu?',
  'Apa nama hewan peliharaan pertamamu?',
  'Di kota mana kamu dilahirkan?',
  'Apa nama sekolah dasarmu?',
  'Siapa nama teman terbaikmu semasa kecil?',
  'Apa makanan favoritmu?',
  'Apa nama jalan tempat tinggalmu semasa kecil?',
];

/// Status keamanan aplikasi: sandi, mode, dan jawaban pertanyaan pemulihan.
/// Sandi dan jawaban hanya disimpan sebagai hash bergaram, tidak pernah sebagai teks asli.
class SecurityState extends ChangeNotifier {
  SecurityState._();

  static final SecurityState instance = SecurityState._();

  static const _kEnabled = 'sec_enabled';
  static const _kMode = 'sec_mode';
  static const _kSalt = 'sec_salt';
  static const _kHash = 'sec_hash';
  static const _kAnswerSalt = 'sec_answer_salt';
  static const _kAnswers = 'sec_answers';

  bool enabled = false;
  SecurityMode mode = SecurityMode.pin;

  String? _salt;
  String? _hash;
  String? _answerSalt;
  final Map<int, String> _answerHashes = {};

  bool get hasCredential => _hash != null && _salt != null;
  int get questionCount => _answerHashes.length;
  bool get questionsReady => questionCount >= kMinSecurityQuestions;

  /// Indeks pertanyaan yang aktif, urut dari kecil.
  List<int> get activeQuestions => _answerHashes.keys.toList()..sort();

  /// Tiga pertanyaan pertama yang aktif; dipakai saat lupa sandi.
  List<int> get recoveryQuestions => activeQuestions.take(3).toList();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _salt = prefs.getString(_kSalt);
    _hash = prefs.getString(_kHash);
    _answerSalt = prefs.getString(_kAnswerSalt);

    final savedMode = prefs.getString(_kMode);
    mode = SecurityMode.values.firstWhere(
      (m) => m.name == savedMode,
      orElse: () => SecurityMode.pin,
    );

    _answerHashes.clear();
    final rawAnswers = prefs.getString(_kAnswers);
    if (rawAnswers != null) {
      try {
        final decoded = jsonDecode(rawAnswers) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          final index = int.tryParse(entry.key);
          if (index != null && index >= 0 && index < kSecurityQuestions.length) {
            _answerHashes[index] = entry.value as String;
          }
        }
      } catch (_) {
        _answerHashes.clear(); // Data rusak: anggap belum diatur
      }
    }

    // Kunci hanya sah jika sandi dan pertanyaan lengkap.
    enabled =
        (prefs.getBool(_kEnabled) ?? false) && hasCredential && questionsReady;
    notifyListeners();
  }

  /// Mencocokkan sandi yang dimasukkan dengan hash tersimpan.
  bool verify(String secret) {
    final salt = _salt;
    final hash = _hash;
    if (salt == null || hash == null) return false;
    return constantTimeEquals(hashSecret(secret, salt), hash);
  }

  /// Menyimpan sandi baru sekaligus modenya.
  Future<void> setCredential(SecurityMode newMode, String secret) async {
    final salt = generateSalt();
    _salt = salt;
    _hash = hashSecret(secret, salt);
    mode = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSalt, salt);
    await prefs.setString(_kHash, _hash!);
    await prefs.setString(_kMode, newMode.name);
    notifyListeners();
  }

  /// Mengubah mode pilihan tanpa sandi (hanya saat belum ada sandi).
  Future<void> setPreferredMode(SecurityMode newMode) async {
    if (hasCredential) return;
    mode = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMode, newMode.name);
    notifyListeners();
  }

  /// Mengaktifkan atau menonaktifkan kunci. Aktif hanya jika sandi dan 3 pertanyaan sudah ada.
  Future<bool> setEnabled(bool value) async {
    if (value && !(hasCredential && questionsReady)) return false;
    enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabled, value);
    notifyListeners();
    return true;
  }

  static String _normalize(String answer) =>
      answer.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Menyimpan pertanyaan aktif. [newAnswers] berisi jawaban baru (indeks → teks);
  /// pertanyaan aktif tanpa jawaban baru memakai jawaban lamanya.
  /// Mengembalikan `false` jika syarat minimal tidak terpenuhi.
  Future<bool> saveQuestions(
    Set<int> active,
    Map<int, String> newAnswers,
  ) async {
    if (active.length < kMinSecurityQuestions) return false;
    final salt = _answerSalt ?? generateSalt();

    final next = <int, String>{};
    for (final index in active) {
      final answer = newAnswers[index];
      if (answer != null && answer.trim().isNotEmpty) {
        // Jawaban lama memakai salt lama; ganti semuanya jika salt baru dibuat.
        next[index] = hashSecret(_normalize(answer), salt);
      } else if (_answerHashes.containsKey(index) && _answerSalt == salt) {
        next[index] = _answerHashes[index]!;
      } else {
        return false; // Pertanyaan aktif tanpa jawaban
      }
    }

    _answerSalt = salt;
    _answerHashes
      ..clear()
      ..addAll(next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAnswerSalt, salt);
    await prefs.setString(
      _kAnswers,
      jsonEncode({for (final e in next.entries) '${e.key}': e.value}),
    );
    notifyListeners();
    return true;
  }

  /// Memeriksa jawaban pemulihan (indeks pertanyaan → jawaban). Semua harus benar.
  bool verifyAnswers(Map<int, String> answers) {
    final salt = _answerSalt;
    if (salt == null || answers.isEmpty) return false;
    for (final entry in answers.entries) {
      final stored = _answerHashes[entry.key];
      if (stored == null) return false;
      final candidate = hashSecret(_normalize(entry.value), salt);
      if (!constantTimeEquals(candidate, stored)) return false;
    }
    return true;
  }

  /// Menghapus seluruh data keamanan (dipakai saat Hapus Data).
  Future<void> reset() async {
    enabled = false;
    mode = SecurityMode.pin;
    _salt = null;
    _hash = null;
    _answerSalt = null;
    _answerHashes.clear();
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      _kEnabled,
      _kMode,
      _kSalt,
      _kHash,
      _kAnswerSalt,
      _kAnswers,
    ]) {
      await prefs.remove(key);
    }
    notifyListeners();
  }
}
