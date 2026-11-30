import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../actions.dart';
import '../app_state.dart';
import '../theme/app_theme.dart';

// Header gradien kuning-oranye bergelombang (gaya referensi)
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showAvatar = true,
    this.child,
  });

  final String title;
  final String? subtitle;
  final bool showAvatar;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(bottom: Radius.circular(32));
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(
          painter: _WavePainter(),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: openSidebar,
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(Icons.menu_rounded, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (showAvatar)
                        ProfileAvatar(radius: 22, onTap: openProfileSheet),
                    ],
                  ),
                  if (child != null) ...[
                    const SizedBox(height: 18),
                    child!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < 7; i++) {
      final y = size.height * (0.12 + i * 0.15);
      final path = Path()..moveTo(0, y);
      for (double x = 0; x <= size.width; x += 8) {
        path.lineTo(x, y + math.sin(x / size.width * 2 * math.pi + i) * 14);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Foto profil (ikon bila belum ada foto)
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.radius = 22, this.onTap});

  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final path = AppState.instance.profile.photoPath;
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: radius,
              backgroundColor: AppColors.yolkSoft,
              backgroundImage: path == null ? null : FileImage(File(path)),
              child: path == null
                  ? Icon(Icons.person_rounded, color: AppColors.orange, size: radius * 1.1)
                  : null,
            ),
          ),
        );
      },
    );
  }
}
