import 'package:equatable/equatable.dart';
import 'service_addon.dart';

class Service extends Equatable {
  final String id;
  final String? categoryId;
  final String title;
  final String description;
  final List<String> images;
  final int durationMinutes;
  final List<String> includedFeatures;

  /// Map of Vehicle Type ID/Name to Price (e.g., "sedan" -> 95.0)
  final Map<String, double> basePrices;
  final List<ServiceAddOn> availableAddOns;
  final bool isRecurring;
  final String? recurringFrequency; // e.g., 'weekly', 'monthly'
  final double? latitude;
  final double? longitude;
  final double serviceRadius; // in kilometers
  final String vendorId;

  const Service({
    required this.id,
    this.categoryId,
    required this.title,
    required this.description,
    required this.images,
    required this.durationMinutes,
    required this.includedFeatures,
    required this.basePrices,
    required this.availableAddOns,
    required this.isRecurring,
    this.recurringFrequency,
    this.latitude,
    this.longitude,
    this.serviceRadius = 10.0, // Default 10km radius
    required this.vendorId,
  });

  @override
  List<Object?> get props => [
    id,
    categoryId,
    title,
    description,
    images,
    durationMinutes,
    includedFeatures,
    basePrices,
    availableAddOns,
    isRecurring,
    recurringFrequency,
  ];
}
