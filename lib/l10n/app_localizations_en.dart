// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgot_password => 'Forgot Password?';

  @override
  String get dont_have_account => 'Don\'t have an account? ';

  @override
  String get already_have_account => 'Already have an account? ';

  @override
  String get welcome_back => 'Welcome Back';

  @override
  String get create_account => 'Create Account';

  @override
  String get home => 'Home';

  @override
  String get car_care => 'Car Care Services';

  @override
  String get service_history => 'Service History';

  @override
  String get no_history_found => 'No service history found.';

  @override
  String get welcome_to_car_care => 'Welcome to Car Care Services';
}
