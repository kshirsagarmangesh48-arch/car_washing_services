import '../repositories/auth_repository.dart';

class CheckEmailVerificationUseCase {
  final AuthRepository repository;

  CheckEmailVerificationUseCase(this.repository);

  bool call() => repository.isEmailVerified();
}
