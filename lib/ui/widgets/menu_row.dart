import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Baris menu seragam (ikon bulat, judul, nilai opsional, panah) untuk profil dan pengaturan.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? value; // Nilai saat ini, tampil di kiri panah
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textOn(context);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: danger ? AppColors.dangerSoft : AppColors.orangeSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: danger ? AppColors.danger : AppColors.orange,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.w600, color: color),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value!,
              style: TextStyle(fontSize: 13, color: AppColors.mutedOn(context)),
            ),
          Icon(Icons.chevron_right_rounded, color: AppColors.mutedOn(context)),
        ],
      ),
    );
  }
}
