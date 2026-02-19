import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/booking.dart';

class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.carId,
    required super.serviceType,
    required super.appointmentTime,
    required super.status,
    super.notes,
    required super.createdAt,
  });

  factory BookingModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      shopId: data['shopId'] ?? '',
      carId: data['carId'] ?? '',
      serviceType: data['serviceType'] ?? 'wash',
      appointmentTime: (data['appointmentTime'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'userId': userId,
      'shopId': shopId,
      'carId': carId,
      'serviceType': serviceType,
      'appointmentTime': appointmentTime,
      'status': status,
      'notes': notes,
      'createdAt': createdAt,
    };
  }
}
