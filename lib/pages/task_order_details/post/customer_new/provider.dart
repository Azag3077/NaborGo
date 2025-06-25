import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/bottom_sheet_layout.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_post/provider.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';

abstract class MyFamilyBaseNotifier<State, Arg>
    extends FamilyNotifier<State, Arg> {
  @override
  State build(Arg arg);

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // state = true;
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      // state = false;
    });
  }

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
