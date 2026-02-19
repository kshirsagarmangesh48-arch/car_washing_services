import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/cars/domain/repositories/car_repository.dart';

class AddCarUseCase {
  final CarRepository repository;

  AddCarUseCase(this.repository);

  Future<void> call(Car car) {
    return repository.addCar(car);
  }
}
