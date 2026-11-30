import 'package:flutter/material.dart';

import 'app_state.dart';
import 'dummy_data.dart';
import 'theme/app_theme.dart';
import 'widgets/app_sheet.dart';
import 'widgets/expense_sheet.dart';
import 'widgets/product_form_sheet.dart';
import 'widgets/profile_sheet.dart';
import 'widgets/stock_adjust_sheet.dart';
import 'widgets/settings_sheet.dart';

// Kunci shell + peluncur sheet global (dipakai header, sidebar, layar)
final shellScaffoldKey = GlobalKey<ScaffoldState>();
final tabIndex = ValueNotifier<int>(0);

BuildContext? get _ctx => shellScaffoldKey.currentContext;

// Bila shell belum terpasang (mis. saat transisi), aksi diabaikan alih-alih crash.
void _sheet(WidgetBuilder builder) {
  final ctx = _ctx;
  if (ctx == null) return;
  showAppSheet<void>(ctx, builder);
}

void openSidebar() => shellScaffoldKey.currentState?.openDrawer();
void closeSidebar() => shellScaffoldKey.currentState?.closeDrawer();

void showSnack(String msg, {bool error = false}) {
  final ctx = _ctx;
  if (ctx == null) return;
  ScaffoldMessenger.of(ctx)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? AppColors.danger : null,
      ),
    );
}

void openProfileSheet() => _sheet((_) => const ProfileSheet());
void openEditProfile() => _sheet((_) => const EditProfileSheet());
void openExpenseSheet() => _sheet((_) => const ExpenseSheet());
void openAdjustStock(StockMode mode) =>
    _sheet((_) => StockAdjustSheet(mode: mode));

void openProductForm({Product? product}) {
  _sheet(
    (_) => ProductFormSheet(
      product: product,
      onSave: (p) {
        AppState.instance.upsertProduct(p);
        showSnack(
          product == null ? '${p.name} ditambahkan' : 'Perubahan disimpan',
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

// Dua jalur: produk sudah ada (tambah stok) / produk baru (form + gambar)
void openAddChooser() {
  _sheet(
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

void openSettings() => _sheet((_) => const SettingsSheet());

Future<void> confirmLogout() async {
  final ctx = _ctx;
  if (ctx == null) return;
  final ok = await showDialog<bool>(
    context: ctx,
    builder: (ctx) => AlertDialog(
      title: const Text('Keluar dari akun?'),
      content: const Text('Anda perlu masuk lagi untuk memakai Kastok.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(
            'Keluar',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      ],
    ),
  );
  if (ok == true) showSnack('Berhasil keluar (demo UI)');
}
