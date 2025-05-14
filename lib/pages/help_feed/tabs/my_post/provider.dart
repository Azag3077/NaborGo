import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/network/api_services/feed.dart';
import '../../../../components/dialog.dart';
import '../../../../components/spinner.dart';
import '../../../../constants/asset_path.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_response.dart';
import '../../../../pages/offer_help/page.dart';
import '../../../../providers/pagination.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../account/components/dialog.dart';
import '../../../post_request/page.dart';
import '../../../task_order_details/post/customer/page.dart';
import '../community/provider.dart';
import 'components/bottom_sheet.dart';

final myPostTabProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<UserFeed>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedAsyncNotifier<UserFeed> {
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

  void updateStatus(int id, FeedResponseStatus status) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == id).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] = item.copyWith(status: status);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, UserFeed details) => pushNamed(
        context,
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

  Future<void> onThreeDot(BuildContext context, UserFeed feed) async {
    final result = await showModalBottomSheet<int?>(
      context: context,
      builder: (_) =>
          UserFeedMoreOptionsBottomSheetContent(canEdit: feed.status.isPending),
    );

    if (!context.mounted || result == null) return;

    if (result == 0) return onShare(context, feed);
    if (result == 1) return onEdit(context, feed);
    if (result == 2) return onDelete(context, feed.id);
  }

  void onEdit(BuildContext context, UserFeed details) =>
      pushNamed(context, PostRequestPage.routeName,
          arguments: PostRequestPageArgs(
            id: details.id,
            title: details.title,
            content: details.content,
            fileUris: details.fileUris,
          ));

  Future<void> onDelete(BuildContext context, int detailsId) async {
    final canDelete = await showModalBottomSheet<bool?>(
      context: context,
      builder: (context) {
        return const ConfirmActionBottomSheetContent(
          title: 'Delete this post?',
          subtitle: 'Are you sure you want to delete this post?',
          icon: ImageAssetNames.trashCan,
          isError: true,
        );
      },
    );

    if (canDelete != true || !context.mounted) return;

    showSpinnerDialog(context);
    final result = await FeedController.deleteFeed(detailsId);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    ref.read(myPostTabProvider.notifier).onRefresh();
    ref.read(communityTabProvider.notifier).onRefresh();
  }

  void onShare(BuildContext context, UserFeed feed) {}

  void onOfferHelp(BuildContext context, UserFeed feed) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: feed);

  void onPostFeed(BuildContext context) {
    if (ref.read(userProfileProvider)!.isGuest) {
      return showAdaptiveDialog(
        context: context,
        builder: (_) => const GuestSigninDialog(),
      ).ignore();
    }

    pushNamed(context, PostRequestPage.routeName);
  }
}
