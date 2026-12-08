import 'package:flutter/material.dart';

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

/// Metode pembayaran. Hanya dicatat (tidak terhubung ke penyedia pembayaran).
enum PaymentMethod {
  cash('tunai', 'Tunai', Icons.payments_rounded),
  transfer('transfer', 'Transfer', Icons.account_balance_rounded),
  qris('qris', 'QRIS', Icons.qr_code_2_rounded),
  ewallet('ewallet', 'E-wallet', Icons.account_balance_wallet_rounded);

  const PaymentMethod(this.id, this.label, this.icon);

  final String id;
  final String label;
  final IconData icon;

  bool get isCash => this == PaymentMethod.cash;

  static PaymentMethod fromId(Object? id) => PaymentMethod.values.firstWhere(
    (m) => m.id == id,
    orElse: () => PaymentMethod.cash,
  );
}

/// Hasil perhitungan subtotal, diskon, pajak, dan total.
class TrxTotals {
  const TrxTotals({
    required this.subtotal,
    required this.discount,
    required this.tax,
  });

  final int subtotal;
  final int discount;
  final int tax;

  int get total => subtotal - discount + tax;

  /// Diskon persen (jika > 0) diutamakan; jika tidak, dipakai diskon nominal.
  /// Pajak dihitung dari nilai setelah diskon.
  factory TrxTotals.compute({
    required int subtotal,
    int discountPercent = 0,
    int discountNominal = 0,
    int taxPercent = 0,
  }) {
    final percent = discountPercent.clamp(0, 100).toInt();
    final discount = percent > 0
        ? (subtotal * percent / 100).round()
        : discountNominal.clamp(0, subtotal).toInt();
    final base = subtotal - discount;
    final tax = taxPercent > 0 ? (base * taxPercent / 100).round() : 0;
    return TrxTotals(subtotal: subtotal, discount: discount, tax: tax);
  }
}

/// Pilihan pembayaran yang diisi di layar pembayaran.
class CheckoutOptions {
  const CheckoutOptions({
    required this.paid,
    this.method = PaymentMethod.cash,
    this.discountPercent = 0,
    this.discountNominal = 0,
    this.taxPercent = 0,
    this.note = '',
  });

  final int paid; // Diabaikan untuk non-tunai (dibayar pas)
  final PaymentMethod method;
  final int discountPercent;
  final int discountNominal;
  final int taxPercent;
  final String note;
}

/// Saran nominal uang bayar: uang pas dan pembulatan terdekat di atas total.
List<int> quickPaymentSuggestions(int total) {
  if (total <= 0) return const [];
  final result = <int>{total};
  for (final step in const [1000, 5000, 10000, 50000, 100000]) {
    final rounded = ((total + step - 1) ~/ step) * step;
    if (rounded > total) result.add(rounded);
    if (result.length >= 4) break;
  }
  return result.toList()..sort();
}

/// Satu baris item dalam transaksi penjualan.
class TrxItem {
  const TrxItem(
    this.productId,
    this.name,
    this.qty,
    this.price, {
    this.returnedQty = 0,
  });

  final int productId;
  final String name;
  final int qty;
  final int price;

  /// Jumlah yang sudah diretur (dikembalikan pembeli).
  final int returnedQty;

  int get subtotal => qty * price;
  int get netQty => qty - returnedQty;
  int get remainingReturnable => qty - returnedQty;

  TrxItem copyWith({int? returnedQty}) =>
      TrxItem(productId, name, qty, price, returnedQty: returnedQty ?? this.returnedQty);

  Map<String, Object?> toMap() => {
    'product_id': productId,
    'name': name,
    'qty': qty,
    'price': price,
    'returned_qty': returnedQty,
  };

