import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/feed.dart';
import '../../pages/post_and_regular_order_details/page.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';
import '../../screens/navigation_bar_screen/unattended_order_count_notifier.dart';
import '../navigation/route_observer.dart';

typedef ScreenHandler = Future<void> Function(
  BuildContext context,
  Map<String, dynamic> data,
);

/// Utility method to ensure `data['data']` is a Map`<String, dynamic>`
Map<String, dynamic> ensureMap(dynamic dataField) {
  if (dataField is Map<String, dynamic>) {
    return dataField;
  }
  if (dataField is String) {
    return jsonDecode(dataField) as Map<String, dynamic>;
  }
  throw ArgumentError(
      'Unsupported data["data"] type: ${dataField.runtimeType}');
}

/// Maps FCM `data['screen']` values to navigation handlers.
/// Add new entries here when you need to support more screens.
final Map<String, ScreenHandler> screenHandlers = {
  'OrderChat': (ctx, data) async {
    final map = ensureMap(data['data']);
    final details = ChatScreenArgs.mapForChatScreen(map);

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
    container
        .read(unattendedOrderCountProvider.notifier)
        .markAsSeen(details.orderId);
  },
  'PostDetails': (ctx, data) async {
    final map = ensureMap(data['data']);
    final details = PostDetails.mapForAcceptedPostScreen(map);

    await pushNamed(
      ctx,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: details.id,
        // partialDetails: map,
        isRegularOrder: false,
        isOwnedByCurrentUser: true,
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  },
  'OrderDetails': (ctx, data) async {
    const routeName = OrderDetailsPageBuilder.routeName;
    final map = ensureMap(data['data']);
    final id = map['id'];
    final postId = map['postId'];
    final isCurrentUserCustomer = map['isCurrentUserCustomer'];
    final arg = OrderDetailsPageBuilderArgs(
      postId: isCurrentUserCustomer || postId == null ? id : postId,
      isRegularOrder: postId == null,
      isOwnedByCurrentUser: isCurrentUserCustomer,
      routedFrom: PostOrderDetailsRoutedFrom.notification,
    );

    if (routeName == currentRouteName) {
      await pushReplacementNamed(ctx, routeName, arguments: arg);
    } else {
      // if (navigatorKey.currentState?.canPop() == false) {
      //   await pushNamed(ctx, routeName, arguments: arg);
      // }
      // if (!ctx.mounted) return;

      await pushNamed(ctx, routeName, arguments: arg);
    }

    final container = ProviderContainer();
    container.read(unattendedOrderCountProvider.notifier).markAsSeen(id);
  },
};
