import 'package:flutter/material.dart';

import '../app_state.dart';
import '../dummy_data.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';

enum StockStatus { all, available, low, out }

enum ProductSort {
  defaultOrder,
  stockAsc,
  stockDesc,
  nameAsc,
  priceAsc,
  priceDesc,
}

const kMaxPrice = 30000; // batas atas slider = tanpa batas

const _statusLabel = {
  StockStatus.all: 'Semua',
  StockStatus.available: 'Tersedia',
  StockStatus.low: 'Menipis',
  StockStatus.out: 'Habis',
};

String sortLabel(ProductSort s) => switch (s) {
  ProductSort.defaultOrder => 'Bawaan',
  ProductSort.stockAsc => 'Stok tersedikit',
  ProductSort.stockDesc => 'Stok terbanyak',
  ProductSort.nameAsc => 'Nama A-Z',
  ProductSort.priceAsc => 'Harga termurah',
  ProductSort.priceDesc => 'Harga termahal',
};

// Filter produk dipakai di Kasir dan Stok
class ProductFilter {
  const ProductFilter({
    this.category = 'Semua',
    this.status = StockStatus.all,
    this.minPrice = 0,
    this.maxPrice = kMaxPrice,
    this.sort = ProductSort.defaultOrder,
  });

  final String category;
  final StockStatus status;
  final int minPrice;
  final int maxPrice;
  final ProductSort sort;

  bool get isCustom =>
      category != 'Semua' ||
      status != StockStatus.all ||
      minPrice > 0 ||
      maxPrice < kMaxPrice;

  ProductFilter copyWith({
    String? category,
    StockStatus? status,
    int? minPrice,
    int? maxPrice,
    ProductSort? sort,
  }) {
    return ProductFilter(
      category: category ?? this.category,
      status: status ?? this.status,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sort: sort ?? this.sort,
    );
  }

  List<Product> apply(List<Product> src, {String query = ''}) {
    final q = query.trim().toLowerCase();
    final out = src.where((p) {
      if (q.isNotEmpty && !p.name.toLowerCase().contains(q)) return false;
      if (category != 'Semua' && p.category != category) return false;
      if (p.price < minPrice) return false;
      if (maxPrice < kMaxPrice && p.price > maxPrice) return false;
      return switch (status) {
        StockStatus.all => true,
        StockStatus.available => !p.isOut,
        StockStatus.low => p.isLow && !p.isOut,
        StockStatus.out => p.isOut,
      };
    }).toList();

    switch (sort) {
      case ProductSort.defaultOrder:
        break;
      case ProductSort.stockAsc:
        out.sort((a, b) {
          final c = a.stock.compareTo(b.stock);
          return c != 0 ? c : a.name.compareTo(b.name);
        });
      case ProductSort.stockDesc:
        out.sort((a, b) => b.stock.compareTo(a.stock));
      case ProductSort.nameAsc:
        out.sort((a, b) => a.name.compareTo(b.name));
      case ProductSort.priceAsc:
        out.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        out.sort((a, b) => b.price.compareTo(a.price));
    }
    return out;
  }
}

// Form filter: kategori, stok, rentang harga, urutan
class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.initial,
    required this.sortOptions,
  });

  final ProductFilter initial;
  final List<ProductSort> sortOptions; // pertama = urutan bawaan

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late ProductFilter _f = widget.initial;

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(
      t,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textOn(context),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final maxText = _f.maxPrice >= kMaxPrice
        ? '${rupiah(kMaxPrice)}+'
        : rupiah(_f.maxPrice);

    return AppSheet(
      title: 'Filter Produk',
      subtitle: 'Atur tampilan daftar produk',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('Kategori'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ['Semua', ...AppState.instance.categories])
                PillChip(
                  label: c,
                  selected: _f.category == c,
                  onTap: () => setState(() => _f = _f.copyWith(category: c)),
                ),
            ],
          ),
          _label('Ketersediaan stok'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in StockStatus.values)
                PillChip(
                  label: _statusLabel[s]!,
                  selected: _f.status == s,
                  onTap: () => setState(() => _f = _f.copyWith(status: s)),
                ),
            ],
          ),
          _label('Rentang harga'),
          Text(
            '${rupiah(_f.minPrice)} - $maxText',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.orangeDeep,
            ),
          ),
          RangeSlider(
            values: RangeValues(_f.minPrice.toDouble(), _f.maxPrice.toDouble()),
            min: 0,
            max: kMaxPrice.toDouble(),
            divisions: kMaxPrice ~/ 1000,
            activeColor: AppColors.orange,
            inactiveColor: AppColors.orangeSoft,
            onChanged: (v) => setState(() {
              _f = _f.copyWith(
                minPrice: v.start.round(),
                maxPrice: v.end.round(),
              );
            }),
          ),
          _label('Urutkan'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in widget.sortOptions)
                PillChip(
                  label: sortLabel(s),
                  selected: _f.sort == s,
                  onTap: () => setState(() => _f = _f.copyWith(sort: s)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(
                    () => _f = ProductFilter(sort: widget.sortOptions.first),
                  ),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _f),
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
