import 'package:flutter/widgets.dart';

import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../main.dart';
import '../../pages/task_order_details/post/customer/page.dart';
import '../../pages/task_order_details/regular/customer/page.dart';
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
      CustomerPostOrderDetailsPage.routeName,
      arguments: PostOrderDetailsPageArgs(
        postId: details.id,
        routeFrom: PostOrderDetailsRouteFrom.notification,
      ),
      // arguments: CustomerPostOrderDetailsPageArgs(
      //   id: details.id,
      //   title: details.title,
      //   content: details.content,
      //   createdOn: details.createdOn,
      //   fileUris: details.fileUris,
      //   status: details.status,
      // ),
    );
  },
  'OrderDetails': (ctx, data) async {
    const routeName = CustomerRegularOrderDetailsPage.routeName;
    final arg = CustomerFullOrderDetails.fromJsonString(data).toOrderDetails();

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
