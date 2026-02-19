import '../entities/service_history_entity.dart';

abstract class ServiceHistoryRepository {
  Future<List<ServiceHistoryEntity>> getServiceHistory(String userId);
}
