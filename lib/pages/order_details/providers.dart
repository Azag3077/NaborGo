import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../data/models/feed.dart';
import '../../data/models/offer.dart';
import '../../data/models/orders.dart';
import '../../data/network/api_services/customer_offer.dart';
import '../../data/network/api_services/feed.dart';
import '../../data/network/api_services/orders.dart';
import '../../pages/orders/customer/provider.dart';
import '../../pages/orders/vendor/provider.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_screen_args.dart';
import '../../utils/dail_contact.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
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
    FutureProvider.family<CustomerOrderDetails, String>((_, orderId) async =>
        await OrdersController.getCustomerOrderDetails(orderId, false, false));

final customerPostOrderDetailsFutureProvider =
    FutureProvider.family<RegularOrder, String>((_, orderId) async {
  final orderDetailsRequest = OrderDetailsRequest(id: orderId, isPost: true);
  final RegularOrder orderDetails =
      await OrdersController.getFullOrderDetails(orderDetailsRequest);
  return orderDetails;
});

final vendorPostDetailsByIdFutureProvider =
    FutureProvider.family<PostDetails, int>((ref, postId) async {
  Position? pos = await Geolocator.getLastKnownPosition();
  pos ??= await Geolocator.getCurrentPosition();

  final user = ref.watch(userProfileProvider);
  final result = await FeedController.getById(
    id: postId,
    userId: user?.id ?? '',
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
    final data = ref.watch(myPostTabProvider).value!.data;
    return data.singleWhere((e) => e.id == arg);
  }

  FeedResponse get getPostDetailsFromMyResponse {
    final data = ref.read(myResponseTabProvider).value!.data;
    return data.singleWhere((e) => e.postId == arg);
  }

  RegularOrder getPostOrderFromOrderTabView() {
    final userRole = ref.read(userProfileProvider)!.roleNames.first;

    final provider = userRole.isVendor
        ? vendorOrdersPageProvider
        : customerOrdersPageProvider;
    final d = ref.read(provider).value!.data;
    return d.singleWhere((e) => arg is int && e.postId == arg || e.id == arg);
  }

  void onChatUser(
    BuildContext context,
    String orderId,
    String username,
    String? profileImage, [
    String? phoneNumber,
  ]) {
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isRegularOrder: false,
        orderId: orderId,
        username: username,
        photoFileUri: profileImage,
        phoneNumber: phoneNumber,
      ),
    );
  }

  void onCallUser(BuildContext context, String username, [String? phoneNumber]) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call $username',
          pryButtonText: 'In-App Call',
          secButtonText: 'Dial Number',
          onPryButton: () {
            pop(context);
            showSnackBar('Feature coming soon');
          },
          onSecButton: () {
            pop(context);
            if (phoneNumber != null && phoneNumber.isNotEmpty) {
              dialContact(phoneNumber);
            } else {
              showSnackBar('Phone number not available');
            }
          },
        );
      },
    );
  }

  void openUserAddressOnMap(String address) => openAddressOnMap(address);
}
