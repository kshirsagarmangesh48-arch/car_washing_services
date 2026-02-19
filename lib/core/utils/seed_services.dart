import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:car_washing_services/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firestore = FirebaseFirestore.instance;

  final services = [
    {
      'id': 'premium_interior_detail',
      'categoryId': 'interior_detail',
      'title': 'Premium Interior Detail',
      'description':
          'A comprehensive deep clean for your vehicle\'s interior, restoring it to a like-new condition. Perfect for a fresh feel and removing stubborn dirt and stains.',
      'images': [
        'https://images.unsplash.com/photo-1552975084-6e027cd345c2?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1507136566006-cfc505b114fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80',
      ],
      'durationMinutes': 90,
      'includedFeatures': [
        'Thorough Vacuuming of Seats & Carpets',
        'Dashboard & Console Polish',
        'Window & Mirror Cleaning',
        'Door Panel & Jamb Wipedown',
      ],
      'basePrices': {
        'sedan': 950.0,
        'suv': 1200.0,
        'hatchback': 850.0,
        'truck': 1500.0,
        'motorcycle': 500.0,
      },
      'availableAddOns': [
        {
          'id': 'tire_shine',
          'name': 'Tire Shine',
          'description': 'Gives your tires a glossy, like-new finish.',
          'price': 100.0,
        },
        {
          'id': 'pet_hair',
          'name': 'Pet Hair Removal',
          'description': 'Specialized tools to remove stubborn pet hair.',
          'price': 250.0,
        },
      ],
      'isRecurring': false,
      'recurringFrequency': null,
      'vendorId': 'vendor_123',
    },
    {
      'id': 'basic_exterior_wash',
      'categoryId': 'exterior_wash',
      'title': 'Basic Exterior Wash',
      'description':
          'Quick and effective exterior cleaning to remove dust and road grime.',
      'images': [
        'https://images.unsplash.com/photo-1552930294-6b595f4c2974?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80',
      ],
      'durationMinutes': 30,
      'includedFeatures': [
        'Safe Hand Wash',
        'Tire Cleaning',
        'Drying with Microfiber',
      ],
      'basePrices': {
        'sedan': 350.0,
        'suv': 450.0,
        'hatchback': 300.0,
        'truck': 600.0,
        'motorcycle': 200.0,
      },
      'availableAddOns': [],
      'isRecurring': false,
      'recurringFrequency': null,
      'vendorId': 'vendor_123',
    },
  ];

  for (final service in services) {
    await firestore
        .collection('services')
        .doc(service['id'] as String)
        .set(service);
    print('Seeded service: ${service['title']}');
  }

  print('Service Seeding Complete!');
}
