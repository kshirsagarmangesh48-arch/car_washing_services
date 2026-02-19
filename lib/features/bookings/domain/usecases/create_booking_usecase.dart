import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

class CreateBookingUseCase {
  final BookingRepository repository;

  CreateBookingUseCase(this.repository);

  Future<void> call(Booking booking) async {
    return await repository.createBooking(booking);
  }
}
