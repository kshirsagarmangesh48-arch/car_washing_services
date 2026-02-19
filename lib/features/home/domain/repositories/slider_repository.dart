import '../entities/slider_banner.dart';

abstract class SliderRepository {
  Future<List<SliderBanner>> getSliders();
}
