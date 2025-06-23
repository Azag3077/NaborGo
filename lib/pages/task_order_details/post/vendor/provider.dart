import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/bottom_sheet_layout.dart';
import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../../offer_help/page.dart';

final vendorPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, _State, int>(_Notifier.new);

class _State {
  const _State({
    this.isLoadingSilently = false,
    this.expandBottomSheet = true,
  });

  final bool isLoadingSilently;
  final bool expandBottomSheet;

  _State copyWith({
    bool? isLoadingSilently,
    bool? expandBottomSheet,
  }) {
    return _State(
      isLoadingSilently: isLoadingSilently ?? this.isLoadingSilently,
      expandBottomSheet: expandBottomSheet ?? this.expandBottomSheet,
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

  void toggleExpandButton() =>
      state = state.copyWith(expandBottomSheet: !state.expandBottomSheet);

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
