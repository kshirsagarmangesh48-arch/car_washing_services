import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/shop_remote_data_source.dart';
import '../models/shop_model.dart';

class ShopRepositoryImpl implements ShopRepository {
  final ShopRemoteDataSource remoteDataSource;

  ShopRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Shop>> getShops({String? query, String? type}) async {
    return await remoteDataSource.getShops(query: query, type: type);
  }

  @override
  Future<Shop?> getShopById(String id) async {
    return await remoteDataSource.getShopById(id);
  }

  @override
  Future<void> createShop(Shop shop) async {
    final shopModel = ShopModel(
      id: shop.id,
      name: shop.name,
      type: shop.type,
      address: shop.address,
      latitude: shop.latitude,
      longitude: shop.longitude,
      imageUrl: shop.imageUrl,
      rating: shop.rating,
      contactNumber: shop.contactNumber,
      isOpen: shop.isOpen,
    );
    await remoteDataSource.createShop(shopModel);
  }
}
