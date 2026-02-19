import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';
import 'package:car_washing_services/features/enquiries/domain/repositories/enquiry_repository.dart';

class CreateEnquiryUseCase {
  final EnquiryRepository repository;

  CreateEnquiryUseCase(this.repository);

  Future<void> call(Enquiry enquiry) async {
    return await repository.createEnquiry(enquiry);
  }
}
