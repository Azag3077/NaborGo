import '../enums.dart';
import 'customer_orders.dart';

class OrderPendingAction {
  final String id;
  final RegularOrderStatus status;
  final bool priceAgreed;
  final bool startAgreementReinitiated;
  final String customerUserId;
  bool? startAgreed;
  String? lastNegotiatedUserId;
  int? postId;

  OrderPendingAction(
      {required this.id,
      required this.status,
      required this.priceAgreed,
      required this.startAgreementReinitiated,
      required this.customerUserId,
      this.lastNegotiatedUserId,
      this.startAgreed,
      this.postId});

  factory OrderPendingAction.fromJson(Map<String, dynamic> json) {
    return OrderPendingAction(
      id: json['id'],
      postId: json['postId'],
      customerUserId: json['customerUserId'],
      status: RegularOrderStatus.parse(json['status']),
      lastNegotiatedUserId: json['lastNegotiatedUserId'] ?? '',
      priceAgreed: json['priceAgreed'],
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
    );
  }

  OrderDetails toOrderDetails(String currentUserId) {
    return OrderDetails(
        id: id,
        status: status,
        allFieldsEmpty: true,
        otherPartyName: '',
        // Provide appropriate value
        otherPartyPhotoFileUri: '',
        // Provide appropriate value
        serviceAction: '',
        // Provide appropriate value
        createdOn: DateTime.now(),
        // Provide appropriate value
        statusDateChanged: DateTime.now(),
        // Provide appropriate value
        postId: postId,
        // Provide appropriate value
        isCurrentUserCustomer: customerUserId == currentUserId,
        onHold: false,
        // Provide appropriate value
        extraDetails: null,
        // Provide appropriate value
        hasExtra: false // Provide appropriate value
        );
  }
}
