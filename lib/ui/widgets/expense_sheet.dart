import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/formatters.dart';
import '../../models/expense.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';

/// Formulir pencatatan pengeluaran toko.
class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({super.key, this.expense});

  /// Jika diisi, formulir mengedit catatan ini; jika tidak, membuat catatan baru.
  final Expense? expense;

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.expense?.title,
  );
  late final _amountController = TextEditingController(
    text: widget.expense == null ? null : '${widget.expense!.amount}',
  );
  late final _noteController = TextEditingController(text: widget.expense?.note);
  late String _category = widget.expense?.category ?? kExpenseCategories.first;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final state = AppState.instance;
    final editing = widget.expense;
    if (editing != null) {
      state.updateExpense(
        editing.copyWith(
          title: _titleController.text.trim(),
          category: _category,
          amount: int.parse(_amountController.text),
          note: _noteController.text.trim(),
          updatedAt: DateTime.now(),
        ),
      );
      Navigator.pop(context, true); // Pemanggil yang menampilkan pesan
      return;
    }
    state.addExpense(
      Expense(
        id: state.nextExpenseId(),
        title: _titleController.text.trim(),
        category: _category,
        amount: int.parse(_amountController.text),
        time: DateTime.now(),
        note: _noteController.text.trim(),
      ),
    );
    Navigator.pop(context);
    showSnack('Pengeluaran dicatat');
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: widget.expense == null ? 'Catat Pengeluaran' : 'Edit Pengeluaran',
      subtitle: 'Biaya bahan, operasional, dan lainnya',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Keperluan'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Keperluan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
              ),
              validator: (value) {
                final amount = int.tryParse(value ?? '');
                return (amount == null || amount < 1)
                    ? 'Nominal wajib diisi'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in kExpenseCategories)
                  PillChip(
                    label: category,
                    icon: expenseIcon(category),
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            FilledButton(onPressed: _submit, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
