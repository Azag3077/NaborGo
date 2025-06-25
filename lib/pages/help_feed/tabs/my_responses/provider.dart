import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/network/api_services/feed.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_response.dart';
import '../../../../providers/pagination.dart';
import '../../../../routers/app_routes.dart';
import '../../../post_request/page.dart';
import '../../../task_order_details/post/customer_new/page.dart';
import '../../../task_order_details/post/vendor/page.dart';
import '../../../task_order_details/state.dart';

final myResponseTabProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<FeedResponse>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedAsyncNotifier<FeedResponse> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<FeedResponse>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await FeedController.getAllUserResponses(
      pageSize: _pageSize,
      pageNumber: page,
    );
  }

  void updateStatus(int postId, RegularOrderStatus status) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.postId == postId).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = item.copyWith(status: status);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, FeedResponse feed) {
    pushNamed(
      context,
      PostOrderDetailsPageBuilder.routeName,
      arguments: PostOrderDetailsPageBuilderArgs(
        postId: feed.postId,
        isRegularOrder: false,
        isOwnedByCustomer: false,
        routedFrom: OrderDetailsRoutedFrom.myOrMyPostResponse,
      ),
    );

    // return;
    // pushNamed(
    //   context,
    //   VendorPostOrderDetailsPage.routeName,
    //   arguments: PostOrderDetailsPageBuilderArgs(
    //     postId: feed.postId,
    //     isRegularOrder: false,
    //     isOwnedByCustomer: false,
    //     routedFrom: OrderDetailsRoutedFrom.myOrMyPostResponse,
    //   ),
    // );
  }

  void onPostFeed(BuildContext context) =>
      pushNamed(context, PostRequestPage.routeName);
}
