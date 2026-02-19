import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';
import 'package:car_washing_services/features/enquiries/domain/repositories/enquiry_repository.dart';

class GetUserEnquiriesUseCase {
  final EnquiryRepository repository;

  GetUserEnquiriesUseCase(this.repository);

  Future<List<Enquiry>> call(String userId) async {
    return await repository.getEnquiries(userId);
  }
}
