import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/network_error_widget.dart';
import '../../data/enums.dart';
import '../../data/models/feed.dart';
import '../../data/models/orders.dart';
import '../../data/network/api_services/feed.dart';
import '../../utils/providers.dart';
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
    this.isSharedPost = false,
    this.orderTab, // Required only if routeFrom is myOrders
    this.order,
  });

  final dynamic postId;
  final bool isRegularOrder;
  final bool isOwnedByCurrentUser;
  final bool isSharedPost;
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
    if (pageArgs.isSharedPost) return AzagDeep(pageArgs.postId);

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
    final provider = sharedPostDetailsFutureProvider(widget.postId);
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
      data: (details) {
        // These are rendering post details.
        final user = ref.watch(userProfileProvider);
        if (details.userId == user?.id) {
          return CustomerPostDetailsPage(
            object: details,
            postId: widget.postId,
            routedFrom: PostOrderDetailsRoutedFrom.id,
          );
        }

        return VendorPostDetailsPage(
          object: details,
          postId: widget.postId,
          routedFrom: PostOrderDetailsRoutedFrom.id,
        );
      },
    );
  }
}

final sharedPostDetailsFutureProvider = FutureProvider.family<PostDetails, int>(
    (_, postId) async => await FeedController.getSharedPostDetails(postId));
