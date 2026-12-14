import 'dart:async';

import 'package:flutter/material.dart';
import '../../controllers/admin_navigation_controller.dart';
import '../../services/inventory_sync_service.dart';
import '../widgets/app_navigation.dart';
import 'customers_screen.dart';
import 'dashboard_screen.dart';
import 'more_screen.dart';
import 'orders_screen.dart';
import 'products_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final controller = AdminNavigationController();
  late final InventorySyncService inventorySync;

  @override
  void initState() {
    super.initState();
    inventorySync = InventorySyncService()..start();
  }

  @override
  void dispose() {
    controller.dispose();
    unawaited(inventorySync.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final wide = MediaQuery.sizeOf(context).width >= 900;
      final screens = [
        DashboardScreen(onViewOrders: () => controller.select(2)),
        const ProductsScreen(),
        const OrdersScreen(),
        const CustomersScreen(),
        const MoreScreen(),
      ];
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              if (wide)
                AppSidebar(
                  selectedIndex: controller.selectedIndex,
                  onSelected: controller.select,
                ),
              Expanded(
                child: IndexedStack(
                  index: controller.selectedIndex,
                  children: screens,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : AppBottomNavigation(
                selectedIndex: controller.selectedIndex,
                onSelected: controller.select,
              ),
      );
    },
  );
}
