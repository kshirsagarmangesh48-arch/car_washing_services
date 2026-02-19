import 'package:car_washing_services/features/address/domain/entities/address.dart';
import 'package:car_washing_services/features/address/domain/repositories/address_repository.dart';

class AddAddress {
  final AddressRepository repository;

  AddAddress(this.repository);

  Future<void> call(Address address) async {
    return await repository.addAddress(address);
  }
}
