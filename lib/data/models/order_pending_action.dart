import '../enums.dart';
import 'customer_orders.dart';

class OrderPendingAction {
  final String id;
  final RegularOrderStatus status;
  final bool priceAgreed;
  final bool startAgreementReinitiated;
  final String customerUserId;
  DateTime? vendorMovementDeadlineUtc; // ⏰ Deadline to start the job
  bool? vendorWillBeLate; // ⚠️ Flag indicating lateness
  bool? startAgreed;
  String? lastNegotiatedUserId;
  int? postId;

  OrderPendingAction({
    required this.id,
    required this.status,
    required this.priceAgreed,
    required this.startAgreementReinitiated,
    required this.customerUserId,
    this.vendorWillBeLate,
    this.vendorMovementDeadlineUtc,
    this.lastNegotiatedUserId,
    this.startAgreed,
    this.postId,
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
      vendorMovementDeadlineUtc: json['vendorMovementDeadlineUtc'] != null
          ? DateTime.tryParse('${json['vendorMovementDeadlineUtc']}Z')?.toLocal()
          : null,
      vendorWillBeLate: json['vendorWillBeLate'],
    );
  }

  OrderDetails toOrderDetails(String currentUserId) {
    return OrderDetails(
      id: id,
      status: status,
      allFieldsEmpty: true,
      otherPartyName: '',
      otherPartyPhotoFileUri: '',
      serviceAction: '',
      createdOn: DateTime.now(),
      statusDateChanged: DateTime.now(),
      postId: postId,
      isCurrentUserCustomer: customerUserId == currentUserId,
      onHold: false,
      extraDetails: null,
      hasExtra: false,
    );
  }
}
