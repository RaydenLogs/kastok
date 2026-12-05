import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';
import 'round_button.dart';

/// Bottom sheet pilihan jalur tambah produk: tambah stok produk lama atau buat baru.
class AddProductChooser extends StatelessWidget {
  const AddProductChooser({
    super.key,
    required this.onExisting,
    required this.onNew,
  });

  final VoidCallback onExisting;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Tambah Produk',
      subtitle: 'Pilih salah satu jalur',
      child: Column(
        children: [
          _ChoiceCard(
            icon: Icons.inventory_rounded,
            title: 'Produk Sudah Ada',
            desc: 'Tambah stok produk yang sudah terdaftar',
            onTap: onExisting,
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            icon: Icons.add_photo_alternate_rounded,
            title: 'Produk Baru',
            desc: 'Daftarkan produk yang belum ada, lengkap dengan gambar',
            onTap: onNew,
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceOn(context),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.accentGradient,
                ),
                child: Icon(icon, color: AppColors.onAccent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textOn(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedOn(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedOn(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form penyesuaian stok (tambah stok masuk atau kurangi stok rusak/hilang).
class StockAdjustSheet extends StatefulWidget {
  const StockAdjustSheet({super.key, required this.mode});

  final StockMode mode;

  @override
  State<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends State<StockAdjustSheet> {
  static const _reasons = ['Rusak', 'Kadaluarsa', 'Hilang', 'Lainnya'];
  static const _maxAddQty = 9999;

  int? _selectedId;
  int _qty = 1;
  String _reason = _reasons.first;
  final _qtyController = TextEditingController(text: '1');

  bool get _isAdd => widget.mode == StockMode.add;

  Product? get _selectedProduct =>
      _selectedId == null ? null : AppState.instance.findProduct(_selectedId!);

  int get _maxAllowed => _isAdd ? _maxAddQty : (_selectedProduct?.stock ?? 0);

  bool get _canEditQty {
    final product = _selectedProduct;
    if (product == null) return false;
    return _isAdd || product.stock > 0;
  }

  bool get _canSubmit {
    final product = _selectedProduct;
    return product != null && _qty >= 1 && (_isAdd || _qty <= product.stock);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _setQty(int value) {
    if (!_canEditQty) return;
    final next = math.min(_maxAllowed, math.max(1, value));
    final text = '$next';
    setState(() {
      _qty = next;
      _qtyController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void _step(int delta) => _setQty(_qty + delta);

  void _onQtyChanged(String value) {
    if (!_canEditQty) return;
    if (value.isEmpty) {
      setState(() => _qty = 0);
      return;
    }
    final parsed = int.tryParse(value);
    if (parsed == null) return;
    if (parsed > _maxAllowed) {
      _setQty(_maxAllowed);
    } else {
      setState(() => _qty = math.max(0, parsed));
    }
  }

  void _submit() {
    final product = _selectedProduct;
    if (product == null || !_canSubmit) return;

    AppState.instance.adjustStock(product.id, _isAdd ? _qty : -_qty);
    Navigator.pop(context);
    showSnack(
      _isAdd
          ? 'Stok ${product.name} bertambah $_qty'
          : 'Stok ${product.name} dikurangi $_qty ($_reason)',
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = [...AppState.instance.products]
      ..sort((a, b) => a.stock.compareTo(b.stock));
    final selected = _selectedProduct;

    return AppSheet(
      title: _isAdd ? 'Tambah Stok' : 'Kurangi Stok',
      subtitle: _isAdd
          ? 'Pilih produk yang sudah ada'
          : 'Catat stok keluar (rusak, kadaluarsa, dll.)',
      child: products.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Belum ada produk terdaftar',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedOn(context)),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 230),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = products[index];
                      final isSelected = item.id == _selectedId;
                      final disabledInReduce = !_isAdd && item.isOut;

                      return Material(
                        color: isSelected
                            ? AppColors.orangeSoft
                            : AppColors.surfaceOn(context),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.orange
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          customBorder: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          onTap: disabledInReduce
                              ? null
                              : () => setState(() {
                                  _selectedId = item.id;
                                  _qty = 1;
                                  _qtyController.value = const TextEditingValue(
                                    text: '1',
                                    selection: TextSelection.collapsed(
                                      offset: 1,
                                    ),
                                  );
                                }),
                          child: Opacity(
                            opacity: disabledInReduce ? 0.5 : 1,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Icon(item.icon, color: AppColors.orange),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? AppColors.text
                                            : AppColors.textOn(context),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    item.isOut
                                        ? 'Habis'
                                        : 'Stok ${item.stock}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: item.isLow
                                          ? AppColors.danger
                                          : isSelected
                                          ? AppColors.muted
                                          : AppColors.mutedOn(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    RoundButton(
                      icon: Icons.remove_rounded,
                      size: 44,
                      onTap: _canEditQty && _qty > 1 ? () => _step(-1) : null,
                    ),
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: _qtyController,
                        enabled: _canEditQty,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        onChanged: _onQtyChanged,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    ),
                    RoundButton(
                      icon: Icons.add_rounded,
                      size: 44,
                      filled: true,
                      onTap: _canEditQty && _qty < _maxAllowed
                          ? () => _step(1)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (selected == null)
                  Text(
                    'Pilih produk terlebih dahulu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.mutedOn(context),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    _isAdd
                        ? 'Stok akhir: ${selected.stock + _qty}'
                        : _qty > selected.stock
                        ? 'Melebihi stok (${selected.stock})'
                        : 'Stok akhir: ${selected.stock - _qty}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: !_isAdd && _qty > selected.stock
                          ? AppColors.danger
                          : AppColors.mutedOn(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (!_isAdd) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final reason in _reasons)
                        PillChip(
                          label: reason,
                          selected: _reason == reason,
                          onTap: () => setState(() => _reason = reason),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _canSubmit ? _submit : null,
                  child: Text(_isAdd ? 'Tambah Stok' : 'Kurangi Stok'),
                ),
              ],
            ),
    );
  }
}
