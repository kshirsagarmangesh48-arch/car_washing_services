import 'package:car_washing_services/features/cars/domain/entities/vehicle_type.dart';
import 'package:car_washing_services/features/cars/domain/repositories/car_repository.dart';

class GetVehicleTypesUseCase {
  final CarRepository repository;

  GetVehicleTypesUseCase(this.repository);

  Future<List<VehicleType>> call() async {
    return await repository.getVehicleTypes();
  }
}
