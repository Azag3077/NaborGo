import 'package:flutter/widgets.dart';

import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../main.dart';
import '../../pages/post_order_details/page.dart';
import '../../routers/router.dart';

typedef ScreenHandler = Future<void> Function(
  BuildContext context,
  Map<String, dynamic> data,
);

/// Maps FCM `data['screen']` values to navigation handlers.
/// Add new entries here when you need to support more screens.
final Map<String, ScreenHandler> screenHandlers = {
  'PostDetails': (ctx, data) async {
    final details = PostDetails.mapForAcceptedPostScreen(data);
    await pushNamed(
      ctx,
      PostOrderDetailsPageBuilder.routeName,
      arguments: PostOrderDetailsPageBuilderArgs(
        postId: details.id,
        isRegularOrder: false,
        isOwnedByCustomer: false, //TODO: Get actual value
        routedFrom: PostOrderDetailsRoutedFrom.notification,
      ),
    );
  },
  'OrderDetails': (ctx, data) async {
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
