import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../models/shop_profile.dart';
import '../../models/transaction.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import '../widgets/app_header.dart';
import '../widgets/app_sheet.dart';
import '../widgets/checkout_sheet.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/held_orders_sheet.dart';
import '../widgets/product_card.dart';
import '../widgets/safe_file_image.dart';
import '../widgets/search_bar_row.dart';
import 'receipt_screen.dart';

/// Halaman utama Kasir: katalog produk, keranjang belanja, dan pembayaran.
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

  final Map<int, int> _cart = {}; // productId -> qty
  final _searchController = TextEditingController();
  ProductFilter _filter = const ProductFilter();
  String _query = '';

  AppState get _state => AppState.instance;

  @override
  void initState() {
    super.initState();
    _restoreCartDraft();
    _state.addListener(_onAppStateChanged);
  }

  /// Memulihkan keranjang yang belum dibayar dari sesi sebelumnya.
  void _restoreCartDraft() {
    for (final entry in _state.cartDraft.entries) {
      final product = _state.findProduct(entry.key);
      if (product == null || product.stock <= 0) continue;
      _cart[entry.key] = math.min(entry.value, product.stock);
    }
  }

  void _persistCart() => _state.saveCartDraft(_cart);

  @override
  void dispose() {
    _state.removeListener(_onAppStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  /// Menyelaraskan keranjang dan filter kategori setiap kali data produk/kategori berubah.
  void _onAppStateChanged() {
    if (!mounted) return;
    var changed = false;

    final invalidIds = <int>[];
    for (final entry in _cart.entries.toList()) {
      final product = _state.findProduct(entry.key);
      if (product == null || product.stock <= 0) {
        invalidIds.add(entry.key);
      } else if (entry.value > product.stock) {
        _cart[entry.key] = product.stock;
        changed = true;
      }
    }
    if (invalidIds.isNotEmpty) {
      for (final id in invalidIds) {
        _cart.remove(id);
      }
      changed = true;
    }

    if (_filter.category != 'Semua' &&
        !_state.categories.contains(_filter.category)) {
      _filter = _filter.copyWith(category: 'Semua');
      changed = true;
    }

    if (changed) {
      _persistCart();
      setState(() {});
    }
  }

  int get _cartCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  int get _cartTotal => _cart.entries.fold(0, (sum, entry) {
    final product = _state.findProduct(entry.key);
    return product == null ? sum : sum + product.price * entry.value;
  });

  void _add(Product product) {
    if (product.isOut) {
      showSnack('Stok Habis', error: true);
      return;
    }
    final currentQty = _cart[product.id] ?? 0;
    if (currentQty >= product.stock) {
      showSnack('Jumlah melebihi stok ${product.name}', error: true);
      return;
    }
    setState(() => _cart[product.id] = currentQty + 1);
    _persistCart();
  }

  void _remove(Product product) {
    final currentQty = _cart[product.id] ?? 0;
    setState(() {
      if (currentQty <= 1) {
        _cart.remove(product.id);
      } else {
        _cart[product.id] = currentQty - 1;
      }
    });
    _persistCart();
  }

  Future<void> _editQty(Product product) async {
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _EditQtyDialog(
        productName: product.name,
        maxStock: product.stock,
        initialQty: _cart[product.id] ?? 0,
      ),
    );
    if (result == null || !mounted) return;

    if (result > product.stock) {
      showSnack('Maksimal ${product.stock} untuk ${product.name}', error: true);
    }
    final clamped = math.min(result, product.stock);
    setState(() {
      if (clamped <= 0) {
        _cart.remove(product.id);
      } else {
        _cart[product.id] = clamped;
      }
    });
    _persistCart();
  }

  Future<void> _openFilter() async {
    final selected = await showAppSheet<ProductFilter>(
      context,
      (_) => FilterSheet(initial: _filter, sortOptions: _sortOptions),
    );
    if (selected != null) setState(() => _filter = selected);
  }

  void _openCheckout() {
    showAppSheet<void>(
      context,
      (_) => CheckoutSheet(
        cart: _cart,
        onChanged: () {
          _persistCart();
          if (mounted) setState(() {});
        },
        onHold: _holdCurrentCart,
        onPaid: (options) {
          final trxId = _state.checkout(_cart, options);
          if (trxId < 0) {
            showSnack('Produk di keranjang sudah tidak tersedia', error: true);
            return;
          }
          setState(_cart.clear);
          _persistCart();
          if (!mounted) return;
          // Struk tampil di layar setelah pembayaran berhasil.
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ReceiptScreen(trxId: trxId, justPaid: true),
            ),
          );
        },
      ),
    );
  }

  /// Menahan keranjang saat ini sebagai pesanan sementara.
  Future<void> _holdCurrentCart() async {
    if (_cart.isEmpty) return;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Tahan pesanan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama pesanan (opsional)',
            hintText: 'Mis. Meja 3 atau nama pembeli',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(96, 48)),
            ),
            onPressed: () => Navigator.pop(dialogCtx, controller.text),
            child: const Text('Tahan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;

    final held = _state.holdOrder(name, _cart);
    if (held == null) return;
    setState(_cart.clear);
    _persistCart();
    showSnack('${held.name} ditahan');
  }

  Future<void> _openHeldOrders() {
    return showAppSheet<void>(
      context,
      (_) => HeldOrdersSheet(onResume: _resumeHeld),
    );
  }

  /// Melanjutkan pesanan yang ditahan; item yang stoknya sudah habis dilewati.
  Future<void> _resumeHeld(HeldOrder order) async {
    if (_cart.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: const Text('Ganti keranjang?'),
          content: const Text(
            'Keranjang saat ini akan diganti dengan pesanan yang ditahan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, true),
              child: const Text('Ganti'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    final restored = <int, int>{};
    var skipped = 0;
    for (final entry in order.items.entries) {
      final product = _state.findProduct(entry.key);
      if (product == null || product.stock <= 0) {
        skipped++;
        continue;
      }
      restored[entry.key] = math.min(entry.value, product.stock);
    }
    if (restored.isEmpty) {
      showSnack('Semua produk di pesanan ini sudah tidak tersedia', error: true);
      return;
    }

    setState(() {
      _cart
        ..clear()
        ..addAll(restored);
    });
    _persistCart();
    _state.removeHeldOrder(order.id);
    showSnack(
      skipped == 0
          ? '${order.name} dilanjutkan'
          : '${order.name} dilanjutkan ($skipped produk tidak tersedia dilewati)',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final products = _filter.apply(_state.products, query: _query);
        final cartNames = _cart.keys
            .map((id) => _state.findProduct(id)?.name)
            .whereType<String>()
            .join(', ');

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
                          _WelcomeCard(
                            profile: _state.profile,
                            todayOmset: _state.todayOmset,
                            todayTrxCount: _state.todayTrx.length,
                          ),
                          const SizedBox(height: 14),
                          SearchBarRow(
                            controller: _searchController,
                            filterActive: _filter.isCustom,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            onFilter: _openFilter,
                          ),
                          if (_state.heldOrders.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _HeldButton(
                                count: _state.heldOrders.length,
                                onTap: _openHeldOrders,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _CategoryRow(
                      categories: _state.categories,
                      categoryImages: _state.categoryImages,
                      selected: _filter.category,
                      onSelected: (category) => setState(
                        () => _filter = _filter.copyWith(category: category),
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
                            '${products.length} produk',
                            style: TextStyle(color: AppColors.mutedOn(context)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (products.isEmpty)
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
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.74,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            qty: _cart[product.id] ?? 0,
                            onAdd: () => _add(product),
                            onRemove: () => _remove(product),
                            onEditQty: () => _editQty(product),
                          );
                        }, childCount: products.length),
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
                    count: _cartCount,
                    names: cartNames,
                    total: _cartTotal,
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

class _EditQtyDialog extends StatefulWidget {
  const _EditQtyDialog({
    required this.productName,
    required this.maxStock,
    required this.initialQty,
  });

  final String productName;
  final int maxStock;
  final int initialQty;

  @override
  State<_EditQtyDialog> createState() => _EditQtyDialogState();
}

class _EditQtyDialogState extends State<_EditQtyDialog> {
  late final _controller = TextEditingController(
    text: '${widget.initialQty}',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.productName),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        decoration: InputDecoration(labelText: 'Jumlah (maks ${widget.maxStock})'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            final parsed = int.tryParse(_controller.text) ?? 0;
            Navigator.pop(context, parsed);
          },
          child: const Text('Atur'),
        ),
      ],
    );
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 11) return 'Selamat pagi,';
  if (hour < 15) return 'Selamat siang,';
  if (hour < 18) return 'Selamat sore,';
  return 'Selamat malam,';
}

/// Kartu ringkasan kasir: profil singkat, omset hari ini, dan alamat toko.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.profile,
    required this.todayOmset,
    required this.todayTrxCount,
  });

  final ShopProfile profile;
  final int todayOmset;
  final int todayTrxCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.orangeDeep.withValues(alpha: 0.2),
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
              const ProfileAvatar(radius: 26, onTap: openProfileSheet),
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
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textOn(context),
                      ),
                    ),
                    Text(
                      '${profile.role} • ${profile.shop}',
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      Text(
                        'Omset hari ini',
                        style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          rupiah(todayOmset),
                          style: TextStyle(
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
                      '$todayTrxCount',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      'transaksi',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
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
              Icon(
                Icons.location_on_rounded,
                size: 18,
                color: AppColors.orange,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  profile.address,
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
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categories,
    required this.categoryImages,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final Map<String, String?> categoryImages;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final allCategories = <String>['Semua', ...categories];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final name in allCategories) ...[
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
                                    ? AppColors.onAccent
                                    : AppColors.orange,
                              )
                            : SafeFileImage(
                                path: categoryImages[name],
                                fallback: Icon(
                                  categoryIcon(name),
                                  size: 28,
                                  color: selected == name
                                      ? AppColors.onAccent
                                      : AppColors.orange,
                                ),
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

/// Tombol kecil "Pesanan ditahan (N)" di header Kasir.
class _HeldButton extends StatelessWidget {
  const _HeldButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.25),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pause_circle_rounded, size: 18, color: AppColors.onAccent),
              const SizedBox(width: 6),
              Text(
                'Pesanan ditahan ($count)',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.onAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.accentGradient,
                ),
                child: Icon(
                  Icons.shopping_bag_rounded,
                  color: AppColors.onAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
