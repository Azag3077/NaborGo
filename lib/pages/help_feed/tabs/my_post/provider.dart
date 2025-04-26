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
import '../../../my_post_response/page.dart';
import '../../../post_request/page.dart';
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

  void onPressed(BuildContext context, UserFeed feed) =>
      pushNamed(context, MyPostResponsePage.routeName, arguments: feed);

  void onThreeDot(BuildContext context, UserFeed feed) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return UserFeedMoreOptionsBottomSheetContent(
          onShare: () => onShare(context, feed),
          onEdit: () => _onEdit(context, feed),
          onDelete: () => _onDelete(context, feed.id),
        );
      },
    );
  }

  void _onEdit(BuildContext context, UserFeed feed) =>
      pushReplacementNamed(context, PostRequestPage.routeName, arguments: feed);

  Future<void> _onDelete(BuildContext context, int detailsId) async {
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
