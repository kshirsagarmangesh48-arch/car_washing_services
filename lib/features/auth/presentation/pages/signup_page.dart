import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_washing_services/l10n/app_localizations.dart';
// import 'package:car_washing_services/core/theme/app_colors.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/core/utils/validation_utils.dart';
import 'package:car_washing_services/core/utils/location_service.dart';
import '../controllers/auth_controller.dart';
import '../widgets/custom_text_field.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController(); // Added
  final addressController = TextEditingController();
  final pincodeController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final authController = sl<AuthController>();
  final locationService = sl<LocationService>();

  bool _isEmailValid = true;
  bool _isPhoneValid = true; // Added
  bool _isAddressValid = true;
  bool _isPincodeValid = true;
  bool _isPasswordValid = true;
  bool _passwordsMatch = true;

  @override
  void initState() {
    super.initState();
    firstNameController.addListener(_updateButtonState);
    lastNameController.addListener(_updateButtonState);
    emailController.addListener(_updateEmailValidation);
    phoneController.addListener(_updatePhoneValidation);
    addressController.addListener(_updateAddressValidation);
    pincodeController.addListener(_updatePincodeValidation);
    passwordController.addListener(_updatePasswordValidation);
    confirmPasswordController.addListener(_updatePasswordValidation);
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    pincodeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _updateEmailValidation() {
    final email = emailController.text;
    _isEmailValid = email.isEmpty || ValidationUtils.isValidEmail(email);
    _updateButtonState();
  }

  void _updatePhoneValidation() {
    final phone = phoneController.text;
    _isPhoneValid = phone.isEmpty || ValidationUtils.isValidPhoneNumber(phone);
    _updateButtonState();
  }

  void _updateAddressValidation() {
    final address = addressController.text;
    _isAddressValid = address.isEmpty || ValidationUtils.isNotEmpty(address);
    _updateButtonState();
  }

  void _updatePincodeValidation() {
    final pincode = pincodeController.text;
    _isPincodeValid =
        pincode.isEmpty || ValidationUtils.isValidPincode(pincode);
    _updateButtonState();
  }

  void _updatePasswordValidation() {
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    _isPasswordValid =
        password.isEmpty || ValidationUtils.isValidPassword(password);
    _passwordsMatch = password == confirmPassword;

    _updateButtonState();
  }

  void _updateButtonState() {
    setState(() {});
  }

  bool get _isFormValid {
    return ValidationUtils.isNotEmpty(firstNameController.text) &&
        ValidationUtils.isNotEmpty(lastNameController.text) &&
        ValidationUtils.isValidEmail(emailController.text) &&
        ValidationUtils.isValidPhoneNumber(phoneController.text) &&
        ValidationUtils.isNotEmpty(addressController.text) &&
        ValidationUtils.isValidPincode(pincodeController.text) &&
        ValidationUtils.isValidPassword(passwordController.text) &&
        passwordController.text == confirmPasswordController.text;
  }

  Future<void> _handleSignup() async {
    try {
      // Get location first (mandatory)
      final position = await locationService.getCurrentLocation();

      await authController.signUp(
        email: emailController.text,
        password: passwordController.text,
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        latitude: position.latitude,
        longitude: position.longitude,
        phoneNumber: phoneController.text,
        address: addressController.text,
        pincode: pincodeController.text,
      );
    } on LocationServiceDisabledException {
      _showLocationDialog(
        title: 'Location Services Disabled',
        message: 'Please enable location services to continue signup.',
        actionLabel: 'Enable',
        onAction: () {
          locationService.openLocationSettings();
          Navigator.pop(context);
        },
      );
    } on LocationPermissionDeniedException {
      _showLocationDialog(
        title: 'Location Permission Required',
        message:
            'We need your location to create your account. Please grant permission.',
        actionLabel: 'Grant',
        onAction: () {
          Navigator.pop(context);
          _handleSignup(); // Retry
        },
      );
    } on LocationPermissionPermanentlyDeniedException {
      _showLocationDialog(
        title: 'Permission Denied',
        message:
            'Location permission is permanently denied. Please enable it in app settings.',
        actionLabel: 'Open Settings',
        onAction: () {
          locationService.openAppSettings();
          Navigator.pop(context);
        },
      );
    } catch (e) {
      sl<AuthController>().snackBarService.showError(e.toString());
    }
  }

  void _showLocationDialog({
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.create_account,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    // color: AppColors.textPrimary, // Handled by theme
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Join us for professional car care services',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'First Name',
                        controller: firstNameController,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        label: 'Last Name',
                        controller: lastNameController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: l10n.email,
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _isEmailValid
                      ? null
                      : 'Please enter a valid email address',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Mobile Number',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  errorText: _isPhoneValid
                      ? null
                      : 'Please enter a valid 10-digit mobile number',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Complete Address',
                  controller: addressController,
                  maxLines: 2,
                  errorText: _isAddressValid ? null : 'Address cannot be empty',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Pincode',
                  controller: pincodeController,
                  keyboardType: TextInputType.number,
                  errorText: _isPincodeValid
                      ? null
                      : 'Please enter a valid 6-digit pincode',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: l10n.password,
                  controller: passwordController,
                  isPassword: true,
                  errorText: _isPasswordValid
                      ? null
                      : 'Password must be at least 6 characters',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Confirm Password',
                  controller: confirmPasswordController,
                  isPassword: true,
                  errorText: _passwordsMatch ? null : 'Passwords do not match',
                ),
                const SizedBox(height: 32),
                Obx(
                  () => ElevatedButton(
                    onPressed: (authController.isLoading.value || !_isFormValid)
                        ? null
                        : _handleSignup,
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
                        : Text(
                            l10n.signup,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        'Login',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
