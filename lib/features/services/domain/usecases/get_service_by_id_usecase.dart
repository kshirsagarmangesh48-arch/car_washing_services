import '../repositories/service_repository.dart';
import '../entities/service.dart';

class GetServiceByIdUseCase {
  final ServiceRepository repository;

  GetServiceByIdUseCase(this.repository);

  Future<Service?> call(String id) {
    return repository.getServiceById(id);
  }
}
