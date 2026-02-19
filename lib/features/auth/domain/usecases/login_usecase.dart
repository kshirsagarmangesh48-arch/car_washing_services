import '../repositories/auth_repository.dart';
import '../entities/app_user.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<AppUser> call(String email, String password) {
    return repository.login(email, password);
  }
}
