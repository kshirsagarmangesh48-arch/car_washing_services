import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': {
      'login': 'Login',
      'signup': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'forgot_password': 'Forgot Password?',
      'dont_have_account': "Don't have an account? ",
      'already_have_account': 'Already have an account? ',
      'welcome_back': 'Welcome Back',
      'create_account': 'Create Account',
      'home': 'Home',
      'car_care': 'Car Care Services',
      'service_history': 'Service History',
      'no_history_found': 'No service history found.',
    },
    'hi_IN': {
      'login': 'लॉगिन',
      'signup': 'साइन अप',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'forgot_password': 'पासवर्ड भूल गए?',
      'dont_have_account': 'क्या आपका खाता नहीं है? ',
      'already_have_account': 'पहले से ही खाता है? ',
      'welcome_back': 'वापस स्वागत है',
      'create_account': 'खाता बनाएं',
      'home': 'होम',
      'car_care': 'कार केयर सर्विसेज',
      'service_history': 'सेवा इतिहास',
      'no_history_found': 'कोई सेवा इतिहास नहीं मिला।',
    },
  };
}
