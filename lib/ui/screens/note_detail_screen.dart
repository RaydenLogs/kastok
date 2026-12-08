import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/note.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import '../widgets/note_dates.dart';
import 'note_edit_screen.dart';

/// Halaman detail catatan biasa: isi lengkap, tanggal dibuat dan terakhir diedit.
class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key, required this.noteId});

  final int noteId;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  // Catatan terakhir yang terlihat; ditampilkan saat animasi keluar setelah dihapus
  // supaya halaman tidak sempat berkedip kosong.
  Note? _last;

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: const Text(
          'Catatan ini akan dihapus dan tidak bisa dikembalikan.',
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
    if (confirmed != true || !mounted) return;
    AppState.instance.deleteNote(widget.noteId);
    Navigator.pop(context);
    showSnack('Catatan dihapus');
  }

  void _togglePin(Note note) {
    AppState.instance.updateNote(note.copyWith(pinned: !note.pinned));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(note.pinned ? 'Sematan dilepas' : 'Catatan disematkan'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final found = AppState.instance.notes.where(
          (n) => n.id == widget.noteId,
        );
        final note = found.isEmpty ? _last : found.first;
        if (note == null) {
          return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
        }
        _last = note;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Detail Catatan',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                tooltip: note.pinned ? 'Lepas sematan' : 'Sematkan',
                icon: Icon(
                  note.pinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: note.pinned ? AppColors.orange : null,
                ),
                onPressed: () => _togglePin(note),
              ),
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => NoteEditScreen(note: note),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _delete,
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                Text(
                  note.title.isEmpty ? 'Tanpa judul' : note.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textOn(context),
                  ),
                ),
                const SizedBox(height: 14),
                NoteDates(createdAt: note.createdAt, updatedAt: note.updatedAt),
                const SizedBox(height: 18),
                SelectableText(
                  note.content.isEmpty ? '-' : note.content,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.textOn(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
