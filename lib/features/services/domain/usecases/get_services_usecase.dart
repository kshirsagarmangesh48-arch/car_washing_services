import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../repositories/service_repository.dart';
import '../entities/service.dart';

class GetServicesUseCase {
  final ServiceRepository repository;

  GetServicesUseCase(this.repository);

  Future<PaginatedResult<Service>> call({
    DocumentSnapshot? lastDoc,
    String? searchQuery,
    int? limit,
  }) async {
    return await repository.getServices(
      lastDoc: lastDoc,
      searchQuery: searchQuery,
      limit: limit,
    );
  }
}
