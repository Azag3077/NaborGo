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
import '../../../../screens/navigation_bar_screen/provider.dart';
import '../../post_and_regular_order_details/page.dart';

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

  void removeSingle(int offerId) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    data.removeWhere((e) => e.id == offerId);
    final value = state.value!.copyWith(data: [...data]);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, FeedResponse feed) {
    pushNamed(
      context,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: feed.postId,
        isRegularOrder: false,
        isOwnedByCurrentUser: false,
        routedFrom: PostOrderDetailsRoutedFrom.myOrMyPostResponse,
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
      ref.read(navigationScreenProvider.notifier).showPostBottomSheet(context);
}
