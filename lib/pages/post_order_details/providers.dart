import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/bottom_sheet_layout.dart';
import '../../data/enums.dart';
import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/customer_offer.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/router.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/orders_screen/customer/provider.dart';
import '../../utils/dail_contact.dart';
import '../../utils/toast.dart';
import '../help_feed/tabs/community/provider.dart';
import '../help_feed/tabs/my_post/provider.dart';
import '../help_feed/tabs/my_responses/provider.dart';

final postAddressAndFilesFutureProvider =
    FutureProvider.family<PostAddressAndFiles, int>((_, postId) async =>
        await CustomerOfferController.getPostAddressAndFiles(postId));

final postOffersFutureProvider = FutureProvider.family<PostOrderOffers, int>(
    (_, postId) async => await CustomerOfferController.getPostOffers(postId));

final customerPostDetailsFutureProvider =
    FutureProvider.family<CustomerPostDetails, int>((_, postId) async =>
        await CustomerOfferController.getVendorPostDetails(postId));

final vendorPostDetailsFutureProvider =
    FutureProvider.family<VendorPostDetails, int>((_, postId) async =>
        await CustomerOfferController.getCustomerPostDetails(postId));

final customerOrderDetailsFutureProvider =
    FutureProvider.family<OrderExtraDetails, String>((_, orderId) async =>
        await OrdersController.getCustomerOrderDetails(orderId, false));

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

  OrderDetails getPostDetailsFromOrderTabView(OrderTab? tab) {
    final d = ref.read(customerOrdersPageProvider(tab)).value!.data;
    return d.singleWhere((e) => arg is int && e.postId == arg || e.id == arg);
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
        isVendorOrder: false,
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
