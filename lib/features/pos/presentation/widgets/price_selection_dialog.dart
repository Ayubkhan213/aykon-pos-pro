import 'package:flutter/material.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../inventory/domain/entities/product.dart';
import '../../../inventory/domain/entities/variant.dart';

class PriceSelectionDialog extends StatefulWidget {
  final Product product;
  final ProductVariant? variant;
  final Function(double quantity, double unitPrice, int? variantId) onConfirm;

  const PriceSelectionDialog({
    super.key,
    required this.product,
    this.variant,
    required this.onConfirm,
  });

  @override
  State<PriceSelectionDialog> createState() => _PriceSelectionDialogState();
}

class _PriceSelectionDialogState extends State<PriceSelectionDialog> {
  final _qtyController = TextEditingController(text: '1');
  final _profitController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _profitController.text = '0';
  }

  @override
  Widget build(BuildContext context) {
    final avgCost = widget.product.defaultSalePrice;
    final currentProfit = double.tryParse(_profitController.text) ?? widget.product.minProfit;
    final finalUnitPrice = avgCost + currentProfit;
    final qty = double.tryParse(_qtyController.text) ?? 1.0;
    final totalAmount = qty * finalUnitPrice;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText('Select Quantity & Profit', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
              const SizedBox(height: 8),
              AppText('Item: ${widget.product.name} ${widget.variant != null ? '(${widget.variant!.name})' : ''}', 
                style: AppTextStyle.bodySmall
              ),
              const Divider(height: 32),
              
              const AppText('1. Quantity', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Enter Quantity',
                hint: '1',
                controller: _qtyController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.add_shopping_cart),
                onChanged: (_) => setState(() {}),
              ),
              
              const Divider(height: 32),
              const AppText('2. Profit Margin', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        AppTextField(
                          label: 'Set Profit (per unit)',
                          hint: '0',
                          controller: _profitController,
                          keyboardType: TextInputType.number,
                          onChanged: (v) => setState(() {}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const AppText('Avg Cost', style: AppTextStyle.caption),
                      AppText('\$${avgCost.toStringAsFixed(2)}', style: AppTextStyle.bodyMedium),
                      const SizedBox(height: 4),
                      const AppText('Sale Price', style: AppTextStyle.caption),
                      AppText('\$${finalUnitPrice.toStringAsFixed(2)}', 
                        style: AppTextStyle.bodyLarge, 
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary
                      ),
                    ],
                  ),
                ],
              ),

              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText('Total:', style: AppTextStyle.bodyLarge),
                  AppText('\$${totalAmount.toStringAsFixed(2)}', 
                    style: AppTextStyle.h2, 
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Add to Cart',
                onPressed: () {
                  final q = double.tryParse(_qtyController.text) ?? 1.0;
                  final availableStock = widget.variant?.stock ?? widget.product.currentStock;

                  if (q <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a valid quantity')),
                    );
                    return;
                  }

                  if (q > availableStock) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Insufficient stock. Available: ${availableStock.toInt()} ${widget.product.unitType}')),
                    );
                    return;
                  }

                  final profit = double.tryParse(_profitController.text) ?? widget.product.minProfit;
                  
                  widget.onConfirm(q, avgCost + profit, widget.variant?.id);
                  Navigator.pop(context);
                },
                width: double.infinity,
                backgroundColor: (double.tryParse(_qtyController.text) ?? 1.0) > (widget.variant?.stock ?? widget.product.currentStock) ? Colors.grey : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
