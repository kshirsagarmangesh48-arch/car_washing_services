import 'package:equatable/equatable.dart';
import 'package:car_washing_services/features/services/domain/entities/service_addon.dart';

class Enquiry extends Equatable {
  final String id;
  final String userId;
  final String serviceId;
  final String carId;
  final String addressId;
  final List<ServiceAddOn> selectedAddOns;
  final double totalPrice;
  final bool isRecurring;
  final DateTime? startDate;
  final String? timeSlot; // "Morning (6-10 AM)" or "Evening (6-10 PM)"
  final String status; // "pending", "accepted", "rejected", "completed"
  final DateTime createdAt;

  const Enquiry({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.carId,
    required this.addressId,
    required this.selectedAddOns,
    required this.totalPrice,
    required this.isRecurring,
    this.startDate,
    this.timeSlot,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    serviceId,
    carId,
    addressId,
    selectedAddOns,
    totalPrice,
    isRecurring,
    startDate,
    timeSlot,
    status,
    createdAt,
  ];
}
