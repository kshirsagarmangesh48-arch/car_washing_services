import 'package:get/get.dart';
import 'package:car_washing_services/core/utils/snackbar_service.dart';
import 'package:car_washing_services/core/utils/auth_error_handler.dart';
import '../../../../core/routing/app_router.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/usecases/send_email_verification_usecase.dart';
import '../../domain/usecases/send_password_reset_email_usecase.dart';
import '../../domain/usecases/check_email_verification_usecase.dart';

import '../../domain/usecases/logout_usecase.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../../../../features/cars/domain/usecases/get_user_cars_usecase.dart';
import '../../../../features/cars/presentation/controllers/car_controller.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  final SendPasswordResetEmailUseCase sendPasswordResetEmailUseCase;
  final CheckEmailVerificationUseCase checkEmailVerificationUseCase;
  final LogoutUseCase logoutUseCase;
  final GetUserCarsUseCase getUserCarsUseCase;
  final CarController carController;
  final SnackBarService snackBarService;

  AuthController({
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.sendEmailVerificationUseCase,
    required this.sendPasswordResetEmailUseCase,
    required this.checkEmailVerificationUseCase,
    required this.logoutUseCase,
    required this.getUserCarsUseCase,
    required this.carController,
    required this.snackBarService,
  });

  User? get currentUser => FirebaseAuth.instance.currentUser;

  final RxBool isLoading = false.obs;

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await loginUseCase(email, password);
      if (checkEmailVerificationUseCase()) {
        await _checkCarsAndNavigate();
      } else {
        AppRouter.router.go('/verify-email');
      }
    } catch (e) {
      snackBarService.showError(AuthErrorHandler.getErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signUp({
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
    try {
      isLoading.value = true;
      await signUpUseCase(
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
      await sendEmailVerificationUseCase();
      AppRouter.router.go('/verify-email');
    } catch (e) {
      snackBarService.showError(AuthErrorHandler.getErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendVerificationEmail() async {
    try {
      isLoading.value = true;
      await sendEmailVerificationUseCase();
      snackBarService.showSuccess(
        'Verification email sent! Please check your spam folder.',
      );
    } catch (e) {
      snackBarService.showError(AuthErrorHandler.getErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkVerificationStatus() async {
    if (checkEmailVerificationUseCase()) {
      await _checkCarsAndNavigate();
    } else {
      snackBarService.showWarning('Please verify your email first.');
    }
  }

  Future<void> _checkCarsAndNavigate() async {
    AppRouter.router.go('/home');
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      isLoading.value = true;
      await sendPasswordResetEmailUseCase(email);
      snackBarService.showSuccess('Password reset email sent!');
      AppRouter.router.pop();
    } catch (e) {
      snackBarService.showError(AuthErrorHandler.getErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await logoutUseCase();
      carController.reset();
      AppRouter.router.go('/login');
    } catch (e) {
      snackBarService.showError(AuthErrorHandler.getErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }
}
