import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/bottom_sheet_layout.dart';
import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../../../data/network/api_services/customer_offer.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../data/network/storage/storage.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_post/provider.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../../offer_help/page.dart';
import '../../components/modals.dart';
import '../../providers.dart';

final vendorPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, _State, int>(_Notifier.new);

class _State {
  const _State({
    this.isLoadingSilently = false,
    this.expandBottomSheet = true,
    this.selectedOfferId,
    this.isAcceptingOffer,
  });

  final bool isLoadingSilently;
  final bool expandBottomSheet;
  final int? selectedOfferId;
  final bool? isAcceptingOffer;

  _State copyWith({
    bool? isLoadingSilently,
    bool? expandBottomSheet,
    int? selectedOfferId,
    bool? isAcceptingOffer,
    bool clearOffer = false,
  }) {
    return _State(
      isLoadingSilently: isLoadingSilently ?? this.isLoadingSilently,
      expandBottomSheet: expandBottomSheet ?? this.expandBottomSheet,
      selectedOfferId:
          clearOffer ? null : selectedOfferId ?? this.selectedOfferId,
      isAcceptingOffer:
          clearOffer ? null : isAcceptingOffer ?? this.isAcceptingOffer,
    );
  }
}

class _Notifier extends FamilyNotifier<_State, int> {
  @override
  _State build(int arg) {
    ref.onResume(_onResume);
    return const _State();
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      state = state.copyWith(isLoadingSilently: true);
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  void onOfferProfile(BuildContext context, InterestedHelper offer) {}

  Future<void> onIgnoreOffer(BuildContext context, int offerId) async {
    final userId = ref.read(userProfileProvider)!.id;
    final ignoreOfferKey = 'IgnoreOfferKeysAs-$userId';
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

    state = state.copyWith(selectedOfferId: offerId, isAcceptingOffer: false);
    final result = await CustomerOfferController.ignoreCustomerOffer(offerId);
    state = state.copyWith(clearOffer: true);

    if (result.hasError) return showToast(result.error!.message);

    ref.invalidate(postOffersFutureProvider(arg));
  }

  Future<void> onAcceptOffer(BuildContext context, int offerId) async {
    if (state.isAcceptingOffer == true) {
      return showToast('You can\' accepting another offer');
    }

    final canAccept = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const AcceptAlertModal(),
    );

    if (canAccept != true) return;

    state = state.copyWith(selectedOfferId: offerId, isAcceptingOffer: true);
    final result = await CustomerOfferController.acceptCustomerOffer(offerId);
    state = state.copyWith(clearOffer: true);

    if (result.hasError) return showToast(result.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request accepted!')),
    );

    const status = FeedResponseStatus.$Accepted;
    if (ref.exists(myPostTabProvider)) {
      ref.read(myPostTabProvider.notifier).updateStatus(arg, status);
    }
    if (ref.exists(communityTabProvider)) {
      ref.read(communityTabProvider.notifier).updateStatus(arg, status);
    }
  }

  PostDetails get getPostDetailsFromCommunity {
    final data = ref.read(communityTabProvider).value!.data;
    return data.singleWhere((e) => e.id == arg);
  }

  OrderDetails getPostDetailsFromOrderTabView(OrderTab? tab) {
    final data = ref.read(customerOrdersPageProvider(tab)).value!.data;
    return data.singleWhere((e) => e.postId == arg);
  }

  FeedResponse get getPostDetailsFromMyResponse {
    final data = ref.read(myResponseTabProvider).value!.data;
    return data.singleWhere((e) => e.postId == arg);
  }

  UserFeed get getPostDetailsFromMyPost {
    final data = ref.read(myPostTabProvider).value!.data;
    return data.singleWhere((e) => e.id == arg);
  }

  void toggleExpandButton() =>
      state = state.copyWith(expandBottomSheet: !state.expandBottomSheet);

  void onBaseActionButton(
    BuildContext context,
    RegularOrderStatus status,
    bool isCustomer,
  ) {
    if (isCustomer) {
      switch (status) {
        case RegularOrderStatus.$Created:
        case RegularOrderStatus.$Accepted:
        case RegularOrderStatus.$PendingStartConfirmation:
        case RegularOrderStatus.$Started:
        case RegularOrderStatus.$AwaitingPayment:
          // _onMakePayment(context);
        case RegularOrderStatus.$Completed:
        case RegularOrderStatus.$Rejected:
        case RegularOrderStatus.$Cancelled:
        case RegularOrderStatus.$Available:
        case RegularOrderStatus.$Pending:
        case RegularOrderStatus.$Active:
        case RegularOrderStatus.$Lost:
      }
    } else {
      switch (status) {
        case RegularOrderStatus.$Created:
        case RegularOrderStatus.$Accepted:
        case RegularOrderStatus.$PendingStartConfirmation:
        case RegularOrderStatus.$Started:
        case RegularOrderStatus.$AwaitingPayment:
        case RegularOrderStatus.$Completed:
        case RegularOrderStatus.$Rejected:
        case RegularOrderStatus.$Cancelled:
        case RegularOrderStatus.$Available:
        case RegularOrderStatus.$Pending:
        case RegularOrderStatus.$Active:
        case RegularOrderStatus.$Lost:
      }
    }
  }

  void onPostOffer(BuildContext context) =>
      pushNamed(context, OfferHelpPage.routeName,
          arguments: getPostDetailsFromCommunity);

  Future<void> onMarkAsComplete(BuildContext context) async {
    showSpinnerDialog(context);

    final result = await OrdersController.completePostOrder(arg);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    const status = FeedResponseStatus.$AwaitingPayment;
    final notifier = ref.read(myResponseTabProvider.notifier);
    notifier.updateStatus(arg, status);
  }

  void onChatUser(BuildContext context) {
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isVendorOrder: false,
        orderId: arg.toString(),
        photoFileUri: '',
        username: 'vendorName',
      ),
    );
  }

  void onCallUser(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call vendorName',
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
