import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Tombol filter bulat dengan indikator titik merah ketika filter sedang aktif.
class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.active,
    required this.onTap,
  });

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.surfaceOn(context),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const SizedBox(
              width: 50,
              height: 50,
              child: Icon(Icons.tune_rounded, color: AppColors.orange),
            ),
          ),
        ),
        if (active)
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
