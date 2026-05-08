import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for PlatformException
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_notification.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_text_field.dart';
import '../../../../core/common/widgets/app_button.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart' as ent; // Aliased to avoid clash
import '../../domain/entities/variant.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';

class AddProductForm extends StatefulWidget {
  final String businessId;
  final List<ent.Category> categories;
  const AddProductForm({super.key, required this.businessId, required this.categories});

  @override
  State<AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends State<AddProductForm> {
  final _nameController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  int? _selectedCategoryId;
  String _unitType = 'unit';
  bool _isVariantMode = false;
  File? _imageFile;

  // Variant management
  final List<TextEditingController> _variantControllers = [TextEditingController()];

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    for (var controller in _variantControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      
      // Determine source
      ImageSource? source;
      
      // On Desktop, camera is usually not supported by image_picker directly.
      final isDesktop = !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);
      
      if (isDesktop) {
        source = ImageSource.gallery;
      } else {
        source = await showDialog<ImageSource>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Select Image Source'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Gallery'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Camera'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      }

      if (source != null) {
        final pickedFile = await picker.pickImage(
          source: source,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        
        if (pickedFile != null && mounted) {
          setState(() {
            _imageFile = File(pickedFile.path);
          });
          debugPrint('Image picked: ${pickedFile.path}');
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        String message = 'Could not pick image';
        if (e is PlatformException && e.code == 'camera_access_denied') {
          message = 'Camera access denied. Please enable it in settings.';
        } else if (e.toString().contains('not supported')) {
          message = 'Camera not supported on this device. Using gallery.';
        }
        
        AppNotification.show(
          context,
          title: 'Image Error',
          message: message,
          type: NotificationType.error,
        );
      }
    }
  }

  void _addVariantField() {
    setState(() {
      _variantControllers.add(TextEditingController());
    });
  }

  void _removeVariantField(int index) {
    if (_variantControllers.length > 1) {
      setState(() {
        _variantControllers[index].dispose();
        _variantControllers.removeAt(index);
      });
    }
  }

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText('Add New Item', style: AppTextStyle.h3, fontWeight: FontWeight.bold),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Image Picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                    ),
                    child: _imageFile != null 
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_a_photo_outlined, size: 32),
                              const SizedBox(height: 8),
                              const AppText('Add Image', style: AppTextStyle.caption),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Mode Selection
              /* Row(
                children: [
                  Expanded(
                    child: _buildModeButton(
                      title: 'Simple Item',
                      isSelected: !_isVariantMode,
                      onTap: () => setState(() => _isVariantMode = false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildModeButton(
                      title: 'Variant Item',
                      isSelected: _isVariantMode,
                      onTap: () => setState(() => _isVariantMode = true),
                    ),
                  ),
                ],
              ), */
              const SizedBox(height: 24),
              AppTextField(
                label: 'Item Name',
                hint: 'e.g. Silk Carpet',
                controller: _nameController,
                prefixIcon: const Icon(Icons.inventory_2_outlined),
                validator: (v) => v!.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppText('Category', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _selectedCategoryId,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: widget.categories.map((ent.Category c) {
                            return DropdownMenuItem<int>(value: c.id, child: Text(c.name));
                          }).toList(),
                          onChanged: (v) => setState(() => _selectedCategoryId = v),
                          hint: const Text('Select'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppText('Unit Type', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _unitType,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'unit', child: Text('Unit (pcs)')),
                            DropdownMenuItem(value: 'sqft', child: Text('SQFT (Carpet)')),
                            DropdownMenuItem(value: 'kg', child: Text('KG')),
                            DropdownMenuItem(value: 'meter', child: Text('Meter')),
                          ],
                          onChanged: (v) => setState(() => _unitType = v!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
              /* if (!_isVariantMode)
                AppTextField(
                  label: 'Barcode / SKU',
                  hint: 'Scan or enter code',
                  controller: _barcodeController,
                  prefixIcon: const Icon(Icons.qr_code_scanner),
                ), */
              /* if (_isVariantMode) ...[
                const AppText('Variants (e.g. Colors, Sizes)', style: AppTextStyle.bodySmall, fontWeight: FontWeight.bold),
                const SizedBox(height: 8),
                ...List.generate(_variantControllers.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Variant Name',
                            hint: 'e.g. Red',
                            controller: _variantControllers[index],
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _removeVariantField(index),
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                        ),
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: _addVariantField,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add Another Variant'),
                ),
              ], */
              const SizedBox(height: 24),
              AppButton(
                text: 'Save Item',
                onPressed: _save,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({required String title, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Center(
          child: AppText(
            title,
            style: AppTextStyle.bodyMedium,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : null,
          ),
        ),
      ),
    );
  }

  String _getUnitLabel() {
    switch (_unitType) {
      case 'sqft':
        return 'ft';
      case 'sqm':
        return 'm';
      case 'kg':
        return 'kg';
      case 'meter':
        return 'm';
      default:
        return 'unit';
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        businessId: widget.businessId,
        categoryId: _selectedCategoryId,
        name: _nameController.text,
        barcode: _isVariantMode ? null : _barcodeController.text,
        unitType: _unitType,
        defaultSalePrice: 0.0,
        minSalePrice: 0.0,
        maxSalePrice: 0.0,
        hasVariants: _isVariantMode,
        imagePath: _imageFile?.path,
        minProfit: 0.0,
        maxProfit: 0.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      List<ProductVariant>? variants;
      if (_isVariantMode) {
        variants = _variantControllers.map((c) {
          return ProductVariant(
            productId: 0, // Will be set in repository
            name: c.text,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }).toList();
      }

      context.read<InventoryBloc>().add(AddProductEvent(product, variants: variants));
      Navigator.pop(context);
    }
  }
}
