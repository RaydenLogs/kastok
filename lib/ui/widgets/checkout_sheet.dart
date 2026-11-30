import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../dummy_data.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import 'app_sheet.dart';
import 'pill_chip.dart';
import 'round_button.dart';

// Keranjang dan pembayaran
class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.cart,
    required this.onChanged,
    required this.onPaid,
  });

  final Map<int, int> cart; // productId -> qty
  final VoidCallback onChanged;
  final ValueChanged<int> onPaid; // uang bayar

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _payCtrl = TextEditingController();

  Product? _p(int id) => AppState.instance.findProduct(id);

  int get _total => widget.cart.entries.fold(0, (s, e) {
    final p = _p(e.key);
    return p == null ? s : s + p.price * e.value;
  });
  int get _paid => int.tryParse(_payCtrl.text) ?? 0;
  bool get _canPay => _total > 0 && _paid >= _total;

  @override
  void dispose() {
    _payCtrl.dispose();
    super.dispose();
  }

  void _step(int id, int delta) {
    final p = _p(id);
    if (p == null) {
      widget.cart.remove(id);
    } else {
      final next = (widget.cart[id] ?? 0) + delta;
      if (next <= 0) {
        widget.cart.remove(id);
      } else if (next <= p.stock) {
        widget.cart[id] = next;
      }
    }
    setState(() {});
    widget.onChanged();
    if (widget.cart.isEmpty) Navigator.pop(context);
  }

  void _setPaid(int amount) {
    _payCtrl.text = amount.toString();
    setState(() {});
  }

  void _pay() {
    final paid = _paid;
    Navigator.pop(context);
    widget.onPaid(paid);
  }

  @override
  Widget build(BuildContext context) {
    final change = _paid - _total;
    final rows = <(Product, int)>[
      for (final e in widget.cart.entries)
        if (_p(e.key) case final p?) (p, e.value),
    ];

    return AppSheet(
      title: 'Keranjang',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (p, qty) in rows)
            _CartRow(
              product: p,
              qty: qty,
              onMinus: () => _step(p.id, -1),
              onPlus: () => _step(p.id, 1),
            ),
          const Divider(height: 28, color: AppColors.outline),
          _SummaryLine(label: 'Total', value: rupiah(_total), bold: true),
          const SizedBox(height: 14),
          TextField(
            controller: _payCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                onTap: () => _setPaid(_total),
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
  final VoidCallback onPlus;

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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
