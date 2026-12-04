import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import 'app_sheet.dart';
import 'category_sheet.dart';
import 'menu_row.dart';

/// Bottom sheet pengaturan: menu akun, integrasi, tema, kategori, dan hapus data.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  void _soon(BuildContext context) {
    Navigator.pop(context);
    showSnack('Segera hadir');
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
              minimumSize: WidgetStatePropertyAll(Size(96, 48)),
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
      subtitle: 'Akun, toko, dan preferensi aplikasi',
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Menu yang dipindahkan dari profil (Edit Profil tetap ada di profil juga)
              MenuRow(
                icon: Icons.edit_rounded,
                label: 'Edit Profil',
                onTap: () {
                  Navigator.pop(context);
                  openEditProfile();
                },
              ),
              MenuRow(
                icon: Icons.storefront_rounded,
                label: 'Pengaturan Toko',
                onTap: () => _soon(context),
              ),
              MenuRow(
                icon: Icons.lock_outline_rounded,
                label: 'Ganti PIN',
                onTap: () => _soon(context),
              ),
              MenuRow(
                icon: Icons.extension_rounded,
                label: 'Integrasi',
                onTap: () => _soon(context),
              ),
              MenuRow(
                icon: Icons.palette_rounded,
                label: 'Tema',
                value: state.themeMode == ThemeMode.dark ? 'Gelap' : 'Terang',
                onTap: () => showAppSheet<void>(
                  context,
                  (_) => const _ThemeSheet(),
                ),
              ),
              MenuRow(
                icon: Icons.category_rounded,
                label: 'Kategori Produk',
                value: '${state.categories.length}',
                onTap: () => showAppSheet<void>(
                  context,
                  (_) => const CategorySheet(),
                ),
              ),
              MenuRow(
                icon: Icons.help_outline_rounded,
                label: 'Bantuan',
                onTap: () => _soon(context),
              ),
              Divider(color: AppColors.outlineOn(context)),
              MenuRow(
                icon: Icons.delete_forever_rounded,
                label: 'Hapus Data',
                danger: true,
                onTap: () => _confirmReset(context),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bottom sheet kecil untuk memilih tema terang atau gelap.
class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Tema',
      subtitle: 'Pilih tampilan aplikasi',
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          return SegmentedButton<ThemeMode>(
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
          );
        },
      ),
    );
  }
}
