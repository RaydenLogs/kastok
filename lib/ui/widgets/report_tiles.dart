import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/expense.dart';
import '../../models/transaction.dart';

/// Dekorasi kartu yang dipakai di halaman laporan dan daftar lengkap.
BoxDecoration reportCardDecoration(BuildContext context) => BoxDecoration(
  color: AppColors.surfaceOn(context),
  borderRadius: BorderRadius.circular(26),
  boxShadow: [
    BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5)),
  ],
);

/// Kartu satu catatan pengeluaran; ketuk untuk melihat detail.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return _TileShell(
      onTap: () => showExpenseDetail(context, expense),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.orangeSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              expenseIcon(expense.category),
              size: 20,
              color: AppColors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOn(context),
                  ),
                ),
                Text(
                  '${expense.category} • ${shortDateTime(expense.time)}'
                  '${expense.note.isEmpty ? '' : ' • ${expense.note}'}',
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
          const SizedBox(width: 8),
          Text(
            '-${rupiah(expense.amount)}',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu satu riwayat transaksi; ketuk untuk melihat detail.
class TrxTile extends StatelessWidget {
  const TrxTile({super.key, required this.trx});

  final Trx trx;

  @override
  Widget build(BuildContext context) {
    return _TileShell(
      onTap: () => showTrxDetail(context, trx),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trx.code,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOn(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  trx.summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedOn(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rupiah(trx.total),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.orangeDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kembali ${rupiah(trx.paid - trx.total)}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedOn(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kerangka kartu yang bisa diketuk (efek riak tetap terlihat di atas latar kartu).
class _TileShell extends StatelessWidget {
  const _TileShell({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: reportCardDecoration(context),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      ),
    );
  }
}

/// Pop up detail catatan pengeluaran.
Future<void> showExpenseDetail(BuildContext context, Expense expense) {
  return showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Detail Pengeluaran'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow('Judul', expense.title),
            _DetailRow('Kategori', expense.category),
            _DetailRow(
              'Jumlah',
              rupiah(expense.amount),
              valueColor: AppColors.danger,
            ),
            _DetailRow('Waktu', fullDateTime(expense.time)),
            _DetailRow(
              'Deskripsi',
              expense.note.isEmpty ? '-' : expense.note,
            ),
          ],
        ),
      ),
      actions: [
        Builder(
          builder: (ctx) => TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ),
      ],
    ),
  );
}

/// Pop up detail transaksi: kode, waktu, daftar item, total, bayar, dan kembalian.
Future<void> showTrxDetail(BuildContext context, Trx trx) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final muted = AppColors.mutedOn(dialogContext);
      final text = AppColors.textOn(dialogContext);
      return AlertDialog(
        title: const Text('Detail Transaksi'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow('Kode', trx.code),
                _DetailRow('Waktu', fullDateTime(trx.time)),
                const SizedBox(height: 4),
                Divider(color: AppColors.outlineOn(dialogContext)),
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
                Divider(color: AppColors.outlineOn(dialogContext)),
                _DetailRow('Jumlah item', '${trx.count}'),
                _DetailRow(
                  'Total',
                  rupiah(trx.total),
                  valueColor: AppColors.orangeDeep,
                ),
                _DetailRow('Bayar', rupiah(trx.paid)),
                _DetailRow('Kembali', rupiah(trx.paid - trx.total)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      );
    },
  );
}

/// Baris "label: nilai" pada pop up detail.
class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.mutedOn(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.textOn(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
