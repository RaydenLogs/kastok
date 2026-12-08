import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import 'report_tiles.dart';

/// Kotak tanggal dibuat dan terakhir diedit di halaman detail catatan.
class NoteDates extends StatelessWidget {
  const NoteDates({super.key, required this.createdAt, required this.updatedAt});

  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineOn(context)),
      ),
      child: Column(
        children: [
          DetailRow('Dibuat', fullDateTime(createdAt)),
          DetailRow('Terakhir diedit', fullDateTime(updatedAt)),
        ],
      ),
    );
  }
}
