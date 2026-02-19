import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/address/presentation/controllers/address_controller.dart';
import 'package:car_washing_services/features/cars/presentation/controllers/car_controller.dart';
import 'package:car_washing_services/features/enquiries/domain/entities/enquiry.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:car_washing_services/features/services/domain/entities/service.dart';
import 'package:car_washing_services/features/cars/domain/entities/car.dart';
import 'package:car_washing_services/features/address/domain/entities/address.dart';
import 'package:go_router/go_router.dart';

class EnquiryDetailsPage extends StatefulWidget {
  final Enquiry enquiry;

  const EnquiryDetailsPage({super.key, required this.enquiry});

  @override
  State<EnquiryDetailsPage> createState() => _EnquiryDetailsPageState();
}

class _EnquiryDetailsPageState extends State<EnquiryDetailsPage> {
  final _carController = sl<CarController>();
  final _serviceController = sl<ServiceController>();
  final _addressController = sl<AddressController>();

  Car? _car;
  Service? _service;
  Address? _address;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() => _isLoading = true);

    // 1. Find Car
    // Try to find in current list first
    try {
      if (_carController.cars.isEmpty) {
        await _carController.fetchUserCars(widget.enquiry.userId);
      }
      try {
        _car = _carController.cars.firstWhere(
          (c) => c.id == widget.enquiry.carId,
        );
      } catch (_) {
        debugPrint(
          'Car with ID ${widget.enquiry.carId} not found. Available cars: ${_carController.cars.map((c) => c.id).toList()}',
        );
        _car = null;
      }
    } catch (e) {
      debugPrint('Error loading car: $e');
    }

    // 2. Find Service
    try {
      _service = await _serviceController.getServiceByIdUseCase(
        widget.enquiry.serviceId,
      );
    } catch (e) {
      debugPrint('Error loading service: $e');
    }

    // 3. Find Address
    try {
      if (_addressController.addresses.isEmpty) {
        await _addressController.loadAddresses(widget.enquiry.userId);
      }
      _address = _addressController.addresses.firstWhere(
        (a) => a.id == widget.enquiry.addressId,
        orElse: () => _addressController.addresses.isNotEmpty
            ? _addressController.addresses.first
            : Address(
                id: 'unknown',
                userId: '',
                label: 'Unknown',
                street: '',
                city: '',
                state: '',
                zipCode: '',
                isDefault: false,
              ),
      );
    } catch (e) {
      debugPrint('Error loading address: $e');
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enquiry Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. CAR DETAILS (Top Priority)
                  if (_car != null) _buildCarCard(_car!),
                  const SizedBox(height: 24),

                  // 2. SERVICE DETAILS
                  if (_service != null) _buildServiceSection(_service!),
                  const SizedBox(height: 24),

                  // 3. SCHEDULE DETAILS
                  _buildScheduleSection(),
                  const SizedBox(height: 24),

                  // 4. PRICE & ADD-ONS
                  _buildPriceSection(),
                  const SizedBox(height: 24),

                  // 5. ADDRESS
                  if (_address != null) _buildAddressSection(_address!),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildCarCard(Car car) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.tertiary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          if (car.photoUrl != null)
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white.withAlpha(50),
              backgroundImage: NetworkImage(car.photoUrl!),
            )
          else
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white.withAlpha(50),
              child: const Icon(
                Icons.directions_car,
                size: 40,
                color: Colors.white,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            car.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            car.carNumber,
            style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              car.color,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSection(Service service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Service',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  service.images.isNotEmpty
                      ? service.images.first
                      : 'https://via.placeholder.com/60',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey,
                    child: const Icon(Icons.broken_image),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildStatusChip(widget.enquiry.status),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'accepted':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildScheduleSection() {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedule',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Theme.of(context).dividerColor.withAlpha(50),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (widget.enquiry.startDate != null)
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Date',
                    dateFormat.format(widget.enquiry.startDate!),
                  ),
                if (widget.enquiry.isRecurring) ...[
                  if (widget.enquiry.startDate != null)
                    const Divider(height: 24),
                  if (widget.enquiry.timeSlot != null) ...[
                    _buildInfoRow(
                      Icons.access_time,
                      'Time Slot',
                      widget.enquiry.timeSlot!,
                    ),
                    const Divider(height: 24),
                  ],
                  _buildInfoRow(Icons.repeat, 'Type', 'Recurring Service'),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Details',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Theme.of(context).dividerColor.withAlpha(50),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Add-ons
                if (widget.enquiry.selectedAddOns.isNotEmpty) ...[
                  ...widget.enquiry.selectedAddOns.map(
                    (addon) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(addon.name),
                          Text('₹${addon.price.toStringAsFixed(0)}'),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                ],
                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹${widget.enquiry.totalPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressSection(Address address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).dividerColor.withAlpha(50),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.label,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${address.street}, ${address.city}, ${address.state} ${address.zipCode}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
          ],
        ),
      ],
    );
  }
}
