import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/network_error_widget.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/orders.dart';
import '../../../../../utils/providers.dart';
import '../../order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../orders/customer/provider.dart';
import '../../orders/vendor/provider.dart';
import '../providers.dart';
import 'customer/page.dart';
import 'customer/provider.dart';
import 'vendor/page.dart';
import 'vendor/provider.dart';

/// Tracks the currently opened order details page
final activeOrderDetailsIdProvider = StateProvider<String?>((ref) => null);

class RegularOrderDetailsPage extends ConsumerStatefulWidget {
  const RegularOrderDetailsPage({
    super.key,
    required this.orderId,
    required this.orderTab,
    required this.order,
  });

  final String orderId;
  final OrderTab? orderTab;
  final RegularOrder? order;

  @override
  ConsumerState<RegularOrderDetailsPage> createState() =>
      _RegularOrderDetailsPageState();
}

class _RegularOrderDetailsPageState
    extends ConsumerState<RegularOrderDetailsPage> {
  OrderTab? _findOrderTab() {
    final userRole = ref.read(userProfileProvider)!.roleNames.first;

    for (var tab in OrderTab.values) {
      final provider = userRole.isVendor
          ? vendorOrdersFutureNotifierProvider(tab)
          : customerOrdersPageProvider(tab);
      if (!ref.exists(provider)) continue;

      final data = ref.read(provider).value?.data;
      final exists = data?.map((e) => e.id).contains(widget.orderId);

      if (exists ?? false) return tab;
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(activeOrderDetailsIdProvider.notifier).state = widget.orderId;
    });
  }

  @override
  void dispose() {
    // Defer cleanup to next frame after widget is removed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) return; // if still mounted, don't clear
      final activeId = ref.read(activeOrderDetailsIdProvider);
      if (activeId == widget.orderId) {
        ref.read(activeOrderDetailsIdProvider.notifier).state = null;
      }
    });

    super.dispose();
}

  @override
  Widget build(BuildContext context) {
    ref.read(customerDetailsChatHubProvider); 
    final currentUser = ref.read(userProfileProvider)!;
    final userRole = currentUser.roleNames.first;

    RegularOrder? order = widget.order;
    bool fetchFull = false;

    if (order == null) {
      final orderTab = widget.orderTab ?? _findOrderTab();

      if (orderTab == null) {
        fetchFull = true;
      } else {
        final ordersProvider = userRole.isVendor
            ? vendorOrdersFutureNotifierProvider(orderTab)
            : customerOrdersPageProvider(orderTab);
        final data = ref.read(ordersProvider).value!.data;
        order = data.singleWhere((e) => e.id == widget.orderId);
      }
    }

    final arg = (widget.orderId, fetchFull);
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
            child: CircularProgressIndicator(
              strokeWidth: 1.6.w,
              strokeCap: StrokeCap.round,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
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

    final mainProvider = orderDetailsPageStateProvider(widget.orderId);

    if (userRole.isVendor) {
      final pageNotifier = ref.read(
          vendorRegularOrderDetailsAsyncNotifierProvider(arg).notifier);
      return MainVendorRegularOrderDetailsPage(
        order: order,
        details: details as VendorOrderDetails?,
        isLoading: async.isLoading,
        currentUserId: currentUser.id,
        unreadChatCount:
            ref.watch(unreadOrderChatCountProvider)[widget.orderId],
        mainState: ref.watch(mainProvider),
        mainNotifier: ref.read(mainProvider.notifier),
        pageNotifier: pageNotifier,
        onRefresh: () => ref.refresh(pageProvider.future),
      );
    }

    final pageProvider_ = customerRegularOrderDetailsAsyncNotifierProvider(arg);
    return MainCustomerRegularOrderPage(
      order: order,
      details: details as CustomerOrderDetails?,
      isLoading: async.isLoading,
      currentUserId: currentUser.id,
      unreadChatCount:
          ref.watch(unreadOrderChatCountProvider)[widget.orderId],
      mainState: ref.watch(mainProvider),
      mainNotifier: ref.read(mainProvider.notifier),
      pageNotifier: ref.read(pageProvider_.notifier),
      onRefresh: () => ref.refresh(pageProvider.future),
    );
  }
}
