import '../../domain/entities/service_history_entity.dart';
import '../../domain/repositories/service_history_repository.dart';
import '../datasources/history_remote_data_source.dart';

class ServiceHistoryRepositoryImpl implements ServiceHistoryRepository {
  final HistoryRemoteDataSource remoteDataSource;

  ServiceHistoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<ServiceHistoryEntity>> getServiceHistory(String userId) async {
    return await remoteDataSource.getServiceHistory(userId);
  }
}
