import 'package:equatable/equatable.dart';

class Address extends Equatable {
  final String id;
  final String userId;
  final String label; // e.g., "Home", "Work"
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final bool isDefault;

  const Address({
    required this.id,
    required this.userId,
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    this.isDefault = false,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    label,
    street,
    city,
    state,
    zipCode,
    isDefault,
  ];
}
