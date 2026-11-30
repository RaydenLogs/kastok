import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import 'app_sheet.dart';
import 'image_pick_box.dart';
import 'pill_chip.dart';

/// Form tambah atau ubah produk lengkap dengan pemilihan gambar dan kategori.
class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({
    super.key,
    this.product,
    required this.onSave,
    this.onDelete,
  });

  final Product? product; // null berarti mode tambah produk baru
  final ValueChanged<Product> onSave;
  final VoidCallback? onDelete;

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.product?.name);
  late final _priceCtrl = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _stockCtrl = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  late final _minStockCtrl = TextEditingController(
    text: (widget.product?.minStock ?? 5).toString(),
  );
  final _newCategoryCtrl = TextEditingController();

  late String _category = _initialCategory();
  late String? _imagePath = widget.product?.imagePath;
  String? _categoryError;
  bool _isAddingCategory = false;

  bool get _isEdit => widget.product != null;

  String _initialCategory() {
    final cats = AppState.instance.categories;
    final existing = widget.product?.category;
    if (existing != null && cats.contains(existing)) return existing;
    return cats.isEmpty ? '' : cats.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _minStockCtrl.dispose();
    _newCategoryCtrl.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value, String label, {int min = 0}) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null) return '$label wajib diisi';
    if (parsed < min) return '$label minimal $min';
    return null;
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Nama wajib diisi';

    final duplicate = AppState.instance.products.any(
      (p) =>
          p.id != widget.product?.id &&
          p.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      return _isEdit
          ? 'Nama produk sudah dipakai produk lain'
          : 'Sudah ada. Pakai jalur "Produk Sudah Ada"';
    }
    return null;
  }

  void _submit() {
    final isFormValid = _formKey.currentState!.validate();
    if (_category.isEmpty) {
      setState(() => _categoryError = 'Pilih atau tambahkan kategori dahulu');
      return;
    }
    if (!isFormValid) return;

    final product = Product(
      id: widget.product?.id ?? AppState.instance.nextProductId(),
      name: _nameCtrl.text.trim(),
      price: int.parse(_priceCtrl.text),
      stock: int.parse(_stockCtrl.text),
      minStock: int.parse(_minStockCtrl.text),
      category: _category,
      icon: categoryIcon(_category),
      imagePath: _imagePath,
    );
    Navigator.pop(context);
    widget.onSave(product);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('${widget.product!.name} akan dihapus dari daftar.'),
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
    if (confirmed == true && mounted) {
      Navigator.pop(context);
      widget.onDelete?.call();
    }
  }

  Future<void> _addCategory() async {
    if (_isAddingCategory) return;
    final name = _newCategoryCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _categoryError = 'Nama kategori baru wajib diisi');
      return;
    }

    setState(() {
      _isAddingCategory = true;
      _categoryError = null;
    });

    final normalized = await AppState.instance.addCategory(name);
    if (!mounted) return;

    setState(() {
      _isAddingCategory = false;
      if (normalized != null) {
        _newCategoryCtrl.clear();
        _category = normalized;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final digitsOnly = [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(9),
    ];

    return AppSheet(
      title: _isEdit ? 'Ubah Produk' : 'Produk Baru',
      subtitle: _isEdit ? null : 'Daftarkan produk yang belum ada di stok',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePickBox(
              path: _imagePath,
              label: 'Tambah gambar produk',
              onChanged: (value) => setState(() => _imagePath = value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama produk'),
              validator: _validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              decoration: const InputDecoration(
                labelText: 'Harga',
                prefixText: 'Rp ',
              ),
              validator: (v) => _validateNumber(v, 'Harga', min: 1),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stockCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: digitsOnly,
                    decoration: const InputDecoration(labelText: 'Stok'),
                    validator: (v) => _validateNumber(v, 'Stok'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _minStockCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: digitsOnly,
                    decoration: const InputDecoration(
                      labelText: 'Stok minimum',
                    ),
                    validator: (v) => _validateNumber(v, 'Stok minimum'),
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
                    controller: _newCategoryCtrl,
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
                  onPressed: _isAddingCategory ? null : _addCategory,
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Tambah kategori',
                ),
              ],
            ),
            if (_categoryError != null) ...[
              const SizedBox(height: 6),
              Text(
                _categoryError!,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in AppState.instance.categories)
                  PillChip(
                    label: category,
                    icon: categoryIcon(category),
                    selected: _category == category,
                    onTap: () => setState(() {
                      _category = category;
                      _categoryError = null;
                    }),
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
