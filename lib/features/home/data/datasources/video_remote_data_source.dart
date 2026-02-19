import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../models/video_model.dart';

abstract class VideoRemoteDataSource {
  Future<PaginatedResult<VideoModel>> getVideos({
    DocumentSnapshot? lastDoc,
    int? limit,
  });
}

class VideoRemoteDataSourceImpl implements VideoRemoteDataSource {
  final FirebaseFirestore firestore;

  VideoRemoteDataSourceImpl({required this.firestore});

  @override
  Future<PaginatedResult<VideoModel>> getVideos({
    DocumentSnapshot? lastDoc,
    int? limit,
  }) async {
    Query query = firestore.collection('videos').limit(limit ?? 10);
    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }
    final snapshot = await query.get();
    final items = snapshot.docs
        .map((doc) => VideoModel.fromSnapshot(doc))
        .toList();
    return PaginatedResult(
      items: items,
      lastDoc: snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
      isLastPage: items.length < 10,
    );
  }
}
