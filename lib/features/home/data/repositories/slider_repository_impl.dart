import '../../domain/entities/slider_banner.dart';
import '../../domain/repositories/slider_repository.dart';
import '../datasources/slider_remote_data_source.dart';

class SliderRepositoryImpl implements SliderRepository {
  final SliderRemoteDataSource remoteDataSource;

  SliderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<SliderBanner>> getSliders() async {
    return await remoteDataSource.getSliders();
  }
}
