import 'package:flutter/widgets.dart';

import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../main.dart';
import '../../pages/post_order_details/page.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';

typedef ScreenHandler = Future<void> Function(
  BuildContext context,
  Map<String, dynamic> data,
);

/// Maps FCM `data['screen']` values to navigation handlers.
/// Add new entries here when you need to support more screens.
final Map<String, ScreenHandler> screenHandlers = {
  'OrderChat': (ctx, data, {bool showSnackBar = false}) async {
    final details = ChatScreenArgs.mapForChatScreen(data);

    await pushNamed(
      ctx,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        username: details.username,
        isRegularOrder: details.isRegularOrder,
        orderId: details.orderId,
        photoFileUri: details.photoFileUri,
      ),
    );
  },
  'PostDetails': (ctx, data, {bool showSnackBar = true}) async {
    final details = PostDetails.mapForAcceptedPostScreen(data);
    await pushNamed(
      ctx,
      PostOrderDetailsPageBuilder.routeName,
      arguments: PostOrderDetailsPageBuilderArgs(
        postId: details.id,
        object: details,
        isRegularOrder: false,
        isOwnedByCustomer: false,
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  },
  'OrderDetails': (ctx, data, {bool showSnackBar = true}) async {
    const routeName = PostOrderDetailsPageBuilder.routeName;
    final obj = CustomerFullOrderDetails.fromJsonString(data).toOrderDetails();
    final arg = PostOrderDetailsPageBuilderArgs(
      object: obj,
      postId: obj.id,
      isRegularOrder: true,
      isOwnedByCustomer: obj.isCustomer,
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
  },
};