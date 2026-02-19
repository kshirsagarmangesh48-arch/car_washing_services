import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';

abstract class CategoryRemoteDataSource {
  Future<List<CategoryModel>> getCategories({int? limit});
  Future<CategoryModel?> getCategoryById(String id);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final FirebaseFirestore firestore;

  CategoryRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<CategoryModel>> getCategories({int? limit}) async {
    Query query = firestore.collection('categories');
    if (limit != null) {
      query = query.limit(limit);
    }
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => CategoryModel.fromSnapshot(doc)).toList();
  }

  @override
  Future<CategoryModel?> getCategoryById(String id) async {
    final doc = await firestore.collection('categories').doc(id).get();
    if (doc.exists) {
      return CategoryModel.fromSnapshot(doc);
    }
    return null;
  }
}
