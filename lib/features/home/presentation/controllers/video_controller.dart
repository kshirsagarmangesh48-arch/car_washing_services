import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../core/models/paginated_result.dart';
import '../../domain/usecases/get_videos_usecase.dart';
import '../../domain/entities/video.dart';

class VideoController extends ChangeNotifier {
  final GetVideosUseCase getVideosUseCase;

  VideoController({required this.getVideosUseCase});

  List<Video> _videos = [];
  List<Video> get videos => _videos;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _isLastPage = false;
  bool get isLastPage => _isLastPage;

  String? _error;
  String? get error => _error;

  DocumentSnapshot? _lastDoc;

  Future<void> loadVideos({int? limit}) async {
    _isLoading = true;
    _error = null;
    _isLastPage = false;
    _lastDoc = null;
    _videos = [];
    notifyListeners();

    try {
      final PaginatedResult<Video> result = await getVideosUseCase(
        limit: limit,
      );
      _videos = result.items;
      _lastDoc = result.lastDoc;
      _isLastPage = result.isLastPage;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreVideos() async {
    if (_isLoadingMore || _isLastPage) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final PaginatedResult<Video> result = await getVideosUseCase(
        lastDoc: _lastDoc,
      );
      _videos.addAll(result.items);
      _lastDoc = result.lastDoc;
      _isLastPage = result.isLastPage;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
