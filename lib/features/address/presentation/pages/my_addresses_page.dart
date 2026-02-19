import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';
import 'package:car_washing_services/features/address/presentation/controllers/address_controller.dart';
import 'package:car_washing_services/features/address/presentation/widgets/address_card.dart';

class MyAddressesPage extends StatefulWidget {
  const MyAddressesPage({super.key});

  @override
  State<MyAddressesPage> createState() => _MyAddressesPageState();
}

class _MyAddressesPageState extends State<MyAddressesPage> {
  final addressController = sl<AddressController>();
  final authController = sl<AuthController>();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Addresses')),
      body: ListenableBuilder(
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
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add an address to make booking easier',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: addressController.addresses.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final address = addressController.addresses[index];
              return AddressCard(
                address: address,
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
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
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
                      await addressController.deleteAddress(address.id, userId);
                    }
                  }
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/add-address');
          _loadAddresses();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add New Address'),
      ),
    );
  }
}
