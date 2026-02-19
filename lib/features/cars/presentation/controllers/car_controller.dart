import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/cars/domain/entities/vehicle_type.dart';
import 'package:car_washing_services/features/cars/domain/usecases/add_car_usecase.dart';
import 'package:car_washing_services/features/cars/domain/usecases/get_user_cars_usecase.dart';
import 'package:car_washing_services/features/cars/domain/usecases/get_vehicle_types_usecase.dart';
import 'package:car_washing_services/features/cars/domain/usecases/upload_car_image_usecase.dart';

class CarController extends ChangeNotifier {
  final AddCarUseCase addCarUseCase;
  final GetUserCarsUseCase getUserCarsUseCase;
  final GetVehicleTypesUseCase getVehicleTypesUseCase;
  final UploadCarImageUseCase uploadCarImageUseCase;
  final SharedPreferences sharedPreferences;

  CarController({
    required this.addCarUseCase,
    required this.getUserCarsUseCase,
    required this.getVehicleTypesUseCase,
    required this.uploadCarImageUseCase,
    required this.sharedPreferences,
  }) {
    _init();
  }

  void _init() {
    _hasSkippedAddCar = sharedPreferences.getBool('skipped_add_car') ?? false;
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Car> _cars = [];
  List<Car> get cars => _cars;

  List<VehicleType> _vehicleTypes = [];
  List<VehicleType> get vehicleTypes => _vehicleTypes;

  File? _selectedImage;
  File? get selectedImage => _selectedImage;

  bool _hasSkippedAddCar = false;
  bool get hasSkippedAddCar => _hasSkippedAddCar;

  String? _error;
  String? get error => _error;

  Future<void> markAddCarSkipped() async {
    _hasSkippedAddCar = true;
    await sharedPreferences.setBool('skipped_add_car', true);
    notifyListeners();
  }

  Future<void> reset() async {
    _hasSkippedAddCar = false;
    await sharedPreferences.remove('skipped_add_car');
    _cars = [];
    _selectedImage = null;
    notifyListeners();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _selectedImage = File(pickedFile.path);
      notifyListeners();
    }
  }

  void clearImage() {
    _selectedImage = null;
    notifyListeners();
  }

  Future<void> loadVehicleTypes() async {
    _isLoading = true;
    notifyListeners();
    try {
      _vehicleTypes = await getVehicleTypesUseCase();
    } catch (e) {
      debugPrint('Error loading vehicle types: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCar({
    required String name,
    required String carNumber,
    required String color,
    required String vehicleTypeId,
    required String userId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      String? photoUrl;
      if (_selectedImage != null) {
        photoUrl = await uploadCarImageUseCase(userId, _selectedImage!);
      }

      final car = Car(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID gen
        name: name,
        carNumber: carNumber,
        color: color,
        vehicleTypeId: vehicleTypeId,
        userId: userId,
        photoUrl: photoUrl,
      );
      await addCarUseCase(car);
      await fetchUserCars(userId); // Refresh list
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserCars(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cars = await getUserCarsUseCase(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool get hasCars => _cars.isNotEmpty;
}
