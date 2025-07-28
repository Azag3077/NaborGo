import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/enums.dart';
import '../../../../utils/providers.dart';
import '../../../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../../orders/customer/provider.dart';
import '../../components/progress_indicator.dart';
import '../../layouts/layouts.dart';
import '../../providers.dart';
import 'components/action_buttons_layout.dart';
import 'components/status_layout.dart';
import 'provider.dart';

class VendorRegularOrderPartialDetails {
  const VendorRegularOrderPartialDetails({
    required this.price,
    required this.status,
    required this.username,
    required this.profileImage,
    required this.isOnHold,
    required this.serviceAction,
    required this.statusDateChanged,
    required this.createdOn,
  });

  final num? price;
  final RegularOrderStatus status;
  final String username;
  final String? profileImage;
  final bool isOnHold;
  final String serviceAction;
  final DateTime? statusDateChanged;
  final DateTime createdOn;
}

class _FromData extends StatelessWidget {
  const _FromData({
    required this.orderId,
    required this.data,
  });

  final String orderId;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final s = data['status'];
    final status = s is String
        ? RegularOrderStatus.parse(s)
        : RegularOrderStatus.parseFromIndex(s);

    final partialDetails = VendorRegularOrderPartialDetails(
      price: data['price'],
      status: status,
      username: data['otherPartyName'],
      profileImage: data['otherPartyPhotoFileUri'],
      isOnHold: data['onHold'],
      serviceAction: data['serviceAction'],
      statusDateChanged: DateTime.parse(data['statusDateChanged']),
      createdOn: DateTime.parse(data['createdOn']),
    );

    return _MainPage(
      orderId: orderId,
      partialDetails: partialDetails,
    );
  }
}

class _FromOrderList extends ConsumerWidget {
  const _FromOrderList({
    required this.orderId,
    required this.orderTab,
  });

  final String orderId;
  final OrderTab? orderTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersProvider = customerOrdersPageProvider;
    final data = ref.read(ordersProvider(orderTab)).value!.data;
    final prevOrderDetails = data.singleWhere((e) => e.id == orderId);

    final partialDetails = VendorRegularOrderPartialDetails(
      price: prevOrderDetails.price,
      status: prevOrderDetails.status,
      username: prevOrderDetails.otherPartyName,
      profileImage: prevOrderDetails.otherPartyPhotoFileUri,
      isOnHold: prevOrderDetails.onHold,
      serviceAction: prevOrderDetails.serviceAction,
      statusDateChanged: prevOrderDetails.statusDateChanged,
      createdOn: prevOrderDetails.createdOn,
    );

    return _MainPage(
      orderId: orderId,
      partialDetails: partialDetails,
    );
  }
}

class CustomerRegularOrderDetailsPage extends StatelessWidget {
  const CustomerRegularOrderDetailsPage({
    super.key,
    required this.orderId,
    required this.orderTab,
    required this.data,
  });

  final String orderId;
  final OrderTab? orderTab;
  final Map<String, dynamic>? data;

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return _FromOrderList(
        orderId: orderId,
        orderTab: orderTab,
      );
    }
    return _FromData(
      orderId: orderId,
      data: data!,
    );
  }
}

class _MainPage extends ConsumerWidget {
  const _MainPage({
    required this.orderId,
    required this.partialDetails,
  });

  final String orderId;
  final VendorRegularOrderPartialDetails partialDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(userProfileProvider)!;
    final unreadChatCounts = ref.watch(unreadOrderChatCountProvider)[orderId];

    /// The provider that belongs to all order details page.
    ///
    /// Function:
    /// Its state and notifier object are used by all order details page.
    final mainProvider = orderDetailsPageStateProvider(orderId);
    final mainNotifier = ref.watch(mainProvider.notifier);
    final mainState = ref.watch(mainProvider);

    /// The provider attached to this this very.
    ///
    /// Function:
    /// The provider is used to fetch the full details of the order.
    final pageProvider =
        customerRegularOrderDetailsAsyncNotifierProvider(orderId);
    final pageNotifier = ref.read(pageProvider.notifier);
    final async = ref.watch(pageProvider);
    final orderDetails = async.valueOrNull;

