import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pencatat error lokal ke berkas teks agar tester mudah melapor ke developer.
class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  static const _maxFileBytes = 256 * 1024; // Batas 256 KB agar berkas tidak membengkak.
  final List<String> _memoryLogs = [];

  Future<File> _logFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'kastok_error_log.txt'));
  }

  /// Mencatat error ke memori dan berkas lokal tanpa melempar exception baru.
  Future<void> logError(
    String source,
    Object error, [
    StackTrace? stackTrace,
  ]) async {
    final timestamp = DateTime.now().toIso8601String();
    final buffer = StringBuffer()
      ..writeln('[$timestamp] [$source] $error');
    if (stackTrace != null) {
      final lines = stackTrace.toString().split('\n').take(8);
      for (final line in lines) {
        if (line.trim().isNotEmpty) buffer.writeln('  $line');
      }
    }
    final entry = buffer.toString().trimRight();
    _memoryLogs.insert(0, entry);
    if (_memoryLogs.length > 100) {
      _memoryLogs.removeLast();
    }

    if (kDebugMode) {
      debugPrint(entry);
    }

    try {
      final file = await _logFile();
      if (await file.exists()) {
        final len = await file.length();
        if (len > _maxFileBytes) {
          final existing = await file.readAsString();
          final half = existing.substring(existing.length ~/ 2);
          await file.writeAsString(half);
        }
      }
      await file.writeAsString('$entry\n\n', mode: FileMode.append);
    } catch (_) {
      // Abaikan jika penyimpanan belum siap (misalnya saat unit test).
    }
  }

  /// Membaca isi log error lokal sebagai teks.
  Future<String> readLogs() async {
    try {
      final file = await _logFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) return content.trim();
      }
    } catch (_) {
      // Gunakan log memori jika file belum tersedia.
    }
    return _memoryLogs.join('\n\n');
  }

  /// Mengembalikan path berkas log lokal jika sudah dibuat.
  Future<String?> getLogFilePath() async {
    try {
      final file = await _logFile();
      if (await file.exists()) return file.path;
    } catch (_) {}
    return null;
  }

  /// Menghapus seluruh isi log error lokal.
  Future<void> clearLogs() async {
    _memoryLogs.clear();
    try {
      final file = await _logFile();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
