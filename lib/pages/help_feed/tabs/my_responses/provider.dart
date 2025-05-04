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
import '../../../post_order_details/page.dart';
import '../../../post_request/page.dart';
import '../../../task_order_details/page.dart';
import '../../../task_order_details/viewer/provider.dart';
import '../community/provider.dart';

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

  void onPressed(BuildContext context, FeedResponse feed) =>
      pushNamed(context, TaskOrderDetailPage.routeName,
          arguments: feed.toTaskDetails());


  void onThreeDot(BuildContext context, FeedResponse feed) {
    // showModalBottomSheet(
    //   context: context,
    //   builder: (_) {
    //     return UserResponseMoreOptionsBottomSheetContent(
    //       onShare: () => onShare(context, feed),
    //       onEdit: () => _onEdit(context, feed),
    //       onDelete: () => _onDelete(context, feed),
    //     );
    //   },
    // );
  }

  void _onEdit(BuildContext context, FeedResponse feed) =>
      pushReplacementNamed(context, PostRequestPage.routeName, arguments: feed);

  Future<void> _onDelete(BuildContext context, FeedResponse feed) async {
    pop(context);
    final canDelete = await showModalBottomSheet<bool?>(
      context: context,
      builder: (context) {
        return const ConfirmActionBottomSheetContent(
          title: 'Delete this response?',
          subtitle: 'Are you sure you want to delete this response?',
          icon: ImageAssetNames.trashCan,
          isError: true,
        );
      },
    );

    if (canDelete != true || !context.mounted) return;

    showSpinnerDialog(context);
    final result = await FeedController.deleteFeed(feed.id);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    ref.read(myResponseTabProvider.notifier).onRefresh();
    ref.read(communityTabProvider.notifier).onRefresh();
  }

  void onShare(BuildContext context, FeedResponse feed) {}

  void onOfferHelp(BuildContext context, FeedResponse feed) =>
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
