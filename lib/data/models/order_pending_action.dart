import '../enums.dart';
import 'customer_orders.dart';

class OrderPendingAction {
  final String id;
  final RegularOrderStatus status;
  final bool priceAgreed;
  final bool startAgreementReinitiated;
  bool? startAgreed;
  String? lastNegotiatedUserId;
  int? postId;

  OrderPendingAction({
    required this.id,
    required this.status,
    required this.priceAgreed,
    required this.startAgreementReinitiated,
    this.lastNegotiatedUserId,
    this.startAgreed,
    this.postId
  });

  factory OrderPendingAction.fromJson(Map<String, dynamic> json) {
    return OrderPendingAction(
      id: json['id'],
      postId: json['postId'],
      status: RegularOrderStatus.parse(json['status']),
      lastNegotiatedUserId: json['lastNegotiatedUserId'] ?? '',
      priceAgreed: json['priceAgreed'],
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
    );
  }

  OrderDetails toOrderDetails() {
    return OrderDetails(
      id: id,
      status: status,
      allFieldsEmpty: true,
      otherPartyName: '', // Provide appropriate value
      otherPartyPhotoFileUri: '', // Provide appropriate value
      serviceAction: '', // Provide appropriate value
      createdOn: DateTime.now(), // Provide appropriate value
      statusDateChanged: DateTime.now(), // Provide appropriate value
      postId: postId, // Provide appropriate value
      isCustomer: false, // Provide appropriate value
      onHold: false, // Provide appropriate value
      extraDetails: null, // Provide appropriate value
      hasExtra: false // Provide appropriate value
    );
  }
}