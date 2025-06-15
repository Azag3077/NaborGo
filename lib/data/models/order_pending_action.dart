import '../enums.dart';

class OrderPendingAction {
  final String id;
  final RegularOrderStatus status;

  OrderPendingAction({
    required this.id,
    required this.status,
  });

  factory OrderPendingAction.fromJson(Map<String, dynamic> json) {
    return OrderPendingAction(
      id: json['id'],
      status: RegularOrderStatus.parse(json['status']),
    );
  }
}