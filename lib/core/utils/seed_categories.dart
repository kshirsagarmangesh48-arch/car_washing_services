import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

Future<void> seedCategories() async {
  final firestore = FirebaseFirestore.instance;
  final collection = firestore.collection('categories');

  final dummyCategories = [
    {
      'categoryId': 'exterior_wash',
      'title': 'Exterior Wash',
      'subtitle': 'Shine like new',
      'description':
          'Complete exterior cleaning including wax and tire polish.',
      'images': [
        'https://images.unsplash.com/photo-1552930294-6b595f4c2974?ixlib=rb-1.2.1&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?ixlib=rb-1.2.1&auto=format&fit=crop',
      ],
      'videoUrls': ['https://example.com/videos/exterior_wash.mp4'],
      'link': 'https://example.com/services/exterior',
    },
    {
      'categoryId': 'interior_detail',
      'title': 'Interior Detail',
      'subtitle': 'Clean and fresh',
      'description':
          'Deep cleaning of seats, carpets, dashboard, and AC vents.',
      'images': [
        'https://images.unsplash.com/photo-1507136566006-cfc505b114fc?ixlib=rb-1.2.1&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1542362567-b07e54358753?ixlib=rb-1.2.1&auto=format&fit=crop',
      ],
      'videoUrls': ['https://example.com/videos/interior_detail.mp4'],
      'link': 'https://example.com/services/interior',
    },
    {
      'categoryId': 'full_service',
      'title': 'Full Service',
      'subtitle': 'Ultimate care',
      'description':
          'The ultimate package: Exterior Wash + Interior Detail + Engine Bay cleaning.',
      'images': [
        'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?ixlib=rb-1.2.1&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?ixlib=rb-1.2.1&auto=format&fit=crop',
      ],
      'videoUrls': ['https://example.com/videos/full_service.mp4'],
      'link': 'https://example.com/services/full',
    },
  ];

  try {
    // We'll replace the existing check with a manual clear or just overwrite based on ID
    for (final category in dummyCategories) {
      await collection.doc(category['categoryId'] as String).set(category);
    }
    debugPrint('Dummy categories added/updated successfully!');
    return; // Exit after update
  } catch (e) {
    debugPrint('Error adding dummy categories: $e');
  }
}
