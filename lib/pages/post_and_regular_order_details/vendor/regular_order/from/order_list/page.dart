import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../data/enums.dart';
import '../../../../../../utils/providers.dart';
import '../../../../../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../../../../orders/vendor/provider.dart';
import '../../../../components/progress_indicator.dart';
import '../../../../layouts/layouts.dart';
import '../../../../providers.dart';
import '../../components/action_buttons_layout.dart';
import '../../components/status_layout.dart';
import 'provider.dart';

class VendorRegularOrderDetailsPageFromOrderList extends ConsumerWidget {
  const VendorRegularOrderDetailsPageFromOrderList({
    super.key,
    required this.orderId,
    this.orderTab,
  });

  final String orderId;
  final OrderTab? orderTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(userProfileProvider)!;
    final unreadChatCounts = ref.watch(unreadOrderChatCountProvider);

    final pageProvider = orderDetailsPageStateProvider(orderId);
    final pageNotifier = ref.watch(pageProvider.notifier);
    final pageState = ref.watch(pageProvider);

    final ordersProvider = vendorOrdersFutureNotifierProvider;
    final data = ref.read(ordersProvider(orderTab)).value!.data;
    final prevOrderDetails = data.singleWhere((e) => e.id == orderId);

    final mainProvider = vendorRegularOrderFromOrderListProvider(orderId);
    final mainNotifier = ref.read(mainProvider.notifier);
    final async = ref.watch(mainProvider);
    final orderDetails = async.valueOrNull;

    final price = orderDetails?.price ?? prevOrderDetails.price;
    final status = orderDetails?.status ?? prevOrderDetails.status;
    final username = prevOrderDetails.otherPartyName;
    final isOnHold = orderDetails?.dispute != null || prevOrderDetails.onHold;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: Column(
        children: <Widget>[
          SilentReloadingProgressIndicator(pageState.isSilentlyReloading),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(mainProvider.future),
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
                children: <Widget>[
                  ServiceAndReferenceLayout(
                    service: orderDetails?.serviceName ??
                        prevOrderDetails.serviceAction,
                    reference: orderDetails?.reference,
                  ),

                  if (orderDetails != null)
                    VendorOrderStatusLayout(
                      details: orderDetails,
                      username: prevOrderDetails.otherPartyName,
                      currentUserId: currentUser.id,
                      isAccepting: pageState.isAccepting,
                      isDeclining: pageState.isDeclining,
                      onDeclineOrder: () =>
                          mainNotifier.onDeclineOrder(context),
                      onAcceptPrice: () =>
                          mainNotifier.onAcceptOrderPrice(context),
                      onAcceptOrder: () => mainNotifier.onAcceptOrder(context),
                      onProposePrice: () =>
                          mainNotifier.onSetOrderPrice(context, price),
                      onChatUser: () =>
                          mainNotifier.onChatUser(context, username),
                      onViewDisputeThread: () =>
                          mainNotifier.onChatUser(context, username),
                    ),
                  PosterProfileAndContactLayout(
                    userType: 'Customer',
                    imageUrl: prevOrderDetails.otherPartyPhotoFileUri,
                    username: prevOrderDetails.otherPartyName,
                    showStatus: !async.isLoading,
                    showContactIcons: !isOnHold,
                    status: status,
                    statusDateChanged: prevOrderDetails.statusDateChanged,
                    chatCount: unreadChatCounts[orderId],
                    // TODO: Replace with real value
                    averageRating: 2.3,
                    // TODO: Replace with real value
                    distance: 23,
                    onChatUser: () =>
                        mainNotifier.onChatUser(context, username),
                    onCallUser: () => mainNotifier.onCallUser(context),
                  ),
                  TaskDescriptionLayout(
                    title: orderDetails?.requestMessage ?? 'No description',
                  ),
                  TaskDateAndTimeLayout(prevOrderDetails.createdOn),
                  TaskLocationLayout(
                    address: orderDetails?.customerAddress,
                    onOpenMaps: () =>
                        mainNotifier.onOpenMaps(orderDetails!.customerAddress),
                  ),

                  if ((orderDetails?.fileUris ?? []).isNotEmpty)
                    AttachedImagesLayout(
                      imagesUrl: orderDetails!.fileUris,
                      imageGridIsExpanded: pageState.imageGridIsExpanded,
                      toggleImageGridExpansion:
                          pageNotifier.toggleImageGridExpansion,
                    ),
                  // InterestedHelpersLayout(
                  //   isLoading: false,
                  //   onRefresh: () async {},
                  //   interestedUsers: const [],
                  //   selectedOfferId: null,
                  //   isAcceptingOffer: false,
                  //   onAcceptOffer: (_) {},
                  //   onIgnoreOffer: (_) {},
                  //   onOfferProfile: (_) {},
                  // ),
                  CancelEditAndReportAProblemLayout(
                    isCanceling: pageState.isCanceling,
                    // Can never be true for this user.
                    isVendorPossiblyAwol: false,
                    isOnHold: isOnHold,
                    status: status,
                    onCancelOrder: () => mainNotifier.onCancelOrder(context),
                    onReportIssue: () => mainNotifier.onReportIssue(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ActionButtonsLayout(
        details: orderDetails,
        isCurrentUserCustomer: false,
        isLoading: pageState.isMarking,
        onPostOffer: () {},
        onMarkAsComplete: () {},
        onMarkInProgress: () => mainNotifier.onMarkAsInProgress(context),
      ),
    );
  }
}
