import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../data/enums.dart';
import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/customer_offer.dart';
import '../../data/network/api_services/feed.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';
import '../../screens/orders_screen/customer/provider.dart';
import '../../screens/orders_screen/vendor/provider.dart';
import '../../utils/dail_contact.dart';
import '../../utils/toast.dart';
import '../help_feed/community/provider.dart';
import '../help_feed/my_post/provider.dart';
import '../help_feed/my_responses/provider.dart';
import 'regular/customer/provider.dart';

final postAddressAndFilesFutureProvider =
    FutureProvider.family<PostAddressAndFiles, int>((_, postId) async =>
        await CustomerOfferController.getPostAddressAndFiles(postId));

final postOffersFutureProvider = FutureProvider.family<PostOrderOffers, int>(
    (_, postId) async => await CustomerOfferController.getPostOffers(postId));

final customerPostDetailsFutureProvider = AsyncNotifierProviderFamily<
    _CustomerPostDetailsNotifier,
    CustomerPostDetails,
    int>(_CustomerPostDetailsNotifier.new);

// final customerPostDetailsFutureProvider = AsyncNotifierProviderFamily<
//     _CustomerPostDetailsNotifier,
//     CustomerPostDetails,
//     int>(_CustomerPostDetailsNotifier.new);

class _CustomerPostDetailsNotifier
    extends FamilyAsyncNotifier<CustomerPostDetails, int> {
  @override
  FutureOr<CustomerPostDetails> build(int postId) async =>
      await CustomerOfferController.getVendorPostDetails(postId);

  void updateState(CustomerPostDetails value) => state = AsyncData(value);
}
//
// abstract class UpdatableFamilyAsyncNotifier<State, Arg>
//     extends FamilyAsyncNotifier<State, Arg> {
//   @override
//   FutureOr<State> build(Arg arg);
//
//   void updateState(State value) => state = AsyncData(value);
// }

final vendorPostDetailsFutureProvider =
    FutureProvider.family<VendorPostDetails, int>((_, postId) async =>
        await CustomerOfferController.getCustomerPostDetails(postId));

final customerOrderDetailsFutureProvider =
    FutureProvider.family<OrderExtraDetails, String>((_, orderId) async =>
        await OrdersController.getCustomerOrderDetails(orderId, false));

final customerPostOrderDetailsFutureProvider = FutureProvider.family<OrderDetails, String>((_, orderId) async {
      final orderDetailsRequest = OrderDetailsRequest(id: orderId, isPost: true);
      final OrderDetails orderDetails = await OrdersController.getFullOrderDetails(orderDetailsRequest);
      return orderDetails;
    });

final vendorPostDetailsByIdFutureProvider =
    FutureProvider.family<PostDetails, int>((_, postId) async {
  Position? pos = await Geolocator.getLastKnownPosition();
  pos ??= await Geolocator.getCurrentPosition();

  final result = await FeedController.getById(
    id: postId,
    latitude: pos.latitude,
    longitude: pos.longitude,
  );

  if (result.hasError) throw result.error!;

  return result.data!;
});

abstract class PostOrderDetailsBaseFamilyNotifier<State, Arg>
    extends FamilyNotifier<State, Arg> {
  @override
  State build(Arg arg);

  PostDetails get getPostDetailsFromCommunity {
    final data = ref.read(communityTabProvider).value!.data;
    return data.singleWhere((e) => e.id == arg);
  }

  UserFeed get getPostDetailsFromMyPost {
    final data = ref.read(myPostTabProvider).value!.data;
    return data.singleWhere((e) => e.id == arg);
  }

  FeedResponse get getPostDetailsFromMyResponse {
    final data = ref.read(myResponseTabProvider).value!.data;
    return data.singleWhere((e) => e.postId == arg);
  }

  OrderDetails getCustomerPostOrderFromOrderTabView(OrderTab? tab) {
    final d = ref.read(customerOrdersPageProvider(tab)).value!.data;
    return d.singleWhere((e) => arg is int && e.postId == arg || e.id == arg);
  }

  OrderDetails getVendorPostOrderFromOrderTabView(OrderTab? tab) {
    final d = ref.read(vendorOrdersFutureNotifierProvider(tab)).value!.data;
    final a =
        d.singleWhere((e) => arg is int && e.postId == arg || e.id == arg);
    return a.toOrderDetails();
  }

  void onChatUser(
    BuildContext context,
    String orderId,
    String username,
    String? profileImage,
  ) {
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isRegularOrder: false,
        orderId: orderId,
        username: username,
        photoFileUri: profileImage,
      ),
    );
  }

  void onCallUser(BuildContext context, String username) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call $username',
          pryButtonText: 'In-App Call',
          secButtonText: 'Dial Number',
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
