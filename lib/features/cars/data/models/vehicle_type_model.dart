import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/vehicle_type.dart';

class VehicleTypeModel extends VehicleType {
  const VehicleTypeModel({required super.id, required super.name, super.icon});

  factory VehicleTypeModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VehicleTypeModel(
      id: doc.id,
      name: data['name'] ?? '',
      icon: data['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'icon': icon};
  }
}
