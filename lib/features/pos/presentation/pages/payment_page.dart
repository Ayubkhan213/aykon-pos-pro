import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../domain/entities/order.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../bloc/sales_bloc.dart';
import '../bloc/sales_event.dart';
import '../bloc/sales_state.dart';

class PaymentPage extends StatefulWidget {
  final int orderId;
  const PaymentPage({super.key, required this.orderId});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _amountController = TextEditingController();
  String _paymentMethod = 'cash';

  @override
  void initState() {
    super.initState();
    _loadOrderData();
  }

  void _loadOrderData() {
    context.read<SalesBloc>().add(LoadOrderDetails(widget.orderId));
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SalesBloc, SalesState>(
      listener: (context, state) {
        if (state is SalesLoaded) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
          
          // If we have an order and either the textfield is empty 
          // or we just finished a payment operation (isOperationLoading was true, now false)
          if (state.selectedOrder != null && !state.isOperationLoading) {
            final currentVal = double.tryParse(_amountController.text) ?? -1;
            // Only update if current value doesn't match new outstanding 
            // This prevents overwriting while the user is typing, 
            // but ensures it updates after the clear() in _processPayment finishes
            if (_amountController.text.isEmpty || currentVal != state.selectedOrder!.outstanding) {
               _amountController.text = state.selectedOrder!.outstanding.toStringAsFixed(2);
            }
          }
        }
      },
      builder: (context, state) {
        if (state is SalesLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (state is SalesError) {
          return Scaffold(body: Center(child: AppText(state.message)));
        }

        if (state is SalesLoaded) {
          final order = state.selectedOrder;
          final payments = state.selectedOrderPayments;

          if (order == null) {
            return const Scaffold(body: Center(child: AppText('Order not found')));
          }

          return Scaffold(
            appBar: AppBar(
              title: const AppText('Process Payment', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
              actions: [
                IconButton(
                  icon: const Icon(Icons.history_edu, color: Colors.blue),
                  tooltip: 'Payment History PDF',
                  onPressed: () => _printHistory(order, payments),
                ),
              ],
            ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOrderSummary(order),
                      if (order.status != 'completed') ...[
                        const SizedBox(height: 32),
                        const AppText('New Payment', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                        const SizedBox(height: 16),
                        _buildPaymentForm(order),
                      ],
                      const SizedBox(height: 32),
                      const AppText('Payment History', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                      const SizedBox(height: 16),
                      _buildPaymentHistory(order, payments),
                    ],
                  ),
                ),
                if (state.isOperationLoading)
                  Container(
                    color: Colors.black12,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildOrderSummary(Order order) {
    return AppCard(
      color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
      child: Column(
        children: [
          _buildSummaryRow('Order Total', '\$${order.totalAmount.toStringAsFixed(2)}', isBold: true),
          _buildSummaryRow('Total Paid', '\$${order.paidAmount.toStringAsFixed(2)}', color: Colors.green),
          const Divider(height: 24),
          _buildSummaryRow('Outstanding Balance', '\$${order.outstanding.toStringAsFixed(2)}', 
            color: Colors.red, isBold: true, fontSize: 18),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false, double fontSize = 14, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(label, style: AppTextStyle.bodyMedium),
          AppText(value, style: AppTextStyle.bodyLarge, fontWeight: isBold ? FontWeight.bold : null, color: color),
        ],
      ),
    );
  }

  Widget _buildPaymentForm(Order order) {
    return AppCard(
      child: Column(
        children: [
          AppTextField(
            label: 'Amount to Pay',
            controller: _amountController,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(Icons.attach_money),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _paymentMethod,
            decoration: const InputDecoration(labelText: 'Payment Method', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'cash', child: Text('Cash')),
              DropdownMenuItem(value: 'card', child: Text('Card')),
              DropdownMenuItem(value: 'transfer', child: Text('Bank Transfer')),
            ],
            onChanged: (v) => setState(() => _paymentMethod = v!),
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'Confirm Payment',
            width: double.infinity,
            onPressed: () => _processPayment(order),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentHistory(Order order, List<OrderPayment> payments) {
    if (payments.isEmpty) return const Center(child: AppText('No payments yet', style: AppTextStyle.bodySmall));
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final p = payments[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: AppText('\$${p.paidAmount.toStringAsFixed(2)} - ${p.paymentMethod.toUpperCase()}', 
            style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
          subtitle: Text(p.paymentDate.toString().substring(0, 16)),
          trailing: IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
            onPressed: () => _printSlip(order, p),
          ),
        );
      },
    );
  }

  void _processPayment(Order order) {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0 || amount > order.outstanding) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid amount')));
      return;
    }

    final businessState = context.read<BusinessProfileBloc>().state;
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      final now = DateTime.now();
      final payment = OrderPayment(
        orderId: order.id!,
        paymentMethod: _paymentMethod,
        paidAmount: amount,
        paymentDate: now,
        createdAt: now,
      );

      context.read<SalesBloc>().add(AddPaymentEvent(payment, businessState.profile!.id));
      
      // Reset amount controller after successful start
      _amountController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Processing payment...')));
    }
  }

  void _printSlip(Order order, OrderPayment payment) {
    final businessState = context.read<BusinessProfileBloc>().state;
    String name = 'My Business';
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      name = businessState.profile!.name;
    }

    PDFService.generatePaymentSlip(
      order: order,
      payment: payment,
      businessName: name,
    );
  }

  void _printHistory(Order order, List<OrderPayment> payments) {
    final businessState = context.read<BusinessProfileBloc>().state;
    String name = 'My Business';
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      name = businessState.profile!.name;
    }

    PDFService.generatePaymentHistory(
      order: order,
      payments: payments,
      businessName: name,
    );
  }
}
