import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../widgets/app_sheet.dart';
import '../widgets/expense_sheet.dart';
import '../widgets/product_form_sheet.dart';
import '../widgets/profile_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/stock_adjust_sheet.dart';

/// Kunci global Scaffold utama dan indeks tab aktif.
final shellScaffoldKey = GlobalKey<ScaffoldState>();
final tabIndex = ValueNotifier<int>(0);

BuildContext? get _shellContext => shellScaffoldKey.currentContext;

void _openSheet(WidgetBuilder builder) {
  final ctx = _shellContext;
  if (ctx == null) return;
  showAppSheet<void>(ctx, builder);
}

void openSidebar() => shellScaffoldKey.currentState?.openDrawer();
void closeSidebar() => shellScaffoldKey.currentState?.closeDrawer();

/// Menampilkan pesan singkat (SnackBar) di Scaffold utama dengan aman.
void showSnack(String message, {bool error = false}) {
  final ctx = _shellContext;
  if (ctx == null) return;
  ScaffoldMessenger.of(ctx)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.danger : null,
      ),
    );
}

void openProfileSheet() => _openSheet((_) => const ProfileSheet());
void openEditProfile() => _openSheet((_) => const EditProfileSheet());
void openExpenseSheet() => _openSheet((_) => const ExpenseSheet());
void openSettings() => _openSheet((_) => const SettingsSheet());

void openAdjustStock(StockMode mode) =>
    _openSheet((_) => StockAdjustSheet(mode: mode));

void openProductForm({Product? product}) {
  _openSheet(
    (_) => ProductFormSheet(
      product: product,
      onSave: (saved) {
        AppState.instance.upsertProduct(saved);
        showSnack(
          product == null ? '${saved.name} ditambahkan' : 'Perubahan disimpan',
        );
      },
      onDelete: product == null
          ? null
          : () {
              AppState.instance.deleteProduct(product.id);
              showSnack('${product.name} dihapus');
            },
    ),
  );
}

/// Membuka pilihan alur tambah produk: tambah stok produk lama atau daftarkan produk baru.
void openAddChooser() {
  _openSheet(
    (sheetCtx) => AddProductChooser(
      onExisting: () {
        Navigator.pop(sheetCtx);
        openAdjustStock(StockMode.add);
      },
      onNew: () {
        Navigator.pop(sheetCtx);
        openProductForm();
      },
    ),
  );
}

Future<void> confirmLogout() async {
  final ctx = _shellContext;
  if (ctx == null) return;
  final confirmed = await showDialog<bool>(
    context: ctx,
    builder: (dialogCtx) => AlertDialog(
      title: const Text('Keluar dari akun?'),
      content: const Text('Anda perlu masuk lagi untuk memakai Kastok.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, true),
          child: const Text(
            'Keluar',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      ],
    ),
  );
  if (confirmed == true) showSnack('Berhasil keluar (demo UI)');
}
