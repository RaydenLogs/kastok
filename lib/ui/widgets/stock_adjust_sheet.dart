import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions.dart';
import '../app_state.dart';
import '../dummy_data.dart';
import '../theme/app_theme.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';
import 'round_button.dart';

enum StockMode { add, reduce }

// Pilihan jalur tambah produk: sudah ada / belum ada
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
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.accentGradient,
                ),
                child: Icon(icon, color: Colors.white),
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

// Form tambah stok (produk yang sudah ada) / kurangi stok
class StockAdjustSheet extends StatefulWidget {
  const StockAdjustSheet({super.key, required this.mode});

  final StockMode mode;

  @override
  State<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends State<StockAdjustSheet> {
  static const _reasons = ['Rusak', 'Kadaluarsa', 'Hilang', 'Lainnya'];

  int? _id;
  int _qty = 1;
  String _reason = _reasons.first;
  final TextEditingController _qtyController = TextEditingController(text: '1');

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  bool get _add => widget.mode == StockMode.add;

  Product? get _selected {
    final i = AppState.instance.products.indexWhere((p) => p.id == _id);
    return i == -1 ? null : AppState.instance.products[i];
  }

  bool get _canSubmit {
    final p = _selected;
    return p != null && _qty >= 1 && (_add || _qty <= p.stock);
  }

  void _step(int d) {
    final max = _add ? 9999 : (_selected?.stock ?? 1);
    _setQty(math.min(max, math.max(1, _qty + d)));
  }

  void _setQty(int value) {
    final max = _add ? 9999 : (_selected?.stock ?? 1);
    final next = math.min(max, math.max(1, value));
    setState(() {
      _qty = next;
      _qtyController.text = '$next';
      _qtyController.selection = TextSelection.fromPosition(
        TextPosition(offset: _qtyController.text.length),
      );
    });
  }

  void _onQtyChanged(String value) {
    final max = _add ? 9999 : (_selected?.stock ?? 1);
    if (value.isEmpty) {
      setState(() => _qty = 0);
      return;
    }
    final parsed = int.tryParse(value);
    if (parsed == null) return;
    if (parsed > max) {
      _setQty(max);
    } else {
      setState(() => _qty = math.max(0, parsed));
    }
  }

  void _submit() {
    final p = _selected!;
    AppState.instance.adjustStock(p.id, _add ? _qty : -_qty);
    Navigator.pop(context);
    showSnack(
      _add
          ? 'Stok ${p.name} bertambah $_qty'
          : 'Stok ${p.name} dikurangi $_qty ($_reason)',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Stok tersedikit di atas
    final list = [...AppState.instance.products]
      ..sort((a, b) => a.stock.compareTo(b.stock));
    final p = _selected;

    return AppSheet(
      title: _add ? 'Tambah Stok' : 'Kurangi Stok',
      subtitle: _add
          ? 'Pilih produk yang sudah ada'
          : 'Catat stok keluar (rusak, kadaluarsa, dll.)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 230),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: list.length,
              separatorBuilder: (context, i) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final item = list[i];
                final sel = item.id == _id;
                return Material(
                  color: sel
                      ? AppColors.orangeSoft
                      : AppColors.surfaceOn(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: sel ? AppColors.orange : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: InkWell(
                    customBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    onTap: () => setState(() {
                      _id = item.id;
                      _qty = 1;
                      _qtyController.text = '1';
                    }),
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
                                color: sel
                                    ? AppColors.text
                                    : AppColors.textOn(context),
                              ),
                            ),
                          ),
                          Text(
                            'Stok ${item.stock}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: item.isLow
                                  ? AppColors.danger
                                  : sel
                                  ? AppColors.muted
                                  : AppColors.mutedOn(context),
                            ),
                          ),
                        ],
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
                onTap: () => _step(-1),
              ),
              SizedBox(
                width: 96,
                child: TextField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                onTap: () => _step(1),
              ),
            ],
          ),
          if (p != null) ...[
            const SizedBox(height: 8),
            Text(
              _add
                  ? 'Stok akhir: ${p.stock + _qty}'
                  : _qty > p.stock
                  ? 'Melebihi stok (${p.stock})'
                  : 'Stok akhir: ${p.stock - _qty}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: !_add && _qty > p.stock
                    ? AppColors.danger
                    : AppColors.mutedOn(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (!_add) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in _reasons)
                  PillChip(
                    label: r,
                    selected: _reason == r,
                    onTap: () => setState(() => _reason = r),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _canSubmit ? _submit : null,
            child: Text(_add ? 'Tambah Stok' : 'Kurangi Stok'),
          ),
        ],
      ),
    );
  }
}
