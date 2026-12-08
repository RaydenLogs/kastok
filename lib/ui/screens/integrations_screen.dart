import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/services/app_logger.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/thermal_printer_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';

/// Halaman Integrasi Lokal: printer Bluetooth thermal 58 mm dan backup/pulihkan data lokal.
class IntegrationsScreen extends StatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen> {
  SavedPrinter? _printer;
  BackupSchedule _schedule = BackupSchedule.off;
  String? _backupFolder;
  DateTime? _lastBackup;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final printer = await ThermalPrinterService.instance.getSavedPrinter();
    final schedule = await BackupService.instance.getSchedule();
    final folder = await BackupService.instance.getBackupFolder();
    final last = await BackupService.instance.getLastBackupTime();
    if (!mounted) return;
    setState(() {
      _printer = printer;
      _schedule = schedule;
      _backupFolder = folder;
      _lastBackup = last;
    });
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: error ? AppColors.danger : null,
        ),
      );
  }

  Future<void> _pickPrinter() async {
    setState(() => _busy = true);
    final devices = await ThermalPrinterService.instance.getPairedPrinters();
    if (!mounted) return;
    setState(() => _busy = false);

    if (devices.isEmpty) {
      _snack(
        'Tidak ada printer Bluetooth yang terpasang. Pasangkan printer di Pengaturan Bluetooth HP.',
        error: true,
      );
      return;
    }

    final selected = await showModalBottomSheet<SavedPrinter>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(
                'Pilih Printer Bluetooth',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            for (final d in devices)
              ListTile(
                leading: const Icon(Icons.print_rounded),
                title: Text(d.name),
                subtitle: Text(d.mac),
                trailing: _printer?.mac == d.mac
                    ? Icon(Icons.check_circle_rounded, color: AppColors.orange)
                    : null,
                onTap: () => Navigator.pop(sheetCtx, d),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );

    if (selected != null) {
      await ThermalPrinterService.instance.savePrinter(selected);
      if (!mounted) return;
      setState(() => _printer = selected);
      _snack('Printer ${selected.name} dipilih');
    }
  }

  Future<void> _testPrint() async {
    if (_busy) return;
    setState(() => _busy = true);
    final err = await ThermalPrinterService.instance.printTestReceipt(
      AppState.instance.profile,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      _snack(err, error: true);
    } else {
      _snack('Struk tes dikirim ke printer');
    }
  }

  Future<void> _createBackup({required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (share) {
        await BackupService.instance.shareBackup();
      } else {
        final file = await BackupService.instance.createBackupFile(
          targetDir: _backupFolder,
        );
        _snack('Backup disimpan: ${file.path}');
      }
      final last = await BackupService.instance.getLastBackupTime();
      if (mounted) setState(() => _lastBackup = last);
    } catch (e, st) {
      await AppLogger.instance.logError('Integrations.backup', e, st);
      _snack('Gagal membuat backup lokal', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Memilih berkas backup. Hasil `pickFiles` berbeda antar versi file_picker
  /// (v11: objek hasil dengan `.files`, v12+: daftar berkas), jadi dibaca secara dinamis.
  Future<String?> _pickBackupPath() async {
    final dynamic result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'kastok'],
    );
    if (result == null) return null;
    final dynamic files = result is List ? result : result.files;
    if (files == null || files.isEmpty) return null;
    final dynamic path = files.first.path;
    return path is String ? path : null;
  }

  Future<void> _restoreBackup() async {
    if (_busy) return;
    final path = await _pickBackupPath();
    if (path == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Pulihkan data dari backup?'),
        content: const Text(
          'Seluruh produk, kategori, transaksi, pengeluaran, catatan, dan profil saat ini '
          'akan diganti dengan isi berkas backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      final decoded = await BackupService.instance.restoreFromFile(path);
      _snack('Data dipulihkan (dari versi ${decoded.appVersion})');
    } catch (e, st) {
      await AppLogger.instance.logError('Integrations.restore', e, st);
      _snack('Berkas backup tidak valid atau rusak', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickBackupFolder() async {
    // pickDirectory menggantikan getDirectoryPath; hasilnya dibaca dinamis
    // (teks path atau objek yang punya `.path`) agar tahan beda versi.
    final dynamic picked = await FilePicker.pickDirectory();
    final String? folder = picked == null
        ? null
        : (picked is String ? picked : picked.path as String?);
    if (folder == null) return;
    await BackupService.instance.setBackupFolder(folder);
    if (!mounted) return;
    setState(() => _backupFolder = folder);
    _snack('Folder backup otomatis diperbarui');
  }

  Future<void> _setSchedule(BackupSchedule schedule) async {
    await BackupService.instance.setSchedule(schedule);
    if (!mounted) return;
    setState(() => _schedule = schedule);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOn(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Integrasi Lokal',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _CardSection(
              title: 'Printer Thermal Bluetooth (58 mm)',
              subtitle:
                  'Hubungkan printer Bluetooth yang sudah dipasangkan di perangkat untuk mencetak struk.',
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.print_rounded, color: AppColors.orange),
                  title: Text(
                    _printer?.name ?? 'Belum ada printer dipilih',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    _printer?.mac ?? 'Ketuk Pilih Printer untuk mencari perangkat',
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _busy ? null : _pickPrinter,
                      icon: const Icon(Icons.bluetooth_searching_rounded, size: 18),
                      label: const Text('Pilih Printer'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy || _printer == null ? null : _testPrint,
                      icon: const Icon(Icons.receipt_long_rounded, size: 18),
                      label: const Text('Tes Cetak'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _CardSection(
              title: 'Backup & Pulihkan Data Lokal',
              subtitle:
                  'Simpan seluruh database dan foto ke berkas ZIP lokal agar aman saat ganti perangkat.',
              children: [
                if (_lastBackup != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Backup terakhir: ${fullDateTime(_lastBackup!)}',
                      style: TextStyle(fontSize: 12.5, color: muted),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _createBackup(share: true),
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: const Text('Bagikan Backup'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _createBackup(share: false),
                      icon: const Icon(Icons.save_alt_rounded, size: 18),
                      label: const Text('Simpan Lokal'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _restoreBackup,
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Pulihkan'),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  'Backup Otomatis Berkala',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 8),
                SegmentedButton<BackupSchedule>(
                  segments: [
                    for (final s in BackupSchedule.values)
                      ButtonSegment(value: s, label: Text(s.label)),
                  ],
                  selected: {_schedule},
                  onSelectionChanged: (val) => _setSchedule(val.first),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.folder_outlined),
                  title: const Text(
                    'Folder Backup',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    _backupFolder ?? 'Folder internal aplikasi (default)',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: TextButton(
                    onPressed: _busy ? null : _pickBackupFolder,
                    child: const Text('Pilih'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSection extends StatelessWidget {
  const _CardSection({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineOn(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.mutedOn(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
