import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/models/offer.dart';

enum PostOrderDetailsRouteFrom {
  community,
  myPost,
  order,
  notification,
  id,
}

class PostOrderDetailsPageArgsOld {
  const PostOrderDetailsPageArgsOld({
    required this.postId,
    required this.routeFrom,
    this.tab,
    this.orderDetails,
  });

  final int postId;
  final PostOrderDetailsRouteFrom routeFrom;
  final OrderTab? tab;
  final PostOrderDetails? orderDetails;
}

final postOrderDetailsPageArgsStateProvider =
    StateProvider<PostOrderDetailsPageArgsOld?>((_) => null);

enum VendorPostOrderDetailsRouteFrom {
  community,
  myResponse,
  order,
  notification,
  id,
}

class VendorPostOrderDetailsPageArgs {
  const VendorPostOrderDetailsPageArgs({
    required this.postId,
    required this.routeFrom,
    this.tab,
    this.orderDetails,
  });

  final int postId;
  final VendorPostOrderDetailsRouteFrom routeFrom;
  final OrderTab? tab;
  final VendorPostOrderDetails? orderDetails;
}

class PostOrderDetailsPageBuilderArgs<T> {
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
  final OrderDetailsRoutedFrom routedFrom;
  final T? object;
}

enum OrderDetailsRoutedFrom {
  community,
  myOrMyPostResponse,
  myOrders,
  notification,
  id,
}

final vendorPostOrderDetailsPageArgsStateProvider =
    StateProvider<VendorPostOrderDetailsPageArgs?>((_) => null);
