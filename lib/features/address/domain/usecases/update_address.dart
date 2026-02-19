import 'package:car_washing_services/features/address/domain/entities/address.dart';
import 'package:car_washing_services/features/address/domain/repositories/address_repository.dart';

class UpdateAddress {
  final AddressRepository repository;

  UpdateAddress(this.repository);

  Future<void> call(Address address) async {
    return await repository.updateAddress(address);
  }
}
