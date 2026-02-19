import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';
import 'package:car_washing_services/features/cars/presentation/controllers/car_controller.dart';
import 'package:car_washing_services/features/shops/domain/entities/shop.dart'; // Fixed import
import '../controllers/booking_controller.dart';

class BookingPage extends StatefulWidget {
  final Shop shop;

  const BookingPage({super.key, required this.shop});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final bookingController = sl<BookingController>();
  final authController = sl<AuthController>();
  final carController = sl<CarController>();

  String? _selectedCarId;
  String _serviceType = 'Washing'; // Default
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final TextEditingController _notesController = TextEditingController();

  final List<String> _serviceTypes = [
    'Washing',
    'Repair',
    'Puncture',
    'Detailing',
  ];

  @override
  void initState() {
    super.initState();
    _loadCars();
  }

  Future<void> _loadCars() async {
    final userId = authController.currentUser?.uid;
    if (userId != null) {
      await carController.fetchUserCars(userId);
      if (mounted && carController.cars.isNotEmpty) {
        setState(() {
          _selectedCarId = carController.cars.first.id;
        });
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _submitBooking() async {
    final userId = authController.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please login to book')));
      return;
    }

    if (_selectedCarId == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    // Combine Date and Time
    final appointmentTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    await bookingController.createBooking(
      userId: userId,
      shopId: widget.shop.id,
      carId: _selectedCarId!,
      serviceType: _serviceType,
      appointmentTime: appointmentTime,
      notes: _notesController.text,
    );

    if (mounted) {
      if (bookingController.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${bookingController.error}')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Booking Confirmed!')));
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book at ${widget.shop.name}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Selection
            Text('Select Car', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: carController,
              builder: (context, _) {
                if (carController.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (carController.cars.isEmpty) {
                  return const Text('No cars found. Please add a car first.');
                }
                return DropdownButtonFormField<String>(
                  value: _selectedCarId,
                  items: carController.cars.map((car) {
                    return DropdownMenuItem(
                      value: car.id,
                      child: Text(
                        '${car.name} (${car.carNumber})',
                      ), // Fixed property names too if needed, checked Car entity
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCarId = val;
                    });
                  },
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Service Type
            Text(
              'Service Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _serviceType,
              items: _serviceTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (val) {
                setState(() {
                  if (val != null) _serviceType = val;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Date & Time
            Text('Date & Time', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      _selectedDate == null
                          ? 'Select Date'
                          : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      _selectedTime == null
                          ? 'Select Time'
                          : _selectedTime!.format(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Notes
            Text(
              'Notes (Optional)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Any specific instructions...',
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            ListenableBuilder(
              listenable: bookingController,
              builder: (context, _) {
                if (bookingController.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _submitBooking,
                    child: const Text('Confirm Booking'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
