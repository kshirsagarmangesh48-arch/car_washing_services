import 'package:car_washing_services/core/theme/app_colors.dart';
import 'package:car_washing_services/features/services/presentation/controllers/service_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AddOnBottomSheet extends StatelessWidget {
  final ServiceController serviceController;

  const AddOnBottomSheet({super.key, required this.serviceController});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      // Limit height or make scrollable
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Spacer(),
                const Text(
                  'Add to your Wash',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: serviceController,
              builder: (context, _) {
                final service = serviceController.service;
                if (service == null) return const SizedBox.shrink();

                return Column(
                  children: service.availableAddOns.map((addon) {
                    final isSelected = serviceController.selectedAddOns
                        .contains(addon);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? Theme.of(
                                context,
                              ).colorScheme.primary.withAlpha(26)
                            : Theme.of(context).cardColor,
                      ),
                      child: CheckboxListTile(
                        value: isSelected,
                        onChanged: (val) =>
                            serviceController.toggleAddOn(addon),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              addon.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '+₹${addon.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          addon.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        activeColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
            ListenableBuilder(
              listenable: serviceController,
              builder: (context, _) {
                final addOnCount = serviceController.selectedAddOns.length;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/select-address');
                  },
                  child: Text(
                    addOnCount > 0
                        ? 'Continue with $addOnCount Add-on${addOnCount > 1 ? 's' : ''}'
                        : 'Skip Add-ons',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
