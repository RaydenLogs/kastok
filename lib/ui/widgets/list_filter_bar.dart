import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_filter.dart';
import '../../core/utils/formatters.dart';
import 'pill_chip.dart';

/// Kolom pencarian dan pilihan tanggal untuk daftar lengkap (pengeluaran dan transaksi).
class ListFilterBar extends StatelessWidget {
  const ListFilterBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.filter,
    required this.onQueryChanged,
    required this.onFilterChanged,
  });

  final TextEditingController controller;
  final String hint;
  final DateFilter filter;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<DateFilter> onFilterChanged;

  String _rangeLabel(DateTimeRange range) {
    final a = shortDate(range.start);
    final b = shortDate(range.end);
    return a == b ? a : '$a - $b';
  }

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: filter.range,
    );
    if (picked != null) {
      onFilterChanged(DateFilter(preset: DatePreset.custom, range: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, DatePreset preset) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PillChip(
        label: label,
        selected: filter.preset == preset,
        onTap: () => onFilterChanged(DateFilter(preset: preset)),
      ),
    );

    final range = filter.range;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.mutedOn(context),
              ),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        controller.clear();
                        onQueryChanged('');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              chip('Semua tanggal', DatePreset.all),
              chip('Hari ini', DatePreset.today),
              chip('7 hari', DatePreset.week),
              chip('Bulan ini', DatePreset.month),
              PillChip(
                label: (filter.preset == DatePreset.custom && range != null)
                    ? _rangeLabel(range)
                    : 'Pilih tanggal',
                icon: Icons.calendar_month_rounded,
                selected: filter.preset == DatePreset.custom,
                onTap: () => _pickRange(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
