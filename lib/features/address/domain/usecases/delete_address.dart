import 'package:car_washing_services/features/address/domain/repositories/address_repository.dart';

class DeleteAddress {
  final AddressRepository repository;

  DeleteAddress(this.repository);

  Future<void> call(String addressId, String userId) async {
    return await repository.deleteAddress(addressId, userId);
  }
}
