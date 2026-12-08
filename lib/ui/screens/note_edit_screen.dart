import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/note.dart';
import '../../state/app_state.dart';

/// Formulir membuat atau mengubah catatan biasa. Mengembalikan `true` jika disimpan.
class NoteEditScreen extends StatefulWidget {
  const NoteEditScreen({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late final _titleCtrl = TextEditingController(text: widget.note?.title);
  late final _contentCtrl = TextEditingController(text: widget.note?.content);
  String? _error;

  /// True jika isian berbeda dari data awal (belum disimpan).
  bool get _dirty =>
      _titleCtrl.text != (widget.note?.title ?? '') ||
      _contentCtrl.text != (widget.note?.content ?? '');

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text('Perubahan yang belum disimpan akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Lanjut mengedit'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty && content.isEmpty) {
      setState(() => _error = 'Isi judul atau isi catatan terlebih dahulu');
      return;
    }

    final state = AppState.instance;
    final now = DateTime.now();
    final existing = widget.note;
    if (existing == null) {
      state.addNote(
        Note(
          id: state.nextNoteId(),
          title: title,
          content: content,
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else {
      state.updateNote(
        existing.copyWith(title: title, content: content, updatedAt: now),
      );
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty, // Tombol kembali menanyakan dulu jika ada perubahan
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.note == null ? 'Catatan Baru' : 'Edit Catatan',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            TextField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentCtrl,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              minLines: 10,
              maxLines: null,
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(
                labelText: 'Isi catatan',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD93025),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Simpan')),
          ],
        ),
      ),
      ),
    );
  }
}
