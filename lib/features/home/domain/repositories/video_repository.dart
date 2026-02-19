import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../entities/video.dart';

abstract class VideoRepository {
  Future<PaginatedResult<Video>> getVideos({
    DocumentSnapshot? lastDoc,
    int? limit,
  });
}
