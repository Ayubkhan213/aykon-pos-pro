import 'package:flutter/material.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../inventory/domain/entities/product.dart';
import '../../../inventory/domain/entities/variant.dart';

class AreaCalculatorDialog extends StatefulWidget {
  final Product product;
  final ProductVariant? variant;
  final Function(double quantity, double width, double length, int? variantId, double unitPrice) onConfirm;

  const AreaCalculatorDialog({
    super.key,
    required this.product,
    this.variant,
    required this.onConfirm,
  });

  @override
  State<AreaCalculatorDialog> createState() => _AreaCalculatorDialogState();
}

class _AreaCalculatorDialogState extends State<AreaCalculatorDialog> {
  final _roomWidthController = TextEditingController();
  final _roomLengthController = TextEditingController();
  final _profitController = TextEditingController();
  double _totalSqft = 0.0;
  double _requiredLength = 0.0;
  double _wastePercentage = 0.0; // Default waste
  late double _selectedProfit;

  @override
  void initState() {
    super.initState();
    _selectedProfit = 0.0;
    _profitController.text = '0';
  }

  void _calculate() {
    final width = double.tryParse(_roomWidthController.text) ?? 0.0;
    final length = double.tryParse(_roomLengthController.text) ?? 0.0;
    final area = width * length;
    final totalAreaWithWaste = area + (area * (_wastePercentage / 100));
    
    setState(() {
      _totalSqft = totalAreaWithWaste;
      if (widget.product.carpetWidth != null && widget.product.carpetWidth! > 0) {
        _requiredLength = _totalSqft / widget.product.carpetWidth!;
      } else {
        _requiredLength = 0.0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final avgCost = widget.product.defaultSalePrice;
    final currentProfit = double.tryParse(_profitController.text) ?? widget.product.minProfit;
    final finalUnitPrice = avgCost + currentProfit;
    final totalPrice = _totalSqft * finalUnitPrice;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText('Carpet Selection', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
              const SizedBox(height: 8),
              AppText('Item: ${widget.product.name} ${widget.variant != null ? '(${widget.variant!.name})' : ''}', 
                style: AppTextStyle.bodySmall
              ),
              const Divider(height: 32),
              
              const AppText('1. Enter Dimensions', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Width (ft)',
                      hint: '0',
                      controller: _roomWidthController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculate(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppTextField(
                      label: 'Length (ft)',
                      hint: '0',
                      controller: _roomLengthController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculate(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText('Waste Percentage:', style: AppTextStyle.bodySmall),
                  DropdownButton<double>(
                    value: _wastePercentage,
                    items: [0.0, 5.0, 10.0, 15.0].map((v) => DropdownMenuItem(value: v, child: Text('$v%'))).toList(),
                    onChanged: (v) {
                      setState(() => _wastePercentage = v!);
                      _calculate();
                    },
                  ),
                ],
              ),
              
              const Divider(height: 32),
              const AppText('2. Select Profit Margin', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        AppTextField(
                          label: 'Set Profit (per ft)',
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText('Total: ${_totalSqft.toStringAsFixed(2)} sqft', style: AppTextStyle.bodyLarge),
                      if (_requiredLength > 0)
                        AppText('Roll Length: ${_requiredLength.toStringAsFixed(2)} ft', style: AppTextStyle.caption),
                    ],
                  ),
                  AppText('\$${totalPrice.toStringAsFixed(2)}', 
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
                  final availableStock = widget.variant?.stock ?? widget.product.currentStock;
                  if (_totalSqft <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter valid dimensions')),
                    );
                    return;
                  }
                  
                  if (_totalSqft > availableStock) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Insufficient stock. Available: ${availableStock.toStringAsFixed(2)} ${widget.product.unitType}')),
                    );
                    return;
                  }

                  final w = double.tryParse(_roomWidthController.text) ?? 0.0;
                  final l = double.tryParse(_roomLengthController.text) ?? 0.0;
                  final profit = double.tryParse(_profitController.text) ?? widget.product.minProfit;
                  
                  widget.onConfirm(_totalSqft, w, l, widget.variant?.id, avgCost + profit);
                  Navigator.pop(context);
                },
                width: double.infinity,
                backgroundColor: _totalSqft > (widget.variant?.stock ?? widget.product.currentStock) ? Colors.grey : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
