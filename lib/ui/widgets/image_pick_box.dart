import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import 'safe_file_image.dart';

/// Kotak pemilih gambar dari kamera atau galeri.
class ImagePickBox extends StatelessWidget {
  const ImagePickBox({
    super.key,
    required this.path,
    required this.onChanged,
    this.circle = false,
    this.label = 'Tambah gambar',
  });

  final String? path;
  final ValueChanged<String?> onChanged;
  final bool circle;
  final String label;

  Future<void> _pick(BuildContext context) async {
    final hasImage = path != null && path!.trim().isNotEmpty;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surfaceOn(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_rounded,
                color: AppColors.orange,
              ),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.orange,
              ),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            if (hasImage)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                title: const Text('Hapus gambar'),
                onTap: () {
                  Navigator.pop(ctx);
                  onChanged(null);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (!context.mounted) return;
      if (picked != null) onChanged(picked.path);
    } catch (_) {
      // Izin ditolak atau pemilih dibatalkan oleh pengguna.
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = path != null && path!.trim().isNotEmpty;
    final placeholder = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_rounded,
          size: 34,
          color: AppColors.orange,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(color: AppColors.mutedOn(context), fontSize: 12.5),
          ),
        ),
      ],
    );

    final box = Container(
      width: circle ? 104 : double.infinity,
      height: circle ? 104 : 132,
      decoration: BoxDecoration(
        color: AppColors.fieldOn(context),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(22),
        border: Border.all(color: AppColors.outlineOn(context), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasImage
          ? SizedBox.expand(
              child: SafeFileImage(
                path: path,
                fallback: Icon(
                  Icons.broken_image_rounded,
                  color: AppColors.mutedOn(context),
                ),
              ),
            )
          : placeholder,
    );

    return Center(
      child: GestureDetector(
        onTap: () => _pick(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            circle ? box : SizedBox(width: double.infinity, child: box),
            if (hasImage)
              Positioned(
                right: circle ? 0 : 10,
                bottom: circle ? 0 : 10,
                child: const CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.orange,
                  child: Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
