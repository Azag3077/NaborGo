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

class PostOrderDetailsPageArgs {
  const PostOrderDetailsPageArgs({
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
    StateProvider<PostOrderDetailsPageArgs?>((_) => null);
