import 'package:car_washing_services/features/address/domain/entities/address.dart';

abstract class AddressRepository {
  Future<void> addAddress(Address address);
  Future<void> updateAddress(Address address);
  Future<void> deleteAddress(String addressId, String userId);
  Future<List<Address>> getUserAddresses(String userId);
}
