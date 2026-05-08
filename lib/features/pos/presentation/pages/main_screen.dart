import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../../../inventory/presentation/bloc/inventory_bloc.dart';
import '../../../inventory/presentation/bloc/inventory_event.dart';
import '../../../inventory/presentation/bloc/inventory_state.dart';
import 'dashboard_page.dart';
import 'inventory_page.dart';
import 'pos_page.dart';
import 'analytics_page.dart';
import 'order_history_page.dart';
import '../../../business_profile/presentation/pages/business_profile_page.dart';

class MainScreen extends StatefulWidget {
  final User user;
  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  int _previousIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const DashboardPage(),
      POSPage(user: widget.user, onBack: _onBackFromPOS),
      InventoryPage(user: widget.user),
      const AnalyticsPage(),
      BusinessProfilePage(user: widget.user),
    ];

    // Centralized initial data loading
    final businessState = context.read<BusinessProfileBloc>().state;
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      final businessId = businessState.profile!.id;
      final inventoryBloc = context.read<InventoryBloc>();
      if (inventoryBloc.state is InventoryInitial) {
        inventoryBloc.add(LoadInventory(businessId));
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _previousIndex = _selectedIndex;
      _selectedIndex = index;
    });
  }

  void _onBackFromPOS() {
    setState(() {
      _selectedIndex = _previousIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: _selectedIndex == 1 ? null : SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:  isDark ? 0.2 : 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onItemTapped,
              backgroundColor: theme.cardColor,
              indicatorColor: theme.colorScheme.primary.withOpacity(0.1),
              elevation: 0,
              height: 65,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                NavigationDestination(
                  icon: Icon(
                    Icons.dashboard_outlined,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  selectedIcon: Icon(
                    Icons.dashboard,
                    color: theme.colorScheme.primary,
                  ),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.point_of_sale_outlined,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  selectedIcon: Icon(
                    Icons.point_of_sale,
                    color: theme.colorScheme.primary,
                  ),
                  label: 'POS',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.inventory_2_outlined,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  selectedIcon: Icon(
                    Icons.inventory_2,
                    color: theme.colorScheme.primary,
                  ),
                  label: 'Inventory',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.bar_chart_outlined,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  selectedIcon: Icon(
                    Icons.bar_chart,
                    color: theme.colorScheme.primary,
                  ),
                  label: 'Analytics',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.person_outline,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  selectedIcon: Icon(
                    Icons.person,
                    color: theme.colorScheme.primary,
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
