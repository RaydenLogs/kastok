import '../core/utils/formatters.dart';
import 'product.dart';

/// Rentang waktu grafik omset di halaman Laporan.
enum OmsetRange {
  hour('1 Jam', 'Dalam 1 jam terakhir'),
  day('1 Hari', 'Hari ini'),
  week('1 Minggu', '7 hari terakhir'),
  month('1 Bulan', '4 minggu terakhir'),
  year('1 Tahun', '12 bulan terakhir');

  const OmsetRange(this.label, this.desc);
  final String label;
  final String desc;
}

/// Pasangan label sumbu-X dan nilai omset untuk diagram batang.
class ChartSeries {
  const ChartSeries(this.labels, this.values);

  final List<String> labels;
  final List<int> values;

  int get total => values.fold(0, (sum, value) => sum + value);
}

/// Satu baris item dalam transaksi penjualan.
class TrxItem {
  const TrxItem(this.productId, this.name, this.qty, this.price);

  final int productId;
  final String name;
  final int qty;
  final int price;

  int get subtotal => qty * price;

  Map<String, Object?> toMap() => {
    'product_id': productId,
    'name': name,
    'qty': qty,
    'price': price,
  };

  factory TrxItem.fromMap(Map<String, Object?> row) => TrxItem(
    (row['product_id'] as int?) ?? 0,
    (row['name'] as String?) ?? '',
    (row['qty'] as int?) ?? 0,
    (row['price'] as int?) ?? 0,
  );
}

/// Catatan transaksi penjualan kasir.
class Trx {
  const Trx({
    required this.id,
    required this.time,
    required this.items,
    required this.paid,
    this.sequence = 0,
  });

  final int id;
  final DateTime time;
  final List<TrxItem> items;
  final int paid;
  final int sequence;

  /// Kode struk unik harian, contoh: `Transaksi #30-11-2026-000 || 14:20`.
  String get code {
    final dd = time.day.toString().padLeft(2, '0');
    final mm = time.month.toString().padLeft(2, '0');
    final yyyy = time.year.toString().padLeft(4, '0');
    final seq = sequence.toString().padLeft(3, '0');
    return 'Transaksi #$dd-$mm-$yyyy-$seq || ${clock(time)}';
  }

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);
  int get count => items.fold(0, (sum, item) => sum + item.qty);
  String get summary => items.map((i) => '${i.qty}x ${i.name}').join(', ');

  factory Trx.fromMap(Map<String, Object?> row) {
    final rawItems = (row['items'] as List<Map<String, Object?>>?) ?? const [];
    return Trx(
      id: row['id'] as int,
      time: DateTime.fromMillisecondsSinceEpoch((row['time'] as int?) ?? 0),
      paid: (row['paid'] as int?) ?? 0,
      items: rawItems.map(TrxItem.fromMap).toList(),
      sequence: (row['daily_order'] as int?) ?? 0,
    );
  }
}

/// Ringkasan produk terlaris pada laporan penjualan.
class BestSeller {
  const BestSeller(this.product, this.qty, this.revenue);

  final Product product;
  final int qty;
  final int revenue;
}
