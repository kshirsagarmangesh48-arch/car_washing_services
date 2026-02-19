import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/core/theme/app_colors.dart';
import 'package:car_washing_services/features/address/presentation/controllers/address_controller.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';
import 'package:car_washing_services/features/address/presentation/widgets/address_card.dart';
import 'package:car_washing_services/features/enquiries/presentation/controllers/enquiry_controller.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';

class SelectAddressPage extends StatefulWidget {
  const SelectAddressPage({super.key});

  @override
  State<SelectAddressPage> createState() => _SelectAddressPageState();
}

class _SelectAddressPageState extends State<SelectAddressPage> {
  final addressController = sl<AddressController>();
  final authController = sl<AuthController>();
  final serviceController = sl<ServiceController>(); // Inject ServiceController
  final enquiryController = sl<EnquiryController>(); // Inject EnquiryController
  String? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  void _loadAddresses() {
    final userId = authController.currentUser?.uid;
    if (userId != null) {
      addressController.loadAddresses(userId);
    }
  }

  Future<void> _submitEnquiry() async {
    final service = serviceController.service;
    final selectedCar = serviceController.selectedCar;
    final user = authController.currentUser;
    final selectedAddress = addressController.addresses.firstWhere(
      (a) => a.id == _selectedAddressId,
    );

    if (service == null || selectedCar == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing required information')),
      );
      return;
    }

    DateTime? startDate;
    String? timeSlot;

    if (service.isRecurring) {
      // 1. Select Date
      final pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 60)),
      );

      if (pickedDate == null) return; // User cancelled
      startDate = pickedDate;

      // 2. Select Time Slot
      final pickedTimeSlot = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Select Preferred Time Slot'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'Morning (6-10 AM)'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Morning (6-10 AM)'),
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'Evening (6-10 PM)'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Evening (6-10 PM)'),
              ),
            ),
          ],
        ),
      );

      if (pickedTimeSlot == null) return; // User cancelled
      timeSlot = pickedTimeSlot;
    }

    // Submit Enquiry
    await enquiryController.submitEnquiry(
      userId: user.uid,
      serviceId: service.id,
      carId: selectedCar.id,
      addressId: selectedAddress.id,
      selectedAddOns: serviceController.selectedAddOns.toList(),
      totalPrice: serviceController.totalPrice,
      isRecurring: service.isRecurring,
      startDate: startDate,
      timeSlot: timeSlot,
    );

    if (enquiryController.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${enquiryController.error}')),
        );
      }
    } else {
      if (mounted) {
        // Success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enquiry Submitted Successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate to home or confirmation page
        context.go('/home'); // Or separate confirmation page
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Address'),
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/add-address');
              _loadAddresses();
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: addressController,
              builder: (context, _) {
                if (addressController.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (addressController.errorMessage != null) {
                  return Center(
                    child: Text('Error: ${addressController.errorMessage}'),
                  );
                }

                if (addressController.addresses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No addresses found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () async {
                            await context.push('/add-address');
                            _loadAddresses();
                          },
                          child: const Text('Add an address'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: addressController.addresses.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final address = addressController.addresses[index];
                    final isSelected = _selectedAddressId == address.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedAddressId = address.id;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(color: AppColors.primary, width: 2)
                              : null,
                        ),
                        child: AddressCard(
                          address: address,
                          showDefaultBorder: false,
                          onEdit: () async {
                            await context.push('/edit-address', extra: address);
                            _loadAddresses();
                          },
                          onDelete: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Address'),
                                content: const Text(
                                  'Are you sure you want to delete this address?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              final userId = authController.currentUser?.uid;
                              if (userId != null) {
                                await addressController.deleteAddress(
                                  address.id,
                                  userId,
                                );
                                if (_selectedAddressId == address.id) {
                                  setState(() {
                                    _selectedAddressId = null;
                                  });
                                }
                              }
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SafeArea(
              child: ListenableBuilder(
                listenable: enquiryController,
                builder: (context, _) {
                  if (enquiryController.isLoading) {
                    return const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _selectedAddressId == null
                        ? null
                        : _submitEnquiry,
                    child: const Text(
                      'Proceed with Enquiry',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
