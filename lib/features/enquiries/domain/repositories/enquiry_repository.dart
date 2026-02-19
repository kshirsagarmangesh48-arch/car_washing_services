import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';

abstract class EnquiryRepository {
  Future<void> createEnquiry(Enquiry enquiry);

  Future<List<Enquiry>> getEnquiries(String userId);
}
