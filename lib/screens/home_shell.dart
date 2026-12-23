import 'package:material_ui/material_ui.dart';
import '../services/store.dart';
import 'dashboard_screen.dart';
import 'debts_screen.dart';
import 'employees_screen.dart';
import 'expenses_screen.dart';
import 'inventory_screen.dart';
import 'invoices_screen.dart';
import 'more_screen.dart';
import 'parties_screen.dart';

class HomeShell extends StatefulWidget {
  final HesabiStore store;
  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pages = [
      DashboardScreen(
        store: store,
        onNavigateTab: (i) => setState(() => _index = i),
        onOpenExpenses: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExpensesScreen(store: store)),
        ),
        onOpenParties: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PartiesScreen(store: store)),
        ),
        onOpenEmployees: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EmployeesScreen(store: store)),
        ),
      ),
      InvoicesScreen(store: store),
      DebtsScreen(store: store),
      InventoryScreen(store: store),
      MoreScreen(store: store),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'الفواتير',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'المديونيات',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'المخزون',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}
