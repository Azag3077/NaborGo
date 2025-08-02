import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/network/api_services/feed.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_response.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/navigation_bar_screen/provider.dart';
import '../../post_and_regular_order_details/page.dart';
import '../providers.dart';

final myPostTabProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<UserFeed>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends FeedBaseNotifier<UserFeed> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<UserFeed>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await FeedController.getAllUserFeeds(
      pageSize: _pageSize,
      pageNumber: page,
    );
  }

  void updateStatus(int id, RegularOrderStatus status) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == id).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = item.copyWith(status: status);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void removeSingle(int postId) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    data.removeWhere((e) => e.id == postId);
    final value = state.value!.copyWith(data: [...data]);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, UserFeed details) {
    pushNamed(
      context,
      OrderDetailsPageBuilder.routeName,
      arguments: OrderDetailsPageBuilderArgs(
        postId: details.id,
        isRegularOrder: false,
        isOwnedByCurrentUser: true,
        routedFrom: PostOrderDetailsRoutedFrom.myOrMyPostResponse,
      ),
    );
  }

  void onOfferHelp(BuildContext context, int postId) => ref
      .read(navigationScreenProvider.notifier)
      .showOfferBottomSheet(context, postId);

  void onPostFeed(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).showPostBottomSheet(context);
}
