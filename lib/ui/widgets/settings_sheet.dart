import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import 'app_sheet.dart';
import 'image_pick_box.dart';

/// Bottom sheet pengaturan tema, kategori produk, dan reset data.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  Future<void> _addCategory(BuildContext context) async {
    final result = await showDialog<_NewCategoryInput>(
      context: context,
      builder: (_) => const _AddCategoryDialog(),
    );
    if (result != null && result.name.isNotEmpty) {
      await AppState.instance.addCategory(
        result.name,
        imagePath: result.imagePath,
      );
    }
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    String category,
  ) async {
    final usedCount = AppState.instance.products
        .where((p) => p.category == category)
        .length;

    if (usedCount == 0) {
      await AppState.instance.deleteCategory(category);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Hapus kategori "$category"?'),
        content: Text(
          'Kategori ini masih dipakai oleh $usedCount produk. '
          'Produk tersebut tetap tersimpan, namun tidak muncul di filter kategori ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AppState.instance.deleteCategory(category);
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Produk, kategori, transaksi, pengeluaran, profil, dan pengaturan akan dikosongkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: const ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(AppColors.danger),
              foregroundColor: WidgetStatePropertyAll(Colors.white),
              textStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AppState.instance.resetAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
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
                        onDeleted: () =>
                            _confirmDeleteCategory(context, category),
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              Divider(color: AppColors.outlineOn(context)),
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

class _NewCategoryInput {
  const _NewCategoryInput(this.name, this.imagePath);
  final String name;
  final String? imagePath;
}

/// Dialog terpisah agar TextEditingController didispose aman setelah animasi dialog selesai.
class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _controller = TextEditingController();
  String? _photoPath;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kategori baru'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama kategori'),
            ),
            const SizedBox(height: 12),
            ImagePickBox(
              path: _photoPath,
              circle: true,
              label: 'Tambah foto kategori',
              onChanged: (value) => setState(() => _photoPath = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _NewCategoryInput(_controller.text.trim(), _photoPath),
          ),
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}
