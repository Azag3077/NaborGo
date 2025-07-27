import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../data/enums.dart';
import '../../../../../orders/vendor/provider.dart';
import '../../page.dart';

class VendorRegularOrderDetailsPageFromOrderList extends ConsumerWidget {
  const VendorRegularOrderDetailsPageFromOrderList({
    super.key,
    required this.orderId,
    this.orderTab,
  });

  final String orderId;
  final OrderTab? orderTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersProvider = vendorOrdersFutureNotifierProvider;
    final data = ref.read(ordersProvider(orderTab)).value!.data;
    final prevOrderDetails = data.singleWhere((e) => e.id == orderId);

    final partialDetails = VendorRegularOrderPartialDetails(
      price: prevOrderDetails.price,
      status: prevOrderDetails.status,
      username: prevOrderDetails.otherPartyName,
      profileImage: prevOrderDetails.otherPartyPhotoFileUri,
      isOnHold: prevOrderDetails.onHold,
      serviceAction: prevOrderDetails.serviceAction,
      statusDateChanged: prevOrderDetails.statusDateChanged,
      createdOn: prevOrderDetails.createdOn,
    );

    return VendorRegularOrderDetailsPage(
      orderId: orderId,
      partialDetails: partialDetails,
    );
  }
}
