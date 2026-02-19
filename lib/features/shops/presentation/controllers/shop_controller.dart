import 'package:flutter/material.dart';
import '../../domain/entities/shop.dart';
import '../../domain/usecases/get_shops_usecase.dart';
import 'package:car_washing_services/core/models/paginated_result.dart'; // Reusing or just list for now

class ShopController extends ChangeNotifier {
  final GetShopsUseCase getShopsUseCase;

  ShopController({required this.getShopsUseCase});

  List<Shop> _shops = [];
  List<Shop> _searchResults = [];
  bool _isLoading = false;
  String? _error;

  List<Shop> get shops => _shops;
  List<Shop> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadShops({String? type}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _shops = await getShopsUseCase(type: type);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchShops(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _searchResults = await getShopsUseCase(query: query);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
