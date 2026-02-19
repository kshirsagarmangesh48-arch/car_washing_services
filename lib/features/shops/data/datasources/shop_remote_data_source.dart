import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shop_model.dart';
import '../../domain/entities/shop.dart';

class ShopRemoteDataSource {
  final FirebaseFirestore firestore;

  ShopRemoteDataSource(this.firestore);

  Future<List<ShopModel>> getShops({String? query, String? type}) async {
    Query queryRef = firestore.collection('shops');

    if (type != null && type.isNotEmpty) {
      queryRef = queryRef.where('type', isEqualTo: type);
    }

    // Note: Firestore doesn't support native text search.
    // We'll filter by query on the client side for this demo or simple startsWith if needed.

    final snapshot = await queryRef.get();

    var shops = snapshot.docs
        .map((doc) => ShopModel.fromSnapshot(doc))
        .toList();

    if (query != null && query.isNotEmpty) {
      final lowercaseQuery = query.toLowerCase();
      shops = shops.where((shop) {
        return shop.name.toLowerCase().contains(lowercaseQuery) ||
            shop.address.toLowerCase().contains(lowercaseQuery);
      }).toList();
    }

    return shops;
  }

  Future<ShopModel?> getShopById(String id) async {
    final doc = await firestore.collection('shops').doc(id).get();
    if (doc.exists) {
      return ShopModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> createShop(ShopModel shop) async {
    await firestore.collection('shops').doc(shop.id).set(shop.toDocument());
  }
}
