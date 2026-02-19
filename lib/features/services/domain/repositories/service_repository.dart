import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../entities/service.dart';

abstract class ServiceRepository {
  Future<Service?> getServiceById(String id);
  Future<PaginatedResult<Service>> getServices({
    DocumentSnapshot? lastDoc,
    String? searchQuery,
    int? limit,
  });
  Future<List<Service>> getServicesByCategoryId(String categoryId);
}
