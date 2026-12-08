import 'package:flutter/material.dart';

/// Mengubah angka ke format Rupiah, contoh: 15000 -> Rp15.000, -5000 -> -Rp5.000.
String rupiah(int value) {
  final digits = value.abs().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
      );
  return '${value < 0 ? '-' : ''}Rp$digits';
}

/// Angka dengan pemisah ribuan titik tanpa simbol, contoh: 15000 -> 15.000.
String formatNumber(num value) {
  final rounded = value.round();
  final digits = rounded.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${rounded < 0 ? '-' : ''}$digits';
}

/// Format singkat untuk label diagram batang, contoh: 1250000 -> 1,3jt | 350000 -> 350rb.
String rupiahShort(int value) {
  final sign = value < 0 ? '-' : '';
  final abs = value.abs();

  if (abs >= 1000000) {
    final formatted = (abs / 1000000).toStringAsFixed(1);
    final clean = formatted.endsWith('.0')
        ? formatted.substring(0, formatted.length - 2)
        : formatted.replaceAll('.', ',');
    return '$sign${clean}jt';
  }

  if (abs >= 1000) {
    final thousands = (abs / 1000).round();
    if (thousands >= 1000) return '${sign}1jt';
    return '$sign${thousands}rb';
  }

  return '$value';
}

/// Format jam menit 24 jam, contoh: 09:05.
String clock(DateTime time) {
  final hh = time.hour.toString().padLeft(2, '0');
  final mm = time.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Format waktu ringkas untuk daftar pengeluaran (tampilkan tanggal jika bukan hari ini).
String shortDateTime(DateTime time) {
  final now = DateTime.now();
  final isToday =
      time.year == now.year && time.month == now.month && time.day == now.day;
  if (isToday) return clock(time);

  final dd = time.day.toString().padLeft(2, '0');
  final mm = time.month.toString().padLeft(2, '0');
  return '$dd/$mm • ${clock(time)}';
}

/// Tanggal ringkas dd/MM/yy; [withTime] menambahkan jam. Dipakai di kartu catatan.
String shortDate(DateTime time, {bool withTime = false}) {
  final dd = time.day.toString().padLeft(2, '0');
  final mm = time.month.toString().padLeft(2, '0');
  final yy = (time.year % 100).toString().padLeft(2, '0');
  return withTime ? '$dd/$mm/$yy ${clock(time)}' : '$dd/$mm/$yy';
}

/// Tanggal dan jam lengkap, contoh: 30/11/2026 • 14:20.
String fullDateTime(DateTime time) {
  final dd = time.day.toString().padLeft(2, '0');
  final mm = time.month.toString().padLeft(2, '0');
  return '$dd/$mm/${time.year} • ${clock(time)}';
}

/// Ikon default untuk kategori produk (case-insensitive).
IconData categoryIcon(String category) {
  return switch (category.trim().toLowerCase()) {
    'minuman' => Icons.local_cafe_rounded,
    'snack' || 'makanan ringan' => Icons.cookie_rounded,
    'makanan' => Icons.restaurant_rounded,
    _ => Icons.category_rounded,
  };
}

/// Ikon untuk kategori pengeluaran.
IconData expenseIcon(String category) {
  return switch (category) {
    'Bahan' => Icons.shopping_basket_rounded,
    'Operasional' => Icons.bolt_rounded,
    'Gaji' => Icons.badge_rounded,
    _ => Icons.receipt_long_rounded,
  };
}
