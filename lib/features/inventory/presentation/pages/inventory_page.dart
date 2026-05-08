import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';
import '../bloc/inventory_state.dart';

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
      BuildContext context, String businessId, InventoryLoaded state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        switch (_tabController.index) {
          case 0:
            return AddProductForm(
                categories: state.categories, businessId: businessId);
          case 1:
            return AddCategoryForm(businessId: businessId);
          case 2:
            return AddSupplierForm(businessId: businessId);
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BusinessProfileBloc, BusinessProfileState>(
      builder: (context, businessState) {
        if (businessState is BusinessProfileLoaded && businessState.profile != null) {
          final businessId = businessState.profile!.id;

          return BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, inventoryState) {
              if (inventoryState is InventoryLoading || inventoryState is InventoryInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (inventoryState is InventoryLoaded) {
                return Scaffold(
                  appBar: AppBar(
                    title: const AppText('Inventory Management',
                        style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(80),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start, // Ensures tabs can expand
                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.grey,
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 20),
                          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
                          tabs: const [
                            Tab(
                              icon: Icon(Icons.inventory_2_outlined, size: 20),
                              text: 'Items',
                              iconMargin: EdgeInsets.only(bottom: 4),
                            ),
                            Tab(
                              icon: Icon(Icons.category_outlined, size: 20),
                              text: 'Categories',
                              iconMargin: EdgeInsets.only(bottom: 4),
                            ),
                            Tab(
                              icon: Icon(Icons.local_shipping_outlined, size: 20),
                              text: 'Suppliers',
                              iconMargin: EdgeInsets.only(bottom: 4),
                            ),
                            Tab(
                              icon: Icon(Icons.history_outlined, size: 20),
                              text: 'Stock Entries',
                              iconMargin: EdgeInsets.only(bottom: 4),
                            ),
                          ],
                        ),
                      ),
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
                  floatingActionButton: ListenableBuilder(
                    listenable: _tabController,
                    builder: (context, child) {
                      return _tabController.index < 3
                          ? FloatingActionButton.extended(
                              onPressed: () => _showAddForm(
                                  context, businessId, inventoryState),
                              label: const Text('Add New'),
                              icon: const Icon(Icons.add),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                );
              }

              if (inventoryState is InventoryError) {
                return Center(child: Text(inventoryState.message));
              }

              return const Center(child: Text('Something went wrong'));
            },
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
