import 'package:flutter/material.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../domain/entities/supplier.dart';

class SuppliersTab extends StatelessWidget {
  final List<Supplier> suppliers;
  const SuppliersTab({super.key, required this.suppliers});

  @override
  Widget build(BuildContext context) {
    if (suppliers.isEmpty) {
      return const Center(child: AppText('No suppliers found', style: AppTextStyle.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: suppliers.length,
      itemBuilder: (context, index) {
        final supplier = suppliers[index];
        return AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.business_outlined),
            title: AppText(supplier.name, style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
            subtitle: AppText(supplier.phone ?? supplier.companyName ?? 'No contact info', 
              style: AppTextStyle.bodySmall),
          ),
        );
      },
    );
  }
}
