import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/business_config.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/utils/image_utils.dart';
import '../../../../core/common/widgets/app_text.dart';
import '../../../../core/common/widgets/app_card.dart';
import '../../../../core/common/widgets/app_image.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/business_profile.dart';
import '../bloc/business_profile_bloc.dart';
import '../bloc/business_profile_event.dart';
import '../bloc/business_profile_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class BusinessProfilePage extends StatefulWidget {
  final User user;
  const BusinessProfilePage({super.key, required this.user});

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _taxController = TextEditingController();
  String _selectedType = BusinessType.general.name;
  String _selectedCurrency = 'PKR';
  String? _logoPath;
  BusinessProfile? _existingProfile;

  @override
  void initState() {
    super.initState();
    // Initialize paths from current states
    final businessState = context.read<BusinessProfileBloc>().state;
    if (businessState is BusinessProfileLoaded && businessState.profile != null) {
      _logoPath = businessState.profile!.logoPath;
      _existingProfile = businessState.profile;
      _nameController.text = businessState.profile!.name;
      _phoneController.text = businessState.profile!.phone ?? '';
      _addressController.text = businessState.profile!.address ?? '';
      _taxController.text = businessState.profile!.taxNumber ?? '';
      _selectedType = businessState.profile!.type;
      _selectedCurrency = businessState.profile!.currency;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
          ),
        ],
      ),
      body: BlocConsumer<BusinessProfileBloc, BusinessProfileState>(
        listener: (context, state) {
          if (state is BusinessProfileLoaded && state.profile != null) {
            _nameController.text = state.profile!.name;
            _phoneController.text = state.profile!.phone ?? '';
            _addressController.text = state.profile!.address ?? '';
            _existingProfile = state.profile;
            setState(() {
              _selectedType = state.profile!.type;
              _selectedCurrency = state.profile!.currency;
              _logoPath = state.profile!.logoPath;
            });
          }
          if (state is BusinessProfileSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile saved successfully!')),
            );
            // In a real app, navigate to Dashboard here
          }
        },
        builder: (context, state) {
          if (state is BusinessProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: _buildImagePicker(
                      label: 'Business Logo',
                      path: _logoPath,
                      onPicked: (path) => setState(() => _logoPath = path),
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Basic Information'),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Business Name',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    validator: (v) => v!.isEmpty ? 'Enter business name' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Business Type',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: BusinessType.values.map((t) {
                      return DropdownMenuItem(value: t.name, child: Text(t.name.toUpperCase()));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedType = v!),
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Contact Details'),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Business Address',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Settings & Compliance'),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _taxController,
                    decoration: const InputDecoration(
                      labelText: 'Tax / GST Number',
                      prefixIcon: Icon(Icons.receipt_long_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    items: ['PKR', 'USD', 'AED', 'SAR', 'GBP'].map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedCurrency = v!),
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                    child: const Text('Save Profile & Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImagePicker({
    required String label,
    required String? path,
    required Function(String) onPicked,
    bool isCircle = false,
  }) {
    return Column(
      children: [
        AppText(label, style: AppTextStyle.bodySmall, color: Colors.grey),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picker = ImagePicker();
            final image = await picker.pickImage(source: ImageSource.gallery);
            if (image != null) {
              final savedPath = await ImageUtils.saveImage(File(image.path), isCircle ? 'avatars' : 'logos');
              if (savedPath != null) {
                onPicked(savedPath);
              }
            }
          },
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isCircle ? null : BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: isCircle ? BorderRadius.circular(50) : BorderRadius.circular(12),
              child: AppImage(
                imagePath: path,
                width: 100,
                height: 100,
                placeholder: Icon(
                  isCircle ? Icons.person_outline : Icons.business_outlined,
                  color: Colors.grey[400],
                  size: 32,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final config = BusinessConfig.fromType(_selectedType);
      
      final profile = BusinessProfile(
        id: _existingProfile?.id ?? const Uuid().v4(),
        userId: widget.user.id,
        name: _nameController.text,
        type: _selectedType,
        phone: _phoneController.text,
        address: _addressController.text,
        logoPath: _logoPath,
        currency: _selectedCurrency,
        taxNumber: _taxController.text,
        defaultUnitType: config.defaultUnitType,
        wastePercentage: config.wastePercentage,
        hasAreaCalculator: config.hasAreaCalculator,
      );
      
      context.read<BusinessProfileBloc>().add(SaveBusinessProfile(profile));
    }
  }
}
