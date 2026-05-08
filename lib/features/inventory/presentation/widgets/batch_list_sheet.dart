import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pos/features/business_profile/presentation/bloc/business_profile_bloc.dart';
import 'package:pos/features/business_profile/presentation/bloc/business_profile_state.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../domain/entities/product.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';
import '../bloc/inventory_state.dart';

class BatchListSheet extends StatefulWidget {
  final Product product;

  const BatchListSheet({super.key, required this.product});

  @override
  State<BatchListSheet> createState() => _BatchListSheetState();
}

class _BatchListSheetState extends State<BatchListSheet> {
  @override
  void initState() {
    super.initState();
    context.read<InventoryBloc>().add(LoadProductBatches(widget.product.id!));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.layers_outlined, color: Colors.blue),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Product Batches',
                    style: AppTextStyle.h3,
                    fontWeight: FontWeight.bold,
                  ),
                  AppText(
                    widget.product.name,
                    style: AppTextStyle.bodySmall,
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BlocBuilder<InventoryBloc, InventoryState>(
              builder: (context, state) {
                if (state is InventoryError) {
                  return Center(child: Text(state.message));
                }
                if (state is! InventoryLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }

                final batches = state.selectedProductBatches;
                if (batches.isEmpty) {
                  return const Center(
                    child: AppText('No active batches for this product'),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: batches.length,
                  itemBuilder: (context, index) {
                    final batch = batches[index];
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText(
                                'Batch: ${batch.batchNumber ?? "B-${batch.id}"}',
                                style: AppTextStyle.bodyLarge,
                                fontWeight: FontWeight.bold,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: AppText(
                                  '${batch.currentQty} / ${batch.initialQty}',
                                  style: AppTextStyle.caption,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _batchStat(
                                'True Cost',
                                '\$${batch.trueCostPerUnit.toStringAsFixed(2)}',
                              ),
                              _batchStat(
                                'Date',
                                DateFormat('dd MMM yy').format(batch.createdAt),
                              ),
                              if (batch.expiryDate != null)
                                _batchStat(
                                  'Expiry',
                                  DateFormat(
                                    'dd MMM yy',
                                  ).format(batch.expiryDate!),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _showBatchAdjustment(batch, 'IN'),
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 18,
                                    color: Colors.green,
                                  ),
                                  label: const Text(
                                    'Stock In',
                                    style: TextStyle(color: Colors.green),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.green),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _showBatchAdjustment(batch, 'OUT'),
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 18,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    'Stock Out',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.red),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showBatchAdjustment(dynamic batch, String type) {
    final qtyController = TextEditingController();
    final noteController = TextEditingController(
      text: type == 'IN' ? 'Manual batch stock in' : 'Manual batch stock out',
    );

    final businessState = context.read<BusinessProfileBloc>().state;
    final businessId = businessState is BusinessProfileLoaded
        ? businessState.profile!.id
        : '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(
          type == 'IN' ? 'Stock In to Batch' : 'Stock Out from Batch',
          style: AppTextStyle.h3,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              'Batch: ${batch.batchNumber ?? "B-${batch.id}"}',
              style: AppTextStyle.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                hintText: 'Enter quantity to ${type.toLowerCase()}',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = double.tryParse(qtyController.text) ?? 0.0;
              if (qty <= 0) return;

              context.read<InventoryBloc>().add(
                AdjustBatchStockEvent(
                  batchId: batch.id!,
                  productId: widget.product.id!,
                  quantity: type == 'IN' ? qty : -qty,
                  type: type,
                  notes: noteController.text,
                  businessId: businessId,
                ),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: type == 'IN' ? Colors.green : Colors.red,
            ),
            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _batchStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(label, style: AppTextStyle.caption, color: Colors.grey),
        AppText(
          value,
          style: AppTextStyle.bodyMedium,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }
}
