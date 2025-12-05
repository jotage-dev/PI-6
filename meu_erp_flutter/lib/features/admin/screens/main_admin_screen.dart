import 'package:flutter/material.dart';
import 'package:meu_erp_flutter/core/providers/auth_provider.dart';
import 'package:meu_erp_flutter/features/admin/screens/dashboard_screen.dart';
import 'package:meu_erp_flutter/features/admin/screens/order_management_screen.dart';
import 'package:meu_erp_flutter/features/admin/screens/product_management_screen.dart';
import 'package:meu_erp_flutter/features/admin/screens/stock_management_screen.dart';
import 'package:provider/provider.dart';

// Navegação principal do painel admin
class MainAdminScreen extends StatefulWidget {
  const MainAdminScreen({super.key});

  @override
  State<MainAdminScreen> createState() => _MainAdminScreenState();
}

class _MainAdminScreenState extends State<MainAdminScreen> {
  int _selectedIndex = 0;

  // Telas do painel
  static const List<Widget> _adminPages = <Widget>[
    DashboardScreen(),
    OrderManagementScreen(),
    ProductManagementScreen(),
    StockManagementScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() => _selectedIndex = index);
            },
            labelType: NavigationRailLabelType.selected,
            leading: Padding(
              padding: const EdgeInsets.only(bottom: 20.0, top: 8.0),
              child: IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  Provider.of<AuthProvider>(context, listen: false).logout();
                },
              ),
            ),
            destinations: const <NavigationRailDestination>[
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt),
                label: Text('Pedidos'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: Text('Produtos'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.add_business_outlined),
                selectedIcon: Icon(Icons.add_business),
                label: Text('Estoque'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _adminPages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
