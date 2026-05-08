import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';

import '../bloc/sales_bloc.dart';
import '../bloc/sales_event.dart';
import '../bloc/sales_state.dart';
import '../../domain/entities/order.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../widgets/customer_selection_widget.dart';
import '../../../../core/common/widgets/app_notification.dart';
import '../../../../core/di/service_locator.dart';
import '../bloc/customer_bloc.dart';

class CheckoutPaymentPage extends StatefulWidget {
  final double totalAmount;
  final String businessId;
  final int? orderId;

  const CheckoutPaymentPage({
    super.key,
    required this.totalAmount,
    required this.businessId,
    this.orderId,
  });

  @override
  State<CheckoutPaymentPage> createState() => _CheckoutPaymentPageState();
}

class _CheckoutPaymentPageState extends State<CheckoutPaymentPage> {
  final _amountController = TextEditingController();
  String _paymentMethod = 'cash';
  bool _isPartial = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.totalAmount.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CartBloc, CartState>(
          listener: (context, state) {
            if (state is CheckoutSuccess && widget.orderId == null) {
              Navigator.pop(context);
              // Notification shown in POSPage listener
            } else if (state is CheckoutError) {
              AppNotification.show(
                context,
                title: 'Checkout Error',
                message: state.message,
                type: NotificationType.error,
              );
            }
          },
        ),
        BlocListener<SalesBloc, SalesState>(
          listener: (context, state) {
            if (state is SalesLoaded && state.successMessage != null) {
              AppNotification.show(
                context,
                title: 'Success',
                message: state.successMessage!,
                type: NotificationType.success,
              );
              if (widget.orderId != null) {
                Navigator.pop(context);
              }
            } else if (state is SalesLoaded && state.errorMessage != null) {
              AppNotification.show(
                context,
                title: 'Error',
                message: state.errorMessage!,
                type: NotificationType.error,
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const AppText('Payment', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const AppText('Total Amount', style: AppTextStyle.bodyLarge),
                        AppText('\$${widget.totalAmount.toStringAsFixed(2)}', 
                          style: AppTextStyle.h2, fontWeight: FontWeight.bold),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                CustomerSelectionWidget(businessId: widget.businessId),
                const SizedBox(height: 32),
                const AppText('Payment Mode', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _paymentModeButton('Full Payment', !_isPartial, () {
                        setState(() {
                          _isPartial = false;
                          _amountController.text = widget.totalAmount.toStringAsFixed(2);
                        });
                      }),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _paymentModeButton('Partial Payment', _isPartial, () {
                        setState(() {
                          _isPartial = true;
                        });
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (_isPartial) ...[
                   AppTextField(
                    label: 'Paid Amount',
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  const SizedBox(height: 24),
                ],
                const AppText('Payment Method', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _paymentMethod,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('Cash')),
                    DropdownMenuItem(value: 'card', child: Text('Card')),
                    DropdownMenuItem(value: 'transfer', child: Text('Bank Transfer')),
                  ],
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                ),
                const SizedBox(height: 40), // Replaced Spacer
                BlocBuilder<CartBloc, CartState>(
                  builder: (context, cartState) {
                    return BlocBuilder<SalesBloc, SalesState>(
                      builder: (context, salesState) {
                        final isLoading = (cartState is CheckoutLoading) || 
                                         (salesState is SalesLoaded && salesState.isOperationLoading) ||
                                         (salesState is SalesLoading);
                        
                        if (isLoading) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        return AppButton(
                          text: widget.orderId != null ? 'Confirm' : 'Checkout',
                          width: double.infinity,
                          onPressed: _completeCheckout,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24), // Extra padding for bottom
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paymentModeButton(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
          border: Border.all(color: Theme.of(context).colorScheme.primary),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: AppText(text, 
            color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _completeCheckout() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) {
       AppNotification.show(
         context,
         title: 'Invalid Amount',
         message: 'Please enter a valid amount to proceed.',
         type: NotificationType.warning,
       );
       return;
    }
    
    if (amount > widget.totalAmount + 0.01) {
       AppNotification.show(
         context,
         title: 'Amount Error',
         message: 'Paid amount cannot exceed the total bill.',
         type: NotificationType.error,
       );
       return;
    }

    if (widget.orderId != null) {
      final now = DateTime.now();
      context.read<SalesBloc>().add(AddPaymentEvent(
        OrderPayment(
          orderId: widget.orderId!,
          paymentMethod: _paymentMethod,
          paidAmount: amount,
          paymentDate: now,
          createdAt: now,
        ),
        widget.businessId,
      ));
    } else {
      context.read<CartBloc>().add(Checkout(
        businessId: widget.businessId,
        paidAmount: amount,
        paymentMethod: _paymentMethod,
      ));
    }
  }
}
