import 'package:flutter/material.dart';

import '../../data/enums.dart';
import 'post/customer/page.dart';
import 'post/vendor/page.dart';
import 'regular/customer/page.dart';

enum PostOrderDetailsRoutedFrom {
  community,
  myOrMyPostResponse,
  myOrders,
  notification,
  id,
}

class PostOrderDetailsPageBuilderArgs {
  const PostOrderDetailsPageBuilderArgs({
    required this.postId,
    required this.isRegularOrder,
    required this.isOwnedByCustomer,
    required this.routedFrom,
    this.orderTab, // Required only if routeFrom is myOrders
    this.object,
  });

  final dynamic postId;
  final bool isRegularOrder;
  final bool isOwnedByCustomer;
  final OrderTab? orderTab;
  final PostOrderDetailsRoutedFrom routedFrom;
  final Object? object;
}

class PostOrderDetailsPageBuilder extends StatelessWidget {
  const PostOrderDetailsPageBuilder(this.pageArgs, {super.key});

  static const routeName = 'post-order-details';
  final PostOrderDetailsPageBuilderArgs pageArgs;

  @override
  Widget build(BuildContext context) {
    if (pageArgs.isRegularOrder) {
      return CustomerOrderDetailsPage(
        orderId: pageArgs.postId,
        routedFrom: pageArgs.routedFrom,
        orderTab: pageArgs.orderTab,
        orderDetails: pageArgs.object,
      );
    }

    if (pageArgs.isOwnedByCustomer) {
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
