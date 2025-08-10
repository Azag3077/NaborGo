import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/network_error_widget.dart';
import '../../data/enums.dart';
import '../../data/models/orders.dart';
import '../../data/network/api_services/feed.dart';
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

class AzagDeep extends ConsumerStatefulWidget {
  const AzagDeep(this.postId, {super.key});

  final int postId;

  @override
  ConsumerState<AzagDeep> createState() => _AzagDeepState();
}

class _AzagDeepState extends ConsumerState<AzagDeep> {
  @override
  Widget build(BuildContext context) {
    final provider = postBelongsToCurrentUserFutureProvider(widget.postId);
    final async = ref.watch(provider);
    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(
          child: CircularProgressIndicator(
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        ),
      ),
      error: (error, stackTrace) {
        return Scaffold(
          appBar: AppBar(title: const Text('Order Details')),
          body: NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => ref.refresh(provider.future),
          ),
        );
      },
      data: (data) {
        final postBelongsToCurrentUser = data.$1;
        final status = data.$2;

        // These are rendering post details.
        if (postBelongsToCurrentUser) {
          return CustomerPostDetailsPage(
            object: status,
            postId: widget.postId,
            routedFrom: PostOrderDetailsRoutedFrom.id,
          );
        }

        return VendorPostDetailsPage(
          postId: widget.postId,
          routedFrom: PostOrderDetailsRoutedFrom.id,
        );
      },
    );
  }
}

final postBelongsToCurrentUserFutureProvider =
    FutureProvider.family<(bool, RegularOrderStatus), int>((_, postId) async =>
        await FeedController.checkIfPostBelongsToCurrentUser(postId));
