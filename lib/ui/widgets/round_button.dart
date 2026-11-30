import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Tombol bulat kecil (+ / -)
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 36,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Material(
      color: disabled
          ? AppColors.fieldOn(context)
          : filled
          ? AppColors.orange
          : AppColors.surfaceOn(context),
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.52,
            color: disabled
                ? AppColors.mutedOn(context)
                : filled
                ? Colors.white
                : AppColors.orange,
          ),
        ),
      ),
    );
  }
}
