import 'package:flutter/material.dart';

import '../screens/cashier_screen.dart';
import '../screens/inventory_screen.dart';
import '../screens/notes_screen.dart';
import '../screens/report_screen.dart';
import '../widgets/app_sidebar.dart';
import 'app_navigator.dart';

/// Kerangka navigasi utama dengan Sidebar Drawer dan Bottom Navigation Bar.
class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (context, index, _) => Scaffold(
        key: shellScaffoldKey,
        drawer: const AppSidebar(),
        // IndexedStack menjaga posisi scroll dan state keranjang tiap tab.
        body: IndexedStack(
          index: index,
          children: const [
            CashierScreen(),
            InventoryScreen(),
            NotesScreen(),
            ReportScreen(),
          ],
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (selected) => tabIndex.value = selected,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.point_of_sale_rounded),
                label: 'Kasir',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: 'Stok',
              ),
              NavigationDestination(
                icon: Icon(Icons.sticky_note_2_outlined),
                selectedIcon: Icon(Icons.sticky_note_2_rounded),
                label: 'Catatan',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Laporan',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
