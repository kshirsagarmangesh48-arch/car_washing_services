import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_washing_services/l10n/app_localizations.dart';
import '../controllers/history_controller.dart';
import 'package:intl/intl.dart';
import 'package:car_washing_services/features/enquiries/presentation/controllers/enquiry_controller.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';
import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';
import 'package:car_washing_services/features/cars/presentation/controllers/car_controller.dart';
import 'package:go_router/go_router.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final historyController = Get.find<HistoryController>();
  final enquiryController = sl<EnquiryController>(); // Use DI
  final authController = sl<AuthController>();
  final serviceController = sl<ServiceController>();
  final carController = sl<CarController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  void _loadData() {
    final userId = authController.currentUser?.uid;
    if (userId != null) {
      enquiryController.fetchEnquiries(userId);
      carController.fetchUserCars(userId);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.service_history),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Bookings'),
            Tab(text: 'Enquiries'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookingsTab(context, l10n),
          _buildEnquiriesTab(context),
        ],
      ),
    );
  }

  Widget _buildBookingsTab(BuildContext context, AppLocalizations l10n) {
    return Obx(() {
      if (historyController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (historyController.historyList.isEmpty) {
        return _buildEmptyState(context, l10n.no_history_found);
      }

      return ListView.builder(
        itemCount: historyController.historyList.length,
        itemBuilder: (context, index) {
          final item = historyController.historyList[index];
          return Card(
            color: Theme.of(context).cardColor,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(
                item.serviceName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('MMM dd, yyyy').format(item.date),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    item.providerName,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${item.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  _buildStatusChip(context, item.status),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildEnquiriesTab(BuildContext context) {
    return ListenableBuilder(
      listenable: enquiryController,
      builder: (context, _) {
        if (enquiryController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (enquiryController.enquiries.isEmpty) {
          return _buildEmptyState(context, 'No enquiries found');
        }

        return ListView.builder(
          itemCount: enquiryController.enquiries.length,
          itemBuilder: (context, index) {
            final enquiry = enquiryController.enquiries[index];
            return _buildEnquiryCard(context, enquiry);
          },
        );
      },
    );
  }

  Widget _buildEnquiryCard(BuildContext context, Enquiry enquiry) {
    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          context.push('/enquiry-details', extra: enquiry);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Enquiry #${enquiry.id.substring(0, 8)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        ListenableBuilder(
                          listenable: carController,
                          builder: (context, _) {
                            final car = carController.cars.firstWhereOrNull(
                              (c) => c.id == enquiry.carId,
                            );
                            if (car == null) return const SizedBox.shrink();
                            return Row(
                              children: [
                                Icon(
                                  Icons.directions_car,
                                  size: 14,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  car.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(context, enquiry.status),
                ],
              ),
              const SizedBox(height: 8),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (enquiry.isRecurring)
                    Text(
                      'Recurring: ${enquiry.timeSlot ?? "N/A"}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontSize: 12,
                      ),
                    )
                  else
                    Text(
                      'One-time Service',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontSize: 12,
                      ),
                    ),
                  Text(
                    '₹${enquiry.totalPrice.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'completed':
      case 'accepted':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'cancelled':
      case 'rejected':
        color = Theme.of(context).colorScheme.error;
        break;
      default:
        color = Theme.of(context).colorScheme.outline;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(26), // 0.1 * 255 ~ 26
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
