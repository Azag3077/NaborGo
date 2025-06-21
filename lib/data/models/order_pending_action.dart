import '../enums.dart';
import 'customer_orders.dart';

class OrderPendingAction {
  final String id;
  final bool isPost;
  final RegularOrderStatus status;
  final bool priceAgreed;
  final bool startAgreementReinitiated;
  bool? startAgreed;
  String? lastNegotiatedUserId;

  OrderPendingAction({
    required this.id,
    required this.isPost,
    required this.status,
    required this.priceAgreed,
    required this.startAgreementReinitiated,
    this.lastNegotiatedUserId,
    this.startAgreed
  });

  factory OrderPendingAction.fromJson(Map<String, dynamic> json) {
    return OrderPendingAction(
      id: json['id'],
      isPost: json['isPost'],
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
      postId: null, // Provide appropriate value
      isCustomer: false, // Provide appropriate value
      onHold: false, // Provide appropriate value
      extraDetails: null, // Provide appropriate value
      hasExtra: false // Provide appropriate value
    );
  }
}