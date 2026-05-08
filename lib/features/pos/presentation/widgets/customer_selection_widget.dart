import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../bloc/customer_bloc.dart';
import '../bloc/customer_event.dart';
import '../bloc/customer_state.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import 'add_customer_dialog.dart';
import '../../domain/entities/customer.dart';

class CustomerSelectionWidget extends StatefulWidget {
  final String businessId;

  const CustomerSelectionWidget({super.key, required this.businessId});

  @override
  State<CustomerSelectionWidget> createState() => _CustomerSelectionWidgetState();
}

class _CustomerSelectionWidgetState extends State<CustomerSelectionWidget> {
  final _searchController = TextEditingController();
  bool _showResults = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        Customer? selectedCustomer;
        if (cartState is CartUpdated) {
          selectedCustomer = cartState.selectedCustomer;
        }

        if (selectedCustomer != null) {
          return AppCard(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: const Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(selectedCustomer!.name, style: AppTextStyle.bodyMedium, fontWeight: FontWeight.bold),
                      if (selectedCustomer!.phone != null)
                        AppText(selectedCustomer!.phone!, style: AppTextStyle.caption, color: Colors.grey),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<CartBloc>().add(const SelectCustomer(null));
                    setState(() {
                      _searchController.clear();
                      _showResults = false;
                    });
                  },
                  child: const AppText('Change', color: Colors.red),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AppText('Link Customer', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                TextButton.icon(
                  onPressed: () => _showAddDialog(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: const AppText('New Customer', style: AppTextStyle.bodySmall),
                ),
              ],
            ),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search customer name/phone...',
                prefixIcon: const Icon(Icons.person_search, size: 20),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (v) {
                if (v.isNotEmpty) {
                  context.read<CustomerBloc>().add(SearchCustomers(widget.businessId, v));
                  setState(() => _showResults = true);
                } else {
                  setState(() => _showResults = false);
                }
              },
            ),
            if (_showResults)
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
                ),
                child: BlocBuilder<CustomerBloc, CustomerState>(
                  builder: (context, state) {
                    if (state is CustomerLoading) {
                      return const Center(child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ));
                    }
                    if (state is CustomerLoaded) {
                      if (state.customers.isEmpty) {
                        return ListTile(
                          title: const AppText('No customer found', color: Colors.grey),
                          trailing: const Icon(Icons.add),
                          onTap: () => _showAddDialog(context),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: state.customers.length,
                        itemBuilder: (context, index) {
                          final customer = state.customers[index];
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.person_outline),
                            title: AppText(customer.name, fontWeight: FontWeight.bold),
                            subtitle: customer.phone != null ? Text(customer.phone!) : null,
                            onTap: () {
                              context.read<CartBloc>().add(SelectCustomer(customer));
                              setState(() => _showResults = false);
                            },
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final customerBloc = context.read<CustomerBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: customerBloc,
        child: AddCustomerDialog(
          businessId: widget.businessId,
          onCustomerAdded: (customer) {
            customerBloc.add(AddCustomer(customer));
          },
        ),
      ),
    );
  }
}
