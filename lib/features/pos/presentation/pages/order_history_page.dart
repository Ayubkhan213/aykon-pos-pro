import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../../business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../../business_profile/presentation/bloc/business_profile_state.dart';
import '../bloc/sales_bloc.dart';
import '../bloc/sales_event.dart';
import '../bloc/sales_state.dart';
import '../../domain/entities/order.dart';
import 'payment_page.dart';
import 'checkout_payment_page.dart';
import '../../../../core/services/pdf_service.dart';

class OrderHistoryPage extends StatefulWidget {
  final int initialTabIndex;
  const OrderHistoryPage({super.key, this.initialTabIndex = 0});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadOrders() {
    final businessState = context.read<BusinessProfileBloc>().state;
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      context.read<SalesBloc>().add(LoadOrders(businessState.profile!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      initialIndex: widget.initialTabIndex,
      child: Scaffold(
        appBar: AppBar(
          title: _isSearching 
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search order # or customer...',
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : const AppText('Order History', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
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
            IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrders),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Partial'),
              Tab(text: 'Completed'),
              Tab(text: 'Pending'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: BlocBuilder<SalesBloc, SalesState>(
          builder: (context, state) {
            if (state is SalesLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SalesError) {
              return Center(child: AppText(state.message));
            }

            if (state is SalesLoaded) {
              final filteredOrders = state.orders.where((o) {
                final query = _searchQuery.toLowerCase();
                return o.orderNumber.toLowerCase().contains(query) || 
                       (o.customerName?.toLowerCase().contains(query) ?? false) ||
                       (o.customerPhone?.toLowerCase().contains(query) ?? false);
              }).toList();

              if (filteredOrders.isEmpty) {
                return const Center(child: AppText('No orders found matching your search'));
              }

              return TabBarView(
                children: [
                  _buildOrderList(filteredOrders), // All
                  _buildOrderList(filteredOrders.where((o) => o.status == 'partial').toList()), // Partial
                  _buildOrderList(filteredOrders.where((o) => o.status == 'completed').toList()), // Completed
                  _buildOrderList(filteredOrders.where((o) => o.status == 'pending').toList()), // Pending
                  _buildOrderList(filteredOrders.where((o) => o.status == 'cancelled').toList()), // Cancelled
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(List<Order> orders) {
    if (orders.isEmpty) {
      return const Center(child: AppText('No orders in this category'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(Order order) {
    final bool isCancelled = order.status == 'cancelled';
    final Color statusColor = _getStatusColor(order.status);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(order.orderNumber, style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
              if (order.customerName != null)
                AppText(' - ${order.customerName}', style: AppTextStyle.bodyLarge),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: AppText(order.status.toUpperCase(), 
                  style: AppTextStyle.bodySmall, color: statusColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppText(DateFormat('MMM dd, yyyy HH:mm').format(order.saleDate), 
            style: AppTextStyle.bodySmall, color: Colors.grey),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText('Total Amount', style: AppTextStyle.bodySmall, color: Colors.grey),
                  AppText('\$${order.totalAmount.toStringAsFixed(2)}', 
                    style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const AppText('Outstanding', style: AppTextStyle.bodySmall, color: Colors.grey),
                  AppText('\$${order.outstanding.toStringAsFixed(2)}', 
                    style: AppTextStyle.bodyLarge, 
                    fontWeight: FontWeight.bold, 
                    color: order.outstanding > 0 ? Colors.red : Colors.green),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: order.status == 'pending' ? 'Continue' : 'Details',
                  onPressed: isCancelled ? null : () => _handleOrderAction(order),
                  variant: AppButtonVariant.outline,
                ),
              ),
              if (!isCancelled) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf, color: Colors.blue),
                  onPressed: () => _printInvoice(order),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Revert',
                    onPressed: () => _confirmRevert(order),
                    backgroundColor: Colors.red,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _printInvoice(Order order) {
    final businessState = context.read<BusinessProfileBloc>().state;
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      PDFService.generateInvoice(
        order: order,
        businessName: businessState.profile!.name,
        businessAddress: businessState.profile!.address,
        businessPhone: businessState.profile!.phone,
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': return Colors.green;
      case 'partial': return Colors.orange;
      case 'pending': return Colors.orange;
      case 'cancelled': return Colors.red;
      case 'voided': return Colors.grey;
      default: return Colors.blue;
    }
  }

  void _handleOrderAction(Order order) {
    if (order.status == 'pending') {
      final businessState = context.read<BusinessProfileBloc>().state;
      if (businessState is BusinessProfileLoaded && businessState.profile != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CheckoutPaymentPage(
              totalAmount: order.totalAmount,
              businessId: businessState.profile!.id,
              orderId: order.id,
            ),
          ),
        ).then((_) => _loadOrders());
      }
    } else {
      _navigateToPayment(order.id!);
    }
  }

  void _navigateToPayment(int orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentPage(orderId: orderId)),
    ).then((_) => _loadOrders());
  }

  void _confirmRevert(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revert Order'),
        content: Text('Are you sure you want to revert order ${order.orderNumber}? This will cancel the order and restore stock.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final businessState = context.read<BusinessProfileBloc>().state;
              if (businessState is BusinessProfileLoaded && businessState.profile != null) {
                context.read<SalesBloc>().add(RevertOrderEvent(order.id!, businessState.profile!.id));
              }
              Navigator.pop(context);
            },
            child: const Text('Revert', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
