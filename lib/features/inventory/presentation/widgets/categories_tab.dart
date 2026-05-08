import 'package:flutter/material.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../domain/entities/category.dart';

class CategoriesTab extends StatelessWidget {
  final List<Category> categories;
  const CategoriesTab({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Center(child: AppText('No categories found', style: AppTextStyle.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.category_outlined),
            title: AppText(category.name, style: AppTextStyle.bodyLarge, fontWeight: FontWeight.bold),
            subtitle: AppText(category.description ?? 'No description', style: AppTextStyle.bodySmall),
          ),
        );
      },
    );
  }
}
