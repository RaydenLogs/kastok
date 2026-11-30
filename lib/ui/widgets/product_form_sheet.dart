import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../dummy_data.dart';
import '../theme/app_theme.dart';
import '../actions.dart';
import 'app_sheet.dart';
import 'image_pick_box.dart';
import 'pill_chip.dart';

// Form produk baru / ubah produk (dengan input gambar)
class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({
    super.key,
    this.product,
    required this.onSave,
    this.onDelete,
  });

  final Product? product; // null = produk baru
  final ValueChanged<Product> onSave;
  final VoidCallback? onDelete;

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  late final _minStock = TextEditingController(
    text: (widget.product?.minStock ?? 5).toString(),
  );
  late String _category =
      widget.product?.category ??
      (AppState.instance.categories.isEmpty
          ? ''
          : AppState.instance.categories.first);
  late String? _image = widget.product?.imagePath;

  final _newCategory = TextEditingController();

  bool get _isEdit => widget.product != null;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _minStock.dispose();
    _newCategory.dispose();
    super.dispose();
  }

  String? _number(String? v, String label, {int min = 0}) {
    final n = int.tryParse(v ?? '');
    if (n == null) return '$label wajib diisi';
    if (n < min) return '$label minimal $min';
    return null;
  }

  String? _validateName(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Nama wajib diisi';
    // Produk baru tidak boleh sama dengan yang sudah ada
    if (!_isEdit &&
        AppState.instance.products.any(
          (p) => p.name.toLowerCase() == t.toLowerCase(),
        )) {
      return 'Sudah ada. Pakai jalur "Produk Sudah Ada"';
    }
    return null;
  }

  void _submit() {
    if (!_key.currentState!.validate()) return;
    if (_category.isEmpty) {
      showSnack('Tambahkan kategori melalui Pengaturan', error: true);
      return;
    }
    final product = Product(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch,
      name: _name.text.trim(),
      price: int.parse(_price.text),
      stock: int.parse(_stock.text),
      minStock: int.parse(_minStock.text),
      category: _category,
      icon: categoryIcon(_category),
      imagePath: _image,
    );
    Navigator.pop(context);
    widget.onSave(product);
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('${widget.product!.name} akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.pop(context);
      widget.onDelete?.call();
    }
  }

  Future<void> _addCategory() async {
    final name = _newCategory.text.trim();
    if (name.isEmpty) {
      showSnack('Nama kategori wajib diisi', error: true);
      return;
    }

    final normalized = await AppState.instance.addCategory(name);
    if (!mounted || normalized == null) return;
    _newCategory.clear();
    setState(() => _category = normalized);
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return AppSheet(
      title: _isEdit ? 'Ubah Produk' : 'Produk Baru',
      subtitle: _isEdit ? null : 'Daftarkan produk yang belum ada di stok',
      child: Form(
        key: _key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePickBox(
              path: _image,
              label: 'Tambah gambar produk',
              onChanged: (v) => setState(() => _image = v),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama produk'),
              validator: _validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
              decoration: const InputDecoration(
                labelText: 'Harga',
                prefixText: 'Rp ',
              ),
              validator: (v) => _number(v, 'Harga', min: 1),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    decoration: const InputDecoration(labelText: 'Stok'),
                    validator: (v) => _number(v, 'Stok'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _minStock,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    decoration: const InputDecoration(
                      labelText: 'Stok minimum',
                    ),
                    validator: (v) => _number(v, 'Stok minimum'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Kategori',
              style: TextStyle(fontSize: 13, color: AppColors.mutedOn(context)),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _newCategory,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addCategory(),
                    decoration: const InputDecoration(
                      hintText: 'Kategori baru',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _addCategory,
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Tambah kategori',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in AppState.instance.categories)
                  PillChip(
                    label: c,
                    icon: categoryIcon(c),
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _submit,
              child: Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
            ),
            if (_isEdit)
              TextButton.icon(
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Hapus produk'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
