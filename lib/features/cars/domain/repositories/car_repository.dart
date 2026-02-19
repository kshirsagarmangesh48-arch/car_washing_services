import 'dart:io';
import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/cars/domain/entities/vehicle_type.dart';

abstract class CarRepository {
  Future<void> addCar(Car car);
  Future<List<Car>> getUserCars(String userId);
  Future<String> uploadCarImage(String userId, File image);
  Future<List<VehicleType>> getVehicleTypes();
}
