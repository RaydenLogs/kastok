import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import 'image_pick_box.dart';

/// Menampilkan pop up form kategori baru. Mengembalikan nama kategori yang dibuat, atau `null` jika dibatalkan.
Future<String?> showCategoryFormDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _CategoryFormDialog(),
  );
}

/// Dialog terpisah agar controller didispose aman setelah animasi dialog selesai.
class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog();

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _photoPath;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama kategori wajib diisi');
      return;
    }
    final exists = AppState.instance.categories.any(
      (c) => c.toLowerCase() == name.toLowerCase(),
    );
    if (exists) {
      setState(() => _error = 'Kategori sudah ada');
      return;
    }

    setState(() => _saving = true);
    final created = await AppState.instance.addCategory(
      name,
      imagePath: _photoPath,
      description: _descCtrl.text,
    );
    if (!mounted) return;
    if (created == null) {
      setState(() {
        _saving = false;
        _error = 'Gagal membuat kategori';
      });
      return;
    }
    Navigator.pop(context, created);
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
              controller: _nameCtrl,
              autofocus: true,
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
              minLines: 2,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi kategori',
              ),
            ),
            const SizedBox(height: 12),
            ImagePickBox(
              path: _photoPath,
              circle: true,
              label: 'Foto kategori',
              onChanged: (value) => setState(() => _photoPath = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Buat Kategori'),
        ),
      ],
    );
  }
}
