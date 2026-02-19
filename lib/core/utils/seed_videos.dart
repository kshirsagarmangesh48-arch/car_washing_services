import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedVideos() async {
  final collection = FirebaseFirestore.instance.collection('videos');

  final videos = [
    {
      'title': 'How to wash your car like a pro',
      'thumbnailUrl':
          'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?auto=format&fit=crop&w=500&q=80',
      'duration': '5:30',
      'videoUrl': 'https://www.youtube.com/watch?v=ubFZEjWkADC',
    },
    {
      'title': 'Interior cleaning hacks',
      'thumbnailUrl':
          'https://images.unsplash.com/photo-1507136566006-cfc505b114fc?auto=format&fit=crop&w=500&q=80',
      'duration': '3:45',
      'videoUrl': 'https://www.youtube.com/watch?v=2Le6h_1QXZg',
    },
    {
      'title': 'Best wax for shine',
      'thumbnailUrl':
          'https://images.unsplash.com/photo-1621905252507-b35a5f9ad401?auto=format&fit=crop&w=500&q=80',
      'duration': '8:20',
      'videoUrl': 'https://www.youtube.com/watch?v=3j3J3_2QXZg',
    },
  ];

  for (final video in videos) {
    await collection.add(video);
    print('Seeded video: ${video['title']}');
  }
}
