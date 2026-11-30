import 'package:flutter/material.dart';

import '../actions.dart';
import '../app_state.dart';
import '../dummy_data.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/expense_sheet.dart';
import '../widgets/omset_bar_chart.dart';
import '../widgets/pill_chip.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  OmsetRange _range = OmsetRange.day;
  String _category = 'Semua'; // filter untuk Item Terlaris & Stok Menipis

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final series = s.omsetSeries(_range);
        final best = s.bestSellers(category: _category).take(5).toList();
        final low =
            s.products
                .where(
                  (p) =>
                      p.isLow &&
                      (_category == 'Semua' || p.category == _category),
                )
                .toList()
              ..sort((a, b) => a.stock.compareTo(b.stock));
        final expenses = s.expenses.take(4).toList();

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              AppHeader(
                title: 'Laporan',
                subtitle: 'Ringkasan penjualan hari ini',
                child: Row(
                  children: [
                    Expanded(
                      child: _GlassStat(
                        icon: Icons.shopping_bag_outlined,
                        value: '${s.todayItems}',
                        label: 'Item terjual',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GlassStat(
                        icon: Icons.receipt_long_outlined,
                        value: '${s.todayTrx.length}',
                        label: 'Transaksi',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _OmsetCard(
                      series: series,
                      range: _range,
                      onRange: (r) => setState(() => _range = r),
                    ),
                    const SizedBox(height: 22),
                    const _Title('Filter Kategori'),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final c in [
                            'Semua',
                            ...AppState.instance.categories,
                          ]) ...[
                            PillChip(
                              label: c,
                              selected: _category == c,
                              onTap: () => setState(() => _category = c),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const _Title('Item Terlaris'),
                    const SizedBox(height: 10),
                    _BestSellerCard(items: best),
                    const SizedBox(height: 22),
                    _Title(
                      'Stok Menipis',
                      trailing: TextButton(
                        onPressed: () => tabIndex.value = 1,
                        child: const Text('Lihat stok'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _LowStockCard(items: low),
                    const SizedBox(height: 22),
                    _Title(
                      'Catatan Pengeluaran',
                      trailing: TextButton.icon(
                        onPressed: openExpenseSheet,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Catat'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _ExpenseCard(
                      items: expenses,
                      omset: s.todayOmset,
                      total: s.todayExpense,
                    ),
                    const SizedBox(height: 22),
                    const _Title('Riwayat Transaksi'),
                    const SizedBox(height: 10),
                    for (final t in s.transactions.take(5)) ...[
                      _TrxTile(trx: t),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textOn(context),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

BoxDecoration _cardDeco(BuildContext context) => BoxDecoration(
  color: AppColors.surfaceOn(context),
  borderRadius: BorderRadius.circular(26),
  boxShadow: const [
    BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5)),
  ],
);

class _GlassStat extends StatelessWidget {
  const _GlassStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Total omset + filter rentang (1 jam - 1 tahun) + diagram batang
class _OmsetCard extends StatelessWidget {
  const _OmsetCard({
    required this.series,
    required this.range,
    required this.onRange,
  });

  final ChartSeries series;
  final OmsetRange range;
  final ValueChanged<OmsetRange> onRange;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _cardDeco(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.yolkSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  size: 20,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Total omset • ${range.desc}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.mutedOn(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              rupiah(series.total),
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AppColors.orangeDeep,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final r in OmsetRange.values) ...[
                  PillChip(
                    label: r.label,
                    selected: r == range,
                    onTap: () => onRange(r),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          OmsetBarChart(labels: series.labels, values: series.values),
        ],
      ),
    );
  }
}

class _BestSellerCard extends StatelessWidget {
  const _BestSellerCard({required this.items});

  final List<BestSeller> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const _Empty('Belum ada penjualan');
    final maxQty = items.first.qty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: _cardDeco(context),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.outline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == 0 ? AppColors.yolk : AppColors.orangeSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: i == 0 ? AppColors.text : AppColors.orangeDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: items[i].qty / maxQty,
                            minHeight: 6,
                            color: AppColors.orange,
                            backgroundColor: AppColors.orangeSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${items[i].qty} terjual',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        rupiah(items[i].revenue),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedOn(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LowStockCard extends StatelessWidget {
  const _LowStockCard({required this.items});

  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const _Empty('Semua stok aman');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: _cardDeco(context),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.outline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.dangerSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      items[i].icon,
                      size: 20,
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                          ),
                        ),
                        Text(
                          'Minimum ${items[i].minStock}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedOn(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      items[i].isOut ? 'Habis' : 'Sisa ${items[i].stock}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.danger,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.items,
    required this.omset,
    required this.total,
  });

  final List<Expense> items;
  final int omset;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(context),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: 'Pengeluaran hari ini',
                  value: rupiah(total),
                  color: AppColors.danger,
                ),
              ),
              Expanded(
                child: _Figure(
                  label: 'Omset - pengeluaran',
                  value: rupiah(omset - total),
                  color: AppColors.orangeDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Belum ada catatan',
                style: TextStyle(color: AppColors.mutedOn(context)),
              ),
            ),
          for (final e in items) ...[
            const Divider(height: 1, color: AppColors.outline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.orangeSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      expenseIcon(e.category),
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
                          e.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${e.category} • ${clock(e.time)}${e.note.isEmpty ? '' : ' • ${e.note}'}',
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
                  Text(
                    '-${rupiah(e.amount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, color: AppColors.mutedOn(context)),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: _cardDeco(context),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.mutedOn(context)),
      ),
    );
  }
}

class _TrxTile extends StatelessWidget {
  const _TrxTile({required this.trx});

  final Trx trx;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(context),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trx.code,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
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
                style: const TextStyle(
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
