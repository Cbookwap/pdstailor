enum JobStatus { pending, inProgress, completed, delivered }

class Job {
  final String id;
  final String customerId;
  final String description;
  final String fabricType;
  final double price;
  final double deposit;
  final DateTime createdAt;
  final DateTime deliveryDate;
  final JobStatus status;
  final List<String> images;
  final String? notes;

  Job({
    required this.id,
    required this.customerId,
    required this.description,
    required this.fabricType,
    required this.price,
    required this.deposit,
    required this.createdAt,
    required this.deliveryDate,
    this.status = JobStatus.pending,
    this.images = const [],
    this.notes,
  });

  double get balance => price - deposit;
}
