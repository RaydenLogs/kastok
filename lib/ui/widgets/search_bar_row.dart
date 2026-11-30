import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'filter_button.dart';

/// Bar pencarian produk bersama tombol filter yang dipakai di Kasir dan Stok.
class SearchBarRow extends StatelessWidget {
  const SearchBarRow({
    super.key,
    required this.controller,
    required this.filterActive,
    required this.onChanged,
    required this.onFilter,
    this.outlined = false,
  });

  final TextEditingController controller;
  final bool filterActive;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final borderSide = outlined
        ? BorderSide(color: AppColors.outlineOn(context))
        : BorderSide.none;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: borderSide,
    );

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'Cari produk',
              hintStyle: TextStyle(color: AppColors.mutedOn(context)),
              fillColor: AppColors.fieldOn(context),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.mutedOn(context),
              ),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.mutedOn(context),
                      ),
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: border,
              enabledBorder: border,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: outlined
                    ? const BorderSide(color: AppColors.orange, width: 1.5)
                    : BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        FilterButton(active: filterActive, onTap: onFilter),
      ],
    );
  }
}
