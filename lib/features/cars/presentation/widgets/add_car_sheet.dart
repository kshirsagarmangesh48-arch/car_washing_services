import 'package:flutter/material.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
// import 'package:car_washing_services/core/theme/app_colors.dart';
import 'package:car_washing_services/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:car_washing_services/features/cars/presentation/controllers/car_controller.dart';
import 'package:car_washing_services/features/auth/presentation/controllers/auth_controller.dart';

class AddCarSheet extends StatefulWidget {
  const AddCarSheet({super.key});

  @override
  State<AddCarSheet> createState() => _AddCarSheetState();
}

class _AddCarSheetState extends State<AddCarSheet> {
  final carNumberController = TextEditingController();
  final carNameController = TextEditingController();
  final colorController = TextEditingController();
  String? selectedVehicleTypeId;
  final carController = sl<CarController>();
  final authController = sl<AuthController>();

  bool get _isFormValid =>
      carNumberController.text.trim().isNotEmpty &&
      carNameController.text.trim().isNotEmpty &&
      colorController.text.trim().isNotEmpty &&
      selectedVehicleTypeId != null;

  @override
  void initState() {
    super.initState();
    carNumberController.addListener(_updateState);
    carNameController.addListener(_updateState);
    colorController.addListener(_updateState);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTypes();
    });
  }

  void _loadTypes() async {
    await carController.loadVehicleTypes();
    if (mounted && carController.vehicleTypes.isNotEmpty) {
      setState(() {
        selectedVehicleTypeId = carController.vehicleTypes.first.id;
      });
    }
  }

  @override
  void dispose() {
    carNumberController.dispose();
    carNameController.dispose();
    colorController.dispose();
    super.dispose();
  }

  void _updateState() {
    setState(() {});
  }

  Future<void> _handleSave() async {
    final userId = authController.currentUser?.uid;
    if (userId == null) return;

    try {
      await carController.addCar(
        name: carNameController.text.trim(),
        carNumber: carNumberController.text.trim(),
        color: colorController.text.trim(),
        vehicleTypeId: selectedVehicleTypeId!,
        userId: userId,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding car: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (rest of search/replace starts after this)

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, right: 16.0),
          child: GestureDetector(
            onTap: () {
              carController.markAddCarSkipped();
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.transparent, // Explicitly transparent
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                color: Theme.of(context).colorScheme.onSurface,
                size: 28,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Add Your Car',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please add your car details to proceed.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Image Picker
                  Center(
                    child: GestureDetector(
                      onTap: carController.pickImage,
                      child: ListenableBuilder(
                        listenable: carController,
                        builder: (context, _) {
                          return Stack(
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary.withAlpha(51),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(
                                        context,
                                      ).shadowColor.withAlpha(26),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                  image: carController.selectedImage != null
                                      ? DecorationImage(
                                          image: FileImage(
                                            carController.selectedImage!,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: carController.selectedImage == null
                                    ? Icon(
                                        Icons.directions_car_filled_outlined,
                                        size: 32,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary.withAlpha(128),
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Tap to add photo (Optional)',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                  CustomTextField(
                    label: 'Car Name (e.g. My Verna)',
                    controller: carNameController,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Car Number',
                    controller: carNumberController,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Color',
                          controller: colorController,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ListenableBuilder(
                          listenable: carController,
                          builder: (context, _) {
                            return DropdownButtonFormField<String>(
                              value: selectedVehicleTypeId,
                              decoration: InputDecoration(
                                labelText: 'Car Type',
                                filled: true,
                                fillColor:
                                    Theme.of(
                                      context,
                                    ).inputDecorationTheme.fillColor ??
                                    Theme.of(context).cardColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: carController.vehicleTypes.map((type) {
                                return DropdownMenuItem(
                                  value: type.id,
                                  child: Text(type.name.toUpperCase()),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedVehicleTypeId = value;
                                });
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ListenableBuilder(
                    listenable: carController,
                    builder: (context, _) {
                      return ElevatedButton(
                        onPressed: _isFormValid && !carController.isLoading
                            ? _handleSave
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: carController.isLoading
                            ? CircularProgressIndicator(
                                color: Theme.of(context).colorScheme.onPrimary,
                              )
                            : const Text(
                                'Save Car',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
