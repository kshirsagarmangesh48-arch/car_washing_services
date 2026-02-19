import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> login(String email, String password);
  Future<AppUser> signUp({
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
  Stream<AppUser?> get user;
}
