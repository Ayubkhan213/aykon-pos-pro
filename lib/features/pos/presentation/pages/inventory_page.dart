import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../inventory/presentation/bloc/inventory_bloc.dart';
import '../../../inventory/presentation/bloc/inventory_event.dart';
import '../../../inventory/presentation/bloc/inventory_state.dart';
import '../../../inventory/presentation/widgets/items_tab.dart';
import '../../../inventory/presentation/widgets/categories_tab.dart';
import '../../../inventory/presentation/widgets/suppliers_tab.dart';
import '../../../inventory/presentation/widgets/stock_entries_tab.dart';

import '../../../inventory/presentation/widgets/add_category_form.dart';
import '../../../inventory/presentation/widgets/add_supplier_form.dart';
import '../../../inventory/presentation/widgets/add_product_form.dart';

class InventoryPage extends StatefulWidget {
  final User user;
  const InventoryPage({super.key, required this.user});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddForm(
    BuildContext context,
    String businessId,
    InventoryLoaded state,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return switch (_tabController.index) {
          0 => AddProductForm(
            businessId: businessId,
            categories: state.categories,
          ),
          1 => AddCategoryForm(businessId: businessId),
          2 => AddSupplierForm(businessId: businessId),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BusinessProfileBloc, BusinessProfileState>(
      builder: (context, businessState) {
        if (businessState is BusinessProfileLoaded &&
            businessState.profile != null) {
          final businessId = businessState.profile!.id;

          return BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, inventoryState) {
              if (inventoryState is InventoryInitial) {
                context.read<InventoryBloc>().add(LoadInventory(businessId));
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (inventoryState is InventoryLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (inventoryState is InventoryLoaded) {
                return Scaffold(
                  appBar: AppBar(
                    title: const AppText(
                      'Inventory',
                      style: AppTextStyle.h3,
                      fontWeight: FontWeight.bold,
                    ),
                    bottom: TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(text: 'Items'),
                        Tab(text: 'Categories'),
                        Tab(text: 'Suppliers'),
                        Tab(text: 'Stock Entries'),
                      ],
                    ),
                  ),
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      ItemsTab(
                        products: inventoryState.products,
                        suppliers: inventoryState.suppliers,
                      ),
                      CategoriesTab(categories: inventoryState.categories),
                      SuppliersTab(suppliers: inventoryState.suppliers),
                      StockEntriesTab(entries: inventoryState.stockEntries),
                    ],
                  ),
                  floatingActionButton: _tabController.index < 3 
                    ? FloatingActionButton.extended(
                        onPressed: () =>
                            _showAddForm(context, businessId, inventoryState),
                        label: const Text('Add New'),
                        icon: const Icon(Icons.add),
                      )
                    : null,
                );
              }

              return const Scaffold(
                body: Center(child: Text('Error loading inventory')),
              );
            },
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
