// 15000 -> Rp15.000
String rupiah(int value) {
  final digits = value.abs().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
      );
  return '${value < 0 ? '-' : ''}Rp$digits';
}

// 1250000 -> 1,3jt | 350000 -> 350rb
String rupiahShort(int v) {
  if (v >= 1000000) {
    final s = (v / 1000000).toStringAsFixed(1);
    final t = s.endsWith('.0') ? s.substring(0, s.length - 2) : s.replaceAll('.', ',');
    return '${t}jt';
  }
  if (v >= 1000) return '${(v / 1000).round()}rb';
  return '$v';
}

String clock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
