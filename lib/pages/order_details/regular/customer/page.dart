// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../components/animated_widgets.dart';
// import '../../../../components/app_buttons.dart';
// import '../../../../constants/color_constants.dart';
// import '../../../../data/enums.dart';
// import '../../../../data/models/orders.dart';
// import '../../../../pages/orders/customer/provider.dart';
// import '../../../../utils/providers.dart';
// import '../../../post_and_regular_order_details/layouts/service_and_reference.dart';
// import '../../components/service_and_ref_row.dart';
// import '../../components/shared_detail_layout.dart';
// import '../../../post_and_regular_order_details/page.dart';
// import '../components/banner.dart';
// import '../components/base_button.dart';
// import '../components/profile_and_contact_row.dart';
// import 'provider.dart';
//
// final _isInitializedStateProvider =
//     StateProvider.family<bool, String>((_, __) => false);
//
// class CustomerOrderDetailsPage extends ConsumerStatefulWidget {
//   const CustomerOrderDetailsPage({
//     super.key,
//     required this.orderId,
//     required this.routedFrom,
//     this.orderTab,
//     this.orderDetails,
//   });
//
//   final String orderId;
//   final OrderTab? orderTab;
//   final PostOrderDetailsRoutedFrom routedFrom;
//   final Object? orderDetails;
//
//   @override
//   ConsumerState<CustomerOrderDetailsPage> createState() =>
//       _CustomerRegularOrderDetailsPageState();
// }
//
// class _CustomerRegularOrderDetailsPageState
//     extends ConsumerState<CustomerOrderDetailsPage> {
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final id = widget.orderId;
//       final d = widget.orderDetails;
//       var details = d;
//
//       if (d is Map<String, dynamic>) {
//         details = RegularOrder.fromJson(d);
//       }
//       final dto = OrderDetailsRequest(
//           id: id, isPost: (details as RegularOrder?)?.postId != null);
//       final initProvider = _isInitializedStateProvider(id);
//
//       if (details is RegularOrder) {
//         ref.read(initProvider.notifier).state = false;
//
//         final pageProvider = customerRegularOrderDetailsPageProvider;
//         ref.refresh(pageProvider(dto).future).then((fetchedOrderDetails) {
//           final updated = fetchedOrderDetails;
//           ref.read(orderDetailsStateProvider.notifier).state = updated;
//           ref.read(initProvider.notifier).state = true;
//         });
//       } else if (details != null) {
//         ref.read(orderDetailsStateProvider.notifier).state = details;
//         ref.read(initProvider.notifier).state = true;
//       } else {
//         final provider = customerOrdersPageProvider(widget.orderTab!);
//         final d = ref.read(provider).value!.data;
//         final orderDetails = d.singleWhere((e) => e.id == id);
//         ref.read(orderDetailsStateProvider.notifier).state = orderDetails;
//         ref.read(initProvider.notifier).state = true;
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isInitialized =
//         ref.watch(_isInitializedStateProvider(widget.orderId));
//
//     if (!isInitialized) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Order Details')),
//         body: Center(
//           child: CircularProgressIndicator(
//             color: epicBlue,
//             strokeCap: StrokeCap.round,
//             backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//           ),
//         ),
//       );
//     }
//     return const _Page();
//   }
// }
//
// class _Page extends ConsumerWidget {
//   const _Page();
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final details_ = ref.read(orderDetailsStateProvider);
//     final orderId = details_!.id;
//     final dto =
//         OrderDetailsRequest(id: orderId, isPost: details_.postId != null);
//     final orderDetailsAsyncValue =
//         ref.watch(customerRegularOrderDetailsPageProvider(dto));
//     final notifier =
//         ref.read(customerRegularOrderDetailsPageProvider(dto).notifier);
//
//     final loadingButtons = ref.watch(loadingStateProvider(orderId));
//     final isAccepting = loadingButtons.contains(LoadableButton.accept);
//     final isCanceling = loadingButtons.contains(LoadableButton.cancel);
//     final isConfirmingProgress =
//         loadingButtons.contains(LoadableButton.confirmInProgress);
//     final isReportingNotStarted =
//         loadingButtons.contains(LoadableButton.serviceNotStarted);
//
//     final isSilentlyReloading =
//         ref.watch(isSilentlyReloadingStateProvider(orderId));
//
//     final orderDetails = orderDetailsAsyncValue.valueOrNull ?? details_;
//     final extraDetails = (orderDetails ?? details_) as CustomerOrderDetails;
//     final username = orderDetails.otherPartyName.split(' ').first;
//
//     final currentUserId = ref.watch(userProfileProvider)!.id;
//
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, _) =>
//           notifier.onPopInvokedWithResult(context, didPop),
//       child: Scaffold(
//         appBar: AppBar(title: const Text('Order Details')),
//         body: Column(
//           children: <Widget>[
//             CustomAnimatedSwitcher(
//               value: isSilentlyReloading,
//               child: LinearProgressIndicator(
//                 color: epicBlue,
//                 backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//                 minHeight: 2.0.h,
//               ),
//             ),
//             Expanded(
//               child: RefreshIndicator(
//                 onRefresh: () => ref.refresh(
//                     customerRegularOrderDetailsPageProvider(dto).future),
//                 child: ListView(
//                   padding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 16.0.w, 64.0.h),
//                   children: <Widget>[
//                     ServiceAndReferenceLayout(
//                       service: 'Service',
//                       reference: extraDetails?.reference,
//                     ),
//
//                     if (!isSilentlyReloading)
//                       StatusBanner(
//                         orderDetails: orderDetails,
//                         username: username,
//                         currentUserId: currentUserId,
//                         isAccepting: isAccepting,
//                         isCanceling: isCanceling,
//                         isConfirmingProgress: isConfirmingProgress,
//                         isReportingNotStarted: isReportingNotStarted,
//                         onAcceptPrice: () => notifier.onAcceptPrice(context),
//                         onCancelOrder: () => notifier.onCancelOrder(context),
//                         onProposePrice: () => notifier.onProposePrice(context),
//                         onChatUser: () => notifier.onChatUser(context),
//                         onViewDisputeThread: () =>
//                             notifier.onViewDisputeThread(context),
//                         onConfirmInProgress: () =>
//                             notifier.onConfirmInProgress(context),
//                         onServiceHasStarted: () =>
//                             notifier.onServiceHasStarted(context),
//                       ),
//
//                     /// 📋 Profile & Contact Row
//                     ProfileAndContactRow(
//                       userType: 'Vendor',
//                       orderId: orderId,
//                       imageUrl: orderDetails.otherPartyPhotoFileUri,
//                       username: username,
//                       averageRating: extraDetails?.vendorAverageRating,
//                       showStatus: !orderDetailsAsyncValue.isLoading,
//                       status: orderDetails.status,
//                       statusDateChanged: orderDetails.statusDateChanged,
//                       showContactIcons: extraDetails?.dispute == null,
//                       onChatUser: () => notifier.onChatUser(context),
//                       onCallUser: () => notifier.onCallUser(context),
//                     ),
//                     8.0.verticalSpace,
//                     Divider(height: 18.0.h),
//
//                     /// 📋 Request Details
//                     SharedDetailLayout(
//                       username: 'customerName',
//                       currentUserId: currentUserId,
//                       title: extraDetails?.requestMessage ?? 'No description',
//                       address: extraDetails?.customerAddress,
//                       dispute: extraDetails?.dispute,
//                       createdOn: orderDetails.createdOn,
//                       fileUris: extraDetails?.fileUris ?? [],
//                       isLoading: orderDetailsAsyncValue.isLoading,
//                       isCurrentUserCustomer: true,
//                       onViewDisputeThread: () =>
//                           notifier.onViewDisputeThread(context),
//                       status: RegularOrderStatus.$Completed, // NOT IN USE,
//                       // imageGridIsExpanded: state.imageGridIsExpanded,
//                       // toggleImageGridExpansion: notifier.toggleImageGridExpansion,
//                     ),
//
//                     if (extraDetails != null &&
//                         (extraDetails.status.isCreated ||
//                             extraDetails.status.isAccepted)) ...[
//                       4.0.verticalSpace,
//                       Row(
//                         spacing: 12.0.w,
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: <Widget>[
//                           Expanded(
//                             child: AppButton.outlinedError(
//                               onPressed: () => notifier.onCancelOrder(context),
//                               isLoading: isCanceling,
//                               text: 'Cancel',
//                             ),
//                           ),
//                           Expanded(
//                             child: AppButton.filled(
//                               onPressed: isCanceling
//                                   ? null
//                                   : () => notifier.onEditOrderDetails(context),
//                               text: 'Edit',
//                             ),
//                           ),
//                         ],
//                       ),
//                       Divider(height: 24.0.h),
//                     ] else if (extraDetails != null &&
//                         (extraDetails.status.isStarted ||
//                             extraDetails.status.isAwaitingPayment) &&
//                         extraDetails.isVendorPossiblyAwol &&
//                         extraDetails.dispute == null) ...[
//                       32.0.verticalSpace,
//                       Center(
//                         child: Text(
//                           'Having issue with this order?',
//                           style: Theme.of(context).textTheme.titleSmall,
//                         ),
//                       ),
//                       8.0.verticalSpace,
//                       Center(
//                         child: AppButton.outlinedPrimary(
//                           text: 'Report a Problem',
//                           onPressed: () => notifier.onReportIssue(context),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//         bottomNavigationBar: ActionButton(
//           orderDetails: orderDetailsAsyncValue.value,
//           onMakePayment: () => notifier.onMakePayment(context),
//           onWhereIsMyVendor: () => notifier.onWhereIsMyVendor(context),
//           onReviewOrder: () => notifier.onReviewOrder(context),
//         ),
//       ),
//     );
//   }
// }
