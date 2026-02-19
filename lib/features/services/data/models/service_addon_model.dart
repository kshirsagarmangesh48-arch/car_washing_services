import '../../domain/entities/service_addon.dart';

class ServiceAddOnModel extends ServiceAddOn {
  const ServiceAddOnModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
  });

  factory ServiceAddOnModel.fromJson(Map<String, dynamic> json) {
    return ServiceAddOnModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'description': description, 'price': price};
  }

  factory ServiceAddOnModel.fromEntity(ServiceAddOn entity) {
    return ServiceAddOnModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
    );
  }
}
