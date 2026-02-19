import '../../domain/repositories/booking_repository.dart';

class CancelBookingUseCase {
  final BookingRepository repository;

  CancelBookingUseCase(this.repository);

  Future<void> call(String bookingId) async {
    return await repository.cancelBooking(bookingId);
  }
}
