import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../features/shops/domain/entities/shop.dart';

class DummyDataGenerator {
  static const double sataraLat = 17.6805;
  static const double sataraLng = 74.0183;
  static final Random _random = Random();
  static const Uuid _uuid = Uuid();

  static List<Shop> generateShops() {
    List<Shop> shops = [];

    // 10 Washing Centers
    for (int i = 0; i < 10; i++) {
      shops.add(
        _createShop(
          'Washing Center ${i + 1}',
          'washing',
          ['Kodoli', 'Sadar Bazar', 'Powai Naka', 'Karanje', 'Godoli'][_random
              .nextInt(5)],
        ),
      );
    }

    // 10 Car Repair Shops
    for (int i = 0; i < 10; i++) {
      shops.add(
        _createShop(
          'Car Repair & Garage ${i + 1}',
          'repair',
          [
            'MIDC',
            'Sangmnagar',
            'Shahupuri',
            'Ajinkyatara Road',
            'Rajwada',
          ][_random.nextInt(5)],
        ),
      );
    }

    // 10 Puncture Shops
    for (int i = 0; i < 10; i++) {
      shops.add(
        _createShop(
          'Puncture & Tyre Works ${i + 1}',
          'puncture',
          [
            'Pune-Bangalore Highway',
            'Wadhe Phata',
            'Bombay Restaurant',
            'Civil Hospital Area',
            'Market Yard',
          ][_random.nextInt(5)],
        ),
      );
    }

    return shops;
  }

  static Shop _createShop(String name, String type, String locality) {
    // Generate random location within ~5km of Satara
    double latOffset = (_random.nextDouble() - 0.5) * 0.05; // +/- ~2.5km
    double lngOffset = (_random.nextDouble() - 0.5) * 0.05;

    return Shop(
      id: _uuid.v4(),
      name: '$name - $locality',
      type: type,
      latitude: sataraLat + latOffset,
      longitude: sataraLng + lngOffset,
      address: '$locality, Satara, Maharashtra',
      imageUrl: _getImageUrl(type),
      rating: 3.5 + _random.nextDouble() * 1.5, // 3.5 to 5.0
      contactNumber: '98${_random.nextInt(90000000) + 10000000}',
      isOpen: _random.nextBool(),
    );
  }

  static String _getImageUrl(String type) {
    switch (type) {
      case 'washing':
        return 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60';
      case 'repair':
        return 'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60';
      case 'puncture':
        return 'https://images.unsplash.com/photo-1578844251758-2f71da645217?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60';
      default:
        return 'https://via.placeholder.com/150';
    }
  }
}
