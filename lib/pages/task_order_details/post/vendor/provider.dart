import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../../../data/network/api_services/customer_offer.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../../offer_help/page.dart';
import '../../state.dart';

final vendorPostDetailsPageFutureProvider = FutureProvider.autoDispose
    .family<PostExtraDetailsOld, (int, FeedResponseStatus)>((ref, args) async {
  final id = args.$1;
  final status = args.$2;

  late final bool useAddressEndpoint;

  switch (status) {
    case FeedResponseStatus.$Available:
    case FeedResponseStatus.$Pending:
    case FeedResponseStatus.$Lost:
      useAddressEndpoint = true;
    case FeedResponseStatus.$Accepted:
    case FeedResponseStatus.$Active: // Will never be reached.
    case FeedResponseStatus.$AwaitingPayment:
    case FeedResponseStatus.$Completed:
      useAddressEndpoint = false;
  }

  return await CustomerOfferController.getPostExtraDetailsOld(
      id, useAddressEndpoint);
});

final vendorPostDetailsPageProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  void onPostOffer(BuildContext context, PostDetails details) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: details);

  Future<void> onMarkAsComplete(BuildContext context, int postId) async {
    showSpinnerDialog(context);

    final result = await OrdersController.completePostOrder(postId);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    const status = FeedResponseStatus.$AwaitingPayment;
    final notifier = _ref.read(myResponseTabProvider.notifier);
    notifier.updateStatus(postId, status);
  }
}

final isSilentlyReloadingStateProvider =
    StateProvider.family<bool, int>((_, __) => false);

final vendorPostOrderDetailsFutureProvider =
    AsyncNotifierProviderFamily<_Notifier, PostOrderDetails, int>(
        _Notifier.new);

class _Notifier extends FamilyAsyncNotifier<PostOrderDetails, int> {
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
        final data = ref.read(myResponseTabProvider).value!.data;
        final item = data.singleWhere((e) => e.postId == pageArgs.postId);
        orderDetails = PostOrderDetails(
          id: pageArgs.postId,
          title: item.postTitle,
          content: item.postContent,
          createdOn: item.createdOn,
          fileUris: [],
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
        // final result = await CustomerOfferController.getPostOffers(id);

        final result = await CustomerOfferController.getPostExtraDetailsOld(
            id, true);
        return orderDetails.copyWith(
          customerAddress: result.customerAddress,
          // offers: result.offers,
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
              vendorName: item.otherPartyName,
              vendorPhotoFileUri: item.otherPartyPhotoFileUri,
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
          // final result = await CustomerOfferController.getPostExtraDetails(id);
          final result = await CustomerOfferController.getPostExtraDetailsOld(
              id, false);
          return orderDetails.copyWith(
            customerAddress: result.customerAddress,
            // extraDetails: result,
          );
        }
    }
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(isSilentlyReloadingStateProvider(arg).notifier).state = true;
      await ref
          .refresh(vendorPostOrderDetailsFutureProvider(arg).future)
          .whenComplete(() {});

      ref.read(isSilentlyReloadingStateProvider(arg).notifier).state = false;
    });
  }
}
