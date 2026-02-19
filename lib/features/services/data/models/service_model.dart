import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/service.dart';

import 'service_addon_model.dart';

class ServiceModel extends Service {
  const ServiceModel({
    required super.id,
    super.categoryId,
    required super.title,
    required super.description,
    required super.images,
    required super.durationMinutes,
    required super.includedFeatures,
    required super.basePrices,
    required super.availableAddOns,
    required super.isRecurring,
    super.recurringFrequency,
    super.latitude,
    super.longitude,
    super.serviceRadius = 10.0,
    required super.vendorId,
  });

  factory ServiceModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceModel(
      id: doc.id,
      categoryId: data['categoryId'] as String?,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      images: List<String>.from(data['images'] ?? []),
      durationMinutes: data['durationMinutes'] as int? ?? 0,
      includedFeatures: List<String>.from(data['includedFeatures'] ?? []),
      basePrices:
          (data['basePrices'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          ) ??
          {},
      availableAddOns:
          (data['availableAddOns'] as List<dynamic>?)
              ?.map(
                (e) => ServiceAddOnModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      isRecurring: data['isRecurring'] as bool? ?? false,
      recurringFrequency: data['recurringFrequency'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      serviceRadius: (data['serviceRadius'] as num?)?.toDouble() ?? 10.0,
      vendorId: data['vendorId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'images': images,
      'durationMinutes': durationMinutes,
      'includedFeatures': includedFeatures,
      'basePrices': basePrices,
      'availableAddOns': availableAddOns
          .map((e) => ServiceAddOnModel.fromEntity(e).toJson())
          .toList(),
      'isRecurring': isRecurring,
      'recurringFrequency': recurringFrequency,
      'latitude': latitude,
      'longitude': longitude,
      'serviceRadius': serviceRadius,
      'vendorId': vendorId,
    };
  }

  factory ServiceModel.fromEntity(Service entity) {
    return ServiceModel(
      id: entity.id,
      categoryId: entity.categoryId,
      title: entity.title,
      description: entity.description,
      images: entity.images,
      durationMinutes: entity.durationMinutes,
      includedFeatures: entity.includedFeatures,
      basePrices: entity.basePrices,
      availableAddOns: entity.availableAddOns,
      isRecurring: entity.isRecurring,
      recurringFrequency: entity.recurringFrequency,
      latitude: entity.latitude,
      longitude: entity.longitude,
      serviceRadius: entity.serviceRadius,
      vendorId: entity.vendorId,
    );
  }
}
