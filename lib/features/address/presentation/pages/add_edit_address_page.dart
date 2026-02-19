import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';
import 'package:car_washing_services/features/address/presentation/controllers/address_controller.dart';
import 'package:car_washing_services/features/address/domain/entities/address.dart';
import 'package:car_washing_services/features/auth/presentation/widgets/custom_text_field.dart';

class AddEditAddressPage extends StatefulWidget {
  final Address?
  address; // If null, we are adding. If provided, we are editing.

  const AddEditAddressPage({super.key, this.address});

  @override
  State<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends State<AddEditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _labelController;
  late TextEditingController _streetController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _zipCodeController;
  bool _isDefault = false;

  final addressController = sl<AddressController>();
  final authController = sl<AuthController>();

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(
      text: widget.address?.label ?? 'Home',
    );
    _streetController = TextEditingController(text: widget.address?.street);
    _cityController = TextEditingController(text: widget.address?.city);
    _stateController = TextEditingController(text: widget.address?.state);
    _zipCodeController = TextEditingController(text: widget.address?.zipCode);
    _isDefault = widget.address?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      // Basic validation in addition to Form validation if needed
    } else {
      return;
    }
    // Check fields logic again if CustomTextField doesn't integrate well with Form
    // Since CustomTextField is a wrapper around TextField and doesn't expose validator properly unless we modify it or Check controllers
    // Checking controllers directly for now as CustomTextField might not implement Validator logic fully exposed or compatible
    if (_streetController.text.isEmpty ||
        _cityController.text.isEmpty ||
        _stateController.text.isEmpty ||
        _zipCodeController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final userId = authController.currentUser?.uid;
    if (userId == null) return;

    try {
      if (widget.address == null) {
        // Add
        await addressController.addAddress(
          userId: userId,
          label: _labelController.text.trim(),
          street: _streetController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          zipCode: _zipCodeController.text.trim(),
          isDefault: _isDefault,
        );
      } else {
        // Edit (Update)
        final updatedAddress = Address(
          id: widget.address!.id,
          userId: userId,
          label: _labelController.text.trim(),
          street: _streetController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          zipCode: _zipCodeController.text.trim(),
          isDefault: _isDefault,
        );
        await addressController.updateAddress(updatedAddress);
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.address != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Address' : 'Add New Address'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Label (e.g. Home, Work)',
                controller: _labelController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Street Address',
                controller: _streetController,
              ),
              const SizedBox(height: 16),
              CustomTextField(label: 'City', controller: _cityController),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'State',
                      controller: _stateController,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      label: 'Zip Code',
                      controller: _zipCodeController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('Set as Default Address'),
                value: _isDefault,
                onChanged: (value) {
                  setState(() {
                    _isDefault = value;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              ListenableBuilder(
                listenable: addressController,
                builder: (context, _) {
                  return ElevatedButton(
                    onPressed: addressController.isLoading
                        ? null
                        : _saveAddress,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: addressController.isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : Text(isEditing ? 'Update Address' : 'Save Address'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
