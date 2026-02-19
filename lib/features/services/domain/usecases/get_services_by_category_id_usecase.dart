import '../repositories/service_repository.dart';
import '../entities/service.dart';

class GetServicesByCategoryIdUseCase {
  final ServiceRepository repository;

  GetServicesByCategoryIdUseCase(this.repository);

  Future<List<Service>> call(String categoryId) {
    return repository.getServicesByCategoryId(categoryId);
  }
}
