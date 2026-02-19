import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/cars/domain/repositories/car_repository.dart';

class GetUserCarsUseCase {
  final CarRepository repository;

  GetUserCarsUseCase(this.repository);

  Future<List<Car>> call(String userId) {
    return repository.getUserCars(userId);
  }
}
