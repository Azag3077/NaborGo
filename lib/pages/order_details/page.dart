import 'package:flutter/material.dart';

import '../../data/enums.dart';
import '../post/customer/page.dart';
import '../post/vendor/page.dart';
import '../post_and_regular_order_details/vendor/regular_order/from/notification/page.dart';
import 'regular/customer/page.dart';
import 'regular/vendor/page.dart';

enum PostOrderDetailsRoutedFrom {
  community,
  myOrMyPostResponse,
  myOrders,
  notification,
  id,
}

class OrderDetailsPageBuilderArgs {
  OrderDetailsPageBuilderArgs(
      {required this.postId,
      required this.isRegularOrder,
      required this.isOwnedByCurrentUser,
      required this.routedFrom,
      this.orderTab, // Required only if routeFrom is myOrders
      this.object});

  final dynamic postId;
  final bool isRegularOrder;
  final bool isOwnedByCurrentUser;
  final OrderTab? orderTab;
  final PostOrderDetailsRoutedFrom routedFrom;
  final Object? object;
}

class OrderDetailsPageBuilder extends StatelessWidget {
  const OrderDetailsPageBuilder(this.pageArgs, {super.key});

  static const routeName = 'post-order-details';
  final OrderDetailsPageBuilderArgs pageArgs;

  @override
  Widget build(BuildContext context) {
    if (pageArgs.isRegularOrder) {
      if (pageArgs.isOwnedByCurrentUser) {
        return VendorRegularOrderDetailsPageFromNotification(
          orderId: pageArgs.postId,
          data: pageArgs.object as Map<String, dynamic>,
        );
        return CustomerOrderDetailsPage(
          orderId: pageArgs.postId,
          routedFrom: pageArgs.routedFrom,
          orderTab: pageArgs.orderTab,
          orderDetails: pageArgs.object,
        );
      }
      return VendorOrderDetailsPage(
        orderId: pageArgs.postId,
        routedFrom: pageArgs.routedFrom,
        orderTab: pageArgs.orderTab,
        object: pageArgs.object,
      );
    }

    // These are rendering post details.
    if (pageArgs.isOwnedByCurrentUser) {
      return CustomerPostDetailsPage(
        postId: pageArgs.postId,
        routedFrom: pageArgs.routedFrom,
        orderTab: pageArgs.orderTab,
        object: pageArgs.object,
      );
    }

    return VendorPostDetailsPage(
      postId: pageArgs.postId,
      routedFrom: pageArgs.routedFrom,
      orderTab: pageArgs.orderTab,
      object: pageArgs.object,
    );
  }
}
