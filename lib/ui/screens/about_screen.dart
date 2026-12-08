import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_info.dart';
import '../../core/services/app_logger.dart';
import '../../core/theme/app_theme.dart';

/// Halaman Tentang aplikasi, lisensi open source, dan penampil log error lokal.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _logs = '';
  bool _loadingLogs = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final text = await AppLogger.instance.readLogs();
    if (!mounted) return;
    setState(() {
      _logs = text;
      _loadingLogs = false;
    });
  }

  Future<void> _shareLogs() async {
    final path = await AppLogger.instance.getLogFilePath();
    if (path != null) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: 'text/plain')],
          subject: 'Log Error Kastok v$kAppVersion',
        ),
      );
      return;
    }
    if (_logs.isNotEmpty) {
      await SharePlus.instance.share(
        ShareParams(text: _logs, subject: 'Log Error Kastok v$kAppVersion'),
      );
    }
  }

  Future<void> _clearLogs() async {
    await AppLogger.instance.clearLogs();
    if (!mounted) return;
    setState(() => _logs = '');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Log error dibersihkan')));
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOn(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tentang Aplikasi',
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
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceOn(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.outlineOn(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.orangeSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.point_of_sale_rounded,
                          color: AppColors.orange,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kastok',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              'Versi $kAppVersion (build $kAppBuild)',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Aplikasi kasir dan manajemen stok offline untuk usaha kecil dan menengah. '
                    'Seluruh data transaksi, produk, catatan, dan backup disimpan lokal di perangkat.',
                    style: TextStyle(fontSize: 13.5, color: muted, height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Kastok',
                      applicationVersion: 'v$kAppVersion',
                    ),
                    icon: const Icon(Icons.description_outlined, size: 18),
                    label: const Text('Lisensi Open Source'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceOn(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.outlineOn(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Log Error Lokal',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (_logs.isNotEmpty) ...[
                        IconButton(
                          tooltip: 'Bagikan log',
                          onPressed: _shareLogs,
                          icon: const Icon(Icons.ios_share_rounded, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Hapus log',
                          onPressed: _clearLogs,
                          icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Catatan error teknis disimpan lokal untuk membantu tim pengembang memeriksa kendala.',
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                  const SizedBox(height: 12),
                  if (_loadingLogs)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_logs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Belum ada error yang tercatat.',
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                    )
                  else
                    Container(
                      constraints: const BoxConstraints(maxHeight: 260),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _logs,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
