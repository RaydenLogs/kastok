import 'package:flutter/material.dart';
import '../actions.dart';
import '../widgets/app_sidebar.dart';
import 'cashier_screen.dart';
import 'inventory_screen.dart';
import 'report_screen.dart';

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (context, index, _) => Scaffold(
        key: shellScaffoldKey,
        drawer: const AppSidebar(),
        // IndexedStack menjaga state tiap tab saat berpindah
        body: IndexedStack(
          index: index,
          children: const [CashierScreen(), InventoryScreen(), ReportScreen()],
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => tabIndex.value = i,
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
