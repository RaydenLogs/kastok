import 'dart:io';

import 'package:flutter/material.dart';

import '../dummy_data.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import 'round_button.dart';

// Kartu produk di Kasir: tap = tambah, stepper kurangi/tambah, tap angka = isi jumlah
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    required this.onEditQty,
  });

  final Product product;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onEditQty;

  @override
  Widget build(BuildContext context) {
    final out = product.isOut;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onAdd,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Thumb(product: product)),
                const SizedBox(height: 10),
                _StockLabel(product: product),
                const SizedBox(height: 2),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: out
                        ? AppColors.mutedOn(context)
                        : AppColors.textOn(context),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          rupiah(product.price),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: out
                                ? AppColors.mutedOn(context)
                                : AppColors.orangeDeep,
                          ),
                        ),
                      ),
                    ),
                    if (!out)
                      _Stepper(
                        qty: qty,
                        onAdd: onAdd,
                        onRemove: onRemove,
                        onEditQty: onEditQty,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    required this.onEditQty,
  });

  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onEditQty;

  @override
  Widget build(BuildContext context) {
    if (qty == 0) {
      return RoundButton(
        icon: Icons.add_rounded,
        onTap: onAdd,
        size: 34,
        filled: true,
      );
    }
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundButton(icon: Icons.remove_rounded, onTap: onRemove, size: 28),
          GestureDetector(
            onTap: onEditQty,
            child: SizedBox(
              width: 26,
              child: Text(
                '$qty',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.text,
                ),
              ),
            ),
          ),
          RoundButton(
            icon: Icons.add_rounded,
            onTap: onAdd,
            size: 28,
            filled: true,
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final icon = Center(
      child: Icon(product.icon, size: 46, color: AppColors.orange),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.yolkSoft, AppColors.orangeSoft],
              ),
            ),
          ),
          if (product.imagePath != null)
            Image.file(
              File(product.imagePath!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => icon,
            )
          else
            icon,
          if (product.isOut)
            Container(
              color: Colors.white.withValues(alpha: 0.7),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'HABIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StockLabel extends StatelessWidget {
  const _StockLabel({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final low = product.isLow;
    final color = product.isOut
        ? AppColors.mutedOn(context)
        : low
        ? AppColors.danger
        : AppColors.orange;
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          product.isOut ? 'Stok habis' : '${product.stock} tersisa',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
