import '../../domain/entities/app_user.dart';

class UserModel extends AppUser {
  UserModel({
    required super.uid,
    required super.email,
    super.displayName,
    super.latitude,
    super.longitude,
    required super.phoneNumber,
    super.address,
    super.pincode,
    required super.role,
  });

  factory UserModel.fromFirebase(Map<String, dynamic> json, String uid) {
    return UserModel(
      uid: uid,
      email: json['email'] ?? '',
      displayName: json['displayName'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      phoneNumber: json['phoneNumber'] ?? '',
      address: json['address'],
      pincode: json['pincode'],
      role: json['role'] ?? 'customer', // Default to customer
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'latitude': latitude,
      'longitude': longitude,
      'phoneNumber': phoneNumber,
      'address': address,
      'pincode': pincode,
      'role': role,
    };
  }
}
