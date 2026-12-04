import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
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

final _digitsOnly = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(9),
];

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

/// Template batas harga cepat: (min, max); max null berarti tanpa batas atas.
const _pricePresets = <(int, int?)>[(0, 10000), (10000, 25000), (25000, null)];

/// Contoh: 10000 -> 10RB.
String _short(int value) => '${value ~/ 1000}RB';

String _presetLabel((int, int?) preset) {
  final (min, max) = preset;
  if (max == null) return '${_short(min)}+';
  return '${_short(min)}-${_short(max)}';
}

class _FilterSheetState extends State<FilterSheet> {
  late ProductFilter _filter = widget.initial;
  late final _minCtrl = TextEditingController(
    text: _filter.minPrice > 0 ? '${_filter.minPrice}' : '',
  );
  late final _maxCtrl = TextEditingController(
    text: _filter.maxPrice != null ? '${_filter.maxPrice}' : '',
  );

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  /// Menyelaraskan filter dengan isi kedua kolom harga (kosong = tanpa batas).
  void _onPriceChanged() {
    final min = int.tryParse(_minCtrl.text) ?? 0;
    final max = int.tryParse(_maxCtrl.text);
    setState(() {
      _filter = _filter.copyWith(
        minPrice: min,
        maxPrice: max,
        clearMaxPrice: max == null,
      );
    });
  }

  void _applyPreset((int, int?) preset) {
    final (min, max) = preset;
    _minCtrl.text = min > 0 ? '$min' : '';
    _maxCtrl.text = max != null ? '$max' : '';
    _onPriceChanged();
  }

  bool _isPresetSelected((int, int?) preset) =>
      _filter.minPrice == preset.$1 && _filter.maxPrice == preset.$2;

  bool get _rangeInvalid =>
      _filter.maxPrice != null && _filter.minPrice > _filter.maxPrice!;

  InputDecoration _priceDecoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.surfaceOn(context),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: AppColors.outlineOn(context), width: 1.5),
    ),
  );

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
          _sectionLabel('Batas harga'),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: _digitsOnly,
                  onChanged: (_) => _onPriceChanged(),
                  decoration: _priceDecoration('MIN'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 14,
                  height: 1.5,
                  color: AppColors.outlineOn(context),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _maxCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: _digitsOnly,
                  onChanged: (_) => _onPriceChanged(),
                  decoration: _priceDecoration('MAX'),
                ),
              ),
            ],
          ),
          if (_rangeInvalid)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Harga min tidak boleh lebih besar dari max',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < _pricePresets.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _PricePreset(
                    label: _presetLabel(_pricePresets[i]),
                    selected: _isPresetSelected(_pricePresets[i]),
                    onTap: () => _applyPreset(_pricePresets[i]),
                  ),
                ),
              ],
            ],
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
                  onPressed: () {
                    _minCtrl.clear();
                    _maxCtrl.clear();
                    setState(
                      () => _filter = ProductFilter(
                        sort: widget.sortOptions.first,
                      ),
                    );
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _rangeInvalid
                      ? null
                      : () => Navigator.pop(context, _filter),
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

/// Tombol template nominal harga; teks mengecil otomatis agar tidak terpotong.
class _PricePreset extends StatelessWidget {
  const _PricePreset({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.orange : AppColors.fieldOn(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.orangeDeep
                : AppColors.outlineOn(context),
            width: 1.4,
          ),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.text : AppColors.textOn(context),
            ),
          ),
        ),
      ),
    );
  }
}
