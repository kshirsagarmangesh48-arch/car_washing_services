import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import '../../domain/entities/booking.dart';

class BookingRemoteDataSource {
  final FirebaseFirestore firestore;

  BookingRemoteDataSource(this.firestore);

  Future<void> createBooking(Booking booking) async {
    final bookingModel = BookingModel(
      id: booking.id,
      userId: booking.userId,
      shopId: booking.shopId,
      carId: booking.carId,
      serviceType: booking.serviceType,
      appointmentTime: booking.appointmentTime,
      status: booking.status,
      notes: booking.notes,
      createdAt: booking.createdAt,
    );

    // Use the ID from the entity if provided, strictly speaking we might want auto-gen IDs
    // but the controller usually generates a UUID before calling this.
    await firestore
        .collection('bookings')
        .doc(booking.id)
        .set(bookingModel.toDocument());
  }

  Future<List<BookingModel>> getUserBookings(String userId) async {
    final snapshot = await firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('appointmentTime', descending: true)
        .get();

    return snapshot.docs.map((doc) => BookingModel.fromSnapshot(doc)).toList();
  }

  Future<void> cancelBooking(String bookingId) async {
    await firestore.collection('bookings').doc(bookingId).update({
      'status': 'cancelled',
    });
  }
}
