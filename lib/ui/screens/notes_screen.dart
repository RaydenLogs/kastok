import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_filter.dart';
import '../../core/utils/formatters.dart';
import '../../models/note.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import '../widgets/app_header.dart';
import '../widgets/app_sheet.dart';
import '../widgets/pill_chip.dart';
import 'expense_detail_screen.dart';
import 'note_detail_screen.dart';
import 'note_edit_screen.dart';

/// Filter jenis kartu di halaman Catatan.
enum _TypeFilter { all, note, expense }

/// Tab Catatan: grid catatan biasa dan catatan pengeluaran (sumber data sama dengan Laporan).
/// Mendukung pencarian, filter jenis, dan sematan (pin) di bagian atas.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  _TypeFilter _type = _TypeFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    final choice = await showAppSheet<String>(
      context,
      (_) => const _AddChooserSheet(),
    );
    if (!mounted) return;
    if (choice == 'note') {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const NoteEditScreen()),
      );
    } else if (choice == 'expense') {
      openExpenseSheet();
    }
  }

  bool _matches(NoteEntry entry) {
    if (_type == _TypeFilter.note && entry.kind != NoteKind.note) return false;
    if (_type == _TypeFilter.expense && entry.kind != NoteKind.expense) {
      return false;
    }
    return matchesQuery(_query, [entry.title, entry.snippet]);
  }

  SliverPadding _grid(List<NoteEntry> entries, int columns, double extent) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: extent,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => NoteCard(entry: entries[index], columns: columns),
          childCount: entries.length,
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, {IconData? icon}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 20, 0),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: AppColors.orange),
              const SizedBox(width: 6),
            ],
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.mutedOn(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: _addNote,
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.onAccent,
        tooltip: 'Tambah catatan',
        child: const Icon(Icons.add_rounded),
      ),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final all = state.noteEntries;
          final entries = all.where(_matches).toList();
          final pinned = entries.where((e) => e.pinned).toList();
          final others = entries.where((e) => !e.pinned).toList();
          final columns = state.notesColumns;
          final extent = switch (columns) {
            2 => 178.0,
            3 => 196.0,
            _ => 214.0,
          };
          final filtering = _query.isNotEmpty || _type != _TypeFilter.all;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: AppHeader(
                  title: 'Catatan',
                  subtitle:
                      '${state.notes.length} catatan • ${state.expenses.length} pengeluaran',
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau isi catatan',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.mutedOn(context),
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final entry in const {
                          _TypeFilter.all: 'Semua',
                          _TypeFilter.note: 'Catatan biasa',
                          _TypeFilter.expense: 'Pengeluaran',
                        }.entries) ...[
                          PillChip(
                            label: entry.value,
                            selected: _type == entry.key,
                            onTap: () => setState(() => _type = entry.key),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          filtering
                              ? '${entries.length} dari ${all.length} kartu'
                              : 'Kolom',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.mutedOn(context),
                          ),
                        ),
                      ),
                      if (!filtering) ...[
                        SegmentedButton<int>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          segments: const [
                            ButtonSegment(value: 2, label: Text('2')),
                            ButtonSegment(value: 3, label: Text('3')),
                            ButtonSegment(value: 4, label: Text('4')),
                          ],
                          selected: {columns},
                          onSelectionChanged: (value) =>
                              state.setNotesColumns(value.first),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (entries.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        all.isEmpty
                            ? 'Belum ada catatan. Ketuk + untuk menambah.'
                            : 'Tidak ada catatan yang cocok.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedOn(context)),
                      ),
                    ),
                  ),
                )
              else ...[
                if (pinned.isNotEmpty) ...[
                  _sectionLabel('Disematkan', icon: Icons.push_pin_rounded),
                  _grid(pinned, columns, extent),
                ],
                if (others.isNotEmpty) ...[
                  if (pinned.isNotEmpty) _sectionLabel('Lainnya'),
                  _grid(others, columns, extent),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 90)),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Kartu catatan: judul, isi singkat, serta tanggal dibuat dan terakhir diedit.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.entry, required this.columns});

  final NoteEntry entry;
  final int columns;

  void _open(BuildContext context) {
    final page = entry.kind == NoteKind.note
        ? NoteDetailScreen(noteId: entry.id)
        : ExpenseDetailScreen(expenseId: entry.id);
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  void _togglePin() {
    final pinned = AppState.instance.togglePin(entry);
    showSnack(pinned ? 'Catatan disematkan' : 'Sematan dilepas');
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = entry.kind == NoteKind.expense;
    final titleSize = switch (columns) { 2 => 14.5, 3 => 12.5, _ => 11.5 };
    final bodySize = switch (columns) { 2 => 12.5, 3 => 11.0, _ => 10.0 };
    final dateSize = switch (columns) { 2 => 10.5, 3 => 9.5, _ => 9.0 };
    final withTime = columns == 2;
    final muted = AppColors.mutedOn(context);
    final text = AppColors.textOn(context);

    Widget dateLine(String label, DateTime time) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        '$label ${shortDate(time, withTime: withTime)}',
        style: TextStyle(fontSize: dateSize, color: muted),
      ),
    );

    final card = Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExpense
              ? AppColors.danger.withValues(alpha: 0.35)
              : AppColors.outlineOn(context),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _open(context),
          onLongPress: () => _togglePin(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              columns == 4 ? 8 : 12,
              10,
              columns == 4 ? 8 : 12,
              8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isExpense
                          ? Icons.receipt_long_rounded
                          : Icons.sticky_note_2_rounded,
                      size: columns == 4 ? 14 : 16,
                      color: isExpense ? AppColors.danger : AppColors.orange,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: columns < 4
                          ? Text(
                              isExpense ? 'Pengeluaran' : 'Catatan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: dateSize,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (entry.pinned)
                      Icon(
                        Icons.push_pin_rounded,
                        size: columns == 4 ? 13 : 15,
                        color: AppColors.orange,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.title.isEmpty ? 'Tanpa judul' : entry.title,
                  maxLines: columns == 4 ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w800,
                    color: text,
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: ClipRect(
                    child: Text(
                      entry.snippet,
                      overflow: TextOverflow.fade,
                      style: TextStyle(
                        fontSize: bodySize,
                        height: 1.3,
                        color: muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                dateLine('Dibuat', entry.createdAt),
                dateLine('Diedit', entry.updatedAt),
              ],
            ),
          ),
        ),
      ),
    );

    // Batasi pembesaran huruf sistem agar kartu berukuran tetap tidak overflow.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
      ),
      child: card,
    );
  }
}

/// Pilihan jenis catatan yang akan dibuat.
class _AddChooserSheet extends StatelessWidget {
  const _AddChooserSheet();

  @override
  Widget build(BuildContext context) {
    Widget option({
      required IconData icon,
      required String title,
      required String subtitle,
      required String value,
      Color? color,
    }) {
      final accent = color ?? AppColors.orange;
      return ListTile(
        onTap: () => Navigator.pop(context, value),
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: accent),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textOn(context),
          ),
        ),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: AppColors.mutedOn(context),
        ),
      );
    }

    return AppSheet(
      title: 'Tambah Catatan',
      subtitle: 'Pilih jenis catatan',
      child: Column(
        children: [
          option(
            icon: Icons.sticky_note_2_rounded,
            title: 'Catatan baru',
            subtitle: 'Catatan biasa dengan judul dan isi',
            value: 'note',
          ),
          option(
            icon: Icons.receipt_long_rounded,
            title: 'Catatan pengeluaran',
            subtitle: 'Biaya bahan, operasional, gaji, dan lainnya',
            value: 'expense',
            color: AppColors.danger,
          ),
        ],
      ),
    );
  }
}
