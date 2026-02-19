import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/theme/app_colors.dart';
import 'package:car_washing_services/features/home/presentation/pages/video_player_screen.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/home/presentation/controllers/video_controller.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class YoutubeVideoSection extends StatefulWidget {
  const YoutubeVideoSection({super.key});

  @override
  State<YoutubeVideoSection> createState() => _YoutubeVideoSectionState();
}

class _YoutubeVideoSectionState extends State<YoutubeVideoSection> {
  final _videoController = sl<VideoController>();

  @override
  void initState() {
    super.initState();
    _videoController.loadVideos(limit: 5);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Our Videos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/all-videos'),
                child: const Text(
                  'View All',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListenableBuilder(
            listenable: _videoController,
            builder: (context, _) {
              if (_videoController.isLoading) {
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (_, __) => const ShimmerVideoCard(),
                );
              }

              if (_videoController.error != null) {
                return Center(child: Text('Error: ${_videoController.error}'));
              }

              final videos = _videoController.videos;

              if (videos.isEmpty) {
                return const Center(child: Text('No videos found'));
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: videos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return YoutubeVideoCard(
                    title: video.title,
                    thumbnailUrl: video.thumbnailUrl,
                    duration: video.duration,
                    videoUrl: video.videoUrl,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class YoutubeVideoCard extends StatelessWidget {
  final String title;
  final String thumbnailUrl;
  final String duration;
  final String videoUrl;

  const YoutubeVideoCard({
    super.key,
    required this.title,
    required this.thumbnailUrl,
    required this.duration,
    required this.videoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                VideoPlayerScreen(videoUrl: videoUrl, title: title),
          ),
        );
      },
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withAlpha(26),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Image.network(
                    thumbnailUrl,
                    height: 135,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(128),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow, color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(179),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      duration,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
