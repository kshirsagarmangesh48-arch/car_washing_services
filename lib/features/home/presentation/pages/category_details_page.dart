import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/home/presentation/controllers/category_controller.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';
import 'package:car_washing_services/features/services/presentation/widgets/service_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/theme/app_colors.dart';

class CategoryDetailsPage extends StatefulWidget {
  final String categoryId;

  const CategoryDetailsPage({super.key, required this.categoryId});

  @override
  State<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends State<CategoryDetailsPage> {
  final _categoryController = sl<CategoryController>();
  final _serviceController = sl<ServiceController>();

  @override
  void initState() {
    super.initState();
    _categoryController.loadCategoryById(widget.categoryId);
    _serviceController.loadServicesByCategory(widget.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: _categoryController,
          builder: (context, _) {
            final category = _categoryController.selectedCategory;
            return Text(
              category?.title ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            );
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {
              // Share logic placeholder
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([_categoryController, _serviceController]),
        builder: (context, _) {
          if (_categoryController.isDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_categoryController.detailError != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${_categoryController.detailError}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _categoryController.loadCategoryById(widget.categoryId);
                      _serviceController.loadServicesByCategory(
                        widget.categoryId,
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final category = _categoryController.selectedCategory;

          if (category == null) {
            return const Center(child: Text('Category not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: DecorationImage(
                      image: NetworkImage(
                        category.images.isNotEmpty
                            ? category.images.first
                            : 'https://via.placeholder.com/400',
                      ),
                      fit: BoxFit.cover,
                      onError: (_, __) {},
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  category.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                // Description
                Text(
                  category.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                // Header for services
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available Services',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_serviceController.servicesByCategory.length} Services',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_serviceController.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_serviceController.servicesByCategory.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.0),
                      child: Text(
                        'No services available yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _serviceController.servicesByCategory.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final service =
                          _serviceController.servicesByCategory[index];
                      return ServiceCard(
                        service: service,
                        onTap: () => context.push('/service/${service.id}'),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
