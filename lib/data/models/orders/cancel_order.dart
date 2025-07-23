import '../service.dart';

class OrderStatusDateArgs {
  final DateTime statusDateChanged;
  final Service service;

  OrderStatusDateArgs({
    required this.statusDateChanged,
    required this.service,
  });

  factory OrderStatusDateArgs.fromJson(Map<String, dynamic> json) {
    return OrderStatusDateArgs(
      statusDateChanged: DateTime.parse(json['statusDateChanged']).toUtc(),
      service: Service.fromJson(json['service']),
    );
  }
}