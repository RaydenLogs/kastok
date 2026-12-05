import 'package:flutter/material.dart';

/// Pilihan warna aplikasi yang tersedia di Pengaturan → Warna Aplikasi.
class AccentOption {
  const AccentOption(this.id, this.label, this.color);

  final String id;
  final String label;
  final Color color;
}

const kDefaultAccentId = 'orange';
const kCustomAccentId = 'custom';

/// Warna bawaan aplikasi (oranye).
const kDefaultAccentColor = Color(0xFFFF6F2D);

/// Daftar warna siap pakai. "Pilih warna" (kustom) ditangani terpisah.
const kAccentOptions = <AccentOption>[
  AccentOption('red', 'Merah', Color(0xFFE53935)),
  AccentOption(kDefaultAccentId, 'Oranye', kDefaultAccentColor),
  AccentOption('yellow', 'Kuning', Color(0xFFFFB800)),
  AccentOption('green', 'Hijau', Color(0xFF2E9E5B)),
  AccentOption('lightblue', 'Biru muda', Color(0xFF29B6F6)),
  AccentOption('darkblue', 'Biru tua', Color(0xFF1B3A8C)),
  AccentOption('purple', 'Ungu', Color(0xFF8E44AD)),
  AccentOption('pink', 'Pink', Color(0xFFEC407A)),
  AccentOption('brown', 'Cokelat', Color(0xFF8D5A3B)),
  AccentOption('gray', 'Abu-abu', Color(0xFF757575)),
  // Hitam di tema terang, otomatis menjadi putih di tema gelap.
  AccentOption('mono', 'Hitam/Putih', Color(0xFF212121)),
];

/// Mencari pilihan berdasarkan id; `null` jika id tidak dikenal atau kustom.
AccentOption? accentOptionById(String id) {
  for (final option in kAccentOptions) {
    if (option.id == id) return option;
  }
  return null;
}
