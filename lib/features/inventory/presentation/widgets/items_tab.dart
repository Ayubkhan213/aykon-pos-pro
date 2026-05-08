import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos/features/inventory/domain/entities/variant.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_image.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/supplier.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';
import '../bloc/inventory_state.dart';
import 'stock_in_form.dart';
import 'stock_adjustment_sheet.dart';
import 'batch_list_sheet.dart';

class ItemsTab extends StatelessWidget {
  final List<Product> products;
  final List<Supplier> suppliers;
  const ItemsTab({super.key, required this.products, required this.suppliers});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Center(
        child: AppText('No products found', style: AppTextStyle.bodyLarge),
      );
    }

    final businessState = context.read<BusinessProfileBloc>().state;
    final String businessId = businessState is BusinessProfileLoaded ? businessState.profile!.id : '';

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          onTap: () => _showOptions(context, product, businessId),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 48,
                height: 48,
                child: AppImage(
                  imagePath: product.imagePath,
                  placeholder: Container(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    child: const Icon(Icons.inventory_2_outlined),
                  ),
                ),
              ),
            ),
            title: AppText(
              product.name,
              style: AppTextStyle.bodyLarge,
              fontWeight: FontWeight.bold,
            ),
            subtitle: AppText(
              'Stock: ${product.currentStock} ${product.unitType} | Avg Price: \$${product.defaultSalePrice.toStringAsFixed(2)}',
              style: AppTextStyle.bodySmall,
            ),
            trailing: const Icon(Icons.more_vert),
          ),
        );
      },
    );
  }

  void _showOptions(BuildContext context, Product product, String businessId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(product.name, style: AppTextStyle.h3, fontWeight: FontWeight.bold),
            const SizedBox(height: 24),
            _optionTile(
              context, 
              icon: Icons.add_business_outlined, 
              title: 'Stock In', 
              color: Colors.green,
              onTap: () {
                Navigator.pop(context);
                _showStockIn(context, product);
              }
            ),
            _optionTile(
              context, 
              icon: Icons.remove_circle_outline, 
              title: 'Stock Out', 
              color: Colors.red,
              onTap: () {
                Navigator.pop(context);
                _showStockOut(context, product, businessId);
              }
            ),
            _optionTile(
              context, 
              icon: Icons.layers_outlined, 
              title: 'View Batches', 
              color: Colors.blue,
              onTap: () {
                Navigator.pop(context);
                _showBatches(context, product);
              }
            ),
          ],
        ),
      ),
    );
  }

  Widget _optionTile(BuildContext context, {required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: AppText(title, style: AppTextStyle.bodyMedium, fontWeight: FontWeight.bold),
      trailing: const Icon(Icons.chevron_right, size: 18),
    );
  }

  void _showStockIn(BuildContext context, Product product) {
    if (product.hasVariants) {
      context.read<InventoryBloc>().add(LoadProductVariants(product.id!));
    }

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
          return StockInForm(
            product: product,
            suppliers: suppliers,
            variants: variants,
          );
        },
      ),
    );
  }

  void _showStockOut(BuildContext context, Product product, String businessId) {
    final qtyController = TextEditingController();
    final noteController = TextEditingController(text: 'Manual stock out');
    int? selectedVariantId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText('Stock Out: ${product.name}', style: AppTextStyle.h3),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (product.hasVariants) ...[
                const AppText('Select Variant (Optional)', style: AppTextStyle.caption),
                const SizedBox(height: 8),
                FutureBuilder<List<ProductVariant>>(
                  future: context.read<InventoryBloc>().repository.getVariants(product.id!),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const CircularProgressIndicator();
                    return DropdownButton<int>(
                      isExpanded: true,
                      value: selectedVariantId,
                      hint: const Text('All Variants'),
                      items: [
                        const DropdownMenuItem<int>(value: null, child: Text('All Variants')),
                        ...snapshot.data!.map((v) => DropdownMenuItem<int>(
                          value: v.id,
                          child: Text('${v.name} (Stock: ${v.stock})'),
                        )),
                      ],
                      onChanged: (val) => setDialogState(() => selectedVariantId = val),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  hintText: 'Enter quantity to remove',
                  suffixText: product.unitType,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final qty = double.tryParse(qtyController.text) ?? 0.0;
                if (qty <= 0) return;

                context.read<InventoryBloc>().add(ManualStockOutEvent(
                  productId: product.id!,
                  quantity: qty,
                  notes: noteController.text,
                  variantId: selectedVariantId,
                  businessId: businessId,
                ));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirm', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showBatches(BuildContext context, Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BatchListSheet(product: product),
    );
  }
}
