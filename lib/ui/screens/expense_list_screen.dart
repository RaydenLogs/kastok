import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../widgets/report_tiles.dart';

/// Daftar lengkap catatan pengeluaran; ketuk kartu untuk melihat detailnya.
class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Catatan Pengeluaran',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final items = AppState.instance.expenses;
          if (items.isEmpty) {
            return Center(
              child: Text(
                'Belum ada catatan',
                style: TextStyle(color: AppColors.mutedOn(context)),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            itemCount: items.length + 1,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  '${items.length} catatan',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedOn(context),
                  ),
                );
              }
              final item = items[index - 1];
              return ExpenseTile(expense: item);
            },
          );
        },
      ),
    );
  }
}
