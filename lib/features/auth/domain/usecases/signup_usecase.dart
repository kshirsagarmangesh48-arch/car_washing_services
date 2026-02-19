import '../repositories/auth_repository.dart';
import '../entities/app_user.dart';

class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  Future<AppUser> call({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required double latitude,
    required double longitude,
    required String phoneNumber,
    required String address,
    required String pincode,
  }) {
    return repository.signUp(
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
}
