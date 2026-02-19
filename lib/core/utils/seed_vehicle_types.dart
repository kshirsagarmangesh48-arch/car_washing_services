import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedVehicleTypes() async {
  final collection = FirebaseFirestore.instance.collection('vehicle_types');

  final types = [
    {'id': 'sedan', 'name': 'Sedan', 'icon': 'directions_car'},
    {'id': 'hatchback', 'name': 'Hatchback', 'icon': 'car_repair'},
    {'id': 'suv', 'name': 'SUV', 'icon': 'airport_shuttle'},
    {'id': 'truck', 'name': 'Truck', 'icon': 'local_shipping'},
  ];

  for (final type in types) {
    await collection.doc(type['id'] as String).set({
      'name': type['name'],
      'icon': type['icon'],
    });
    print('Seeded vehicle type: ${type['name']}');
  }
}
