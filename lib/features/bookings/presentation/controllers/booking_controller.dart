import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/booking.dart';
import '../../domain/usecases/create_booking_usecase.dart';
import '../../domain/usecases/get_user_bookings_usecase.dart';
import '../../domain/usecases/cancel_booking_usecase.dart';

class BookingController extends ChangeNotifier {
  final CreateBookingUseCase createBookingUseCase;
  final GetUserBookingsUseCase getUserBookingsUseCase;
  final CancelBookingUseCase cancelBookingUseCase;

  BookingController({
    required this.createBookingUseCase,
    required this.getUserBookingsUseCase,
    required this.cancelBookingUseCase,
  });

  List<Booking> _userBookings = [];
  bool _isLoading = false;
  String? _error;

  List<Booking> get userBookings => _userBookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final _uuid = const Uuid();

  Future<void> loadUserBookings(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userBookings = await getUserBookingsUseCase(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createBooking({
    required String userId,
    required String shopId,
    required String carId,
    required String serviceType,
    required DateTime appointmentTime,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final booking = Booking(
        id: _uuid.v4(),
        userId: userId,
        shopId: shopId,
        carId: carId,
        serviceType: serviceType,
        appointmentTime: appointmentTime,
        status: 'pending',
        notes: notes,
        createdAt: DateTime.now(),
      );

      await createBookingUseCase(booking);
      // Refresh list
      await loadUserBookings(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId, String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await cancelBookingUseCase(bookingId);
      await loadUserBookings(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
