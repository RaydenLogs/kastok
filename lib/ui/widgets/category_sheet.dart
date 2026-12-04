import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';
import '../screens/category_detail_screen.dart';
import 'app_sheet.dart';
import 'category_form_dialog.dart';
import 'safe_file_image.dart';

/// Bottom sheet daftar kategori produk; ketuk satu kategori untuk membuka halaman detailnya.
class CategorySheet extends StatelessWidget {
  const CategorySheet({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Kategori Produk',
      subtitle: 'Kelola kategori dan produk di dalamnya',
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () => showCategoryFormDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah Kategori'),
              ),
              const SizedBox(height: 8),
              if (state.categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Belum ada kategori',
                      style: TextStyle(color: AppColors.mutedOn(context)),
                    ),
                  ),
                )
              else
                for (final name in state.categories)
                  _CategoryRow(
                    name: name,
                    count: state.productCountOf(name),
                    imagePath: state.categoryImages[name],
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.name,
    required this.count,
    required this.imagePath,
  });

  final String name;
  final int count;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => CategoryDetailScreen(categoryName: name),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CategoryAvatar(name: name, imagePath: imagePath),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.textOn(context),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count produk',
            style: TextStyle(fontSize: 13, color: AppColors.mutedOn(context)),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.mutedOn(context)),
        ],
      ),
    );
  }
}

/// Avatar bulat kategori: foto jika ada, jika tidak ikon bawaan.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.name,
    required this.imagePath,
    this.size = 40,
  });

  final String name;
  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.orangeSoft,
        shape: BoxShape.circle,
      ),
      child: SafeFileImage(
        path: imagePath,
        fallback: Icon(
          categoryIcon(name),
          size: size * 0.5,
          color: AppColors.orange,
        ),
      ),
    );
  }
}
