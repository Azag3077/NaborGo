import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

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
import '../../../post_order_details/page.dart';
import '../../../post_request/page.dart';
import '../my_post/provider.dart';
import 'components/bottom_sheet.dart';

final communityTabProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<Feed>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedAsyncNotifier<Feed> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<Feed>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    final position = await Geolocator.getCurrentPosition();

    return await FeedController.getAllFeeds(
      pageSize: _pageSize,
      pageNumber: page,
      longitude: position.longitude,
      latitude: position.latitude,
    );
  }

  void onPressed(BuildContext context, Feed feed, bool isUserPost) {
    final routeName = isUserPost
        ? MyPostResponsePage.routeName
        : PostOrderDetailPage.routeName;

    final arguments = isUserPost ? feed.toUserFeed() : feed;

    pushNamed(context, routeName, arguments: arguments);
  }

  void onThreeDot(BuildContext context, Feed feed) {
    final userProfile = ref.read(userProfileProvider);

    if (feed.userId == userProfile!.id) {
      return ref
          .read(myPostTabProvider.notifier)
          .onThreeDot(context, feed.toUserFeed());
    }

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return FeedMoreOptionsBottomSheetContent(
          onReport: () => _onReport(context, feed),
        );
      },
    );
  }

  Future<void> _onReport(BuildContext context, Feed feed) async {
    pop(context);
    final canDelete = await showModalBottomSheet<bool?>(
      context: context,
      builder: (context) {
        return const ConfirmActionBottomSheetContent(
          title: 'Report this post?',
          subtitle: 'Are you sure you want to report this post?',
          icon: ImageAssetNames.trashCan,
          isError: true,
        );
      },
    );

    if (canDelete != true || !context.mounted) return;

    showSpinnerDialog(context, canPop: true);
    final result = await FeedController.spamFeed(feed.id);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    ref.read(communityTabProvider.notifier).onRefresh();
  }

  void onShare(BuildContext context, Feed feed) {}

  void onOfferHelp(BuildContext context, Feed feed) =>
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
