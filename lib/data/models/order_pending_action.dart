import '../enums.dart';
import '../../utils/date_time_utils.dart';

class OrderPendingAction {
  final String id;
  final RegularOrderStatus status;
  final bool priceAgreed;
  final bool startAgreementReinitiated;
  final String customerUserId;
  DateTime? vendorMovementDeadline; // ⏰ Deadline to start the job
  bool? vendorWillBeLate; // ⚠️ Flag indicating lateness
  bool? startAgreed;
  String? lastNegotiatedUserId;
  int? postId;
  bool? hasReviewed; // Customer has reviewed the vendor
  String?
      serviceAgentNoun; // e.g., "plumber", "electrician" (for regular orders)

  OrderPendingAction({
    required this.id,
    required this.status,
    required this.priceAgreed,
    required this.startAgreementReinitiated,
    required this.customerUserId,
    this.vendorWillBeLate,
    this.vendorMovementDeadline,
    this.lastNegotiatedUserId,
    this.startAgreed,
    this.postId,
    this.hasReviewed,
    this.serviceAgentNoun,
  });

  factory OrderPendingAction.fromJson(Map<String, dynamic> json) {
    return OrderPendingAction(
      id: json['id'],
      postId: json['postId'],
      customerUserId: json['customerUserId'],
      status: RegularOrderStatus.parse(json['status']),
      lastNegotiatedUserId: json['lastNegotiatedUserId'],
      priceAgreed: json['priceAgreed'],
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
      vendorMovementDeadline: json['vendorMovementDeadline'] != null
          ? parseUtcNullable(json['vendorMovementDeadline'])?.toLocal()
          : null,
      vendorWillBeLate: json['vendorWillBeLate'],
      hasReviewed: json['hasReviewed'],
      serviceAgentNoun: json['serviceAgentNoun'],
    );
  }
}
