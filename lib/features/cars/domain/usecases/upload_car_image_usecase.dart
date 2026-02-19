import 'dart:io';
import 'package:car_washing_services/features/cars/domain/repositories/car_repository.dart';

class UploadCarImageUseCase {
  final CarRepository repository;

  UploadCarImageUseCase(this.repository);

  Future<String> call(String userId, File image) {
    return repository.uploadCarImage(userId, image);
  }
}
