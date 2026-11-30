import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import 'app_sheet.dart';
import 'image_pick_box.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  Future<void> _addCategory(BuildContext context) async {
    final controller = TextEditingController();
    String? photo;

    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Kategori baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama kategori'),
                ),
                const SizedBox(height: 12),
                ImagePickBox(
                  path: photo,
                  circle: true,
                  label: 'Tambah foto kategori',
                  onChanged: (value) => setDialogState(() => photo = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
    if (name != null && name.isNotEmpty) {
      await AppState.instance.addCategory(name, imagePath: photo);
    }
    controller.dispose();
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Produk, kategori, transaksi, pengeluaran, profil, dan pengaturan akan dikosongkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: ButtonStyle(
              backgroundColor: const WidgetStatePropertyAll(AppColors.danger),
              foregroundColor: const WidgetStatePropertyAll(Colors.white),
              textStyle: const WidgetStatePropertyAll(
                TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AppState.instance.resetAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua data berhasil dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Pengaturan',
      subtitle: 'Tema dan kategori produk',
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Tema', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_rounded),
                    label: Text('Terang'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded),
                    label: Text('Gelap'),
                  ),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (value) => state.setThemeMode(value.first),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Kategori Produk',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _addCategory(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              if (state.categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Belum ada kategori',
                    style: TextStyle(color: AppColors.mutedOn(context)),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in state.categories)
                      InputChip(
                        label: Text(category),
                        deleteIcon: const Icon(Icons.close_rounded, size: 18),
                        onDeleted: () => state.deleteCategory(category),
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: const ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(AppColors.danger),
                  foregroundColor: WidgetStatePropertyAll(Colors.white),
                  minimumSize: WidgetStatePropertyAll(Size.fromHeight(54)),
                  shape: WidgetStatePropertyAll(StadiumBorder()),
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                onPressed: () => _confirmReset(context),
                icon: const Icon(Icons.delete_forever_rounded),
                label: const Text('Hapus Semua Data'),
              ),
            ],
          );
        },
      ),
    );
  }
}
