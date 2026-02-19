class Car {
  final String id;
  final String name;
  final String carNumber;
  final String color;
  final String vehicleTypeId;
  final String userId;
  final String? photoUrl;

  Car({
    required this.id,
    required this.name,
    required this.carNumber,
    required this.color,
    required this.vehicleTypeId,
    required this.userId,
    this.photoUrl,
  });
}
