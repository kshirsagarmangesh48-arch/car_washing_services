import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/slider_banner.dart';

class SliderBannerModel extends SliderBanner {
  const SliderBannerModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.imageUrl,
    required super.link,
  });

  factory SliderBannerModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SliderBannerModel(
      id: doc.id,
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      link: data['link'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'link': link,
    };
  }
}
