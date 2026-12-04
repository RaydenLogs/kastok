import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../widgets/image_pick_box.dart';
import '../widgets/safe_file_image.dart';

/// Halaman detail kategori: ubah nama, foto, deskripsi, dan lihat produk di dalamnya.
class CategoryDetailScreen extends StatefulWidget {
  const CategoryDetailScreen({super.key, required this.categoryName});

  final String categoryName;

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  AppState get _state => AppState.instance;

  late String _current = widget.categoryName; // Nama tersimpan saat ini
  late final _nameCtrl = TextEditingController(text: _current);
  late final _descCtrl = TextEditingController(
    text: _state.categoryDescriptions[_current] ?? '',
  );
  late String? _photoPath = _state.categoryImages[_current];
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    // Pakai nama baru lebih dulu agar daftar produk tidak sempat kosong saat menyimpan.
    final previous = _current;
    final wanted = _nameCtrl.text.trim();
    setState(() {
      _saving = true;
      if (wanted.isNotEmpty) _current = wanted;
    });

    final error = await _state.updateCategory(
      previous,
      newName: _nameCtrl.text,
      imagePath: _photoPath,
      description: _descCtrl.text,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _saving = false;
        _current = previous; // Gagal: kembali ke nama lama
        _error = error;
      });
      return;
    }
    setState(() {
      _saving = false;
      _error = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Kategori diperbarui')));
  }

  Future<void> _delete() async {
    final count = _state.productCountOf(_current);
    if (count > 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Kategori masih punya $count produk. Pindahkan produknya dulu',
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Hapus kategori "$_current"?'),
        content: const Text('Kategori ini akan dihapus.'),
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
    if (confirmed != true) return;
    final deleted = await _state.deleteCategory(_current);
    if (deleted && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Kategori',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            ImagePickBox(
              path: _photoPath,
              circle: true,
              label: 'Foto kategori',
              onChanged: (value) => setState(() => _photoPath = value),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Nama kategori',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi kategori',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Simpan Perubahan'),
            ),
            const SizedBox(height: 28),
            ListenableBuilder(
              listenable: _state,
              builder: (context, _) => _ProductSection(
                products: _state.products
                    .where((p) => p.category == _current)
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Hapus kategori'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductSection extends StatelessWidget {
  const _ProductSection({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Produk di kategori ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOn(context),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${products.length} produk',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orangeDeep,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (products.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'Belum ada produk di kategori ini',
                style: TextStyle(color: AppColors.mutedOn(context)),
              ),
            ),
          )
        else
          for (final product in products)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceOn(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.outlineOn(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.orangeSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SafeFileImage(
                      path: product.imagePath,
                      fallback: Icon(product.icon, color: AppColors.orange),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textOn(context),
                          ),
                        ),
                        Text(
                          'Stok ${product.stock}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: product.isOut
                                ? AppColors.danger
                                : AppColors.mutedOn(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    rupiah(product.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.orangeDeep,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
