import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';

class GetShopsUseCase {
  final ShopRepository repository;

  GetShopsUseCase(this.repository);

  Future<List<Shop>> call({String? query, String? type}) async {
    return await repository.getShops(query: query, type: type);
  }
}
