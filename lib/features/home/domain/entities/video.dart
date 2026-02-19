import 'package:equatable/equatable.dart';

class Video extends Equatable {
  final String id;
  final String title;
  final String thumbnailUrl;
  final String duration;
  final String videoUrl;

  const Video({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.duration,
    required this.videoUrl,
  });

  @override
  List<Object?> get props => [id, title, thumbnailUrl, duration, videoUrl];
}
