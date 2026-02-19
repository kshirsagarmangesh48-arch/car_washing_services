import '../entities/category.dart';
import '../repositories/category_repository.dart';

class GetCategoriesUseCase {
  final CategoryRepository repository;

  GetCategoriesUseCase({required this.repository});

  Future<List<Category>> call({int? limit}) async {
    return await repository.getCategories(limit: limit);
  }
}
