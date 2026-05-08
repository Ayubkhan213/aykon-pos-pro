import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../../core/common/widgets/app_image.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/entities/inventory_batch.dart';
import '../../domain/entities/variant.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';

class StockInForm extends StatefulWidget {
  final Product product;
  final List<Supplier> suppliers;
  final List<ProductVariant> variants;

  const StockInForm({
    super.key,
    required this.product,
    required this.suppliers,
    this.variants = const [],
  });

  @override
  State<StockInForm> createState() => _StockInFormState();
}

class _StockInFormState extends State<StockInForm> {
  final _qtyController = TextEditingController();
  final _widthController = TextEditingController(); // For SQFT calculation
  final _lengthController = TextEditingController(); // For SQFT calculation
  final _costController = TextEditingController();
  final _totalPurchasePriceController = TextEditingController();
  final _transportController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  int? _selectedSupplierId;
  int? _selectedVariantId;
  double _landedCost = 0.0;

  void _calculatePricing({bool fromTotal = false, bool fromUnit = false}) {
    double qty = 0.0;
    if (widget.product.unitType == 'sqft') {
      final w = double.tryParse(_widthController.text) ?? 0.0;
      final l = double.tryParse(_lengthController.text) ?? 0.0;
      qty = w * l;
      _qtyController.text = qty.toStringAsFixed(2);
    } else {
      qty = double.tryParse(_qtyController.text) ?? 0.0;
    }

    if (fromTotal) {
      final total = double.tryParse(_totalPurchasePriceController.text) ?? 0.0;
      if (qty > 0) {
        final unitPrice = total / qty;
        _costController.text = unitPrice.toStringAsFixed(2);
      }
    } else if (fromUnit) {
      final unitPrice = double.tryParse(_costController.text) ?? 0.0;
      if (qty > 0) {
        final total = unitPrice * qty;
        _totalPurchasePriceController.text = total.toStringAsFixed(2);
      }
    } else {
      // If qty changed, update total based on unit price
      final unitPrice = double.tryParse(_costController.text) ?? 0.0;
      final total = unitPrice * qty;
      _totalPurchasePriceController.text = total.toStringAsFixed(2);
    }

    final cost = double.tryParse(_costController.text) ?? 0.0;
    final transport = double.tryParse(_transportController.text) ?? 0.0;

    if (qty > 0) {
      setState(() {
        _landedCost = ((cost * qty) + transport) / qty;
      });
    } else {
      setState(() {
        _landedCost = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final isSqft = widget.product.unitType == 'sqft';
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 50,
                      height: 50,
                      child: AppImage(imagePath: widget.product.imagePath),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppText('Stock In: ${widget.product.name}', 
                      style: AppTextStyle.h3, 
                      fontWeight: FontWeight.bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (widget.product.hasVariants && widget.variants.isNotEmpty) ...[
                const SizedBox(height: 16),
                const AppText('Select Variant', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedVariantId,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: widget.variants.map((v) {
                    return DropdownMenuItem(value: v.id, child: Text(v.name));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedVariantId = v),
                  hint: const Text('Select Color/Size'),
                ),
              ],
              const SizedBox(height: 24),
              if (isSqft) ...[
                const AppText('Calculate Quantity (Width x Length)', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Width (ft)',
                        hint: '0',
                        controller: _widthController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculatePricing(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTextField(
                        label: 'Length (ft)',
                        hint: '0',
                        controller: _lengthController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculatePricing(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppText('Total Calculated SQFT: ${_qtyController.text}', style: AppTextStyle.bodyMedium, fontWeight: FontWeight.bold),
              ] else ...[
                AppTextField(
                  label: 'Quantity',
                  hint: '0',
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _calculatePricing(),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Total Purchase Price',
                      hint: '0.00',
                      controller: _totalPurchasePriceController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.payments_outlined),
                      onChanged: (_) => _calculatePricing(fromTotal: true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppTextField(
                      label: 'Buy Price (Per ${widget.product.unitType})',
                      hint: '0.00',
                      controller: _costController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculatePricing(fromUnit: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Transport Cost (Total)',
                hint: '0.00',
                controller: _transportController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.local_shipping_outlined),
                onChanged: (_) => _calculatePricing(),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText('True Landed Cost', style: AppTextStyle.bodySmall),
                        AppText('(Cost + Transport) / Qty', style: AppTextStyle.caption),
                      ],
                    ),
                    AppText('\$${_landedCost.toStringAsFixed(2)}', 
                      style: AppTextStyle.h3, 
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Confirm Stock In',
                onPressed: _save,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final qty = double.tryParse(_qtyController.text) ?? 0.0;
      final cost = double.tryParse(_costController.text) ?? 0.0;
      final transport = double.tryParse(_transportController.text) ?? 0.0;
      
      final batch = InventoryBatch(
        productId: widget.product.id!,
        variantId: _selectedVariantId,
        supplierId: _selectedSupplierId,
        initialQty: qty,
        currentQty: qty,
        costPrice: cost,
        transportCostTotal: transport,
        trueCostPerUnit: (cost * qty + transport) / (qty > 0 ? qty : 1),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      context.read<InventoryBloc>().add(StockInEvent(batch, widget.product.businessId));
      Navigator.pop(context);
    }
  }
}
