import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_data_source.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;

  BookingRepositoryImpl(this.remoteDataSource);

  @override
  Future<void> createBooking(Booking booking) async {
    return await remoteDataSource.createBooking(booking);
  }

  @override
  Future<List<Booking>> getUserBookings(String userId) async {
    return await remoteDataSource.getUserBookings(userId);
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    return await remoteDataSource.cancelBooking(bookingId);
  }
}
