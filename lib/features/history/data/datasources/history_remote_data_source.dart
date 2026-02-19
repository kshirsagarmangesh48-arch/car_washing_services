import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_history_model.dart';

abstract class HistoryRemoteDataSource {
  Future<List<ServiceHistoryModel>> getServiceHistory(String userId);
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final FirebaseFirestore firestore;

  HistoryRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<ServiceHistoryModel>> getServiceHistory(String userId) async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('service_history')
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => ServiceHistoryModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }
}