  factory TrxItem.fromMap(Map<String, Object?> row) => TrxItem(
    (row['product_id'] as int?) ?? 0,
    (row['name'] as String?) ?? '',
    (row['qty'] as int?) ?? 0,
    (row['price'] as int?) ?? 0,
    returnedQty: (row['returned_qty'] as int?) ?? 0,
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
    this.discount = 0,
    this.discountPercent = 0,
    this.tax = 0,
    this.taxPercent = 0,
    this.method = PaymentMethod.cash,
    this.note = '',
    this.voided = false,
    this.voidReason = '',
    this.voidedAt,
  });

  final int id;
  final DateTime time;
  final List<TrxItem> items;
  final int paid;
  final int sequence;
  final int discount; // Rupiah
  final int discountPercent; // 0 = diskon nominal
  final int tax; // Rupiah
  final int taxPercent;
  final PaymentMethod method;
  final String note;
  final bool voided;
  final String voidReason;
  final DateTime? voidedAt;

  Trx copyWith({
    List<TrxItem>? items,
    int? sequence,
    bool? voided,
    String? voidReason,
    DateTime? voidedAt,
  }) => Trx(
    id: id,
    time: time,
    items: items ?? this.items,
    paid: paid,
    sequence: sequence ?? this.sequence,
    discount: discount,
    discountPercent: discountPercent,
    tax: tax,
    taxPercent: taxPercent,
    method: method,
    note: note,
    voided: voided ?? this.voided,
    voidReason: voidReason ?? this.voidReason,
    voidedAt: voidedAt ?? this.voidedAt,
  );

  /// Kode struk unik harian, contoh: `Transaksi #30-11-2026-000 || 14:20`.
  String get code {
    final dd = time.day.toString().padLeft(2, '0');
    final mm = time.month.toString().padLeft(2, '0');
    final yyyy = time.year.toString().padLeft(4, '0');
    final seq = sequence.toString().padLeft(3, '0');
    return 'Transaksi #$dd-$mm-$yyyy-$seq || ${clock(time)}';
  }

  /// Kode ringkas untuk nama berkas, contoh: `30-11-2026-000`.
  String get shortCode {
    final dd = time.day.toString().padLeft(2, '0');
    final mm = time.month.toString().padLeft(2, '0');
    final yyyy = time.year.toString().padLeft(4, '0');
    return '$dd-$mm-$yyyy-${sequence.toString().padLeft(3, '0')}';
  }

  /// Jumlah harga semua item sebelum diskon dan pajak.
  int get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);

  /// Total yang harus dibayar pembeli: subtotal - diskon + pajak.
  int get total => subtotal - discount + tax;

  int get change => paid - total;
  int get count => items.fold(0, (sum, item) => sum + item.qty);
  String get summary => items.map((i) => '${i.qty}x ${i.name}').join(', ');

  int get returnedSubtotal =>
      items.fold(0, (sum, item) => sum + item.returnedQty * item.price);
  bool get hasReturn => items.any((i) => i.returnedQty > 0);
  bool get fullyReturned => items.isNotEmpty && items.every((i) => i.netQty <= 0);

  /// Uang yang dikembalikan ke pembeli untuk barang yang diretur (proporsional terhadap total).
  int get refund =>
      subtotal == 0 ? 0 : (returnedSubtotal * total / subtotal).round();

  /// Nilai penjualan bersih untuk laporan: 0 jika dibatalkan, dikurangi retur.
  int get netTotal => voided ? 0 : total - refund;

  /// Jumlah barang bersih terjual (setelah retur; 0 jika dibatalkan).
  int get netCount =>
      voided ? 0 : items.fold(0, (sum, item) => sum + item.netQty);

  factory Trx.fromMap(Map<String, Object?> row) {
    final rawItems = (row['items'] as List<Map<String, Object?>>?) ?? const [];
    final voidedAt = row['voided_at'] as int?;
    return Trx(
      id: row['id'] as int,
      time: DateTime.fromMillisecondsSinceEpoch((row['time'] as int?) ?? 0),
      paid: (row['paid'] as int?) ?? 0,
      items: rawItems.map(TrxItem.fromMap).toList(),
      sequence: (row['daily_order'] as int?) ?? 0,
      discount: (row['discount'] as int?) ?? 0,
      discountPercent: (row['discount_percent'] as int?) ?? 0,
      tax: (row['tax'] as int?) ?? 0,
      taxPercent: (row['tax_percent'] as int?) ?? 0,
      method: PaymentMethod.fromId(row['payment_method']),
      note: (row['note'] as String?) ?? '',
      voided: row['status'] == 'batal',
      voidReason: (row['void_reason'] as String?) ?? '',
      voidedAt: voidedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(voidedAt),
    );
  }
}

/// Pesanan yang ditahan sementara (hold order).
class HeldOrder {
  const HeldOrder({
    required this.id,
    required this.name,
    required this.items,
    required this.createdAt,
  });

  final int id;
  final String name;
  final Map<int, int> items; // productId -> qty
  final DateTime createdAt;

  int get count => items.values.fold(0, (sum, qty) => sum + qty);
}

/// Ringkasan produk terlaris pada laporan penjualan.
class BestSeller {
  const BestSeller(this.product, this.qty, this.revenue);

  final Product product;
  final int qty;
  final int revenue;
}
