import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories({int? limit});
  Future<Category?> getCategoryById(String id);
}
