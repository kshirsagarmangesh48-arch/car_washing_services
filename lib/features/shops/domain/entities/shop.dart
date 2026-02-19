import 'package:equatable/equatable.dart';

class Shop extends Equatable {
  final String id;
  final String name;
  final String type; // 'washing', 'puncture', 'repair'
  final String address;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final double rating;
  final String contactNumber;
  final bool isOpen;

  const Shop({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    required this.rating,
    required this.contactNumber,
    required this.isOpen,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    address,
    latitude,
    longitude,
    imageUrl,
    rating,
    contactNumber,
    isOpen,
  ];
}
