import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions.dart';
import '../app_state.dart';
import '../dummy_data.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/app_sheet.dart';
import '../widgets/checkout_sheet.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/product_card.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  static const _sortOptions = [
    ProductSort.defaultOrder,
    ProductSort.nameAsc,
    ProductSort.priceAsc,
    ProductSort.priceDesc,
  ];

  final Map<int, int> _cart = {}; // productId -> qty (state sementara UI)
  ProductFilter _filter = const ProductFilter();
  String _query = '';

  AppState get _s => AppState.instance;

  int get _count => _cart.values.fold(0, (a, b) => a + b);
  int get _total => _cart.entries.fold(0, (sum, e) {
    final p = _s.findProduct(e.key);
    return p == null ? sum : sum + p.price * e.value;
  });

  void _add(Product p) {
    if (p.isOut) {
      showSnack('Stok Habis', error: true);
      return;
    }
    final qty = _cart[p.id] ?? 0;
    if (qty >= p.stock) {
      showSnack('Jumlah melebihi stok ${p.name}', error: true);
      return;
    }
    setState(() => _cart[p.id] = qty + 1);
  }

  void _remove(Product p) {
    final qty = _cart[p.id] ?? 0;
    setState(() {
      if (qty <= 1) {
        _cart.remove(p.id);
      } else {
        _cart[p.id] = qty - 1;
      }
    });
  }

  // Isi jumlah manual dengan mengetuk angka di stepper
  Future<void> _editQty(Product p) async {
    final ctrl = TextEditingController(text: '${_cart[p.id] ?? 0}');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(p.name),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: 'Jumlah (maks ${p.stock})'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text) ?? 0),
            child: const Text('Atur'),
          ),
        ],
      ),
    );
    if (v == null || !mounted) {
      ctrl.dispose();
      return;
    }
    ctrl.dispose();
    if (v > p.stock) {
      showSnack('Maksimal ${p.stock} untuk ${p.name}', error: true);
    }
    final next = math.min(v, p.stock);
    setState(() {
      if (next <= 0) {
        _cart.remove(p.id);
      } else {
        _cart[p.id] = next;
      }
    });
  }

  Future<void> _openFilter() async {
    final r = await showAppSheet<ProductFilter>(
      context,
      (_) => FilterSheet(initial: _filter, sortOptions: _sortOptions),
    );
    if (r != null) setState(() => _filter = r);
  }

  void _openCheckout() {
    showAppSheet<void>(
      context,
      (_) => CheckoutSheet(
        cart: _cart,
        onChanged: () => setState(() {}),
        onPaid: (paid) {
          final id = _s.checkout(_cart, paid);
          if (id < 0) {
            showSnack('Produk di keranjang sudah tidak tersedia', error: true);
            return;
          }
          setState(_cart.clear);
          final trx = _s.transactions.firstWhere((item) => item.id == id);
          showSnack('${trx.code} berhasil');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _s,
      builder: (context, _) {
        // Buang produk yang sudah dihapus dari tab lain agar keranjang tidak
        // menunjuk id yang tidak ada lagi.
        _cart.removeWhere((id, _) => _s.findProduct(id) == null);
        final list = _filter.apply(_s.products, query: _query);

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: AppHeader(
                      title: 'Kastok',
                      subtitle: 'Kasir',
                      showAvatar: false,
                      child: Column(
                        children: [
                          _WelcomeCard(),
                          const SizedBox(height: 14),
                          _SearchRow(
                            filterActive: _filter.isCustom,
                            onChanged: (v) => setState(() => _query = v),
                            onFilter: _openFilter,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _CategoryRow(
                      selected: _filter.category,
                      onSelected: (c) => setState(
                        () => _filter = _filter.copyWith(category: c),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Menu Hari Ini',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textOn(context),
                              ),
                            ),
                          ),
                          Text(
                            '${list.length} produk',
                            style: TextStyle(color: AppColors.mutedOn(context)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (list.isEmpty)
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
                      // Ruang bawah agar tidak tertutup bar checkout
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.74,
                            ),
                        delegate: SliverChildBuilderDelegate((context, i) {
                          final p = list[i];
                          return ProductCard(
                            product: p,
                            qty: _cart[p.id] ?? 0,
                            onAdd: () => _add(p),
                            onRemove: () => _remove(p),
                            onEditQty: () => _editQty(p),
                          );
                        }, childCount: list.length),
                      ),
                    ),
                ],
              ),
              if (_cart.isNotEmpty)
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 16,
                  child: _CheckoutBar(
                    count: _count,
                    names: _cart.keys
                        .map((id) => _s.findProduct(id)?.name)
                        .whereType<String>()
                        .join(', '),
                    total: _total,
                    onTap: _openCheckout,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 11) return 'Selamat pagi,';
  if (h < 15) return 'Selamat siang,';
  if (h < 18) return 'Selamat sore,';
  return 'Selamat malam,';
}

// Kartu welcome: foto profil, omset hari ini, alamat toko
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final p = s.profile;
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
                  ProfileAvatar(radius: 26, onTap: openProfileSheet),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.mutedOn(context),
                          ),
                        ),
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOn(context),
                          ),
                        ),
                        Text(
                          '${p.role} • ${p.shop}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedOn(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.yolkSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Omset hari ini',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              rupiah(s.todayOmset),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppColors.orangeDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${s.todayTrx.length}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const Text(
                          'transaksi',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      p.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedOn(context),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.filterActive,
    required this.onChanged,
    required this.onFilter,
  });

  final bool filterActive;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'Cari produk',
              hintStyle: TextStyle(color: AppColors.mutedOn(context)),
              fillColor: AppColors.fieldOn(context),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.mutedOn(context),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        FilterButton(active: filterActive, onTap: onFilter),
      ],
    );
  }
}

// Tombol filter bulat (titik merah bila filter aktif)
class FilterButton extends StatelessWidget {
  const FilterButton({super.key, required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.surfaceOn(context),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const SizedBox(
              width: 50,
              height: 50,
              child: Icon(Icons.tune_rounded, color: AppColors.orange),
            ),
          ),
        ),
        if (active)
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final categories = <String>['Semua', ...state.categories];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final name in categories) ...[
              GestureDetector(
                onTap: () => onSelected(name),
                child: SizedBox(
                  width: 72,
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected == name ? null : AppColors.yolkSoft,
                          gradient: selected == name
                              ? AppColors.accentGradient
                              : null,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: name == 'Semua'
                            ? Icon(
                                Icons.filter_list,
                                size: 28,
                                color: selected == name
                                    ? Colors.white
                                    : AppColors.orange,
                              )
                            : _CategoryImage(
                                name: name,
                                path: state.categoryImages[name],
                                selected: selected == name,
                              ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: selected == name
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: AppColors.textOn(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryImage extends StatelessWidget {
  const _CategoryImage({
    required this.name,
    required this.path,
    required this.selected,
  });

  final String name;
  final String? path;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (path != null && path!.isNotEmpty) {
      return Image.file(
        File(path!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          categoryIcon(name),
          size: 28,
          color: selected ? Colors.white : AppColors.orange,
        ),
      );
    }
    return Icon(
      categoryIcon(name),
      size: 28,
      color: selected ? Colors.white : AppColors.orange,
    );
  }
}

// Bar melayang: ringkasan keranjang dan tombol keranjang
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.count,
    required this.names,
    required this.total,
    required this.onTap,
  });

  final int count;
  final String names;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.dark,
      elevation: 8,
      shadowColor: const Color(0x66000000),
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count item dipilih',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      names,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xB3FFFFFF),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                rupiah(total),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.accentGradient,
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
