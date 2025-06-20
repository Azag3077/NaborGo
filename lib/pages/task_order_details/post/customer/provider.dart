import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/bottom_sheet_layout.dart';
import '../../../../components/spinner.dart';
import '../../../../components/webview.dart';
import '../../../../constants/text_constants.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../../../data/network/api_services/customer_offer.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../data/network/storage/storage.dart';
import '../../../../routers/router.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_post/provider.dart';
import '../../../post_request/page.dart';
import '../../../rate_vendor/page.dart';
import '../../components/modals.dart';
import 'page.dart';

final loadingStateProvider = StateProvider.autoDispose<Set<String>>((_) => {});

final isSilentlyReloadingStateProvider =
    StateProvider.family<bool, int>((_, __) => false);

final postOrderDetailsPageArgsStateProvider =
    StateProvider<PostOrderDetailsPageArgs?>((_) => null);

final customerPostOrderDetailsFutureProvider =
    AsyncNotifierProviderFamily<_Notifier1, PostOrderDetails, int>(
        _Notifier1.new);

class _Notifier1 extends FamilyAsyncNotifier<PostOrderDetails, int> {
  @override
  Future<PostOrderDetails> build(int id) async {
    ref.onResume(_onResume);

    final pageArgs = ref.read(postOrderDetailsPageArgsStateProvider)!;
    late final PostOrderDetails orderDetails;
    late final OrderDetails item;

    switch (pageArgs.routeFrom) {
      case PostOrderDetailsRouteFrom.community:
        final data = ref.read(communityTabProvider).value!.data;
        final item = data.singleWhere((e) => e.id == pageArgs.postId);
        orderDetails = PostOrderDetails(
          id: pageArgs.postId,
          title: item.title,
          content: item.content,
          createdOn: item.createdOn,
          fileUris: item.fileUris,
          status: item.status,
        );

      case PostOrderDetailsRouteFrom.myPost:
        final data = ref.read(myPostTabProvider).value!.data;
        final item = data.singleWhere((e) => e.id == pageArgs.postId);
        orderDetails = PostOrderDetails(
          id: pageArgs.postId,
          title: item.title,
          content: item.content,
          createdOn: item.createdOn,
          fileUris: item.fileUris,
          status: item.status,
        );

      case PostOrderDetailsRouteFrom.order:
        final tab = pageArgs.tab;
        final data = ref.read(customerOrdersPageProvider(tab)).value!.data;
        item = data.singleWhere((e) => e.postId == pageArgs.postId);
        orderDetails = PostOrderDetails(
          id: pageArgs.postId,
          title: item.serviceAction,
          content: '',
          createdOn: item.createdOn,
          fileUris: [],
          // status: item.status,
          status: FeedResponseStatus.parse(item.status.label),
        );

      case PostOrderDetailsRouteFrom.notification:
        return pageArgs.orderDetails!;

      case PostOrderDetailsRouteFrom.id:
    }

    switch (orderDetails.status) {
      case FeedResponseStatus.$Available:
      case FeedResponseStatus.$Pending:
      case FeedResponseStatus.$Lost: // Will never be reached.
        final result = await CustomerOfferController.getPostOffers(id);
        return orderDetails.copyWith(
          customerAddress: result.customerAddress,
          offers: result.offers,
        );

      case FeedResponseStatus.$Accepted:
      case FeedResponseStatus.$Active:
      case FeedResponseStatus.$AwaitingPayment:
      case FeedResponseStatus.$Completed:
        if (pageArgs.routeFrom == PostOrderDetailsRouteFrom.order) {
          final result =
              await CustomerOfferController.getPostMinimalDetails(id);
          return orderDetails.copyWith(
            fileUris: result.fileUris,
            customerAddress: result.customerAddress,
            extraDetails: PostOrderExtraDetails(
              id: result.id,
              vendorName: item.vendorName,
              vendorPhotoFileUri: item.vendorPhotoFileUri,
              vendorAverageRating: result.vendorAverageRating,
              customerAddress: result.customerAddress,
              createdOn: item.createdOn,
              acceptedDate: result.acceptedDate,
              // completedDate: result.completedDate,
              status: item.status,
              price: item.price,
              hasReviewed: result.hasReviewed,
              dispute: result.dispute,
              statusDateChanged: item.statusDateChanged,
              reference: result.reference,
            ),
          );
        } else {
          final result = await CustomerOfferController.getPostExtraDetails(id);
          return orderDetails.copyWith(
            customerAddress: result.customerAddress,
            extraDetails: result,
          );
        }
    }
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(isSilentlyReloadingStateProvider(arg).notifier).state = true;
      await ref
          .refresh(customerPostOrderDetailsFutureProvider(arg).future)
          .whenComplete(() {});

      ref.read(isSilentlyReloadingStateProvider(arg).notifier).state = false;
    });
  }

