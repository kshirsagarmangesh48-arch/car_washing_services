import 'package:equatable/equatable.dart';

class Booking extends Equatable {
  final String id;
  final String userId;
  final String shopId;
  final String carId;
  final String serviceType; // e.g., 'wash', 'repair', 'puncture'
  final DateTime appointmentTime;
  final String status; // 'pending', 'confirmed', 'completed', 'cancelled'
  final String? notes;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.userId,
    required this.shopId,
    required this.carId,
    required this.serviceType,
    required this.appointmentTime,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    shopId,
    carId,
    serviceType,
    appointmentTime,
    status,
    notes,
    createdAt,
  ];
}
