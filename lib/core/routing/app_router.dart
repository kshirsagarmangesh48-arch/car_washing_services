import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/intro_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/category_details_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/home/presentation/pages/all_categories_page.dart';
import '../../features/services/presentation/pages/service_details_page.dart';
import '../../features/home/presentation/pages/all_videos_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/home/presentation/pages/main_wrapper_page.dart';
import '../../features/cars/presentation/pages/manage_cars_page.dart';
import '../../features/address/presentation/pages/my_addresses_page.dart';
import '../../features/address/presentation/pages/add_edit_address_page.dart';
import '../../features/address/domain/entities/address.dart';

import '../../features/services/presentation/pages/all_services_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/address/presentation/pages/select_address_page.dart';

import '../../features/history/presentation/controllers/history_controller.dart';
import 'package:get/get.dart';
import '../di/injection_container.dart';

import '../../features/enquiries/presentation/pages/enquiry_details_page.dart';
import '../../features/enquiries/domain/entities/enquiry.dart';
import '../../features/shops/presentation/pages/shop_details_page.dart';
import '../../features/bookings/presentation/pages/booking_page.dart';
import '../../features/shops/domain/entities/shop.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'go_router_refresh_stream.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/intro',
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    redirect: (context, state) async {
      final prefs = await SharedPreferences.getInstance();
      final bool showIntro = prefs.getBool('showIntro') ?? true;
      final user = FirebaseAuth.instance.currentUser;
      final isLoggedIn = user != null;
      final isEmailVerified = user?.emailVerified ?? false;

      final isIntro = state.uri.toString() == '/intro';
      final isLogin = state.uri.toString() == '/login';
      final isSignup = state.uri.toString() == '/signup';
      final isVerifyEmail = state.uri.toString() == '/verify-email';
      final isForgotPassword = state.uri.toString() == '/forgot-password';

      final isAuthRoute = isLogin || isSignup || isIntro || isForgotPassword;

      if (!isLoggedIn) {
        if (isIntro && !showIntro) return '/login';
        if (!isAuthRoute) return '/login';
        return null;
      }

      if (isLoggedIn) {
        if (!isEmailVerified) {
          if (isVerifyEmail) return null;
          return '/verify-email';
        }

        if (isAuthRoute || isVerifyEmail) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/intro', builder: (context, state) => const IntroPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailPage(),
      ),

      // SHELL ROUTE
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainWrapperPage(navigationShell: navigationShell);
        },
        branches: [
          // BRANCH 1: HOME
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // BRANCH 2: SEARCH
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) {
                  final initialIndex = state.extra is int
                      ? state.extra as int
                      : 0;
                  return SearchPage(initialTabIndex: initialIndex);
                },
              ),
            ],
          ),
          // BRANCH 3: HISTORY
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) {
                  Get.put(sl<HistoryController>());
                  return const HistoryPage();
                },
              ),
            ],
          ),
          // BRANCH 4: VIDEOS
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/all-videos',
                builder: (context, state) => const AllVideosPage(),
              ),
            ],
          ),
          // BRANCH 5: SETTINGS
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),

      // DETAILS ROUTES (Pushed over bottom nav)
      GoRoute(
        path: '/all-categories',
        builder: (context, state) => const AllCategoriesPage(),
      ),
      GoRoute(
        path: '/category/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CategoryDetailsPage(categoryId: id);
        },
      ),
      GoRoute(
        path: '/service/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ServiceDetailsPage(serviceId: id);
        },
      ),
      GoRoute(
        path: '/manage-cars',
        builder: (context, state) => const ManageCarsPage(),
      ),
      GoRoute(
        path: '/manage-addresses',
        builder: (context, state) => const MyAddressesPage(),
      ),
      GoRoute(
        path: '/add-address',
        builder: (context, state) => const AddEditAddressPage(),
      ),
      GoRoute(
        path: '/edit-address',
        builder: (context, state) {
          final address = state.extra as Address;
          return AddEditAddressPage(address: address);
        },
      ),
      GoRoute(
        path: '/select-address',
        builder: (context, state) => const SelectAddressPage(),
      ),
      GoRoute(
        path: '/all-services',
        builder: (context, state) => const AllServicesPage(),
      ),
      GoRoute(
        path: '/enquiry-details',
        builder: (context, state) {
          final enquiry = state.extra as Enquiry;
          return EnquiryDetailsPage(enquiry: enquiry);
        },
      ),

      GoRoute(
        path: '/shop-details',
        builder: (context, state) {
          final shop = state.extra as Shop;
          return ShopDetailsPage(shop: shop);
        },
      ),
      GoRoute(
        path: '/book-shop-visit',
        builder: (context, state) {
          final shop = state.extra as Shop;
          return BookingPage(shop: shop);
        },
      ),
    ],
  );
}
