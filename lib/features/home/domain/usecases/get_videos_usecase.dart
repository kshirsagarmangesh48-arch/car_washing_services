import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../entities/video.dart';
import '../repositories/video_repository.dart';

class GetVideosUseCase {
  final VideoRepository repository;

  GetVideosUseCase(this.repository);

  Future<PaginatedResult<Video>> call({
    DocumentSnapshot? lastDoc,
    int? limit,
  }) async {
    return await repository.getVideos(lastDoc: lastDoc, limit: limit);
  }
}
