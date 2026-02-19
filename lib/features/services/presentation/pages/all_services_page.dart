import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../services/presentation/widgets/service_card.dart';
import '../controllers/service_controller.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/di/injection_container.dart';

class AllServicesPage extends StatefulWidget {
  const AllServicesPage({super.key});

  @override
  State<AllServicesPage> createState() => _AllServicesPageState();
}

class _AllServicesPageState extends State<AllServicesPage> {
  final ScrollController _scrollController = ScrollController();
  late ServiceController _serviceController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _serviceController = sl<ServiceController>();
    // Reset search query
    _serviceController.searchServices('');
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      _serviceController.loadMorePopularServices();
    }
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _serviceController.searchServices(_searchController.text);
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _serviceController.searchServices('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () => context.pop(),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search services...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              )
            : Text(
                'All Services',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _serviceController,
        builder: (context, child) {
          if (_serviceController.isLoading &&
              _serviceController.popularServices.isEmpty) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, __) => const ShimmerServiceCard(),
            );
          }

          if (_serviceController.error != null &&
              _serviceController.popularServices.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${_serviceController.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _serviceController.searchServices(
                      _searchController.text,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final services = _serviceController.popularServices;

          if (services.isEmpty) {
            return Center(
              child: Text(
                _searchController.text.isNotEmpty
                    ? 'No services found matching "${_searchController.text}"'
                    : 'No services found',
              ),
            );
          }

          return ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount:
                services.length +
                (_serviceController.isLastPagePopular ? 0 : 1),
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              if (index < services.length) {
                final service = services[index];
                return ServiceCard(
                  service: service,
                  onTap: () => context.push('/service/${service.id}'),
                );
              } else {
                return const ShimmerServiceCard();
              }
            },
          );
        },
      ),
    );
  }
}
