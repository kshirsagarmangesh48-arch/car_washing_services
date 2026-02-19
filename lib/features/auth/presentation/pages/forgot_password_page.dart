import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:car_washing_services/core/theme/app_colors.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/core/utils/validation_utils.dart';
import '../controllers/auth_controller.dart';
import '../widgets/custom_text_field.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();
  final authController = sl<AuthController>();
  bool _isEmailValid = true;

  @override
  void initState() {
    super.initState();
    emailController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    final email = emailController.text;
    if (email.isNotEmpty) {
      _isEmailValid = ValidationUtils.isValidEmail(email);
    } else {
      _isEmailValid = true;
    }
    setState(() {});
  }

  bool get _canSubmit {
    return emailController.text.isNotEmpty && _isEmailValid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: AppColors.background, // Handled by theme
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Forgot Password?',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    // color: AppColors.textPrimary, // Handled by theme
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your email address and we will send you a link to reset your password.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 48),
                CustomTextField(
                  label: 'Email',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _isEmailValid
                      ? null
                      : 'Please enter a valid email address',
                ),
                const SizedBox(height: 40),
                Obx(
                  () => ElevatedButton(
                    onPressed: (authController.isLoading.value || !_canSubmit)
                        ? null
                        : () => authController.sendPasswordResetEmail(
                            emailController.text,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      elevation: 4,
                      shadowColor: Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha(77),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: authController.isLoading.value
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.onPrimary,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Send Reset Link',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
