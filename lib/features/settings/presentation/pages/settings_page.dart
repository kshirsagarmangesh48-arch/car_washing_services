import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:car_washing_services/core/di/injection_container.dart';
import 'package:car_washing_services/core/theme/theme_controller.dart';
import 'package:car_washing_services/core/utils/dummy_data_generator.dart';
import 'package:car_washing_services/features/shops/domain/repositories/shop_repository.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  Future<void> _logout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await sl<FirebaseAuth>().signOut();
      if (mounted) {
        context.go('/login');
      }
    }
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = sl<ThemeController>();
        return AlertDialog(
          title: const Text('Select Theme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<ThemeMode>(
                title: const Text('System Default'),
                value: ThemeMode.system,
                groupValue: controller.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    controller.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Light Mode'),
                value: ThemeMode.light,
                groupValue: controller.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    controller.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Dark Mode'),
                value: ThemeMode.dark,
                groupValue: controller.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    controller.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('App Theme'),
            subtitle: ListenableBuilder(
              listenable: sl<ThemeController>(),
              builder: (context, _) {
                final mode = sl<ThemeController>().themeMode;
                if (mode == ThemeMode.system) {
                  return const Text('System Default');
                }
                if (mode == ThemeMode.light) {
                  return const Text('Light Mode');
                }
                return const Text('Dark Mode');
              },
            ),
            onTap: _showThemeDialog,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.directions_car),
            title: const Text('Manage Cars'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => context.push('/manage-cars'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Manage Addresses'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => context.push('/manage-addresses'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.cloud_upload),
            title: const Text('Seed Dummy Shops'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Seed Dummy Data'),
                  content: const Text(
                    'This will add 30 dummy shops to Firestore. Proceed?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Seed'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                try {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Seeding data...')),
                  );

                  final shops = DummyDataGenerator.generateShops();
                  final repo = sl<ShopRepository>();
                  for (final shop in shops) {
                    await repo.createShop(shop);
                  }

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('30 shops added successfully!'),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.logout,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'Logout',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: _logout,
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Version: $_version',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ),
        ],
      ),
    );
  }
}
