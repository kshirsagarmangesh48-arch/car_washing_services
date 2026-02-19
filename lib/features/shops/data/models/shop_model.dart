import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/shop.dart';

class ShopModel extends Shop {
  const ShopModel({
    required super.id,
    required super.name,
    required super.type,
    required super.address,
    required super.latitude,
    required super.longitude,
    super.imageUrl,
    required super.rating,
    required super.contactNumber,
    required super.isOpen,
  });

  factory ShopModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ShopModel(
      id: doc.id,
      name: data['name'] ?? '',
      type: data['type'] ?? 'washing',
      address: data['address'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      contactNumber: data['contactNumber'] ?? '',
      isOpen: data['isOpen'] ?? true,
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'name': name,
      'type': type,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
      'rating': rating,
      'contactNumber': contactNumber,
      'isOpen': isOpen,
    };
  }
}
