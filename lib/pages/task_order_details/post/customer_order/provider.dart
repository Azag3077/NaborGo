import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/bottom_sheet_layout.dart';
import '../../../../components/spinner.dart';
import '../../../../components/webview.dart';
import '../../../../constants/text_constants.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../../../data/network/api_services/customer_offer.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/router.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_post/provider.dart';
import '../../../post_request/page.dart';
import '../../../rate_vendor/page.dart';

final loadingStateProvider = StateProvider.autoDispose<Set<String>>((_) => {});

final customerPostOrderDetailsPageProvider =
    AutoDisposeAsyncNotifierProviderFamily<_Notifier, CustomerOffers,
        (int, FeedResponseStatus)>(_Notifier.new);

class _Notifier extends AutoDisposeFamilyAsyncNotifier<CustomerOffers,
    (int, FeedResponseStatus)> {
  @override
  Future<CustomerOffers> build((int, FeedResponseStatus) args) async {
    final id = args.$1;
    final status = args.$2;

    late final bool useAddressEndpoint;

    switch (status) {
      case FeedResponseStatus.$Available:
      case FeedResponseStatus.$Pending:
      case FeedResponseStatus.$Lost: // Will never be reached.
        useAddressEndpoint = true;
      case FeedResponseStatus.$Accepted:
      case FeedResponseStatus.$Active:
      case FeedResponseStatus.$AwaitingPayment:
      case FeedResponseStatus.$Completed:
        useAddressEndpoint = false;
    }

    return await CustomerOfferController.getCustomerOffers(
        id, useAddressEndpoint, true);
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    final value =
        await ref.refresh(customerPostOrderDetailsPageProvider(arg).future);
    state = AsyncData(value);
  }

  void onDelete(BuildContext context, int detailsId) =>
      ref.read(myPostTabProvider.notifier).onDelete(context, detailsId);

  void onShare(
    BuildContext context,
    feed,
    // CustomerPostOrderDetailsFromRegularPageArgs feed,
  ) {}

  // ref.read(myPostTabProvider.notifier).onShare(context, feed);

  void onEdit(
    BuildContext context,
    details,
    // CustomerPostOrderDetailsFromRegularPageArgs details,
  ) =>
      pushNamed(context, PostRequestPage.routeName,
          arguments: PostRequestPageArgs(
            id: details.id,
            title: details.title,
            content: details.content,
            fileUris: details.fileUris,
          ));

  Future<void> onIgnore(BuildContext context, int id) async {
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
    _addLoadingKey('Accept$id');
    final result = await CustomerOfferController.acceptCustomerOffer(id);
    _removeLoadingKey('Accept$id');

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request accepted!')),
    );

    const status = FeedResponseStatus.$Accepted;
    ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
    ref.read(communityTabProvider.notifier).updateStatus(arg.$1, status);
  }

  Future<void> onMakePayment(BuildContext context) async {
    showSpinnerDialog(context);
    final result = await OrdersController.generatePostOrderPaymentLink(arg.$1);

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
    ref.read(myPostTabProvider.notifier).updateStatus(arg.$1, status);
  }

  void onReviewOrder(BuildContext context, String id) =>
      pushNamed(context, RateVendorPage.routeName, arguments: (id, false));

  void onChatUser(BuildContext context, String id, String vendorName) {
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isVendorOrder: false,
        orderId: id,
        // photoFileUri: state.value!.vendorName,
        photoFileUri: null,
        username: vendorName,
      ),
    );
  }

  void onCallUser(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call ${state.value!.vendor!.vendorName}',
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
