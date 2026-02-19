import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;

  CategoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Category>> getCategories({int? limit}) async {
    return await remoteDataSource.getCategories(limit: limit);
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    return await remoteDataSource.getCategoryById(id);
  }
}
