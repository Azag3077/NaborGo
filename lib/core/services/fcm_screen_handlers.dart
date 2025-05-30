import 'package:flutter/widgets.dart';

import '../../data/enums.dart';
import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../pages/task_order_details/post/customer/page.dart';
import '../../pages/task_order_details/regular/customer/page.dart';
import '../../pages/task_order_details/regular/customer/pre_page.dart';
import '../../routers/router.dart';

typedef ScreenHandler = Future<void> Function(
  BuildContext context,
  Map<String, dynamic> data,
);

/// Maps FCM `data['screen']` values to navigation handlers.
/// Add new entries here when you need to support more screens.
final Map<String, ScreenHandler> screenHandlers = {
  'AcceptedPost': (ctx, data) async {
    final details = PostDetails.mapForAcceptedPostScreen(data);
    await pushNamed(
      ctx,
      CustomerPostOrderDetailsPage.routeName,
      arguments: CustomerPostOrderDetailsPageArgs(
        id: details.id,
        title: details.title,
        content: details.content,
        createdOn: details.createdOn,
        fileUris: details.fileUris,
        status: details.status,
      ),
    );
  },
  'ProposedPrice': (ctx, data) async {
    final details =
        CustomerFullOrderDetails.fromJsonString(data).toOrderDetails();
    await pushNamed(
      ctx,
      CustomerRegularOrderDetailsPrePage.routeName,
      arguments: details,
    );
  },
  'CompletedOrder': (ctx, data) async {
    final details = CustomerFullOrderDetails.fromJsonString(data);
    await pushNamed(
      ctx,
      CustomerRegularOrderDetailsPage.routeName,
      arguments: (null, OrderTab.$Completed, details),
    );
  },
  'CancelledOrder': (ctx, data) async {
    final details =
        CustomerFullOrderDetails.fromJsonString(data).toOrderDetails();
    await pushNamed(
      ctx,
      CustomerRegularOrderDetailsPrePage.routeName,
      arguments: details,
    );
  },
};
