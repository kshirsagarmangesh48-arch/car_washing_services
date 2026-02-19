import '../../domain/entities/service_history_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceHistoryModel extends ServiceHistoryEntity {
  const ServiceHistoryModel({
    required super.id,
    required super.serviceName,
    required super.date,
    required super.status,
    required super.amount,
    required super.providerName,
  });

  factory ServiceHistoryModel.fromFirestore(
    Map<String, dynamic> json,
    String id,
  ) {
    return ServiceHistoryModel(
      id: id,
      serviceName: json['serviceName'] ?? '',
      date: (json['date'] as Timestamp).toDate(),
      status: json['status'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      providerName: json['providerName'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'serviceName': serviceName,
      'date': Timestamp.fromDate(date),
      'status': status,
      'amount': amount,
      'providerName': providerName,
    };
  }
}
