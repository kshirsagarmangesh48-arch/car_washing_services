import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/paginated_result.dart';
import '../../domain/entities/video.dart';
import '../../domain/repositories/video_repository.dart';
import '../datasources/video_remote_data_source.dart';

class VideoRepositoryImpl implements VideoRepository {
  final VideoRemoteDataSource remoteDataSource;

  VideoRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PaginatedResult<Video>> getVideos({
    DocumentSnapshot? lastDoc,
    int? limit,
  }) async {
    return await remoteDataSource.getVideos(lastDoc: lastDoc, limit: limit);
  }
}
