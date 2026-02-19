import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

abstract class FirebaseAuthDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required double latitude,
    required double longitude,
    required String phoneNumber,
    required String address,
    required String pincode,
  });
  Future<void> logout();
  Future<void> sendEmailVerification();
  Future<void> sendPasswordResetEmail(String email);
  bool isEmailVerified();
  Stream<UserModel?> get userStream;
  User? get currentUser;
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  FirebaseAuthDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  Future<UserModel> login(String email, String password) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final userDoc = await firestore
        .collection('users')
        .doc(credential.user!.uid)
        .get();
    return UserModel.fromFirebase(userDoc.data() ?? {}, credential.user!.uid);
  }

  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required double latitude,
    required double longitude,
    required String phoneNumber,
    required String address,
    required String pincode,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final userModel = UserModel(
      uid: credential.user!.uid,
      email: email,
      displayName: '$firstName $lastName',
      latitude: latitude,
      longitude: longitude,
      phoneNumber: phoneNumber,
      address: address,
      pincode: pincode,
      role: 'customer',
    );
    await firestore
        .collection('users')
        .doc(credential.user!.uid)
        .set(userModel.toJson());
    return userModel;
  }

  @override
  Future<void> logout() => firebaseAuth.signOut();

  @override
  Future<void> sendEmailVerification() async {
    final user = firebaseAuth.currentUser;
    debugPrint('Attempting to send verification email to: ${user?.email}');

    if (user == null) {
      debugPrint('Error: No user found when trying to send email.');
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No user signed in.',
      );
    }

    if (!user.emailVerified) {
      debugPrint('User is not verified, sending email now...');
      await user.sendEmailVerification();
      debugPrint('Verification email sent successfully from client side.');
    } else {
      debugPrint('User is already verified, skipping email.');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  bool isEmailVerified() {
    firebaseAuth.currentUser?.reload();
    return firebaseAuth.currentUser?.emailVerified ?? false;
  }

  @override
  Stream<UserModel?> get userStream =>
      firebaseAuth.authStateChanges().map((user) {
        if (user == null) return null;
        return UserModel(
          uid: user.uid,
          email: user.email!,
          phoneNumber:
              '', // Default empty as authStateChanges doesn't provide phone
          role: 'customer',
        );
      });

  @override
  User? get currentUser => firebaseAuth.currentUser;
}
