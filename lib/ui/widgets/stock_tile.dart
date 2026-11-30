import 'dart:io';

import 'package:flutter/material.dart';

import '../dummy_data.dart';
import '../format.dart';
import '../theme/app_theme.dart';

// Baris produk di halaman Stok
class StockTile extends StatelessWidget {
  const StockTile({
    super.key,
    required this.product,
    required this.onRestock,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onRestock; // tombol +10
  final VoidCallback onTap; // buka form ubah

  @override
  Widget build(BuildContext context) {
    final low = product.isLow;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _Thumb(product: product),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOn(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${rupiah(product.price)} • ${product.category}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedOn(context),
                        ),
                      ),
                      if (low) ...[
                        const SizedBox(height: 6),
                        _LowBadge(isOut: product.isOut),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${product.stock}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: low ? AppColors.danger : AppColors.orangeDeep,
                      ),
                    ),
                    Text(
                      'Stok',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedOn(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Material(
                  color: AppColors.orangeSoft,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: onRestock,
                    child: const SizedBox(
                      width: 52,
                      height: 40,
                      child: Center(
                        child: Text(
                          '+10',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.orangeDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(product.icon, color: AppColors.orange);
    return Container(
      width: 54,
      height: 54,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.yolkSoft, AppColors.orangeSoft],
        ),
      ),
      child: product.imagePath == null
          ? icon
          : Image.file(
              File(product.imagePath!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => icon,
            ),
    );
  }
}

class _LowBadge extends StatelessWidget {
  const _LowBadge({required this.isOut});

  final bool isOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOut ? 'Habis' : 'Menipis',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.danger,
        ),
      ),
    );
  }
}
