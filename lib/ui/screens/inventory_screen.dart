import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import '../widgets/app_header.dart';
import '../widgets/app_sheet.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/search_bar_row.dart';
import '../widgets/stock_tile.dart';

/// Halaman pengelolaan stok barang, filter stok menipis/habis, dan restock cepat.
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

  final _searchController = TextEditingController();
  ProductFilter _filter = const ProductFilter(sort: ProductSort.stockAsc);
  String _query = '';

  AppState get _state => AppState.instance;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onAppStateChanged);
  }

  @override
  void dispose() {
    _state.removeListener(_onAppStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onAppStateChanged() {
    if (!mounted) return;
    if (_filter.category != 'Semua' &&
        !_state.categories.contains(_filter.category)) {
      setState(() => _filter = _filter.copyWith(category: 'Semua'));
    }
  }

  Future<void> _openFilter() async {
    final selected = await showAppSheet<ProductFilter>(
      context,
      (_) => FilterSheet(initial: _filter, sortOptions: _sortOptions),
    );
    if (selected != null) setState(() => _filter = selected);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final items = _filter.apply(_state.products, query: _query);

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
                  subtitle: '${_state.products.length} produk terdaftar',
                  child: _CategorySummary(
                    products: _state.products,
                    categories: _state.categories,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                  child: SearchBarRow(
                    controller: _searchController,
                    outlined: true,
                    filterActive: _filter.isCustom,
                    onChanged: (value) => setState(() => _query = value),
                    onFilter: _openFilter,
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
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 170),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: StockTile(
                          product: product,
                          onRestock: () => _state.adjustStock(product.id, 10),
                          onTap: () => openProductForm(product: product),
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

/// Kartu ringkasan total produk, status menipis/habis, dan distribusi per kategori.
class _CategorySummary extends StatelessWidget {
  const _CategorySummary({
    required this.products,
    required this.categories,
  });

  final List<Product> products;
  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    final lowCount = products.where((p) => p.isLow && !p.isOut).length;
    final outCount = products.where((p) => p.isOut).length;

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
              if (lowCount + outCount > 0)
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
                        '$lowCount menipis • $outCount habis',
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
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < categories.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    _CategoryTile(
                      category: categories[i],
                      count: products
                          .where((p) => p.category == categories[i])
                          .length,
                    ),
                  ],
                ],
              ),
            ),
          ],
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
      width: 96,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
