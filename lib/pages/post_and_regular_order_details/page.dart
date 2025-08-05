import 'package:flutter/material.dart';

import '../../data/enums.dart';
import '../../data/models/orders.dart';
import '../post/customer/page.dart';
import '../post/vendor/page.dart';
import 'regular/page.dart';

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
    this.order,
  });

  final dynamic postId;
  final bool isRegularOrder;
  final bool isOwnedByCurrentUser;
  final OrderTab? orderTab;
  final PostOrderDetailsRoutedFrom routedFrom;
  final RegularOrder? order;
}

class OrderDetailsPageBuilder extends StatelessWidget {
  const OrderDetailsPageBuilder(this.pageArgs, {super.key});

  static const routeName = 'post-order-details';
  final OrderDetailsPageBuilderArgs pageArgs;

  @override
  Widget build(BuildContext context) {
    if (pageArgs.isRegularOrder) {
      return RegularOrderDetailsPage(
        orderId: pageArgs.postId,
        orderTab: pageArgs.orderTab,
        order: pageArgs.order,
      );
    }

    // These are rendering post details.
    if (pageArgs.isOwnedByCurrentUser) {
      return CustomerPostDetailsPage(
        postId: pageArgs.postId,
        routedFrom: pageArgs.routedFrom,
        orderTab: pageArgs.orderTab,
        object: pageArgs.order,
      );
    }

    return VendorPostDetailsPage(
      postId: pageArgs.postId,
      routedFrom: pageArgs.routedFrom,
      orderTab: pageArgs.orderTab,
      object: pageArgs.order,
    );
  }
}
