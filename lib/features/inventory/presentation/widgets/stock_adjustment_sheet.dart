import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../domain/entities/product.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';

class StockAdjustmentSheet extends StatefulWidget {
  final Product product;
  final String businessId;
  final bool isRemoving;

  const StockAdjustmentSheet({
    super.key,
    required this.product,
    required this.businessId,
    this.isRemoving = false,
  });

  @override
  State<StockAdjustmentSheet> createState() => _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends State<StockAdjustmentSheet> {
  final _qtyController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = widget.isRemoving ? 'Remove Stock' : 'Add Stock (Adjustment)';
    final color = widget.isRemoving ? Colors.red : Colors.orange;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.isRemoving ? Icons.remove_circle_outline : Icons.add_circle_outline, color: color),
                ),
                const SizedBox(width: 16),
                AppText(title, style: AppTextStyle.h3, fontWeight: FontWeight.bold),
              ],
            ),
            const SizedBox(height: 8),
            AppText('Product: ${widget.product.name}', style: AppTextStyle.bodyMedium, color: Colors.grey),
            const SizedBox(height: 24),
            AppTextField(
              controller: _qtyController,
              label: 'Quantity (${widget.product.unitType})',
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Invalid number';
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notesController,
              label: 'Notes / Reason',
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Confirm ${widget.isRemoving ? "Removal" : "Adjustment"}',
              width: double.infinity,
              backgroundColor: color,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final qty = double.parse(_qtyController.text);
      context.read<InventoryBloc>().add(AdjustStockEvent(
            productId: widget.product.id!,
            quantity: widget.isRemoving ? -qty : qty,
            type: widget.isRemoving ? 'OUT' : 'ADJUSTMENT',
            notes: _notesController.text,
            businessId: widget.businessId,
          ));
      Navigator.pop(context);
    }
  }
}
