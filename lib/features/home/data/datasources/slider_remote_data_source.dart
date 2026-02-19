import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/slider_banner_model.dart';
import '../../domain/entities/slider_banner.dart';

abstract class SliderRemoteDataSource {
  Future<List<SliderBanner>> getSliders();
}

class SliderRemoteDataSourceImpl implements SliderRemoteDataSource {
  final FirebaseFirestore firestore;

  SliderRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<SliderBanner>> getSliders() async {
    final snapshot = await firestore.collection('sliders').get();
    return snapshot.docs
        .map((doc) => SliderBannerModel.fromSnapshot(doc))
        .toList();
  }
}
