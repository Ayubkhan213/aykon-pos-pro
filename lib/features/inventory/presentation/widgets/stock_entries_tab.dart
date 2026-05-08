import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../domain/entities/stock_entry.dart';

class StockEntriesTab extends StatelessWidget {
  final List<StockEntry> entries;
  const StockEntriesTab({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: AppText('No stock entries found', style: AppTextStyle.bodyLarge),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: _getColor(entry.stockType).withOpacity(0.1),
              child: Icon(_getIcon(entry.stockType), color: _getColor(entry.stockType), size: 20),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: AppText(
                    entry.productName,
                    style: AppTextStyle.bodyLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppText(
                  '${entry.quantity > 0 ? "+" : ""}${entry.quantity}',
                  style: AppTextStyle.bodyLarge,
                  fontWeight: FontWeight.bold,
                  color: _getColor(entry.stockType),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      entry.stockType,
                      style: AppTextStyle.caption,
                      color: _getColor(entry.stockType),
                      fontWeight: FontWeight.bold,
                    ),
                    AppText(
                      DateFormat('dd MMM yyyy, hh:mm a').format(entry.createdAt),
                      style: AppTextStyle.caption,
                    ),
                  ],
                ),
                if (entry.notes != null && entry.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  AppText(
                    entry.notes!,
                    style: AppTextStyle.bodySmall,
                    color: Colors.grey,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getColor(String type) {
    return switch (type.toUpperCase()) {
      'IN' => Colors.green,
      'OUT' => Colors.red,
      'ADJUSTMENT' => Colors.orange,
      'RETURN' => Colors.blue,
      _ => Colors.grey,
    };
  }

  IconData _getIcon(String type) {
    return switch (type.toUpperCase()) {
      'IN' => Icons.add_business_outlined,
      'OUT' => Icons.shopping_cart_outlined,
      'ADJUSTMENT' => Icons.settings_backup_restore_outlined,
      'RETURN' => Icons.assignment_return_outlined,
      _ => Icons.help_outline,
    };
  }
}
