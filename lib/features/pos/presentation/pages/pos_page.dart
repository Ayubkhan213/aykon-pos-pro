import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_notification.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../inventory/presentation/bloc/inventory_bloc.dart';
import '../../../inventory/presentation/bloc/inventory_event.dart';
import '../../../inventory/presentation/bloc/inventory_state.dart';
import '../../../inventory/domain/entities/product.dart';
import '../../../inventory/domain/entities/category.dart';
import '../../../inventory/domain/entities/variant.dart';
import '../widgets/area_calculator_dialog.dart';
import '../widgets/price_selection_dialog.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import 'checkout_payment_page.dart';
import 'order_history_page.dart';
import 'package:pos/features/pos/domain/entities/cart_item.dart';
import 'package:pos/features/business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../../core/common/widgets/app_image.dart';
import '../../../../core/common/widgets/app_button.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/service_locator.dart';
import '../bloc/customer_bloc.dart';
import '../widgets/customer_selection_widget.dart';

class POSPage extends StatefulWidget {
  final User user;
  final VoidCallback? onBack;
  const POSPage({super.key, required this.user, this.onBack});

  @override
  State<POSPage> createState() => _POSPageState();
}

class _POSPageState extends State<POSPage> {
  String _searchQuery = '';
  int? _selectedCategoryId;
  bool _isSearching = false;
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<CustomerBloc>(),
      child: BlocBuilder<BusinessProfileBloc, BusinessProfileState>(
        builder: (context, businessState) {
        if (businessState is BusinessProfileLoaded && businessState.profile != null) {
          final businessId = businessState.profile!.id;
          
          return BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, inventoryState) {
              if (inventoryState is InventoryInitial || inventoryState is InventoryLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (inventoryState is InventoryLoaded) {
                final filteredProducts = inventoryState.products.where((p) {
                  final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesCategory = _selectedCategoryId == null || p.categoryId == _selectedCategoryId;
                  return matchesSearch && matchesCategory;
                }).toList();

                return Scaffold(
                  appBar: AppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: widget.onBack,
                    ),
                    title: _isSearching 
                      ? TextField(
                          controller: _searchController,
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'Search items...',
                            border: InputBorder.none,
                          ),
                          onChanged: (v) => setState(() => _searchQuery = v),
                        )
                      : const AppText('Point of Sale', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                    actions: [
                      if (_isSearching)
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              _isSearching = false;
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () => setState(() => _isSearching = true),
                        ),
                      _buildHeaderAction(
                        icon: Icons.pending_actions,
                        label: 'Pending',
                        color: Colors.orange,
                        onTap: () => Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (context) => const OrderHistoryPage(initialTabIndex: 3))
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  body: Column(
                    children: [
                      _buildCategoryHeader(inventoryState.categories),
                      Expanded(
                        child: _buildProductGrid(filteredProducts),
                      ),
                    ],
                  ),
                  bottomNavigationBar: _buildBottomCartBar(businessId),
                );
              }

              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            },
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    ),
    );
  }

  Widget _buildCategoryHeader(List<Category> categories) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _buildCategoryChip(null, 'All');
          final category = categories[index - 1];
          return _buildCategoryChip(category.id, category.name);
        },
      ),
    );
  }

  Widget _buildBottomCartBar(String businessId) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state is! CartUpdated || state.items.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5)),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText('${state.items.length} Items Selected', style: AppTextStyle.bodySmall, color: Colors.grey),
                    AppText('\$${state.totalAmount.toStringAsFixed(2)}', 
                      style: AppTextStyle.h3, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                  ],
                ),
                const Spacer(),
                AppButton(
                  text: 'View Cart',
                  icon: Icons.shopping_cart,
                  width: 150,
                  onPressed: () => _showCartSheet(context, businessId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            AppText(label, style: AppTextStyle.caption, fontWeight: FontWeight.bold, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(int? id, String label) {
    final isSelected = _selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategoryId = selected ? id : null;
          });
        },
        selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        labelStyle: TextStyle(
          color: isSelected ? Theme.of(context).colorScheme.primary : null,
          fontWeight: isSelected ? FontWeight.bold : null,
        ),
      ),
    );
  }

  Widget _buildProductGrid(List<Product> products) {
    if (products.isEmpty) {
      return const Center(child: AppText('No items found', style: AppTextStyle.bodyMedium));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () {
        if (product.currentStock <= 0 && !product.hasVariants) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${product.name} is out of stock')),
          );
          return;
        }

        if (product.hasVariants) {
          _showVariantSelector(product);
        } else if (product.unitType == 'sqft') {
          _showAreaCalculator(product);
        } else {
          _showPriceSelector(product);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppImage(
              imagePath: product.imagePath,
              width: double.infinity,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(product.name, style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: AppText('Stock: ${product.currentStock} ${product.unitType}', 
                        style: AppTextStyle.bodySmall,
                        color: product.currentStock <= 0 ? Colors.red : null,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (product.currentStock <= 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const AppText('OUT OF STOCK', style: AppTextStyle.caption, color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText('\$${product.defaultSalePrice.toStringAsFixed(2)}', 
                            style: AppTextStyle.bodyLarge, 
                            fontWeight: FontWeight.bold, 
                            color: product.currentStock <= 0 ? Colors.grey : Theme.of(context).colorScheme.primary
                          ),
                          if (product.minSalePrice > 0)
                            AppText('\$${product.minSalePrice.toInt()}-\$${product.maxSalePrice.toInt()}', 
                              style: AppTextStyle.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: product.currentStock <= 0 ? Colors.grey : Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showVariantSelector(Product product) {
    context.read<InventoryBloc>().add(LoadProductVariants(product.id!));
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
          if (state is! InventoryLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final variants = state.selectedProductVariants;

          return Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText('Select Option: ${product.name}', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                const SizedBox(height: 24),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.8,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: variants.length,
                    itemBuilder: (context, index) {
                      final variant = variants[index];
                      return AppCard(
                        onTap: () {
                          if (variant.stock <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${variant.name} is out of stock')),
                            );
                            return;
                          }
                          Navigator.pop(context);
                          if (product.unitType == 'sqft') {
                            _showAreaCalculator(product, variant: variant);
                          } else {
                            _showPriceSelector(product, variant: variant);
                          }
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              child: AppImage(
                                imagePath: variant.imagePath,
                                placeholder: const Icon(Icons.palette_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                            AppText(variant.name, style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
                            AppText('Stock: ${variant.stock}', 
                              style: AppTextStyle.caption,
                              color: variant.stock <= 0 ? Colors.red : null,
                            ),
                            if (variant.priceOverride != null)
                              AppText('\$${variant.priceOverride!.toStringAsFixed(2)}', 
                                style: AppTextStyle.bodyMedium, 
                                color: Theme.of(context).colorScheme.primary
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAreaCalculator(Product product, {ProductVariant? variant}) {
    showDialog(
      context: context,
      builder: (_) => AreaCalculatorDialog(
        product: product,
        variant: variant,
        onConfirm: (qty, width, length, variantId, unitPrice) {
          final item = CartItem(
            id: const Uuid().v4(),
            product: product,
            variant: variant,
            quantity: qty,
            unitPrice: unitPrice,
            roomWidth: width,
            roomLength: length,
          );
          context.read<CartBloc>().add(AddToCart(item));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Added ${qty.toStringAsFixed(2)} ${product.unitType} of ${product.name} to cart')),
          );
        },
      ),
    );
  }

  void _showPriceSelector(Product product, {ProductVariant? variant}) {
    showDialog(
      context: context,
      builder: (_) => PriceSelectionDialog(
        product: product,
        variant: variant,
        onConfirm: (qty, unitPrice, variantId) {
          final item = CartItem(
            id: const Uuid().v4(),
            product: product,
            variant: variant,
            quantity: qty,
            unitPrice: unitPrice,
          );
          context.read<CartBloc>().add(AddToCart(item));
          AppNotification.show(
            context,
            title: 'Added to Cart',
            message: '${qty.toInt()} ${product.unitType} of ${product.name}',
            type: NotificationType.success,
          );
        },
      ),
    );
  }

  void _showCartSheet(BuildContext context, String businessId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CustomerBloc>(),
        child: _CartSheet(businessId: businessId),
      ),
    );
  }
}

class _CartSheet extends StatelessWidget {
  final String businessId;
  const _CartSheet({required this.businessId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CheckoutSuccess) {
          Navigator.pop(context);
          context.read<InventoryBloc>().add(LoadInventory(businessId));
          AppNotification.show(
            context,
            title: 'Success',
            message: 'Sale completed successfully! Stock updated.',
            type: NotificationType.success,
          );
        } else if (state is CheckoutError) {
          AppNotification.show(
            context,
            title: 'Checkout Failed',
            message: state.message,
            type: NotificationType.error,
          );
        }
      },
      builder: (context, state) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText('Shopping Cart', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomerSelectionWidget(businessId: businessId),
              const Divider(height: 32),
              _buildCartContent(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartContent(BuildContext context, CartState state) {
    List<CartItem> items = [];
    double total = 0.0;
    if (state is CartUpdated) {
      items = state.items;
      total = state.totalAmount;
    }

    if (items.isEmpty) {
      return const Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              AppText('Your cart is empty', style: AppTextStyle.bodyLarge, color: Colors.grey),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 32),
              itemBuilder: (context, index) {
                final item = items[index];
                return Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: item.product.imagePath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AppImage(imagePath: item.product.imagePath!, fit: BoxFit.cover),
                            )
                          : const Icon(Icons.image_outlined),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(item.product.name, style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
                          if (item.variant != null)
                            AppText('Variant: ${item.variant!.name}', style: AppTextStyle.caption),
                          if (item.roomWidth != null)
                            AppText('Size: ${item.roomWidth} x ${item.roomLength} ft', style: AppTextStyle.caption),
                          AppText(
                            '${item.quantity.toStringAsFixed(2)} ${item.product.unitType} x \$${item.unitPrice.toStringAsFixed(2)}',
                            style: AppTextStyle.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppText('\$${item.total.toStringAsFixed(2)}', style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => context.read<CartBloc>().add(RemoveFromCart(item.id)),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText('Total Amount:', style: AppTextStyle.h3),
              AppText('\$${total.toStringAsFixed(2)}', 
                style: AppTextStyle.h2, 
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (state is CheckoutLoading)
            const Center(child: CircularProgressIndicator())
          else
            Column(
              children: [
                AppButton(
                  text: 'Save as Pending',
                  onPressed: () {
                    context.read<CartBloc>().add(SavePending(businessId));
                  },
                  width: double.infinity,
                  backgroundColor: Colors.orange,
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Complete Payment & Checkout',
                  onPressed: () {
                    final customerBloc = context.read<CustomerBloc>();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: customerBloc,
                          child: CheckoutPaymentPage(
                            totalAmount: total,
                            businessId: businessId,
                          ),
                        ),
                      ),
                    );
                  },
                  width: double.infinity,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
