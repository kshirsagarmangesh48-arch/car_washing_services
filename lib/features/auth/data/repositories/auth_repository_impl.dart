import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AppUser> login(String email, String password) =>
      remoteDataSource.login(email, password);

  @override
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
  }) async {
    return remoteDataSource.signUp(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      latitude: latitude,
      longitude: longitude,
      phoneNumber: phoneNumber,
      address: address,
      pincode: pincode,
    );
  }

  @override
  Future<void> logout() => remoteDataSource.logout();

  @override
  Future<void> sendEmailVerification() =>
      remoteDataSource.sendEmailVerification();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      remoteDataSource.sendPasswordResetEmail(email);

  @override
  bool isEmailVerified() => remoteDataSource.isEmailVerified();

  @override
  Stream<AppUser?> get user => remoteDataSource.userStream;
}
