import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/cars/presentation/controllers/car_controller.dart';
import 'package:car_washing_services/features/cars/presentation/widgets/add_car_sheet.dart';
import 'package:car_washing_services/core/widgets/shimmer_loading.dart';

class ManageCarsPage extends StatefulWidget {
  const ManageCarsPage({super.key});

  @override
  State<ManageCarsPage> createState() => _ManageCarsPageState();
}

class _ManageCarsPageState extends State<ManageCarsPage> {
  final _carController = sl<CarController>();
  final _auth = sl<FirebaseAuth>();

  @override
  void initState() {
    super.initState();
    _loadCars();
  }

  Future<void> _loadCars() async {
    final userId = _auth.currentUser?.uid;
    if (userId != null) {
      await _carController.fetchUserCars(userId);
    }
  }

  void _showAddCarSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddCarSheet(),
    ).then((_) {
      // Refresh list after adding
      _loadCars();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Cars')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCarSheet,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _carController,
        builder: (context, _) {
          if (_carController.isLoading) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 3,
              itemBuilder: (_, __) =>
                  const ShimmerServiceCard(), // Reusing generic shimmer
            );
          }

          if (_carController.error != null) {
            return Center(child: Text('Error: ${_carController.error}'));
          }

          final cars = _carController.cars;

          if (cars.isEmpty) {
            return const Center(child: Text('No cars added yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cars.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final car = cars[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey[200],
                    backgroundImage: car.photoUrl != null
                        ? NetworkImage(car.photoUrl!)
                        : null,
                    child: car.photoUrl == null
                        ? const Icon(Icons.directions_car)
                        : null,
                  ),
                  title: Text(
                    '${car.color} ${car.vehicleTypeId.toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(car.carNumber),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // TODO: Implement delete functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Delete not implemented yet'),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
