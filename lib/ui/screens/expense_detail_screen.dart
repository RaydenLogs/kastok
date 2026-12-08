import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/expense.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import '../widgets/app_sheet.dart';
import '../widgets/expense_sheet.dart';
import '../widgets/note_dates.dart';
import '../widgets/report_tiles.dart';

/// Halaman detail catatan pengeluaran. Datanya sama dengan Catatan Pengeluaran di Laporan.
class ExpenseDetailScreen extends StatefulWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});

  final int expenseId;

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  // Data terakhir yang terlihat, dipakai saat animasi keluar setelah dihapus.
  Expense? _last;

  void _togglePin(Expense expense) {
    AppState.instance.updateExpense(expense.copyWith(pinned: !expense.pinned));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            expense.pinned ? 'Sematan dilepas' : 'Catatan disematkan',
          ),
        ),
      );
  }

  Future<void> _edit(Expense expense) async {
    final saved = await showAppSheet<bool>(
      context,
      (_) => ExpenseSheet(expense: expense),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Pengeluaran diperbarui')));
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus catatan pengeluaran?'),
        content: const Text(
          'Catatan ini juga hilang dari Laporan dan menambah kembali selisih omset - pengeluaran.',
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
    AppState.instance.deleteExpense(widget.expenseId);
    Navigator.pop(context);
    showSnack('Catatan pengeluaran dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final found = AppState.instance.expenses.where(
          (e) => e.id == widget.expenseId,
        );
        final expense = found.isEmpty ? _last : found.first;
        if (expense == null) {
          return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
        }
        _last = expense;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Detail Pengeluaran',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                tooltip: expense.pinned ? 'Lepas sematan' : 'Sematkan',
                icon: Icon(
                  expense.pinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: expense.pinned ? AppColors.orange : null,
                ),
                onPressed: () => _togglePin(expense),
              ),
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _edit(expense),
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Catatan pengeluaran',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  expense.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textOn(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(expense.amount),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOn(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outlineOn(context)),
                  ),
                  child: Column(
                    children: [
                      DetailRow('Kategori', expense.category),
                      DetailRow(
                        'Deskripsi',
                        expense.note.isEmpty ? '-' : expense.note,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                NoteDates(
                  createdAt: expense.time,
                  updatedAt: expense.lastEdited,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
