import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction.dart';
import '../../state/app_state.dart';
import '../widgets/app_sheet.dart';
import '../widgets/report_tiles.dart';
import 'receipt_screen.dart';

/// Detail transaksi: rincian, struk, retur sebagian, dan pembatalan (void).
class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({super.key, required this.trxId});

  final int trxId;

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  // Data terakhir yang terlihat; mencegah layar kosong sesaat setelah data berubah.
  Trx? _last;

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _return(Trx trx) async {
    final refund = await showAppSheet<int>(
      context,
      (_) => _ReturnSheet(trx: trx),
    );
    if (refund == null || !mounted) return;
    _snack(
      refund > 0
          ? 'Retur diproses. Kembalikan ${rupiah(refund)} ke pembeli'
          : 'Retur diproses',
    );
  }

  Future<void> _void(Trx trx) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Batalkan transaksi?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stok barang dikembalikan dan transaksi tidak dihitung lagi di laporan. '
              'Tindakan ini tidak bisa dibatalkan.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Alasan (opsional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Kembali'),
          ),
          FilledButton(
            style: const ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(AppColors.danger),
              foregroundColor: WidgetStatePropertyAll(Colors.white),
              minimumSize: WidgetStatePropertyAll(Size(120, 48)),
            ),
            onPressed: () => Navigator.pop(dialogCtx, controller.text),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || !mounted) return;
    final ok = AppState.instance.voidTransaction(trx.id, reason);
    _snack(ok ? 'Transaksi dibatalkan, stok dikembalikan' : 'Tidak bisa dibatalkan');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final trx = AppState.instance.findTrx(widget.trxId) ?? _last;
        if (trx == null) {
          return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
        }
        _last = trx;

        final muted = AppColors.mutedOn(context);
        final text = AppColors.textOn(context);
        final canReturn =
            !trx.voided && trx.items.any((i) => i.remainingReturnable > 0);

        Widget card(List<Widget> children) => Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceOn(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.outlineOn(context)),
          ),
          child: Column(children: children),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Detail Transaksi',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                if (trx.voided)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Transaksi dibatalkan',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.danger,
                          ),
                        ),
                        if (trx.voidedAt != null)
                          Text(
                            fullDateTime(trx.voidedAt!),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.danger,
                            ),
                          ),
                        if (trx.voidReason.isNotEmpty)
                          Text(
                            'Alasan: ${trx.voidReason}',
                            style: const TextStyle(color: AppColors.danger),
                          ),
                      ],
                    ),
                  ),
                card([
                  DetailRow('Kode', trx.code.split(' || ').first),
                  DetailRow('Waktu', fullDateTime(trx.time)),
                  DetailRow('Pembayaran', trx.method.label),
                  if (trx.note.isNotEmpty) DetailRow('Catatan', trx.note),
                ]),
                card([
                  for (final item in trx.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: text,
                                  ),
                                ),
                                Text(
                                  '${item.qty} x ${rupiah(item.price)}',
                                  style: TextStyle(fontSize: 12.5, color: muted),
                                ),
                                if (item.returnedQty > 0)
                                  Text(
                                    'Diretur ${item.returnedQty}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.danger,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            rupiah(item.subtotal),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: text,
                            ),
                          ),
                        ],
                      ),
                    ),
                ]),
                card([
                  DetailRow('Subtotal', rupiah(trx.subtotal)),
                  if (trx.discount > 0)
                    DetailRow(
                      trx.discountPercent > 0
                          ? 'Diskon (${trx.discountPercent}%)'
                          : 'Diskon',
                      '-${rupiah(trx.discount)}',
                      valueColor: AppColors.danger,
                    ),
                  if (trx.tax > 0)
                    DetailRow('PPN (${trx.taxPercent}%)', rupiah(trx.tax)),
                  DetailRow(
                    'Total',
                    rupiah(trx.total),
                    valueColor: AppColors.orangeDeep,
                  ),
                  if (trx.method.isCash) ...[
                    DetailRow('Bayar', rupiah(trx.paid)),
                    DetailRow('Kembali', rupiah(trx.change)),
                  ],
                  if (trx.hasReturn && !trx.voided) ...[
                    DetailRow(
                      'Retur',
                      '-${rupiah(trx.refund)}',
                      valueColor: AppColors.danger,
                    ),
                    DetailRow('Total bersih', rupiah(trx.netTotal)),
                  ],
                ]),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ReceiptScreen(trxId: trx.id),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: const Text('Lihat struk'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: canReturn ? () => _return(trx) : null,
                  icon: const Icon(Icons.assignment_return_rounded),
                  label: const Text('Retur barang'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: trx.voided ? null : () => _void(trx),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Batalkan transaksi'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    minimumSize: const Size.fromHeight(48),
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

/// Memilih barang dan jumlah yang diretur.
class _ReturnSheet extends StatefulWidget {
  const _ReturnSheet({required this.trx});

  final Trx trx;

  @override
  State<_ReturnSheet> createState() => _ReturnSheetState();
}

class _ReturnSheetState extends State<_ReturnSheet> {
  final Map<int, int> _selected = {}; // productId -> jumlah

  Trx get _trx => widget.trx;

  int get _selectedSubtotal => _trx.items.fold(
    0,
    (sum, item) => sum + (_selected[item.productId] ?? 0) * item.price,
  );

  /// Uang yang harus dikembalikan, proporsional terhadap total (termasuk diskon dan pajak).
  int get _estimatedRefund {
    if (_trx.subtotal == 0) return 0;
    final afterRefund =
        ((_trx.returnedSubtotal + _selectedSubtotal) * _trx.total / _trx.subtotal)
            .round();
    return afterRefund - _trx.refund;
  }

  void _step(TrxItem item, int delta) {
    final next = (_selected[item.productId] ?? 0) + delta;
    setState(() {
      if (next <= 0) {
        _selected.remove(item.productId);
      } else if (next <= item.remainingReturnable) {
        _selected[item.productId] = next;
      }
    });
  }

  void _confirm() {
    final refund = AppState.instance.returnItems(_trx.id, _selected);
    if (refund < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Retur tidak valid')),
      );
      return;
    }
    Navigator.pop(context, refund);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOn(context);
    final text = AppColors.textOn(context);

    return AppSheet(
      title: 'Retur Barang',
      subtitle: 'Pilih barang yang dikembalikan pembeli',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in _trx.items)
            if (item.remainingReturnable > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: text,
                            ),
                          ),
                          Text(
                            'Bisa diretur ${item.remainingReturnable} • ${rupiah(item.price)}',
                            style: TextStyle(fontSize: 12.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _step(item, -1),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${_selected[item.productId] ?? 0}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: text,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _step(item, 1),
                      icon: Icon(
                        Icons.add_circle_rounded,
                        color: AppColors.orange,
                      ),
                    ),
                  ],
                ),
              ),
          Divider(height: 24, color: AppColors.outlineOn(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Uang dikembalikan',
                style: TextStyle(fontWeight: FontWeight.w700, color: text),
              ),
              Text(
                rupiah(_selected.isEmpty ? 0 : _estimatedRefund),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.orangeDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Stok barang yang diretur akan bertambah kembali. Nilai retur '
            'dihitung proporsional terhadap diskon dan PPN transaksi.',
            style: TextStyle(fontSize: 12.5, color: muted),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _selected.isEmpty ? null : _confirm,
            child: const Text('Proses retur'),
          ),
        ],
      ),
    );
  }
}
