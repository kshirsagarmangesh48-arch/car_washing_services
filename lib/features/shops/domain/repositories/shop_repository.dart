import 'package:car_washing_services/features/shops/domain/entities/shop.dart';

abstract class ShopRepository {
  Future<List<Shop>> getShops({String? query, String? type});
  Future<Shop?> getShopById(String id);
  Future<void> createShop(Shop shop);
}
