import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../models/transaction.dart';
import '../../state/app_state.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';
import 'round_button.dart';

/// Bottom sheet pembayaran: keranjang, catatan, diskon, PPN, metode bayar, dan uang bayar.
class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.cart,
    required this.onChanged,
    required this.onPaid,
    required this.onHold,
  });

  final Map<int, int> cart;
  final VoidCallback onChanged;
  final ValueChanged<CheckoutOptions> onPaid;
  final VoidCallback onHold; // Tahan pesanan ini

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _payController = TextEditingController();
  final _noteController = TextEditingController();
  final _discountController = TextEditingController();
  late final _taxController = TextEditingController(
    text: '${AppState.instance.taxPercent}',
  );

  bool _discountIsPercent = false;
  bool _taxOn = false;
  PaymentMethod _method = PaymentMethod.cash;
  bool _isSubmitting = false;

  Product? _findProduct(int id) => AppState.instance.findProduct(id);

  int get _subtotal => AppState.instance.cartSubtotal(widget.cart);
  int get _discountValue => int.tryParse(_discountController.text) ?? 0;
  int get _taxPercent =>
      _taxOn
      ? (int.tryParse(_taxController.text) ?? 0).clamp(0, 100).toInt()
      : 0;

  TrxTotals get _totals => TrxTotals.compute(
    subtotal: _subtotal,
    discountPercent: _discountIsPercent ? _discountValue : 0,
    discountNominal: _discountIsPercent ? 0 : _discountValue,
    taxPercent: _taxPercent,
  );

  int get _total => _totals.total;
  int get _paid => int.tryParse(_payController.text) ?? 0;
  bool get _canPay =>
      !_isSubmitting &&
      _subtotal > 0 &&
      (!_method.isCash || _paid >= _total);

  @override
  void dispose() {
    _payController.dispose();
    _noteController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  void _stepQty(int productId, int delta) {
    final product = _findProduct(productId);
    if (product == null || product.stock <= 0) {
      widget.cart.remove(productId);
    } else {
      final next = (widget.cart[productId] ?? 0) + delta;
      if (next <= 0) {
        widget.cart.remove(productId);
      } else if (next <= product.stock) {
        widget.cart[productId] = next;
      }
    }

    setState(() {});
    widget.onChanged();
    if (widget.cart.isEmpty && mounted) {
      Navigator.pop(context);
    }
  }

  void _setPaid(int amount) {
    final text = amount.toString();
    _payController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  void _pay() {
    if (!_canPay) return;
    _isSubmitting = true;
    final options = CheckoutOptions(
      paid: _paid,
      method: _method,
      discountPercent: _discountIsPercent
          ? _discountValue.clamp(0, 100).toInt()
          : 0,
      discountNominal: _discountIsPercent ? 0 : _discountValue,
      taxPercent: _taxPercent,
      note: _noteController.text,
    );
    Navigator.pop(context);
    widget.onPaid(options);
  }

  void _hold() {
    Navigator.pop(context);
    widget.onHold();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final totals = _totals;
        final total = totals.total;
        final change = _paid - total;
        final rows = <(Product, int)>[
          for (final entry in widget.cart.entries)
            if (_findProduct(entry.key) case final product?)
              (product, entry.value),
        ];
        final muted = AppColors.mutedOn(context);

        return AppSheet(
          title: 'Keranjang',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (product, qty) in rows)
                _CartRow(
                  product: product,
                  qty: qty,
                  onMinus: () => _stepQty(product.id, -1),
                  onPlus: qty < product.stock
                      ? () => _stepQty(product.id, 1)
                      : null,
                ),
              Divider(height: 28, color: AppColors.outlineOn(context)),
              TextField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: const InputDecoration(
                  labelText: 'Catatan transaksi (opsional)',
                  hintText: 'Nama pembeli, meja, dsb.',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(
                          _discountIsPercent ? 3 : 9,
                        ),
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Diskon',
                        prefixText: _discountIsPercent ? null : 'Rp ',
                        suffixText: _discountIsPercent ? '%' : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: const [
                      ButtonSegment(value: false, label: Text('Rp')),
                      ButtonSegment(value: true, label: Text('%')),
                    ],
                    selected: {_discountIsPercent},
                    onSelectionChanged: (value) => setState(() {
                      _discountIsPercent = value.first;
                      _discountController.clear();
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Switch(
                    value: _taxOn,
                    onChanged: (value) => setState(() => _taxOn = value),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'PPN',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOn(context),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: _taxController,
                      enabled: _taxOn,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(suffixText: '%'),
                    ),
                  ),
                ],
              ),
              Divider(height: 28, color: AppColors.outlineOn(context)),
              _SummaryLine(label: 'Subtotal', value: rupiah(totals.subtotal)),
              if (totals.discount > 0) ...[
                const SizedBox(height: 6),
                _SummaryLine(
                  label: _discountIsPercent && _discountValue > 0
                      ? 'Diskon ($_discountValue%)'
                      : 'Diskon',
                  value: '-${rupiah(totals.discount)}',
                  color: AppColors.danger,
                ),
              ],
              if (totals.tax > 0) ...[
                const SizedBox(height: 6),
                _SummaryLine(
                  label: 'PPN ($_taxPercent%)',
                  value: rupiah(totals.tax),
                ),
              ],
              const SizedBox(height: 10),
              _SummaryLine(label: 'Total', value: rupiah(total), bold: true),
              const SizedBox(height: 16),
              Text(
                'Metode pembayaran',
                style: TextStyle(fontWeight: FontWeight.w800, color: muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final method in PaymentMethod.values)
                    PillChip(
                      label: method.label,
                      icon: method.icon,
                      selected: _method == method,
                      onTap: () => setState(() => _method = method),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (_method.isCash) ...[
                TextField(
                  controller: _payController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Uang bayar',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amount in quickPaymentSuggestions(total))
                      PillChip(
                        label: amount == total ? 'Uang pas' : rupiah(amount),
                        selected: false,
                        onTap: () => _setPaid(amount),
                      ),
                  ],
                ),
                if (_paid > 0) ...[
                  const SizedBox(height: 14),
                  _SummaryLine(
                    label: change >= 0 ? 'Kembalian' : 'Uang kurang',
                    value: rupiah(change.abs()),
                    color: change >= 0 ? AppColors.orangeDeep : AppColors.danger,
                  ),
                ],
              ] else
                Text(
                  'Dibayar pas lewat ${_method.label}. Pembayaran hanya dicatat; '
                  'pastikan dana sudah diterima.',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.cart.isEmpty ? null : _hold,
                      child: const Text('Tahan'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _canPay ? _pay : null,
                      child: const Text('Bayar'),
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

class _CartRow extends StatelessWidget {
  const _CartRow({
    required this.product,
    required this.qty,
    required this.onMinus,
    required this.onPlus,
  });

  final Product product;
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOn(context),
                  ),
                ),
                Text(
                  rupiah(product.price * qty),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedOn(context),
                  ),
                ),
              ],
            ),
          ),
          RoundButton(icon: Icons.remove_rounded, onTap: onMinus),
          SizedBox(
            width: 38,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textOn(context),
              ),
            ),
          ),
          RoundButton(icon: Icons.add_rounded, onTap: onPlus, filled: true),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 20 : 16,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      color: color ?? AppColors.textOn(context),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
