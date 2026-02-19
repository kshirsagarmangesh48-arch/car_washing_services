import 'package:car_washing_services/features/cars/domain/entities/car.dart';

class CarModel extends Car {
  CarModel({
    required super.id,
    required super.name,
    required super.carNumber,
    required super.color,
    required super.vehicleTypeId,
    required super.userId,
    super.photoUrl,
  });

  factory CarModel.fromFirebase(Map<String, dynamic> json, String id) {
    return CarModel(
      id: id,
      name: json['name'] ?? '',
      carNumber: json['carNumber'] ?? '',
      color: json['color'] ?? '',
      vehicleTypeId: json['vehicleTypeId'] ?? json['type'] ?? 'other',
      userId: json['userId'] ?? '',
      photoUrl: json['photoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'carNumber': carNumber,
      'color': color,
      'vehicleTypeId': vehicleTypeId,
      'userId': userId,
      'photoUrl': photoUrl,
    };
  }
}
