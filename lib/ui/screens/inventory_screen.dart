import 'package:flutter/material.dart';

import '../actions.dart';
import '../app_state.dart';
import '../dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/app_sheet.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/stock_tile.dart';
import '../widgets/stock_adjust_sheet.dart';
import 'cashier_screen.dart' show FilterButton;

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  static const _sortOptions = [
    ProductSort.stockAsc,
    ProductSort.stockDesc,
    ProductSort.nameAsc,
    ProductSort.priceAsc,
    ProductSort.priceDesc,
  ];

  // Bawaan: stok tersedikit paling atas
  ProductFilter _filter = const ProductFilter(sort: ProductSort.stockAsc);
  String _query = '';

  Future<void> _openFilter() async {
    final r = await showAppSheet<ProductFilter>(
      context,
      (_) => FilterSheet(initial: _filter, sortOptions: _sortOptions),
    );
    if (r != null) setState(() => _filter = r);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final items = _filter.apply(s.products, query: _query);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FloatingActionButton.extended(
                heroTag: 'fab-reduce',
                onPressed: () => openAdjustStock(StockMode.reduce),
                backgroundColor: AppColors.yolk,
                foregroundColor: AppColors.text,
                icon: const Icon(Icons.remove_rounded),
                label: const Text(
                  'Kurangi Stok',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              FloatingActionButton.extended(
                heroTag: 'fab-add',
                onPressed: openAddChooser,
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'Tambah Produk',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: AppHeader(
                  title: 'Stok Barang',
                  subtitle: '${s.products.length} produk terdaftar',
                  // Ringkasan total produk per kategori (paling atas)
                  child: _CategorySummary(
                    products: s.products,
                    categories: s.categories,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: 'Cari produk',
                            hintStyle: TextStyle(
                              color: AppColors.mutedOn(context),
                            ),
                            fillColor: AppColors.fieldOn(context),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: AppColors.mutedOn(context),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(
                                color: AppColors.outline,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(
                                color: AppColors.outline,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilterButton(
                        active: _filter.isCustom,
                        onTap: _openFilter,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 10),
                  child: Text(
                    'Urut: ${sortLabel(_filter.sort)} • ${items.length} produk',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.mutedOn(context),
                    ),
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'Produk tidak ditemukan',
                        style: TextStyle(color: AppColors.mutedOn(context)),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  // Ruang bawah untuk dua FAB
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 170),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final p = items[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: StockTile(
                          product: p,
                          onRestock: () => s.adjustStock(p.id, 10),
                          onTap: () => openProductForm(product: p),
                        ),
                      );
                    }, childCount: items.length),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// Total produk + jumlah per kategori
class _CategorySummary extends StatelessWidget {
  const _CategorySummary({required this.products, required this.categories});

  final List<Product> products;
  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    final low = products.where((p) => p.isLow && !p.isOut).length;
    final out = products.where((p) => p.isOut).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33B8480A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Produk',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedOn(context),
                      ),
                    ),
                    Text(
                      '${products.length}',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: AppColors.orangeDeep,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              if (low + out > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$low menipis • $out habis',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < categories.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _CategoryTile(
                    category: categories[i],
                    count: products
                        .where((p) => p.category == categories[i])
                        .length,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.count});

  final String category;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.yolkSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(categoryIcon(category), color: AppColors.orange),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          Text(
            category,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
