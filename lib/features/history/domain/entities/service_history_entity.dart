class ServiceHistoryEntity {
  final String id;
  final String serviceName;
  final DateTime date;
  final String status;
  final double amount;
  final String providerName;

  const ServiceHistoryEntity({
    required this.id,
    required this.serviceName,
    required this.date,
    required this.status,
    required this.amount,
    required this.providerName,
  });
}
