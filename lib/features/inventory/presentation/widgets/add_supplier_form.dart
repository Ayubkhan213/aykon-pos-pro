import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../domain/entities/supplier.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';

class AddSupplierForm extends StatefulWidget {
  final String businessId;
  const AddSupplierForm({super.key, required this.businessId});

  @override
  State<AddSupplierForm> createState() => _AddSupplierFormState();
}

class _AddSupplierFormState extends State<AddSupplierForm> {
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _phoneController = TextEditingController();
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
                const AppText('Add New Supplier', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Supplier Name',
              hint: 'Enter name',
              controller: _nameController,
              prefixIcon: const Icon(Icons.person_outline),
              validator: (v) => v!.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Company Name',
              hint: 'Enter company name',
              controller: _companyController,
              prefixIcon: const Icon(Icons.business_outlined),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Phone Number',
              hint: 'Enter phone',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Save Supplier',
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
      final supplier = Supplier(
        businessId: widget.businessId,
        name: _nameController.text,
        companyName: _companyController.text,
        phone: _phoneController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      context.read<InventoryBloc>().add(AddSupplierEvent(supplier));
      Navigator.pop(context);
    }
  }
}
