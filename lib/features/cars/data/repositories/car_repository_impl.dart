import 'dart:io';
import 'package:car_washing_services/features/cars/data/datasources/car_remote_data_source.dart';
import 'package:car_washing_services/features/cars/data/models/car_model.dart';
import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/cars/domain/entities/vehicle_type.dart';
import 'package:car_washing_services/features/cars/domain/repositories/car_repository.dart';

class CarRepositoryImpl implements CarRepository {
  final CarRemoteDataSource remoteDataSource;

  CarRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> addCar(Car car) {
    // Convert entity to model
    final carModel = CarModel(
      id: car.id,
      name: car.name,
      carNumber: car.carNumber,
      color: car.color,
      vehicleTypeId: car.vehicleTypeId,
      userId: car.userId,
      photoUrl: car.photoUrl,
    );
    return remoteDataSource.addCar(carModel);
  }

  @override
  Future<List<Car>> getUserCars(String userId) async {
    return await remoteDataSource.getUserCars(userId);
  }

  @override
  Future<String> uploadCarImage(String userId, File image) async {
    return await remoteDataSource.uploadCarImage(userId, image);
  }

  @override
  Future<List<VehicleType>> getVehicleTypes() async {
    return await remoteDataSource.getVehicleTypes();
  }
}