    /// Extract some needed values from the latest state (the page provider).
    /// Fallback to the parent state if not available yet.
    final price = orderDetails?.price ?? partialDetails.price;
    final status = orderDetails?.status ?? partialDetails.status;
    final username = partialDetails.username;
    final profileImage = partialDetails.profileImage;
    final isOnHold = orderDetails?.dispute != null || partialDetails.isOnHold;
    final service = orderDetails?.serviceName ?? partialDetails.serviceAction;
    final statusDateChanged =
        partialDetails.statusDateChanged ?? partialDetails.createdOn;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: Column(
        children: <Widget>[
          SilentReloadingProgressIndicator(mainState.isSilentlyReloading),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(pageProvider.future),
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
                children: <Widget>[
                  ServiceAndReferenceLayout(
                    service: service,
                    reference: orderDetails?.reference,
                  ),
                  if (!mainState.isSilentlyReloading)
                    CustomerOrderStatusLayout(
                      details: orderDetails,
                      username: username,
                      currentUserId: currentUser.id,
                      isAccepting: mainState.isAccepting,
                      isCanceling: mainState.isCanceling,
                      isConfirmingProgress: mainState.isConfirmingProgress,
                      isReportingNotStarted: mainState.isReportingNotStarted,
                      onAcceptPrice: () =>
                          pageNotifier.onAcceptOrderPrice(context),
                      onCancelOrder: () => pageNotifier.onCancelOrder(context),
                      onProposePrice: () =>
                          pageNotifier.onSetOrderPrice(context, price),
                      onChatUser: () => mainNotifier.enterUserChatPage(
                          context, username, profileImage, false),
                      onViewDisputeThread: () =>
                          mainNotifier.enterDisputeThreadPage(context, false),
                      onConfirmInProgress: () =>
                          pageNotifier.onConfirmInProgress(context),
                      onServiceHasStarted: () =>
                          pageNotifier.onServiceHasStarted(context),
                    ),
                  PosterProfileAndContactLayout(
                    userType: 'Vendor',
                    imageUrl: profileImage,
                    username: username,
                    showStatus: !async.isLoading,
                    showContactIcons: !isOnHold,
                    status: status,
                    statusDateChanged: statusDateChanged,
                    chatCount: unreadChatCounts,
                    // TODO: Replace with real value
                    averageRating: 2.3,
                    // TODO: Replace with real value
                    distance: 23,
                    onChatUser: () => mainNotifier.enterUserChatPage(
                        context, username, profileImage, false),
                    onCallUser: () =>
                        mainNotifier.showCallUserModal(context, username),
                  ),
                  TaskDescriptionLayout(
                    title: orderDetails?.requestMessage ?? 'No description',
                    onEdit: status.isPending || status.isAvailable
                        ? () => pageNotifier.onEdit(context)
                        : null,
                  ),
                  TaskDateAndTimeLayout(partialDetails.createdOn),
                  TaskLocationLayout(
                    title: 'My Location',
                    address: orderDetails?.customerAddress,
                    onOpenMaps: () => mainNotifier
                        .openUserAddressOnMap(orderDetails!.customerAddress),
                  ),
                  if (orderDetails?.priceAgreed == true) PriceLayout(price),
                  if ((orderDetails?.fileUris ?? []).isNotEmpty)
                    AttachedImagesLayout(
                      imagesUrl: orderDetails!.fileUris,
                      imageGridIsExpanded: mainState.imageGridIsExpanded,
                      toggleImageGridExpansion:
                          mainNotifier.toggleImageGridExpansion,
                    ),
                  CancelEditAndReportAProblemLayout(
                    isCanceling: mainState.isCanceling,
                    isVendorPossiblyAwol:
                        orderDetails?.isVendorPossiblyAwol ?? false,
                    isOnHold: isOnHold,
                    status: status,
                    onCancelOrder: () => pageNotifier.onCancelOrder(context),
                    onReportIssue: () => pageNotifier.onReportIssue(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomerActionButtonsLayout(
        details: orderDetails,
        isLoading: mainState.isMarking,
        onMakePayment: () => pageNotifier.onMakePayment(context),
        onWhereIsMyVendor: () =>
            pageNotifier.onWhereIsMyVendor(context, username),
        onReviewOrder: () => pageNotifier.onReviewOrder(context),
      ),
    );
  }
}
