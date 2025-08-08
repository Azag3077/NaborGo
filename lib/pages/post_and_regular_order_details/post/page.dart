// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../../components/network_error_widget.dart';
// import '../../../../../data/enums.dart';
// import '../../../../../data/models/orders.dart';
// import '../../../../../utils/providers.dart';
// import '../../order_details/regular/customer/unread_chat_count_notifier.dart';
// import '../../orders/customer/provider.dart';
// import '../../orders/vendor/provider.dart';
// import '../providers.dart';
// import 'customer/page.dart';
// import 'customer/provider.dart';
// import 'helper/page.dart';
// import 'helper/provider.dart';
//
// class PostOrderDetailsPage extends ConsumerWidget {
//   const PostOrderDetailsPage({
//     super.key,
//     required this.orderId,
//     required this.orderTab,
//     required this.order,
//   });
//
//   final String orderId;
//   final OrderTab? orderTab;
//   final RegularOrder? order;
//
//   OrderTab? _findOrderTab(WidgetRef ref) {
//     final userRole = ref.read(userProfileProvider)!.roleNames.first;
//
//     for (var tab in OrderTab.values) {
//       final provider = userRole.isVendor
//           ? vendorOrdersFutureNotifierProvider(tab)
//           : customerOrdersPageProvider(tab);
//       if (!ref.exists(provider)) continue;
//
//       final data = ref.read(provider).value?.data;
//       final exists = data?.map((e) => e.id).contains(orderId);
//
//       if (exists ?? false) return tab;
//     }
//
//     return null;
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final userRole = ref.read(userProfileProvider)!.roleNames.first;
//     RegularOrder? order = this.order;
//     bool fetchFull = false;
//
//     if (order == null) {
//       final orderTab = this.orderTab ?? _findOrderTab(ref);
//
//       /// Order was not found in the state.
//       if (orderTab == null) {
//         fetchFull = true;
//       } else {
//         final ordersProvider = userRole.isVendor
//             ? vendorOrdersFutureNotifierProvider(orderTab)
//             : customerOrdersPageProvider(orderTab);
//         final data = ref.read(ordersProvider).value!.data;
//         order = data.singleWhere((e) => e.id == orderId);
//       }
//     }
//
//     /// The provider attached to this this very.
//     ///
//     /// Function:
//     /// The provider is used to fetch the full details of the order.
//     final arg = (orderId, fetchFull);
//     final pageProvider = userRole.isVendor
//         ? vendorRegularOrderDetailsAsyncNotifierProvider(arg)
//         : customerRegularOrderDetailsAsyncNotifierProvider(arg);
//     final async = ref.watch(pageProvider);
//     final details = async.valueOrNull;
//
//     if (order == null) {
//       if (async.isLoading && !async.hasValue) {
//         return Scaffold(
//           appBar: AppBar(title: const Text('Order Details')),
//           body: Center(
//             child: CircularProgressIndicator(
//               strokeWidth: 1.6.w,
//               strokeCap: StrokeCap.round,
//               backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//             ),
//           ),
//         );
//       }
//
//       if (async.hasError) {
//         return Scaffold(
//           appBar: AppBar(title: const Text('Order Details')),
//           body: NetworkErrorWidget(
//             error: async.error!,
//             stackTrace: async.stackTrace!,
//             actionCallback: () => ref.refresh(pageProvider),
//           ),
//         );
//       }
//
//       if (userRole.isVendor) {
//         details as VendorOrderDetails?;
//         order = details!.order!;
//       } else {
//         details as CustomerOrderDetails?;
//         order = details!.order!;
//       }
//     }
//
//     /// The provider that belongs to all order details page.
//     ///
//     /// Function:
//     /// Its state and notifier object are used by all order details page.
//     final mainProvider = orderDetailsPageStateProvider(orderId);
//
//     if (userRole.isVendor) {
//       final pageProvider = vendorRegularOrderDetailsAsyncNotifierProvider(arg);
//       return MainHelperPostOrderDetailsPage(
//         order: order,
//         details: details as VendorOrderDetails?,
//         isLoading: async.isLoading,
//         currentUserId: ref.watch(userProfileProvider)!.id,
//         unreadChatCount: ref.watch(unreadOrderChatCountProvider)[orderId],
//         mainState: ref.watch(mainProvider),
//         mainNotifier: ref.read(mainProvider.notifier),
//         pageNotifier: ref.read(pageProvider.notifier),
//         onRefresh: () => ref.refresh(pageProvider.future),
//       );
//     }
//
//     final pageProvider_ = customerRegularOrderDetailsAsyncNotifierProvider(arg);
//     return MainCustomerPostOrderPage(
//       order: order,
//       details: details as CustomerOrderDetails?,
//       isLoading: async.isLoading,
//       currentUserId: ref.watch(userProfileProvider)!.id,
//       unreadChatCount: ref.watch(unreadOrderChatCountProvider)[orderId],
//       mainState: ref.watch(mainProvider),
//       mainNotifier: ref.read(mainProvider.notifier),
//       pageNotifier: ref.read(pageProvider_.notifier),
//       onRefresh: () => ref.refresh(pageProvider.future),
//     );
//   }
// }
