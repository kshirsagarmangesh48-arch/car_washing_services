class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final double? latitude;
  final double? longitude;
  final String phoneNumber;
  final String? address;
  final String? pincode;
  final String role;

  AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.latitude,
    this.longitude,
    required this.phoneNumber,
    this.address,
    this.pincode,
    required this.role,
  });
}
