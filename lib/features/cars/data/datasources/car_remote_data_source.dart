import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:car_washing_services/features/cars/data/models/car_model.dart';
import 'package:car_washing_services/features/cars/data/models/vehicle_type_model.dart';

abstract class CarRemoteDataSource {
  Future<void> addCar(CarModel car);
  Future<List<CarModel>> getUserCars(String userId);
  Future<String> uploadCarImage(String userId, File image);
  Future<List<VehicleTypeModel>> getVehicleTypes();
}

class CarRemoteDataSourceImpl implements CarRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  CarRemoteDataSourceImpl({required this.firestore, required this.storage});

  @override
  Future<String> uploadCarImage(String userId, File image) async {
    final ref = storage
        .ref()
        .child('user_cars')
        .child(userId)
        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

    await ref.putFile(image);
    return await ref.getDownloadURL();
  }

  @override
  Future<void> addCar(CarModel car) async {
    await firestore
        .collection('users')
        .doc(car.userId)
        .collection('cars')
        .doc(car.id)
        .set(car.toJson());
  }

  @override
  Future<List<CarModel>> getUserCars(String userId) async {
    final querySnapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('cars')
        .get();

    return querySnapshot.docs
        .map((doc) => CarModel.fromFirebase(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<VehicleTypeModel>> getVehicleTypes() async {
    final querySnapshot = await firestore.collection('vehicle_types').get();
    return querySnapshot.docs
        .map((doc) => VehicleTypeModel.fromSnapshot(doc))
        .toList();
  }
}
