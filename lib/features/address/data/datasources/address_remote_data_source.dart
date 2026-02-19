import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:car_washing_services/features/address/data/models/address_model.dart';

abstract class AddressRemoteDataSource {
  Future<void> addAddress(AddressModel address);
  Future<void> updateAddress(AddressModel address);
  Future<void> deleteAddress(String addressId, String userId);
  Future<List<AddressModel>> getUserAddresses(String userId);
}

class AddressRemoteDataSourceImpl implements AddressRemoteDataSource {
  final FirebaseFirestore firestore;

  AddressRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> addAddress(AddressModel address) async {
    final collection = firestore
        .collection('users')
        .doc(address.userId)
        .collection('addresses');

    if (address.isDefault) {
      // If setting as default, update other addresses to be non-default
      final batch = firestore.batch();
      final snapshots = await collection
          .where('isDefault', isEqualTo: true)
          .get();
      for (var doc in snapshots.docs) {
        batch.update(doc.reference, {'isDefault': false});
      }
      final newDoc = collection.doc(); // Generate ID
      batch.set(newDoc, address.toDocument());
      await batch.commit();
    } else {
      await collection.add(address.toDocument());
    }
  }

  @override
  Future<void> updateAddress(AddressModel address) async {
    final docRef = firestore
        .collection('users')
        .doc(address.userId)
        .collection('addresses')
        .doc(address.id);

    if (address.isDefault) {
      final batch = firestore.batch();
      final collection = firestore
          .collection('users')
          .doc(address.userId)
          .collection('addresses');
      final snapshots = await collection
          .where('isDefault', isEqualTo: true)
          .get();
      for (var doc in snapshots.docs) {
        if (doc.id != address.id) {
          batch.update(doc.reference, {'isDefault': false});
        }
      }
      batch.update(docRef, address.toDocument());
      await batch.commit();
    } else {
      await docRef.update(address.toDocument());
    }
  }

  @override
  Future<void> deleteAddress(String addressId, String userId) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }

  @override
  Future<List<AddressModel>> getUserAddresses(String userId) async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .get();

    return snapshot.docs.map((doc) => AddressModel.fromSnapshot(doc)).toList();
  }
}
