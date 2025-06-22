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

class _State {
  const _State({
    required this.profileImage,
    required this.username,
    required this.createdOn,
    this.distance,
    required this.status,
    required this.title,
    required this.content,
    this.address,
    this.imageUrls = const [],
    this.price,
    this.acceptedDate,
  });

  final String? profileImage;
  final String username;
  final DateTime createdOn;
  final String? distance; // Not in response
  final FeedResponseStatus? status;
  final String title;
  final String? content; // Not in order
  final String? address; // Not in community, response and order
  final List<String> imageUrls; // Not in response and order
  final num? price; // Not in community, response and order
  final DateTime? acceptedDate; // Not in community and response and order
}

final azagTempStateProvider =
    StateProvider.family<_State?, int>((_, __) => null);

final vendorPostOrderDetailsFutureProvider =
    AsyncNotifierProviderFamily<_Notifier, VendorPostOrderDetails, int>(
        _Notifier.new);

class _Notifier extends FamilyAsyncNotifier<VendorPostOrderDetails, int> {
  PostDetails? _postDetailsFromCommunity;

  @override
  Future<VendorPostOrderDetails> build(int id) async {
    ref.onResume(_onResume);

    final pageArgs = ref.read(vendorPostOrderDetailsPageArgsStateProvider)!;
    late final VendorPostOrderDetails orderDetails;
    late final OrderDetails item;

    switch (pageArgs.routeFrom) {
      case VendorPostOrderDetailsRouteFrom.community:
        final data = ref.read(communityTabProvider).value!.data;
        final item = data.singleWhere((e) => e.id == pageArgs.postId);
        _postDetailsFromCommunity = item;
        orderDetails = VendorPostOrderDetails(
          id: pageArgs.postId,
          title: item.title,
          content: item.content,
          createdOn: item.createdOn,
          fileUris: item.fileUris,
          status: item.status,
        );

        final value = _State(
          profileImage: item.customerPhotoFileUri,
          username: item.customerName,
          createdOn: item.createdOn,
          // distance: item.distance,
          status: item.status,
          title: item.title,
          content: item.content,
          // address: item.address,
          imageUrls: item.fileUris,
          // price: item.price,
          // acceptedDate: item.acceptedDate,
        );
        // ref.read(azagTempStateProvider(id).notifier).state = value;

      case VendorPostOrderDetailsRouteFrom.myResponse:
        final data = ref.read(myResponseTabProvider).value!.data;
        final item = data.singleWhere((e) => e.postId == pageArgs.postId);
        orderDetails = VendorPostOrderDetails(
          id: pageArgs.postId,
          title: item.postTitle,
          content: item.postContent,
          createdOn: item.createdOn,
          fileUris: [],
          status: item.status,
        );

      case VendorPostOrderDetailsRouteFrom.order:
        final tab = pageArgs.tab;
        final data = ref.read(customerOrdersPageProvider(tab)).value!.data;
        item = data.singleWhere((e) => e.postId == pageArgs.postId);
        orderDetails = VendorPostOrderDetails(
          id: pageArgs.postId,
          title: item.serviceAction,
          content: '',
          createdOn: item.createdOn,
          fileUris: [],
          status: FeedResponseStatus.parse(item.status.label),
        );

      case VendorPostOrderDetailsRouteFrom.notification:
        return pageArgs.orderDetails!;

      case VendorPostOrderDetailsRouteFrom.id:
    }

    switch (orderDetails.status) {
      case FeedResponseStatus.$Available:
      case FeedResponseStatus.$Pending:
      case FeedResponseStatus.$Lost: // Will never be reached.
        // final result = await CustomerOfferController.getPostOffers(id);

        final result =
            await CustomerOfferController.getPostExtraDetailsOld(id, true);
        return orderDetails.copyWith(
          customerAddress: result.customerAddress,
        );

      case FeedResponseStatus.$Accepted:
      case FeedResponseStatus.$Active:
      case FeedResponseStatus.$AwaitingPayment:
      case FeedResponseStatus.$Completed:
        if (pageArgs.routeFrom == VendorPostOrderDetailsRouteFrom.order) {
          final result =
              await CustomerOfferController.getPostMinimalDetails(id);
          return orderDetails.copyWith(
            fileUris: result.fileUris,
            customerAddress: result.customerAddress,
            extraDetails: VendorPostOrderExtraDetails(
              id: result.id,
              customerName: item.otherPartyName,
              customerPhotoFileUri: item.otherPartyPhotoFileUri,
              customerAverageRating: result.vendorAverageRating,
              customerAddress: result.customerAddress,
              createdOn: item.createdOn,
              acceptedDate: result.acceptedDate,
              // completedDate: result.completedDate,
              status: item.status,
              price: item.price,
              // hasReviewed: result.hasReviewed,
              dispute: result.dispute,
              // statusDateChanged: item.statusDateChanged,
              reference: result.reference,
              fileUris: [],
            ),
          );
        } else {
          final result =
              await CustomerOfferController.getVendorPostExtraDetails(id);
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
          .refresh(vendorPostOrderDetailsFutureProvider(arg).future)
          .whenComplete(() {});

      ref.read(isSilentlyReloadingStateProvider(arg).notifier).state = false;
    });
  }

  void onPostOffer(BuildContext context) =>
      pushNamed(context, OfferHelpPage.routeName,
          arguments: _postDetailsFromCommunity);

  Future<void> onMarkAsComplete(BuildContext context) async {
    showSpinnerDialog(context);

    final result = await OrdersController.completePostOrder(state.value!.id);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    const status = FeedResponseStatus.$AwaitingPayment;
    final notifier = ref.read(myResponseTabProvider.notifier);
    notifier.updateStatus(state.value!.id, status);
  }
}
