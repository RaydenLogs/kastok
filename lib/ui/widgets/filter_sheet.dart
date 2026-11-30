import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';

const _statusLabels = {
  StockStatus.all: 'Semua',
  StockStatus.available: 'Tersedia',
  StockStatus.low: 'Menipis',
  StockStatus.out: 'Habis',
};

/// Bottom sheet untuk mengatur filter kategori, status stok, rentang harga, dan urutan produk.
class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.initial,
    required this.sortOptions,
  });

  final ProductFilter initial;
  final List<ProductSort> sortOptions;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late ProductFilter _filter = widget.initial;

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textOn(context),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final maxText = _filter.maxPrice >= kMaxPrice
        ? '${rupiah(kMaxPrice)}+'
        : rupiah(_filter.maxPrice);

    return AppSheet(
      title: 'Filter Produk',
      subtitle: 'Atur tampilan daftar produk',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionLabel('Kategori'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in ['Semua', ...AppState.instance.categories])
                PillChip(
                  label: category,
                  selected: _filter.category == category,
                  onTap: () => setState(
                    () => _filter = _filter.copyWith(category: category),
                  ),
                ),
            ],
          ),
          _sectionLabel('Ketersediaan stok'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in StockStatus.values)
                PillChip(
                  label: _statusLabels[status]!,
                  selected: _filter.status == status,
                  onTap: () => setState(
                    () => _filter = _filter.copyWith(status: status),
                  ),
                ),
            ],
          ),
          _sectionLabel('Rentang harga'),
          Text(
            '${rupiah(_filter.minPrice)} - $maxText',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.orangeDeep,
            ),
          ),
          RangeSlider(
            values: RangeValues(
              _filter.minPrice.toDouble(),
              _filter.maxPrice.toDouble(),
            ),
            min: 0,
            max: kMaxPrice.toDouble(),
            divisions: kMaxPrice ~/ 1000,
            activeColor: AppColors.orange,
            inactiveColor: AppColors.orangeSoft,
            onChanged: (values) => setState(() {
              _filter = _filter.copyWith(
                minPrice: values.start.round(),
                maxPrice: values.end.round(),
              );
            }),
          ),
          _sectionLabel('Urutkan'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sort in widget.sortOptions)
                PillChip(
                  label: sortLabel(sort),
                  selected: _filter.sort == sort,
                  onTap: () =>
                      setState(() => _filter = _filter.copyWith(sort: sort)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(
                    () => _filter = ProductFilter(sort: widget.sortOptions.first),
                  ),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _filter),
                  child: const Text('Terapkan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
