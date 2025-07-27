import 'package:flutter/material.dart';

import '../../../../../../data/enums.dart';
import '../../page.dart';

class VendorRegularOrderDetailsPageFromNotification extends StatelessWidget {
  const VendorRegularOrderDetailsPageFromNotification({
    super.key,
    required this.orderId,
    required this.data,
  });

  final String orderId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final partialDetails = VendorRegularOrderPartialDetails(
      price: data['price'],
      status: RegularOrderStatus.values.elementAt(data['status']),
      username: data['otherPartyName'],
      profileImage: data['otherPartyPhotoFileUri'],
      isOnHold: data['onHold'],
      serviceAction: data['serviceAction'],
      statusDateChanged: data['statusDateChanged'],
      createdOn: data['createdOn'],
    );

    return VendorRegularOrderDetailsPage(
      orderId: orderId,
      partialDetails: partialDetails,
    );
  }
}
