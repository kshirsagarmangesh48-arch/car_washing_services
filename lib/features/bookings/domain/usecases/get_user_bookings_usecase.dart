import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

class GetUserBookingsUseCase {
  final BookingRepository repository;

  GetUserBookingsUseCase(this.repository);

  Future<List<Booking>> call(String userId) async {
    return await repository.getUserBookings(userId);
  }
}
