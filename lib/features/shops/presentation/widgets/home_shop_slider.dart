import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import '../controllers/shop_controller.dart';
import 'shop_card.dart';

class HomeShopSlider extends StatefulWidget {
  const HomeShopSlider({super.key});

  @override
  State<HomeShopSlider> createState() => _HomeShopSliderState();
}

class _HomeShopSliderState extends State<HomeShopSlider> {
  final shopController = sl<ShopController>();

  @override
  void initState() {
    super.initState();
    // Load shops if not already loaded or if you want fresh data
    shopController.loadShops();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shopController,
      builder: (context, _) {
        if (shopController.isLoading) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (shopController.shops.isEmpty) {
          return const SizedBox.shrink(); // Hide if no shops
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nearby Centers',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context.go(
                        '/search',
                        extra: 1,
                      ); // Navigate to Search with Centers tab (index 1)
                    },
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
            const SizedBox(height: 16),
            SizedBox(
              height: 245,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: shopController.shops.length,
                itemBuilder: (context, index) {
                  final shop = shopController.shops[index];
                  return ShopCard(
                    shop: shop,
                    onTap: () {
                      // Navigate to details (to be implemented)
                      context.push('/shop-details', extra: shop);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
