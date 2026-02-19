import 'package:car_washing_services/features/bookings/domain/entities/booking.dart';

abstract class BookingRepository {
  Future<void> createBooking(Booking booking);
  Future<List<Booking>> getUserBookings(String userId);
  Future<void> cancelBooking(String bookingId);
}
