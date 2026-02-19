import '../repositories/service_history_repository.dart';
import '../entities/service_history_entity.dart';

class GetServiceHistoryUseCase {
  final ServiceHistoryRepository repository;

  GetServiceHistoryUseCase(this.repository);

  Future<List<ServiceHistoryEntity>> call(String userId) {
    return repository.getServiceHistory(userId);
  }
}
