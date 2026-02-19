import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';
import 'package:car_washing_services/features/services/data/models/service_addon_model.dart';

class EnquiryModel extends Enquiry {
  const EnquiryModel({
    required super.id,
    required super.userId,
    required super.serviceId,
    required super.carId,
    required super.addressId,
    required super.selectedAddOns,
    required super.totalPrice,
    required super.isRecurring,
    super.startDate,
    super.timeSlot,
    required super.status,
    required super.createdAt,
  });

  factory EnquiryModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EnquiryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      carId: data['carId'] ?? '',
      addressId: data['addressId'] ?? '',
      selectedAddOns:
          (data['selectedAddOns'] as List<dynamic>?)
              ?.map(
                (x) => ServiceAddOnModel.fromJson(x as Map<String, dynamic>),
              )
              .toList() ??
          [],
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      isRecurring: data['isRecurring'] ?? false,
      startDate: data['startDate'] != null
          ? (data['startDate'] as Timestamp).toDate()
          : null,
      timeSlot: data['timeSlot'],
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'userId': userId,
      'serviceId': serviceId,
      'carId': carId,
      'addressId': addressId,
      'selectedAddOns': selectedAddOns.map((e) {
        // Check if it's already a model, otherwise convert
        if (e is ServiceAddOnModel) {
          return e.toJson();
        }
        return ServiceAddOnModel(
          id: e.id,
          name: e.name,
          description: e.description,
          price: e.price,
        ).toJson();
      }).toList(),
      'totalPrice': totalPrice,
      'isRecurring': isRecurring,
      'startDate': startDate,
      'timeSlot': timeSlot,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
