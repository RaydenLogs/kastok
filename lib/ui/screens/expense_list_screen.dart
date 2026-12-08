import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_filter.dart';

import '../../state/app_state.dart';
import '../widgets/list_filter_bar.dart';
import '../widgets/report_tiles.dart';

/// Daftar lengkap catatan pengeluaran: cari, filter tanggal, dan ketuk kartu untuk detail.
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  DateFilter _dateFilter = const DateFilter();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: ListFilterBar(
              controller: _searchCtrl,
              hint: 'Cari keperluan, kategori, atau catatan',
              filter: _dateFilter,
              onQueryChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
              onFilterChanged: (value) => setState(() => _dateFilter = value),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: AppState.instance,
              builder: (context, _) {
                final all = AppState.instance.expenses;
                final items = all.where((item) {
                  return _dateFilter.matches(item.time) &&
                      matchesQuery(_query, [
                        item.title,
                        item.category,
                        item.note,
                        '${item.amount}',
                      ]);
                }).toList();

                if (all.isEmpty) {
                  return _Empty('Belum ada catatan');
                }
                if (items.isEmpty) {
                  return const _Empty('Tidak ada yang cocok dengan pencarian atau tanggal');
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  itemCount: items.length + 1,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Text(
                        items.length == all.length
                            ? '${all.length} catatan'
                            : '${items.length} dari ${all.length} catatan',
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
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.mutedOn(context)),
        ),
      ),
    );
  }
}
