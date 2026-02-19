import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../../domain/repositories/service_repository.dart';
import '../datasources/service_remote_data_source.dart';
import '../../domain/entities/service.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ServiceRemoteDataSource remoteDataSource;

  ServiceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Service?> getServiceById(String id) async {
    return await remoteDataSource.getServiceById(id);
  }

  @override
  Future<PaginatedResult<Service>> getServices({
    DocumentSnapshot? lastDoc,
    String? searchQuery,
    int? limit,
  }) async {
    return await remoteDataSource.getServices(
      lastDoc: lastDoc,
      searchQuery: searchQuery,
      limit: limit,
    );
  }

  @override
  Future<List<Service>> getServicesByCategoryId(String categoryId) async {
    return await remoteDataSource.getServicesByCategoryId(categoryId);
  }
}
