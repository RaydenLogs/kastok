import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database_helper.dart';
import '../../state/app_state.dart';
import '../app_info.dart';
import 'app_logger.dart';

/// Jadwal backup otomatis berkala ke folder lokal perangkat.
enum BackupSchedule {
  off('off', 'Nonaktif'),
  daily('daily', 'Harian'),
  weekly('weekly', 'Mingguan');

  const BackupSchedule(this.id, this.label);
  final String id;
  final String label;

  static BackupSchedule fromId(String? id) => BackupSchedule.values.firstWhere(
    (s) => s.id == id,
    orElse: () => BackupSchedule.off,
  );
}

/// Hasil pembacaan berkas backup sebelum dipulihkan ke database.
class DecodedBackup {
  const DecodedBackup({
    required this.formatVersion,
    required this.appVersion,
    required this.createdAt,
    required this.tables,
    required this.images,
  });

  final int formatVersion;
  final String appVersion;
  final DateTime createdAt;
  final Map<String, dynamic> tables;
  final Map<String, Uint8List> images;
}

/// Layanan backup dan pemulihan data lokal Kastok (database + foto dalam satu berkas ZIP).
class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  static const _kSchedule = 'backup_schedule';
  static const _kFolder = 'backup_folder';
  static const _kLastAt = 'backup_last_at';

  Future<BackupSchedule> getSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    return BackupSchedule.fromId(prefs.getString(_kSchedule));
  }

  Future<void> setSchedule(BackupSchedule schedule) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSchedule, schedule.id);
  }

  Future<String?> getBackupFolder() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kFolder);
  }

  Future<void> setBackupFolder(String? folderPath) async {
    final prefs = await SharedPreferences.getInstance();
    if (folderPath == null || folderPath.trim().isEmpty) {
      await prefs.remove(_kFolder);
    } else {
      await prefs.setString(_kFolder, folderPath.trim());
    }
  }

  Future<DateTime?> getLastBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_kLastAt);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> _markBackupDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastAt, DateTime.now().millisecondsSinceEpoch);
  }

  /// Menjalankan backup otomatis jika jadwal aktif dan sudah jatuh tempo.
  Future<bool> runScheduledBackupIfDue() async {
    try {
      final schedule = await getSchedule();
      if (schedule == BackupSchedule.off) return false;

      final folder = await getBackupFolder();
      if (folder == null || !await Directory(folder).exists()) return false;

      final last = await getLastBackupTime();
      final now = DateTime.now();
      final due = last == null ||
          (schedule == BackupSchedule.daily &&
              now.difference(last).inHours >= 24) ||
          (schedule == BackupSchedule.weekly &&
              now.difference(last).inDays >= 7);
      if (!due) return false;

      await createBackupFile(targetDir: folder);
      return true;
    } catch (e, st) {
      await AppLogger.instance.logError('BackupService.autoBackup', e, st);
      return false;
    }
  }

  /// Membuat berkas backup (.zip) di [targetDir] atau folder dokumen aplikasi.
  Future<File> createBackupFile({String? targetDir}) async {
    final tables = await DatabaseHelper.instance.exportAllTables();
    final images = <String, Uint8List>{};
    final pathToKey = <String, String>{};
    var imgIndex = 1;

    Future<String?> collectImage(Object? rawPath) async {
      if (rawPath is! String || rawPath.trim().isEmpty) return null;
      if (pathToKey.containsKey(rawPath)) return pathToKey[rawPath];
      final file = File(rawPath);
      if (!await file.exists()) return null;
      final ext = p.extension(rawPath).isEmpty ? '.jpg' : p.extension(rawPath);
      final key = 'images/img_${imgIndex++}$ext';
      images[key] = await file.readAsBytes();
      pathToKey[rawPath] = key;
      return key;
    }

    // Salin referensi foto ke dalam arsip dan ubah path menjadi path relatif.
    final clonedTables = <String, dynamic>{};
    for (final entry in tables.entries) {
      final rows = entry.value as List<Map<String, Object?>>;
      final clonedRows = <Map<String, Object?>>[];
      for (final row in rows) {
        final copy = Map<String, Object?>.from(row);
        if (copy.containsKey('image_path')) {
          copy['image_path'] = await collectImage(copy['image_path']);
        }
        if (copy.containsKey('photo_path')) {
          copy['photo_path'] = await collectImage(copy['photo_path']);
        }
        if (copy.containsKey('receipt_logo_path')) {
          copy['receipt_logo_path'] = await collectImage(
            copy['receipt_logo_path'],
          );
        }
        clonedRows.add(copy);
      }
      clonedTables[entry.key] = clonedRows;
    }

    final bytes = encodeBackupZip(tables: clonedTables, images: images);
    final dirPath =
        targetDir ?? (await getApplicationDocumentsDirectory()).path;
    final dir = Directory(dirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final stamp = _fileTimestamp(DateTime.now());
    final outFile = File(p.join(dir.path, 'kastok_backup_$stamp.zip'));
    await outFile.writeAsBytes(bytes, flush: true);
    await _markBackupDone();
    return outFile;
  }

  /// Membuat backup sementara lalu membagikannya lewat menu Bagikan perangkat.
  Future<void> shareBackup() async {
    final tempDir = await getTemporaryDirectory();
    final file = await createBackupFile(targetDir: tempDir.path);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/zip')],
        subject: 'Backup Data Kastok v$kAppVersion',
      ),
    );
  }

  /// Memulihkan data dan foto dari berkas backup [filePath].
  Future<DecodedBackup> restoreFromFile(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    final decoded = decodeBackupZip(bytes);

    final docsDir = await getApplicationDocumentsDirectory();
    final imageDir = Directory(p.join(docsDir.path, 'kastok_images'));
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    // Ekstrak gambar ke folder internal aplikasi dan petakan path barunya.
    final keyToLocalPath = <String, String>{};
    final stamp = DateTime.now().millisecondsSinceEpoch;
    var index = 1;
    for (final entry in decoded.images.entries) {
      final ext = p.extension(entry.key).isEmpty
          ? '.jpg'
          : p.extension(entry.key);
      final target = File(
        p.join(imageDir.path, 'restored_${stamp}_${index++}$ext'),
      );
      await target.writeAsBytes(entry.value, flush: true);
      keyToLocalPath[entry.key] = target.path;
    }

    final restoredTables = <String, dynamic>{};
    for (final entry in decoded.tables.entries) {
      final rawRows = entry.value;
      if (rawRows is! List) continue;
      final mappedRows = <Map<String, Object?>>[];
      for (final raw in rawRows) {
        if (raw is! Map) continue;
        final row = Map<String, Object?>.from(raw);
        for (final col in const [
          'image_path',
          'photo_path',
          'receipt_logo_path',
        ]) {
          final val = row[col];
          if (val is String && keyToLocalPath.containsKey(val)) {
            row[col] = keyToLocalPath[val];
          }
        }
        mappedRows.add(row);
      }
      restoredTables[entry.key] = mappedRows;
    }

    await DatabaseHelper.instance.restoreAllTables(restoredTables);
    await AppState.instance.reloadFromDatabase();
    return decoded;
  }

  /// Mengemas payload JSON dan gambar menjadi bytes ZIP. Dipisahkan agar mudah diuji.
  static Uint8List encodeBackupZip({
    required Map<String, dynamic> tables,
    Map<String, Uint8List> images = const {},
  }) {
    final manifest = {
      'formatVersion': kBackupFormatVersion,
      'appVersion': kAppVersion,
      'dbVersion': 8,
      'createdAt': DateTime.now().toIso8601String(),
      'tables': tables,
    };
    final jsonBytes = utf8.encode(jsonEncode(manifest));

    final archive = Archive()
      ..addFile(ArchiveFile('backup.json', jsonBytes.length, jsonBytes));
    for (final entry in images.entries) {
      archive.addFile(
        ArchiveFile(entry.key, entry.value.length, entry.value),
      );
    }

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded);
  }

  /// Membaca dan memvalidasi bytes ZIP backup. Melempar [FormatException] jika tidak valid.
  static DecodedBackup decodeBackupZip(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    ArchiveFile? manifestFile;
    final images = <String, Uint8List>{};

    for (final file in archive) {
      if (!file.isFile) continue;
      if (file.name == 'backup.json') {
        manifestFile = file;
      } else if (file.name.startsWith('images/')) {
        images[file.name] = Uint8List.fromList(file.content as List<int>);
      }
    }

    if (manifestFile == null) {
      throw const FormatException('Berkas backup.json tidak ditemukan.');
    }

    final rawJson = utf8.decode(manifestFile.content as List<int>);
    final map = jsonDecode(rawJson);
    if (map is! Map<String, dynamic>) {
      throw const FormatException('Format data backup tidak valid.');
    }

    final formatVersion = map['formatVersion'];
    if (formatVersion is! int || formatVersion > kBackupFormatVersion) {
      throw FormatException(
        'Versi format backup ($formatVersion) belum didukung aplikasi ini.',
      );
    }

    final tables = map['tables'];
    if (tables is! Map<String, dynamic>) {
      throw const FormatException('Data tabel pada backup tidak lengkap.');
    }

    final createdAt =
        DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
        DateTime.now();

    return DecodedBackup(
      formatVersion: formatVersion,
      appVersion: (map['appVersion'] as String?) ?? '-',
      createdAt: createdAt,
      tables: tables,
      images: images,
    );
  }

  static String _fileTimestamp(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}${two(dt.month)}${two(dt.day)}_${two(dt.hour)}${two(dt.minute)}';
  }
}
