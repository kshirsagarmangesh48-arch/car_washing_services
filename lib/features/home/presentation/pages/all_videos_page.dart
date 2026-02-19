import 'package:flutter/material.dart';
import '../widgets/youtube_video_section.dart';
import '../controllers/video_controller.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/di/injection_container.dart';

class AllVideosPage extends StatefulWidget {
  const AllVideosPage({super.key});

  @override
  State<AllVideosPage> createState() => _AllVideosPageState();
}

class _AllVideosPageState extends State<AllVideosPage> {
  final ScrollController _scrollController = ScrollController();
  late VideoController _videoController;

  @override
  void initState() {
    super.initState();
    _videoController = sl<VideoController>();
    _videoController.loadVideos();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      _videoController.loadMoreVideos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Videos'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: ListenableBuilder(
        listenable: _videoController,
        builder: (context, child) {
          if (_videoController.isLoading && _videoController.videos.isEmpty) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              itemBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(bottom: 16.0),
                child: ShimmerVideoCard(),
              ),
            );
          }

          if (_videoController.error != null &&
              _videoController.videos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${_videoController.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _videoController.loadVideos(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (_videoController.videos.isEmpty) {
            return const Center(child: Text('No videos found'));
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount:
                _videoController.videos.length +
                (_videoController.isLastPage ? 0 : 1),
            itemBuilder: (context, index) {
              if (index < _videoController.videos.length) {
                final video = _videoController.videos[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: YoutubeVideoCard(
                    title: video.title,
                    thumbnailUrl: video.thumbnailUrl,
                    duration: video.duration,
                    videoUrl: video.videoUrl,
                  ),
                );
              } else {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: ShimmerVideoCard(),
                );
              }
            },
          );
        },
      ),
    );
  }
}
