import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/router.dart';
import '../../../help_feed/tabs/my_post/provider.dart';
import '../../../post_request/page.dart';

final customerRegularOrderDetailsPageProvider =
    AutoDisposeAsyncNotifierProviderFamily<_Notifier, CustomerOrderDetails,
        String>(_Notifier.new);

class _Notifier
    extends AutoDisposeFamilyAsyncNotifier<CustomerOrderDetails, String> {
  @override
  Future<CustomerOrderDetails> build(String args) async {
    return await OrdersController.getCustomerOrderDetails(args);
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    final value =
        await ref.refresh(customerRegularOrderDetailsPageProvider(arg).future);
    state = AsyncData(value);
  }

  void onDelete(BuildContext context, int detailsId) =>
      ref.read(myPostTabProvider.notifier).onDelete(context, detailsId);

  void onShare(BuildContext context, UserFeed feed) =>
      ref.read(myPostTabProvider.notifier).onShare(context, feed);

  void onEdit(BuildContext context, UserFeed details) =>
      pushNamed(context, PostRequestPage.routeName, arguments: PostRequestPageArgs(
        id: details.id,
        title: details.title,
        content: details.content,
        fileUris: details.fileUris,
      ));
}
