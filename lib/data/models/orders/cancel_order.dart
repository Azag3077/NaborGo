import '../service.dart';
import '../../../utils/date_time_utils.dart';

class OrderStatusDateArgs {
  final DateTime statusDateChanged;
  final Service service;

  OrderStatusDateArgs({
    required this.statusDateChanged,
    required this.service,
  });

  factory OrderStatusDateArgs.fromJson(Map<String, dynamic> json) {
    return OrderStatusDateArgs(
  statusDateChanged: parseUtcSafe(json['statusDateChanged']),
      service: Service.fromJson(json['service']),
    );
  }
}