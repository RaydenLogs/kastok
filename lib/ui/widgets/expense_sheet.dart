import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions.dart';
import '../app_state.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';

const kExpenseCategories = ['Bahan', 'Operasional', 'Gaji', 'Lainnya'];

IconData expenseIcon(String c) => switch (c) {
  'Bahan' => Icons.shopping_basket_rounded,
  'Operasional' => Icons.bolt_rounded,
  'Gaji' => Icons.badge_rounded,
  _ => Icons.receipt_long_rounded,
};

// Form catatan pengeluaran
class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({super.key});

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _category = kExpenseCategories.first;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_key.currentState!.validate()) return;
    AppState.instance.addExpense(
      Expense(
        id: DateTime.now().millisecondsSinceEpoch,
        title: _title.text.trim(),
        category: _category,
        amount: int.parse(_amount.text),
        time: DateTime.now(),
        note: _note.text.trim(),
      ),
    );
    Navigator.pop(context);
    showSnack('Pengeluaran dicatat');
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Catat Pengeluaran',
      subtitle: 'Biaya bahan, operasional, dan lainnya',
      child: Form(
        key: _key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Keperluan'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Keperluan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n < 1) ? 'Nominal wajib diisi' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in kExpenseCategories)
                  PillChip(
                    label: c,
                    icon: expenseIcon(c),
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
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
