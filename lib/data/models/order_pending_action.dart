import '../enums.dart';

class OrderPendingAction {
  final String id;
  final RegularOrderStatus status;
  final bool priceAgreed;
  final bool startAgreementReinitiated;
  bool? startAgreed;
  String? lastNegotiatedUserId;

  OrderPendingAction({
    required this.id,
    required this.status,
    required this.priceAgreed,
    required this.startAgreementReinitiated,
    this.lastNegotiatedUserId,
    this.startAgreed
  });

  factory OrderPendingAction.fromJson(Map<String, dynamic> json) {
    return OrderPendingAction(
      id: json['id'],
      status: RegularOrderStatus.parse(json['status']),
      lastNegotiatedUserId: json['lastNegotiatedUserId'] ?? '',
      priceAgreed: json['priceAgreed'] ?? false,
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
    );
  }
}