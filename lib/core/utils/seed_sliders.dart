import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

Future<void> seedSliders() async {
  final firestore = FirebaseFirestore.instance;
  final collection = firestore.collection('sliders');

  final dummySliders = [
    {
      'title': 'Premium Car Spa',
      'subtitle': 'Get 20% off on your first premium wash!',
      'imageUrl':
          'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?ixlib=rb-1.2.1&auto=format&fit=crop&w=1950&q=80',
      'link': 'https://example.com/premium',
    },
    {
      'title': 'Interior Detailing',
      'subtitle': 'Deep clean for a fresh new look.',
      'imageUrl':
          'https://images.unsplash.com/photo-1552930294-6b595f4c2974?ixlib=rb-1.2.1&auto=format&fit=crop&w=1350&q=80',
      'link': 'https://example.com/interior',
    },
    {
      'title': 'Express Shine',
      'subtitle': 'Quick polish for busy days.',
      'imageUrl':
          'https://images.unsplash.com/photo-1507136566006-cfc505b114fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=1350&q=80',
      'link': 'https://example.com/express',
    },
  ];

  try {
    // Check if sliders already exist to avoid duplicates
    final snapshot = await collection.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      debugPrint('Sliders collection already has data. Skipping seed.');
      return;
    }

    for (final slider in dummySliders) {
      await collection.add(slider);
    }
    debugPrint('Dummy sliders added successfully!');
  } catch (e) {
    debugPrint('Error adding dummy sliders: $e');
  }
}
