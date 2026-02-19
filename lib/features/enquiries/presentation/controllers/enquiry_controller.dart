import 'package:flutter/foundation.dart';
import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';
import 'package:car_washing_services/features/enquiries/domain/usecases/create_enquiry_usecase.dart';
import 'package:car_washing_services/features/enquiries/domain/usecases/get_user_enquiries_usecase.dart';
import 'package:uuid/uuid.dart';

class EnquiryController extends ChangeNotifier {
  final CreateEnquiryUseCase createEnquiryUseCase;
  final GetUserEnquiriesUseCase getUserEnquiriesUseCase;

  EnquiryController({
    required this.createEnquiryUseCase,
    required this.getUserEnquiriesUseCase,
  });

  bool _isLoading = false;
  String? _error;
  List<Enquiry> _enquiries = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Enquiry> get enquiries => _enquiries;

  Future<void> submitEnquiry({
    required String userId,
    required String serviceId,
    required String carId,
    required String addressId,
    required List<dynamic> selectedAddOns, // dynamic to accept Entity list
    required double totalPrice,
    required bool isRecurring,
    DateTime? startDate,
    String? timeSlot,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final enquiry = Enquiry(
        id: const Uuid().v4(),
        userId: userId,
        serviceId: serviceId,
        carId: carId,
        addressId: addressId,
        selectedAddOns: List.from(selectedAddOns),
        totalPrice: totalPrice,
        isRecurring: isRecurring,
        startDate: startDate,
        timeSlot: timeSlot,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await createEnquiryUseCase(enquiry);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchEnquiries(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _enquiries = await getUserEnquiriesUseCase(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
