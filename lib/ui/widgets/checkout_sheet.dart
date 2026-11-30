import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';
import 'round_button.dart';

/// Bottom sheet ringkasan keranjang dan input uang pembayaran.
class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.cart,
    required this.onChanged,
    required this.onPaid,
  });

  final Map<int, int> cart;
  final VoidCallback onChanged;
  final ValueChanged<int> onPaid;

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _payController = TextEditingController();
  bool _isSubmitting = false;

  Product? _findProduct(int id) => AppState.instance.findProduct(id);

  int get _total => widget.cart.entries.fold(0, (sum, entry) {
    final product = _findProduct(entry.key);
    return product == null ? sum : sum + product.price * entry.value;
  });

  int get _paid => int.tryParse(_payController.text) ?? 0;
  bool get _canPay => !_isSubmitting && _total > 0 && _paid >= _total;

  @override
  void dispose() {
    _payController.dispose();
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
    final paidAmount = _paid;
    Navigator.pop(context);
    widget.onPaid(paidAmount);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final total = _total;
        final change = _paid - total;
        final rows = <(Product, int)>[
          for (final entry in widget.cart.entries)
            if (_findProduct(entry.key) case final product?)
              (product, entry.value),
        ];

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
              _SummaryLine(label: 'Total', value: rupiah(total), bold: true),
              const SizedBox(height: 14),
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
                  PillChip(
                    label: 'Uang pas',
                    selected: false,
                    onTap: () => _setPaid(total),
                  ),
                  PillChip(
                    label: 'Rp50.000',
                    selected: false,
                    onTap: () => _setPaid(50000),
                  ),
                  PillChip(
                    label: 'Rp100.000',
                    selected: false,
                    onTap: () => _setPaid(100000),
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
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _canPay ? _pay : null,
                child: const Text('Bayar'),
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
