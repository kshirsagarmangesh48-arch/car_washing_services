import 'package:flutter/foundation.dart' hide Category;
import '../../domain/entities/category.dart';
import '../../domain/usecases/get_categories_usecase.dart';

import '../../domain/usecases/get_category_by_id_usecase.dart';

class CategoryController extends ChangeNotifier {
  final GetCategoriesUseCase getCategoriesUseCase;
  final GetCategoryByIdUseCase getCategoryByIdUseCase;

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  Category? _selectedCategory;
  bool _isDetailLoading = false;
  String? _detailError;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Category? get selectedCategory => _selectedCategory;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailError => _detailError;

  CategoryController({
    required this.getCategoriesUseCase,
    required this.getCategoryByIdUseCase,
  });

  Future<void> loadCategories({int? limit}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await getCategoriesUseCase(limit: limit);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategoryById(String id) async {
    _isDetailLoading = true;
    _detailError = null;
    _selectedCategory = null; // Clear previous selection
    notifyListeners();

    try {
      _selectedCategory = await getCategoryByIdUseCase(id);
      if (_selectedCategory == null) {
        _detailError = "Category not found";
      }
    } catch (e) {
      _detailError = e.toString();
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }
}
