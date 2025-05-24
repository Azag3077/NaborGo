import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../../data/network/api_services/feed.dart';
import '../../../../components/spinner.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_response.dart';
import '../../../../data/network/constants.dart';
import '../../../../pages/offer_help/page.dart';
import '../../../../providers/pagination.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../account/components/dialog.dart';
import '../../../post_request/page.dart';
import '../../../task_order_details/post/customer/page.dart';
import '../../../task_order_details/post/vendor/page.dart';
import '../my_post/provider.dart';
import 'components/bottom_sheet.dart';
import 'package:share_plus/share_plus.dart';

final communityTabProvider =
    AsyncNotifierProvider<_AsyncNotifier, PaginatedResponse<PostDetails>>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedAsyncNotifier<PostDetails> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<PostDetails>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    Position? position = await Geolocator.getLastKnownPosition();

    position ??= await Geolocator.getCurrentPosition();

    return await FeedController.getAllFeeds(
      pageSize: _pageSize,
      pageNumber: page,
      longitude: position.longitude,
      latitude: position.latitude,
    );
  }

  void updateStatus(int postId, FeedResponseStatus status) {
    if (!state.hasValue) return;

    final data = state.value!.data;
    final item = data.where((e) => e.id == postId).firstOrNull;

    if (item == null) return;

    data[data.indexOf(item)] =
        item.copyWith(status: status, hasSubmittedOffer: true);

    final value = state.value!.copyWith(data: data);
    state = AsyncData(value);
  }

  void onPressed(BuildContext context, PostDetails details) {
    final userProfile = ref.read(userProfileProvider);

    if (details.userId == userProfile!.id) {
      pushNamed(
        context,
        CustomerPostOrderDetailsPage.routeName,
        arguments: CustomerPostOrderDetailsPageArgs(
          id: details.id,
          title: details.title,
          content: details.content,
          createdOn: details.createdOn,
          fileUris: details.fileUris,
          status: FeedResponseStatus.$Pending,
        ),
      );
    } else {
      pushNamed(
        context,
        VendorPostOrderDetailsPage.routeName,
        arguments: details,
      );
    }
  }

  Future<void> onThreeDot(BuildContext context, PostDetails feed) async {
    final userProfile = ref.read(userProfileProvider);

    if (feed.userId == userProfile!.id) {
      return ref
          .read(myPostTabProvider.notifier)
          .onThreeDot(context, feed.toUserFeed())
          .ignore();
    }

    final reportAsSpam = await showModalBottomSheet<bool?>(
      context: context,
      builder: (_) => const FeedMoreOptionsBottomSheetContent(),
    );

    if (!context.mounted || reportAsSpam != true) return;

    final spamType = await showModalBottomSheet<int?>(
      context: context,
      builder: (_) => const ReportAsSpamBottomSheetContent(),
    );

    if (!context.mounted || spamType is! int || spamType.isNegative) return;

    _onReport(context, feed.id, spamType);
  }

  Future<void> _onReport(BuildContext context, int id, int type) async {
    showSpinnerDialog(context, canPop: true);
    final result = await FeedController.spamFeed(id, type);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    ref.read(communityTabProvider.notifier).onRefresh();
  }

  void onShare(BuildContext context, PostDetails feed) async {
    final link = '${baseUrl}deeplinks/posts/${feed.id}?api-version=1.0';
    await SharePlus.instance.share(
      ShareParams(
        text: 'Check out this post: $link',
        subject: feed.title,
      ),
    );
  }

  void onOfferHelp(BuildContext context, PostDetails feed) =>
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
