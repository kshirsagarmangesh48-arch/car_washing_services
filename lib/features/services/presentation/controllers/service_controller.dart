import 'package:flutter/foundation.dart';
import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/cars/domain/usecases/get_user_cars_usecase.dart';
import 'package:car_washing_services/features/services/domain/entities/service.dart';
import 'package:car_washing_services/features/services/domain/entities/service_addon.dart';
import 'package:car_washing_services/features/services/domain/usecases/get_service_by_id_usecase.dart';
import 'package:geolocator/geolocator.dart';
import 'package:car_washing_services/features/services/domain/usecases/get_services_by_category_id_usecase.dart';
import 'package:car_washing_services/features/services/domain/usecases/get_services_usecase.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:car_washing_services/core/models/paginated_result.dart';

class ServiceController extends ChangeNotifier {
  final GetServiceByIdUseCase getServiceByIdUseCase;
  final GetServicesByCategoryIdUseCase getServicesByCategoryIdUseCase;
  final GetServicesUseCase getServicesUseCase;
  final GetUserCarsUseCase getUserCarsUseCase;
  final FirebaseAuth firebaseAuth;

  Service? _service;
  List<Service> _servicesByCategory = [];
  List<Service> _popularServices = [];
  List<Car> _userCars = [];
  Car? _selectedCar;
  final Set<ServiceAddOn> _selectedAddOns = {};
  bool _isLoading = false;
  bool _isLoadingMorePopular = false;
  bool _isLastPagePopular = false;
  DocumentSnapshot? _lastDocPopular;
  String? _error;
  String? _searchQuery;

  Service? get service => _service;
  List<Service> get servicesByCategory => _servicesByCategory;
  List<Service> get popularServices => _popularServices;
  List<Car> get userCars => _userCars;
  Car? get selectedCar => _selectedCar;
  Set<ServiceAddOn> get selectedAddOns => _selectedAddOns;
  bool get isLoading => _isLoading;
  bool get isLoadingMorePopular => _isLoadingMorePopular;
  bool get isLastPagePopular => _isLastPagePopular;
  String? get error => _error;

  ServiceController({
    required this.getServiceByIdUseCase,
    required this.getServicesByCategoryIdUseCase,
    required this.getServicesUseCase,
    required this.getUserCarsUseCase,
    required this.firebaseAuth,
  });

  double get totalPrice {
    if (_service == null || _selectedCar == null) return 0.0;

    // Determine base price based on car type
    double basePrice = 0.0;
    final typeName = _selectedCar!.vehicleTypeId.toLowerCase();

    // Try to find exact match, or fallback to 'sedan' or first available price
    if (_service!.basePrices.containsKey(typeName)) {
      basePrice = _service!.basePrices[typeName]!;
    } else if (_service!.basePrices.isNotEmpty) {
      basePrice = _service!.basePrices.values.first; // Fallback
    }

    double addOnsPrice = _selectedAddOns.fold(
      0,
      (total, addon) => total + addon.price,
    );
    return basePrice + addOnsPrice;
  }

  Future<void> loadServicesByCategory(String categoryId) async {
    await Future.microtask(() {}); // Deduct sync execution
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final allServices = await getServicesByCategoryIdUseCase(categoryId);
      _servicesByCategory = await _filterServicesByLocation(allServices);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ... (keeping getters)

  Future<void> searchServices(String query) async {
    _searchQuery = query;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (query.isEmpty) {
        await loadPopularServices();
      } else {
        // GetServicesUseCase supports searchQuery and returns PaginatedResult
        final result = await getServicesUseCase(searchQuery: query);
        _popularServices =
            result.items; // Update the list displayed in SearchPage
      }
    } catch (e) {
      _error = e.toString();
      _popularServices = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPopularServices({int? limit}) async {
    await Future.microtask(() {}); // Deduct sync execution
    _isLoading = true;
    _error = null;
    _isLastPagePopular = false;
    _lastDocPopular = null;
    _popularServices = [];
    notifyListeners();
    try {
      final PaginatedResult<Service> result = await getServicesUseCase(
        searchQuery: _searchQuery,
        limit: limit,
      );

      final filteredServices = await _filterServicesByLocation(result.items);
      _popularServices = filteredServices;
      _lastDocPopular = result.lastDoc;
      _isLastPagePopular = result.isLastPage;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMorePopularServices() async {
    if (_isLoadingMorePopular || _isLastPagePopular) return;

    _isLoadingMorePopular = true;
    notifyListeners();

    try {
      final PaginatedResult<Service> result = await getServicesUseCase(
        lastDoc: _lastDocPopular,
        searchQuery: _searchQuery,
      );

      final filteredServices = await _filterServicesByLocation(result.items);
      _popularServices.addAll(filteredServices);

      _lastDocPopular = result.lastDoc;
      _isLastPagePopular = result.isLastPage;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMorePopular = false;
      notifyListeners();
    }
  }

  Future<List<Service>> _filterServicesByLocation(
    List<Service> services,
  ) async {
    try {
      // Check permission and service status first
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return services;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return services;
      }

      final Position position = await Geolocator.getCurrentPosition();

      return services.where((service) {
        // If service has no specific location, assume it's available everywhere (or update policy)
        if (service.latitude == null || service.longitude == null) return true;

        final double distanceInMeters = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          service.latitude!,
          service.longitude!,
        );

        // Convert radius from km to meters
        return distanceInMeters <= (service.serviceRadius * 1000);
      }).toList();
    } catch (e) {
      debugPrint('Error filtering services by location: $e');
      return services; // Return all if location check fails
    }
  }

  Future<void> loadService(String id) async {
    await Future.microtask(() {}); // Deduct sync execution
    _isLoading = true;
    _error = null;
    _service = null;
    _selectedAddOns.clear();
    notifyListeners();

    try {
      // Fetch service
      _service = await getServiceByIdUseCase(id);

      // Fetch user cars
      final userId = firebaseAuth.currentUser?.uid;
      if (userId != null) {
        _userCars = await getUserCarsUseCase(userId);
        if (_userCars.isNotEmpty) {
          _selectedCar = _userCars.first; // Default select first car
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> reloadUserCars() async {
    final userId = firebaseAuth.currentUser?.uid;
    if (userId != null) {
      final oldCars = List<Car>.from(_userCars);
      final previousSelectedId = _selectedCar?.id;

      _userCars = await getUserCarsUseCase(userId);

      if (_userCars.isNotEmpty) {
        if (_userCars.length > oldCars.length) {
          // A new car was added. Let's find it.
          // Usually it's the one in _userCars not in oldCars (compare by ID).
          try {
            final newCar = _userCars.firstWhere(
              (car) => !oldCars.any((old) => old.id == car.id),
              orElse: () => _userCars.first,
            );
            _selectedCar = newCar;
          } catch (_) {
            _selectedCar = _userCars.first;
          }
        } else if (previousSelectedId != null) {
          // No new car, or list size same/smaller. Restore previous selection by ID.
          try {
            _selectedCar = _userCars.firstWhere(
              (c) => c.id == previousSelectedId,
            );
          } catch (_) {
            _selectedCar = _userCars.first;
          }
        } else {
          _selectedCar = _userCars.first;
        }
      } else {
        _selectedCar = null;
      }
      notifyListeners();
    }
  }

  void selectCar(Car car) {
    _selectedCar = car;
    notifyListeners();
  }

  void toggleAddOn(ServiceAddOn addOn) {
    if (_selectedAddOns.contains(addOn)) {
      _selectedAddOns.remove(addOn);
    } else {
      _selectedAddOns.add(addOn);
    }
    notifyListeners();
  }
}
