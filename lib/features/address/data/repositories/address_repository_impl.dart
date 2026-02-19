import 'package:car_washing_services/features/address/data/datasources/address_remote_data_source.dart';
import 'package:car_washing_services/features/address/data/models/address_model.dart';
import 'package:car_washing_services/features/address/domain/entities/address.dart';
import 'package:car_washing_services/features/address/domain/repositories/address_repository.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDataSource remoteDataSource;

  AddressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> addAddress(Address address) async {
    await remoteDataSource.addAddress(AddressModel.fromEntity(address));
  }

  @override
  Future<void> updateAddress(Address address) async {
    await remoteDataSource.updateAddress(AddressModel.fromEntity(address));
  }

  @override
  Future<void> deleteAddress(String addressId, String userId) async {
    await remoteDataSource.deleteAddress(addressId, userId);
  }

  @override
  Future<List<Address>> getUserAddresses(String userId) async {
    return await remoteDataSource.getUserAddresses(userId);
  }
}
