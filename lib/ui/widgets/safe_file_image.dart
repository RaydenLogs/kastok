import 'dart:io';

import 'package:flutter/material.dart';

/// Menampilkan gambar lokal dengan aman dan langsung jatuh ke [fallback] bila path kosong atau file hilang.
class SafeFileImage extends StatelessWidget {
  const SafeFileImage({
    super.key,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  final String? path;
  final Widget fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return fallback;
    }

    return Image.file(
      File(trimmed),
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
