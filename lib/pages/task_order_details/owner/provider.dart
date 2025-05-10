import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../components/webview.dart';
import '../../../data/models/feed.dart';
import '../../../data/models/offer.dart';
import '../../../data/network/api_services/customer_offer.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../routers/router.dart';
import '../../../utils/toast.dart';
import '../../help_feed/tabs/community/provider.dart';
import '../../help_feed/tabs/my_post/provider.dart';
import '../../post_request/page.dart';

final loadingStateProvider = StateProvider.autoDispose<Set<String>>((_) => {});

final ownerTaskOrderDetailPageProvider =
    AutoDisposeAsyncNotifierProviderFamily<_Notifier, CustomerOffers, int>(
        _Notifier.new);

class _Notifier extends AutoDisposeFamilyAsyncNotifier<CustomerOffers, int> {
  @override
  Future<CustomerOffers> build(int id) async {
    final taskDetails = ref.read(myPostTabProvider).valueOrNull;
    final details = taskDetails?.data.where((d) => d.id == id);
    final status = details?.firstOrNull?.status;

    bool isActive = false;

    if (status != null) {
      isActive = status.isActive || status.isAwaitingPayment;
    }

    final result =
        await CustomerOfferController.getCustomerOffers(id, isActive);

    ref.read(myPostTabProvider.notifier).onRefresh();

    return result;
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    final value =
        await ref.refresh(ownerTaskOrderDetailPageProvider(arg).future);
    state = AsyncData(value);
  }

  void onDelete(BuildContext context, int detailsId) =>
      ref.read(myPostTabProvider.notifier).onDelete(context, detailsId);

  void onShare(BuildContext context, UserFeed feed) =>
      ref.read(myPostTabProvider.notifier).onShare(context, feed);

  void onEdit(BuildContext context, UserFeed feed) =>
      pushNamed(context, PostRequestPage.routeName, arguments: feed);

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

    await ref.read(myPostTabProvider.notifier).onRefresh();
    ref.read(communityTabProvider.notifier).onRefresh();
    ref.invalidateSelf();
  }

  Future<void> onMakePayment(BuildContext context, int postId) async {
    showSpinnerDialog(context);
    final result = await OrdersController.generatePaymentLink(postId);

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
    showToast(result1.data!.label);
  }
}
