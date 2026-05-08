import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../domain/entities/category.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';

class AddCategoryForm extends StatefulWidget {
  final String businessId;
  const AddCategoryForm({super.key, required this.businessId});

  @override
  State<AddCategoryForm> createState() => _AddCategoryFormState();
}

class _AddCategoryFormState extends State<AddCategoryForm> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AppText('Add New Category', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Category Name',
              hint: 'e.g. Beverages, Snacks',
              controller: _nameController,
              prefixIcon: const Icon(Icons.category_outlined),
              validator: (v) => v!.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Description',
              hint: 'Optional description',
              controller: _descController,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Save Category',
              onPressed: _save,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final category = Category(
        businessId: widget.businessId,
        name: _nameController.text,
        description: _descController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      context.read<InventoryBloc>().add(AddCategoryEvent(category));
      Navigator.pop(context);
    }
  }
}
