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
  bool _fabOpen = false; // Status speed dial FAB

  AppState get _state => AppState.instance;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onAppStateChanged);
    tabIndex.addListener(_closeFab);
  }

  @override
  void dispose() {
    _state.removeListener(_onAppStateChanged);
    tabIndex.removeListener(_closeFab);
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

  void _closeFab() {
    if (_fabOpen && mounted) setState(() => _fabOpen = false);
  }

  /// Menutup menu FAB lalu menjalankan aksinya.
  void _fabAction(VoidCallback action) {
    _closeFab();
    action();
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

        return PopScope(
          canPop: !_fabOpen, // Tombol back menutup menu FAB dulu
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _closeFab();
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: _SpeedDialFab(
              open: _fabOpen,
              onToggle: () => setState(() => _fabOpen = !_fabOpen),
              onAdd: () => _fabAction(openAddChooser),
              onReduce: () =>
                  _fabAction(() => openAdjustStock(StockMode.reduce)),
            ),
            body: Stack(
              children: [
                CustomScrollView(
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
                              style: TextStyle(
                                color: AppColors.mutedOn(context),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 170),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final product = items[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: StockTile(
                                product: product,
                                onRestock: () =>
                                    _state.adjustStock(product.id, 10),
                                onTap: () => openProductForm(product: product),
                              ),
                            );
                          }, childCount: items.length),
                        ),
                      ),
                  ],
                ),
                // Latar redup; ketuk di luar menu untuk menutup
                if (_fabOpen)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _closeFab,
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: 0.28),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// FAB tunggal tanpa teks; saat dibuka berubah jadi silang dan menampilkan dua aksi bulat di atasnya.
class _SpeedDialFab extends StatelessWidget {
  const _SpeedDialFab({
    required this.open,
    required this.onToggle,
    required this.onAdd,
    required this.onReduce,
  });

  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onAdd;
  final VoidCallback onReduce;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.bottomRight,
          child: open
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _MiniAction(
                      label: 'Menambah produk',
                      icon: Icons.add_rounded,
                      background: AppColors.orange,
                      foreground: Colors.white,
                      onTap: onAdd,
                    ),
                    const SizedBox(height: 14),
                    _MiniAction(
                      label: 'Kurangi stok',
                      icon: Icons.remove_rounded,
                      background: AppColors.yolk,
                      foreground: AppColors.text,
                      onTap: onReduce,
                    ),
                    const SizedBox(height: 16),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        FloatingActionButton(
          heroTag: null,
          onPressed: onToggle,
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) => RotationTransition(
              turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              open ? Icons.close_rounded : Icons.add_rounded,
              key: ValueKey(open),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol aksi bulat kecil dengan keterangan di sebelah kirinya.
class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: AppColors.surfaceOn(context),
          elevation: 3,
          shadowColor: Colors.black38,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOn(context),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Margin kanan 8 agar tombol kecil (40) sejajar tengah dengan FAB utama (56)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FloatingActionButton.small(
            heroTag: null,
            onPressed: onTap,
            backgroundColor: background,
            foregroundColor: foreground,
            child: Icon(icon),
          ),
        ),
      ],
    );
  }
}

/// Kartu ringkasan total produk, status menipis/habis, dan distribusi per kategori.
class _CategorySummary extends StatelessWidget {
  const _CategorySummary({required this.products, required this.categories});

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
