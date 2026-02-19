import 'package:cloud_firestore/cloud_firestore.dart';

class PaginatedResult<T> {
  final List<T> items;
  final DocumentSnapshot? lastDoc;
  final bool isLastPage;

  PaginatedResult({
    required this.items,
    this.lastDoc,
    required this.isLastPage,
  });
}
