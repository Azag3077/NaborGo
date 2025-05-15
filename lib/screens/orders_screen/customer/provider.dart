import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/models/feed.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../pages/task_order_details/post/customer/page.dart';
import '../../../pages/task_order_details/post/customer/provider.dart';
import '../../../pages/task_order_details/post/customer_order/page.dart';
import '../../../pages/task_order_details/regular/customer/page.dart';
import '../../../providers/pagination.dart';
import '../../../routers/app_routes.dart';
import '../../navigation_bar_screen/provider.dart';

final customerOrdersPageProvider = AsyncNotifierProviderFamily<_Notifier,
    PaginatedResponse<CustomerOrder>, RegularOrderStatus?>(_Notifier.new);

class _Notifier
    extends PaginatedFamilyAsyncNotifier<CustomerOrder, RegularOrderStatus?> {
  final _sizePerPage = 20;

  @override
  Future<PaginatedResponse<CustomerOrder>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await OrdersController.getCustomerOrders(
      status: arg?.label,
      pageSize: _sizePerPage,
      pageNumber: page,
    );
  }

  void onPressed(BuildContext context, CustomerOrder details) async {
    if (details.postId == null) {
      pushNamed(
        context,
        CustomerRegularOrderDetailsPage.routeName,
        arguments: details.id,
      );
    } else if (details.isCustomer) {
      ref.read(comingFromOrderStateProvider.notifier).state = true;
      pushNamed(
        context,
        CustomerPostOrderDetailsFromRegularPage.routeName,
        arguments: CustomerPostOrderDetailsFromRegularPageArgs(
          id: details.postId!,
          title: details.serviceAction,
          createdOn: details.createdOn,
          fileUris: [],
          status: FeedResponseStatus.parse(details.status.label),
        ),
      );
    } else {
      pushNamed(
        context,
        CustomerPostOrderDetailsPage.routeName,
        arguments: CustomerPostOrderDetailsPageArgs(
          id: details.postId!,
          title: details.serviceAction,
          // content: details.content,
          content: 'details.content',
          createdOn: details.createdOn,
          // fileUris: details.fileUris,
          fileUris: [],
          status: FeedResponseStatus.parse(details.status.label),
        ),
      );
    }
  }

  void onRequestVendor(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(context, 0);
}
