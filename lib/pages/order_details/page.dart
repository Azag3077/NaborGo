import 'package:flutter/material.dart';

import '../../data/enums.dart';
import '../post/customer/page.dart';
import '../post/vendor/page.dart';
import '../post_and_regular_order_details/regular/customer/page.dart';
import '../post_and_regular_order_details/regular/vendor/page.dart';
import 'regular/customer/page.dart';

enum PostOrderDetailsRoutedFrom {
  community,
  myOrMyPostResponse,
  myOrders,
  notification,
  id,
}

class OrderDetailsPageBuilderArgs {
  OrderDetailsPageBuilderArgs({
    required this.postId,
    required this.isRegularOrder,
    required this.isOwnedByCurrentUser,
    required this.routedFrom,
    this.orderTab, // Required only if routeFrom is myOrders
    this.data,
  });

  final dynamic postId;
  final bool isRegularOrder;
  final bool isOwnedByCurrentUser;
  final OrderTab? orderTab;
  final PostOrderDetailsRoutedFrom routedFrom;
  final Map<String, dynamic>? data;
}

class OrderDetailsPageBuilder extends StatelessWidget {
  const OrderDetailsPageBuilder(this.pageArgs, {super.key});

  static const routeName = 'post-order-details';
  final OrderDetailsPageBuilderArgs pageArgs;

  @override
  Widget build(BuildContext context) {
    if (pageArgs.isRegularOrder) {
      if (pageArgs.isOwnedByCurrentUser) {
        // return
          CustomerRegularOrderDetailsPage(
          orderId: pageArgs.postId,
          orderTab: pageArgs.orderTab,
          data: pageArgs.data,
        );
        return CustomerOrderDetailsPage(
          orderId: pageArgs.postId,
          routedFrom: pageArgs.routedFrom,
          orderTab: pageArgs.orderTab,
          orderDetails: pageArgs.data,
        );
      }
      return VendorRegularOrderDetailsPage(
        orderId: pageArgs.postId,
        orderTab: pageArgs.orderTab,
        data: pageArgs.data,
      );
    }

    // These are rendering post details.
    if (pageArgs.isOwnedByCurrentUser) {
      return CustomerPostDetailsPage(
        postId: pageArgs.postId,
        routedFrom: pageArgs.routedFrom,
        orderTab: pageArgs.orderTab,
        object: pageArgs.data,
      );
    }

    return VendorPostDetailsPage(
      postId: pageArgs.postId,
      routedFrom: pageArgs.routedFrom,
      orderTab: pageArgs.orderTab,
      object: pageArgs.data,
    );
  }
}
