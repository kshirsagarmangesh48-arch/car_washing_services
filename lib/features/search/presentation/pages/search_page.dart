import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/shops/presentation/controllers/shop_controller.dart';
import 'package:car_washing_services/features/shops/presentation/widgets/shop_card.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';
import 'package:car_washing_services/features/services/presentation/widgets/service_card.dart';

class SearchPage extends StatefulWidget {
  final int initialTabIndex;

  const SearchPage({super.key, this.initialTabIndex = 0});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final shopController = sl<ShopController>();
  final serviceController = sl<ServiceController>();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );

    // Auto-load shops if starting on Centers tab
    if (widget.initialTabIndex == 1 && shopController.shops.isEmpty) {
      shopController.loadShops();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_tabController.index == 0) {
        // Search Services
        // serviceController.searchServices(query); // Verify this exists
        // For now, assuming loadPopularServices acts as search or similar,
        // normally we'd implementation a specific search method.
        // If not exists, we might need to implement it.
        // Let's assume for now we just want to filter locally or call a search.
        print("Searching services: $query");
      } else {
        // Search Shops
        shopController.searchShops(query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar Area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color:
                theme.appBarTheme.backgroundColor ??
                theme.scaffoldBackgroundColor,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search for services or centers...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withOpacity(0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
              ),
            ),
          ),

          // Tab Bar
          TabBar(
            controller: _tabController,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            indicatorColor: theme.colorScheme.primary,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: const [
              Tab(text: 'Services'),
              Tab(text: 'Centers'),
            ],
            onTap: (index) {
              if (_searchController.text.isNotEmpty) {
                _onSearchChanged(_searchController.text);
              }
              if (index == 1 &&
                  shopController.shops.isEmpty &&
                  !shopController.isLoading) {
                shopController.loadShops();
              }
            },
          ),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Services Tab
                ListenableBuilder(
                  listenable: serviceController,
                  builder: (context, _) {
                    if (serviceController.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final services = serviceController.popularServices;
                    // Note: Implementation of actual search filtering for services might be needed
                    // if serviceController.popularServices doesn't support search query.

                    if (services.isEmpty) {
                      return _buildEmptyState('No services found');
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: services.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final service = services[index];
                        return ServiceCard(
                          service: service,
                          onTap: () {
                            context.push('/service/${service.id}');
                          },
                        );
                      },
                    );
                  },
                ),

                // Shops Tab
                ListenableBuilder(
                  listenable: shopController,
                  builder: (context, _) {
                    if (shopController.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final displayShops = _searchController.text.isEmpty
                        ? shopController.shops
                        : shopController.searchResults;

                    if (displayShops.isEmpty) {
                      if (_searchController.text.isNotEmpty) {
                        return _buildEmptyState(
                          'No centers found matching "${_searchController.text}"',
                        );
                      }
                      // If no search text and no shops loaded, try loading.
                      if (shopController.shops.isEmpty &&
                          !shopController.isLoading) {
                        // Using Future.microtask to avoid build phase errors
                        Future.microtask(() => shopController.loadShops());
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _buildEmptyState('No centers available');
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayShops.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final shop = displayShops[index];
                        return ShopCard(
                          shop: shop,
                          onTap: () {
                            context.push('/shop-details', extra: shop);
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Theme.of(context).disabledColor,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Theme.of(context).disabledColor),
          ),
        ],
      ),
    );
  }
}
