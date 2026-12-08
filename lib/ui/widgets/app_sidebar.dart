import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import 'app_header.dart';

/// Drawer navigasi cepat dan ringkasan profil toko.
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  void _run(VoidCallback action) {
    closeSidebar();
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surfaceOn(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const _SidebarHeader(),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: tabIndex,
              builder: (context, currentTab, _) => ListView(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
                children: [
                  const _Section('Menu'),
                  _Tile(
                    icon: Icons.point_of_sale_rounded,
                    label: 'Kasir',
                    selected: currentTab == 0,
                    onTap: () => _run(() => tabIndex.value = 0),
                  ),
                  _Tile(
                    icon: Icons.inventory_2_rounded,
                    label: 'Stok',
                    selected: currentTab == 1,
                    onTap: () => _run(() => tabIndex.value = 1),
                  ),
                  _Tile(
                    icon: Icons.sticky_note_2_rounded,
                    label: 'Catatan',
                    selected: currentTab == 2,
                    onTap: () => _run(() => tabIndex.value = 2),
                  ),
                  _Tile(
                    icon: Icons.bar_chart_rounded,
                    label: 'Laporan',
                    selected: currentTab == 3,
                    onTap: () => _run(() => tabIndex.value = 3),
                  ),
                  const _Section('Aksi Cepat'),
                  _Tile(
                    icon: Icons.add_box_rounded,
                    label: 'Tambah Produk',
                    onTap: () => _run(openAddChooser),
                  ),
                  _Tile(
                    icon: Icons.playlist_add_rounded,
                    label: 'Tambah Stok',
                    onTap: () => _run(() => openAdjustStock(StockMode.add)),
                  ),
                  _Tile(
                    icon: Icons.remove_circle_outline_rounded,
                    label: 'Kurangi Stok',
                    onTap: () => _run(() => openAdjustStock(StockMode.reduce)),
                  ),
                  _Tile(
                    icon: Icons.receipt_long_rounded,
                    label: 'Catat Pengeluaran',
                    onTap: () => _run(openExpenseSheet),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: AppColors.outlineOn(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  _Tile(
                    icon: Icons.settings_rounded,
                    label: 'Pengaturan',
                    onTap: () => _run(openSettings),
                  ),
                  _Tile(
                    icon: Icons.logout_rounded,
                    label: 'Keluar',
                    danger: true,
                    onTap: () => _run(confirmLogout),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: InkWell(
          onTap: () {
            closeSidebar();
            openProfileSheet();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: ListenableBuilder(
              listenable: AppState.instance,
              builder: (context, _) {
                final profile = AppState.instance.profile;
                return Row(
                  children: [
                    const ProfileAvatar(radius: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onAccent,
                            ),
                          ),
                          Text(
                            '${profile.role} • ${profile.shop}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.onAccent.withValues(alpha: 0.9),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.onAccent,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: AppColors.mutedOn(context),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final textColor = danger
        ? AppColors.danger
        : selected
        ? AppColors.orangeDeep
        : AppColors.textOn(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? AppColors.orangeSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: danger ? AppColors.danger : AppColors.orange,
                  size: 24,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: textColor,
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
