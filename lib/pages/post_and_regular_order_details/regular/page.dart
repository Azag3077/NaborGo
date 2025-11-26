import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../data/models/orders.dart';
import '../../../../../utils/providers.dart';
import '../../../components/network_error_widget.dart';
import '../../../screens/home_screen/customer/provider.dart';
import '../../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../orders/customer/provider.dart';
import '../../orders/vendor/provider.dart';
import '../providers.dart';
import 'customer/page.dart';
import 'customer/provider.dart';
import 'vendor/page.dart';
import 'vendor/provider.dart';

class RegularOrderDetailsPage extends ConsumerWidget {
  const RegularOrderDetailsPage({
    super.key,
    required this.orderId,
    required this.order,
  });

  final String orderId;
  final RegularOrder? order;

  RegularOrder? _findOrder(WidgetRef ref) {
    final userRole = ref.read(userProfileProvider)!.roleNames.first;

    final provider = userRole.isVendor
        ? vendorOrdersPageProvider
        : customerOrdersPageProvider;
    if (!ref.exists(provider)) return null;

    final data = ref.read(provider).value?.data;
    return data?.where((e) => e.id == orderId).firstOrNull;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep the global chatHub provider alive by watching it
    ref.watch(chatHubProvider);
    final currentUser = ref.read(userProfileProvider);
    
    // Show loading while user is being restored
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    final userRole = currentUser.roleNames.first;

    RegularOrder? order = this.order ?? _findOrder(ref);
    final arg = RegularOrderProviderArg(
      orderId: orderId,
      fetchFull: order == null,
    );

    final pageProvider = userRole.isVendor
        ? vendorRegularOrderDetailsAsyncNotifierProvider(arg)
        : customerRegularOrderDetailsAsyncNotifierProvider(arg);
    final async = ref.watch(pageProvider);
    final details = async.valueOrNull;

    if (order == null) {
      if (async.isLoading && !async.hasValue) {
        return Scaffold(
          appBar: AppBar(title: const Text('Order Details')),
          body: Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 88.0.h),
              child: CircularProgressIndicator(
                strokeCap: StrokeCap.round,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
            ),
          ),
        );
      }

      if (async.hasError) {
        return Scaffold(
          appBar: AppBar(title: const Text('Order Details')),
          body: NetworkErrorWidget(
            error: async.error!,
            stackTrace: async.stackTrace!,
            actionCallback: () => ref.refresh(pageProvider),
          ),
        );
      }

      if (userRole.isVendor) {
        details as VendorOrderDetails?;
        order = details!.order!;
      } else {
        details as CustomerOrderDetails?;
        order = details!.order!;
      }
    }

    final mainProvider = orderDetailsPageStateProvider(orderId);

    if (userRole.isVendor) {
      final pageNotifier = ref
          .read(vendorRegularOrderDetailsAsyncNotifierProvider(arg).notifier);
      return MainVendorRegularOrderDetailsPage(
        order: order,
        details: details as VendorOrderDetails?,
        isLoading: async.isLoading,
        currentUserId: currentUser.id,
        unreadChatCount: ref.watch(unreadOrderChatCountProvider)[orderId],
        mainState: ref.watch(mainProvider),
        mainNotifier: ref.read(mainProvider.notifier),
        pageNotifier: pageNotifier,
        onRefresh: () => ref.refresh(pageProvider.future),
      );
    }

    final pageProvider_ = customerRegularOrderDetailsAsyncNotifierProvider(arg);
    
    // Check if this is the latest order only when order is cancelled
    bool isLatestOrder = true;
    if (order.status.isCancelled && ref.exists(customerOrdersPageProvider)) {
      final ordersList = ref.read(customerOrdersPageProvider).value?.data;
      if (ordersList != null && ordersList.isNotEmpty) {
        final latestOrder = ordersList.reduce((a, b) => 
          a.createdOn.isAfter(b.createdOn) ? a : b
        );
        isLatestOrder = latestOrder.id == orderId;
      }
    }
    
    return MainCustomerRegularOrderPage(
      order: order,
      details: details as CustomerOrderDetails?,
      isLoading: async.isLoading,
      currentUserId: currentUser.id,
      unreadChatCount: ref.watch(unreadOrderChatCountProvider)[orderId],
      mainState: ref.watch(mainProvider),
      mainNotifier: ref.read(mainProvider.notifier),
      pageNotifier: ref.read(pageProvider_.notifier),
      onRefresh: () => ref.refresh(pageProvider.future),
      isLatestOrder: isLatestOrder,
    );
  }
}
