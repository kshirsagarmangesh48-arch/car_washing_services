import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String categoryId;
  final String title;
  final String subtitle;
  final String description;
  final List<String> images;
  final List<String> videoUrls;
  final String? link;

  const Category({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.images,
    required this.videoUrls,
    this.link,
  });

  @override
  List<Object?> get props => [
    id,
    categoryId,
    title,
    subtitle,
    description,
    images,
    videoUrls,
    link,
  ];
}