// Future<void> retry() async {
//   state = const AsyncLoading();
//   final value =
//       await ref.refresh(customerPostOrderDetailsPageProvider(arg).future);
//   state = AsyncData(value);
// }
//
  void onDelete(BuildContext context) =>
      ref.read(myPostTabProvider.notifier).onDelete(context, arg);

  void onShare(BuildContext context) {}

// ref.read(myPostTabProvider.notifier).onShare(context, feed);

  void onEdit(BuildContext context) =>
      pushNamed(context, PostRequestPage.routeName,
          arguments: PostRequestPageArgs(
            id: arg,
            title: state.value!.title,
            content: state.value!.content,
            fileUris: state.value!.fileUris,
          ));

  Future<void> onIgnore(BuildContext context, int id) async {
    final userId = ref.read(userProfileProvider)!.id;
    final ignoreOfferKey = 'IgnoreOfferKey-$userId a';
    final skipDialog = await AppStorage.getBool(ignoreOfferKey);

    if (!context.mounted) return;

    if (!skipDialog) {
      final result = await showModalBottomSheet<(bool, bool)?>(
        context: context,
        showDragHandle: true,
        builder: (_) => IgnoreAlertModal(),
      );

      if (result == null) return;

      final (shouldIgnore, skipDialog) = result;

      if (skipDialog) AppStorage.updateBool(ignoreOfferKey, true);

      if (!shouldIgnore) return;
    }

    _addLoadingKey('Ignore$id');
    final result = await CustomerOfferController.ignoreCustomerOffer(id);
    _removeLoadingKey('Ignore$id');

    if (result.hasError) return showToast(result.error!.message);

    final offers = state.value!.offers;
    offers?.removeWhere((offer) => offer.id == id);
    final value = state.value!.copyWith(offers: offers);
    state = AsyncValue.data(value);
  }

  void _addLoadingKey(String key) => ref
      .read(loadingStateProvider.notifier)
      .update((state) => {...state, key});

  void _removeLoadingKey(String key) {
    final state = ref.read(loadingStateProvider).toList();
    state.remove(key);
    ref.read(loadingStateProvider.notifier).state = {...state};
  }

  Future<void> onAccept(BuildContext context, int id) async {
    final canAccept = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const AcceptAlertModal(),
    );

    if (canAccept != true) return;

    _addLoadingKey('Accept$id');
    final result = await CustomerOfferController.acceptCustomerOffer(id);
    _removeLoadingKey('Accept$id');

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request accepted!')),
    );

    const status = FeedResponseStatus.$Accepted;
    ref.read(myPostTabProvider.notifier).updateStatus(arg, status);
    ref.read(communityTabProvider.notifier).updateStatus(arg, status);
  }

  Future<void> onMakePayment(BuildContext context) async {
    showSpinnerDialog(context);
    final result = await OrdersController.generatePostOrderPaymentLink(arg);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    final queryParams = await pushNamed(
      context,
      WebViewPage.routeName,
      arguments: result.data!,
    );

    if (queryParams is! Map) return;

    final result1 = await OrdersController.verifyTransactions(
      transactionId: queryParams['transaction_id'],
      uniqueReference: queryParams['tx_ref'],
    );

    if (result.hasError) return showToast(result1.error!.message);

    ref.read(myPostTabProvider.notifier).onRefresh();
    showToast(result1.data!.status.label);
    const status = FeedResponseStatus.$Completed;
    ref.read(myPostTabProvider.notifier).updateStatus(arg, status);
  }

  void onReviewOrder(BuildContext context, String id) =>
      pushNamed(context, RateVendorPage.routeName, arguments: (id, false));

  void onChatUser(BuildContext context) {
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isVendorOrder: false,
        orderId: state.value!.extraDetails!.id,
        photoFileUri: state.value!.extraDetails!.vendorPhotoFileUri,
        username: state.value!.extraDetails!.vendorName,
      ),
    );
  }

  void onCallUser(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call ${state.value!.extraDetails!.vendorName}',
          pryButtonText: Work4MeText.inAppCall,
          secButtonText: Work4MeText.dialNumber,
          onPryButton: () {
            pop(context);
            showToast('Feature coming soon');
          },
          onSecButton: () {
            pop(context);
            dialContact('08143780745');
          },
        );
      },
    );
  }
}
