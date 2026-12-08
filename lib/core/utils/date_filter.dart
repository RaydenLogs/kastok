import 'package:flutter/material.dart';

enum DatePreset { all, today, week, month, custom }

/// Filter tanggal untuk daftar lengkap. Pilihan relatif (hari ini, 7 hari, bulan ini)
/// dihitung saat dicocokkan, jadi tetap benar walau layar dibiarkan terbuka.
class DateFilter {
  const DateFilter({this.preset = DatePreset.all, this.range});

  final DatePreset preset;
  final DateTimeRange? range; // Dipakai saat preset == custom

  bool get isActive => preset != DatePreset.all;

  bool matches(DateTime time) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    switch (preset) {
      case DatePreset.all:
        return true;
      case DatePreset.today:
        return !time.isBefore(todayStart);
      case DatePreset.week:
        return !time.isBefore(todayStart.subtract(const Duration(days: 6)));
      case DatePreset.month:
        return !time.isBefore(DateTime(now.year, now.month, 1));
      case DatePreset.custom:
        final r = range;
        if (r == null) return true;
        final start = DateTime(r.start.year, r.start.month, r.start.day);
        final endExclusive = DateTime(r.end.year, r.end.month, r.end.day + 1);
        return !time.isBefore(start) && time.isBefore(endExclusive);
    }
  }
}

/// Memeriksa apakah [query] (sudah huruf kecil) ada di salah satu teks [fields].
bool matchesQuery(String query, Iterable<String> fields) {
  if (query.isEmpty) return true;
  return fields.any((field) => field.toLowerCase().contains(query));
}
