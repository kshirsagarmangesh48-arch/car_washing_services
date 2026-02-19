import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.categoryId,
    required super.title,
    required super.subtitle,
    required super.description,
    required super.images,
    required super.videoUrls,
    super.link,
  });

  factory CategoryModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      categoryId: data['categoryId'] ?? doc.id,
      title: data['title'] ?? data['name'] ?? '',
      subtitle: data['subtitle'] ?? '',
      description: data['description'] ?? '',
      images: List<String>.from(
        data['images'] ?? [if (data['imageUrl'] != null) data['imageUrl']],
      ),
      videoUrls: List<String>.from(
        data['videoUrls'] ?? [if (data['videoUrl'] != null) data['videoUrl']],
      ),
      link: data['link'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'images': images,
      'videoUrls': videoUrls,
      'link': link,
    };
  }
}
