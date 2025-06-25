import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import r'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../data/network/api_services/feed.dart';
import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_response.dart';
import '../../../../data/network/constants.dart';
import '../../../../pages/offer_help/page.dart';
import '../../../../providers/pagination.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../account/provider.dart';
import '../../../post_request/page.dart';
import '../../../task_order_details/post/customer/page.dart';
import '../../../task_order_details/post/customer_new/page.dart';
import '../../../task_order_details/post/vendor/page.dart';
import '../../../task_order_details/state.dart';
import '../my_post/provider.dart';
import 'components/bottom_sheet.dart';

enum FilterKey {
  $Default,
  $Nearest,
  $Newest;

  String get label => name.replaceFirst('\$', '');
}

final filterKeysStateProvider =
    StateProvider<Set<FilterKey>>((_) => {FilterKey.$Default});

final isSilentlyReloadingStateProvider = StateProvider<bool>((_) => false);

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

    final filterKeys = ref.read(filterKeysStateProvider);
    final userId = ref.read(userProfileProvider)?.id;
    return await FeedController.getAllFeeds(
      pageSize: _pageSize,
      pageNumber: page,
      filterKeys: filterKeys.contains(FilterKey.$Default)
          ? []
          : filterKeys.map((e) => e.label).toList(),
      longitude: position.longitude,
      latitude: position.latitude,
      userId: userId,
    );
  }

  Future<void> onFilterTabSwitch(
    FilterKey filterKey,
    ScrollController controller,
  ) async {
    final filterKeys = ref.read(filterKeysStateProvider);

    if (filterKey == FilterKey.$Default) {
      ref.read(filterKeysStateProvider.notifier).state = {filterKey};

      if (filterKeys.contains(filterKey)) return;
    } else {
      filterKeys.remove(FilterKey.$Default);
      if (filterKeys.contains(filterKey)) {
        filterKeys.remove(filterKey);

        if (filterKeys.isEmpty) {
          filterKeys.add(FilterKey.$Default);
        }
      } else {
        filterKeys.add(filterKey);
      }
      ref.read(filterKeysStateProvider.notifier).state = filterKeys;
    }

    ref.read(isSilentlyReloadingStateProvider.notifier).state = true;
    final wasSuccessful = await onRefresh();
    ref.read(isSilentlyReloadingStateProvider.notifier).state = false;

    if (wasSuccessful == true) {
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.linear,
      );
    }
  }

  void updateStatus(int postId, RegularOrderStatus status) {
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

    pushNamed(
      context,
      PostOrderDetailsPageBuilder.routeName,
      arguments: PostOrderDetailsPageBuilderArgs(
        postId: details.id,
        isRegularOrder: false,
        isOwnedByCustomer: details.userId == userProfile!.id,
        routedFrom: OrderDetailsRoutedFrom.community,
      ),
    );

    return;

    // if (details.userId == userProfile!.id) {
    //   pushNamed(
    //     context,
    //     CustomerPostOrderDetailsPage.routeName,
    //     arguments: PostOrderDetailsPageArgsOld(
    //       postId: details.id,
    //       routeFrom: PostOrderDetailsRouteFrom.community,
    //     ),
    //   );
    // } else {
    //   pushNamed(
    //     context,
    //     VendorPostOrderDetailsPage.routeName,
    //     arguments: PostOrderDetailsPageArgs(
    //       postId: details.id,
    //       isRegularOrder: false,
    //       isOwnedByCustomer: details.userId == userProfile!.id,
    //       routedFrom: OrderDetailsRoutedFrom.community,
    //     ),
    //     // arguments: VendorPostOrderDetailsPageArgs(
    //     //   postId: details.id,
    //     //   routeFrom: VendorPostOrderDetailsRouteFrom.community,
    //     // ),
    //   );
    // }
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

    onRefresh();
  }

  void onShare(BuildContext context, PostDetails feed) async {
    final link = '${baseUrl}deeplinks/posts/${feed.id}';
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
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'post your request')) return;

    pushNamed(context, PostRequestPage.routeName);
  }
}
