import '../entities/slider_banner.dart';
import '../repositories/slider_repository.dart';

class GetSlidersUseCase {
  final SliderRepository repository;

  GetSlidersUseCase(this.repository);

  Future<List<SliderBanner>> call() async {
    return await repository.getSliders();
  }
}
