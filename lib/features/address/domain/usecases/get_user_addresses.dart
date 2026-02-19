import 'package:car_washing_services/features/address/domain/entities/address.dart';
import 'package:car_washing_services/features/address/domain/repositories/address_repository.dart';

class GetUserAddresses {
  final AddressRepository repository;

  GetUserAddresses(this.repository);

  Future<List<Address>> call(String userId) async {
    return await repository.getUserAddresses(userId);
  }
}
