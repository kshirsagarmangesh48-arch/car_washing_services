import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// import 'package:car_washing_services/core/theme/app_colors.dart';

import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';
import 'package:car_washing_services/features/cars/presentation/controllers/car_controller.dart';
import 'package:car_washing_services/features/cars/presentation/widgets/add_car_sheet.dart';
import 'package:car_washing_services/features/home/presentation/widgets/home_app_bar.dart';
import 'package:car_washing_services/features/home/presentation/widgets/promo_banner.dart';
// import 'package:car_washing_services/features/home/presentation/widgets/category_section.dart';
import 'package:car_washing_services/features/home/presentation/widgets/home_category_grid.dart';
import '../widgets/popular_services_section.dart';

import 'package:car_washing_services/features/home/presentation/widgets/youtube_video_section.dart';
import 'package:car_washing_services/features/shops/presentation/widgets/home_shop_slider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final authController = sl<AuthController>();
  final carController = sl<CarController>();

  @override
  void initState() {
    super.initState();
    _checkAndShowAddCarSheet();
  }

  Future<void> _checkAndShowAddCarSheet() async {
    final user = authController.currentUser;
    if (user != null) {
      await carController.fetchUserCars(user.uid);
      if (!carController.hasCars &&
          !carController.hasSkippedAddCar &&
          mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const AddCarSheet(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: AppColors.background, // Removed to use Theme
      appBar: const HomeAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PromoBanner(),
              const SizedBox(height: 16),
              const HomeCategoryGrid(),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Most Popular Services',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/all-services'),
                      child: Row(
                        children: [
                          Text(
                            'View All',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const PopularServicesSection(),
              const SizedBox(height: 32),
              const HomeShopSlider(),
              const SizedBox(height: 32),
              const YoutubeVideoSection(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
