import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/expense.dart';
import '../../models/transaction.dart';
import '../screens/transaction_detail_screen.dart';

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

/// Kartu satu riwayat transaksi; ketuk untuk membuka detail.
/// Kiri: kode, waktu, jumlah dan nama barang. Kanan: total, bayar, dan kembalian.
class TrxTile extends StatelessWidget {
  const TrxTile({super.key, required this.trx});

  final Trx trx;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOn(context);
    final text = AppColors.textOn(context);
    final voided = trx.voided;

    Widget money(String label, int value, {bool bold = false}) {
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: TextStyle(fontSize: 12, color: muted),
            ),
            TextSpan(
              text: rupiah(value),
              style: TextStyle(
                fontSize: bold ? 15 : 12.5,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: voided
                    ? muted
                    : (bold ? AppColors.orangeDeep : text),
                decoration: voided ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.end,
      );
    }

    Widget badge(String label, Color color) => Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );

    return _TileShell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => TransactionDetailScreen(trxId: trx.id),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        trx.code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: text,
                        ),
                      ),
                    ),
                    if (voided)
                      badge('Dibatalkan', AppColors.danger)
                    else if (trx.hasReturn)
                      badge('Retur', AppColors.orangeDeep),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${fullDateTime(trx.time)} • ${trx.method.label}',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                const SizedBox(height: 6),
                Text(
                  '${trx.count} item • ${trx.summary}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, height: 1.3, color: text),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              money('Total', trx.total, bold: true),
              const SizedBox(height: 4),
              money('Bayar', trx.paid),
              const SizedBox(height: 2),
              money('Kembali', trx.change),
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
            DetailRow('Judul', expense.title),
            DetailRow('Kategori', expense.category),
            DetailRow(
              'Jumlah',
              rupiah(expense.amount),
              valueColor: AppColors.danger,
            ),
            DetailRow('Dibuat', fullDateTime(expense.time)),
            DetailRow('Diedit', fullDateTime(expense.lastEdited)),
            DetailRow(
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

/// Baris "label: nilai" pada pop up detail.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key, this.valueColor});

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
