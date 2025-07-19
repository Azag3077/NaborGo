import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../main.dart';
import '../../pages/order_details/page.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';
import '../../screens/navigation_bar_screen/unattended_order_count_notifier.dart';

typedef ScreenHandler = Future<void> Function(
  BuildContext context,
  Map<String, dynamic> data,
);

/// Maps FCM `data['screen']` values to navigation handlers.
/// Add new entries here when you need to support more screens.
final Map<String, ScreenHandler> screenHandlers = {
  'OrderChat': (ctx, data) async {
    final details = ChatScreenArgs.mapForChatScreen(data);

    await pushNamed(
      ctx,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
          username: details.username,
          isRegularOrder: details.isRegularOrder,
          orderId: details.orderId,
          photoFileUri: details.photoFileUri),
    );

    final container = ProviderContainer();
    container.read(unattendedOrderCountProvider.notifier).markAsSeen(details.orderId);
  },
  'PostDetails': (ctx, data) async {
    final details = PostDetails.mapForAcceptedPostScreen(data);

    await pushNamed(
      ctx,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: details.id,
        object: details,
        isRegularOrder: false,
        isOwnedByCurrentUser: false,
        //TODO: Get actual value
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  },
  'OrderDetails': (ctx, data) async {
    const routeName = OrderDetailsPageBuilder.routeName;
    final obj = CustomerFullOrderDetails.fromJsonString(data).toOrderDetails();
    final arg = OrderDetailsPageBuilderArgs(
      object: obj,
      postId: obj.isCurrentUserCustomer || obj.postId == null ? obj.id : obj.postId,
      // TODO: Cleanup
      isRegularOrder: obj.postId == null,
      isOwnedByCurrentUser: obj.isCurrentUserCustomer,
      routedFrom: PostOrderDetailsRoutedFrom.notification,
    );

    if (routeName == ModalRoute.of(ctx)?.settings.name) {
      await pushReplacementNamed(ctx, routeName, arguments: arg);
    } else {
      if (navigatorKey.currentState?.canPop() == false) {
        await pushNamed(ctx, routeName, arguments: arg);
      }
      if (!ctx.mounted) return;

      await pushNamed(ctx, routeName, arguments: arg);
    }

    final container = ProviderContainer();
    container.read(unattendedOrderCountProvider.notifier).markAsSeen(obj.id);
  },
};