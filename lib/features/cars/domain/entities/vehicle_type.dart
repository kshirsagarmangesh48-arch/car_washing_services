import 'package:equatable/equatable.dart';

class VehicleType extends Equatable {
  final String id;
  final String name;
  final String? icon; // Can be an icon name or URL

  const VehicleType({required this.id, required this.name, this.icon});

  @override
  List<Object?> get props => [id, name, icon];
}
