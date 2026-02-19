import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../models/service_model.dart';

abstract class ServiceRemoteDataSource {
  Future<ServiceModel?> getServiceById(String id);
  Future<PaginatedResult<ServiceModel>> getServices({
    DocumentSnapshot? lastDoc,
    String? searchQuery,
    int? limit,
  });
  Future<List<ServiceModel>> getServicesByCategoryId(String categoryId);
}

class ServiceRemoteDataSourceImpl implements ServiceRemoteDataSource {
  final FirebaseFirestore firestore;

  ServiceRemoteDataSourceImpl({required this.firestore});

  @override
  Future<ServiceModel?> getServiceById(String id) async {
    final doc = await firestore.collection('services').doc(id).get();
    if (doc.exists) {
      return ServiceModel.fromSnapshot(doc);
    }
    return null;
  }

  @override
  Future<PaginatedResult<ServiceModel>> getServices({
    DocumentSnapshot? lastDoc,
    String? searchQuery,
    int? limit,
  }) async {
    Query query = firestore.collection('services');

    if (searchQuery != null && searchQuery.isNotEmpty) {
      // Assuming 'title' is the field to search on.
      // Note: This is case-sensitive. For better search, store a lowercase version.
      query = query
          .where('title', isGreaterThanOrEqualTo: searchQuery)
          .where('title', isLessThan: '$searchQuery\uf8ff')
          .orderBy('title');
    }

    query = query.limit(limit ?? 10);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    final snapshot = await query.get();
    final items = snapshot.docs
        .map((doc) => ServiceModel.fromSnapshot(doc))
        .toList();
    return PaginatedResult(
      items: items,
      lastDoc: snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
      isLastPage: items.length < 10,
    );
  }

  @override
  Future<List<ServiceModel>> getServicesByCategoryId(String categoryId) async {
    final snapshot = await firestore
        .collection('services')
        .where('categoryId', isEqualTo: categoryId)
        .get();
    return snapshot.docs.map((doc) => ServiceModel.fromSnapshot(doc)).toList();
  }
}
