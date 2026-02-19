import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';
import 'package:car_washing_services/features/services/presentation/widgets/service_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class PopularServicesSection extends StatefulWidget {
  const PopularServicesSection({super.key});

  @override
  State<PopularServicesSection> createState() => _PopularServicesSectionState();
}

class _PopularServicesSectionState extends State<PopularServicesSection> {
  final _serviceController = sl<ServiceController>();

  @override
  void initState() {
    super.initState();
    _serviceController.loadPopularServices(limit: 5);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _serviceController,
      builder: (context, _) {
        if (_serviceController.isLoading) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: List.generate(
                3,
                (index) => const Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: ShimmerServiceCard(),
                ),
              ),
            ),
          );
        }

        if (_serviceController.error != null) {
          return const SizedBox.shrink();
        }

        final services = _serviceController.popularServices;

        if (services.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: services
                .map(
                  (service) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: ServiceCard(
                      service: service,
                      onTap: () {
                        context.push('/service/${service.id}');
                      },
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
