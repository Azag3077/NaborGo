import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pages/orders/customer/provider.dart';
import '../../../pages/orders/vendor/provider.dart';
import '../../../pages/post_and_regular_order_details/providers.dart';
import '../../../pages/post_and_regular_order_details/regular/customer/provider.dart';
import '../../../pages/post_and_regular_order_details/regular/vendor/provider.dart';
import '../../../utils/providers.dart';
import '../../chat/chat_hub.dart';
import '../../navigation_bar_screen/unattended_order_count_notifier.dart';
import '../vendor/provider.dart';

class ChatHubNotifier extends StateNotifier<void> {
  final Ref ref;
  final ChatHub _chatHub;
  Timer? _healthCheckTimer;

  ChatHubNotifier(this.ref, String hubUrl)
      : _chatHub = ChatHub(hubUrl),
        super(null) {
    _connectAndRegister();
    _startHealthCheck();
  }

  ChatHub get hub => _chatHub;

  void _startHealthCheck() {
    // Check connection health every 30 seconds
    _healthCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _chatHub.ensureConnected();
    });
  }

  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    super.dispose();
  }

  Future<void> _connectAndRegister() async {
    // Registering these handlers first — They will persist after reconnect
    _chatHub.onUnattendedOrderCountIncremented((orderId) {
      ref.read(unattendedOrderCountProvider.notifier).increment(orderId);
    });

    _chatHub.onOrderStatusChanged(_onOrderStatusChanged);

    _chatHub.onPostDetailStatusChanged((data) {
      //ref.invalidate(customerPendingActionsProvider);
    });

    _chatHub.setOnReconnected(() {
      ref.invalidate(pendingActionsProvider);
    });

    _chatHub.setOnDisconnected((error) {
      /* showSnackBar(
        'Connection lost. Reconnecting...',
        SnackBarType.error,
      ); */
    });

    await _chatHub.connect();
  }

  void _onOrderStatusChanged(Map<String, dynamic> data) {
    ref.invalidate(pendingActionsProvider);

    // Invalidate order lists to refresh them
    ref.invalidate(customerOrdersPageProvider);
    ref.invalidate(vendorOrdersPageProvider);

    // Invalidate vendor dashboard statistics
    ref.invalidate(vendorStatisticsFutureProvider);

    final orderId = data['id'] as String?;
    if (orderId == null) return;
    
    final activeId = ref.read(activeOrderDetailsIdProvider);
    final currentUser = ref.read(userProfileProvider)!;

    /// It's a RegularOrder
    if (data['postId'] == null) {
      final arg = RegularOrderProviderArg(orderId: orderId);
      
      // Always invalidate the order details to trigger refresh
      if (currentUser.roleNames.first.isVendor) {
        ref.invalidate(vendorRegularOrderDetailsAsyncNotifierProvider(arg));
      } else {
        ref.invalidate(customerRegularOrderDetailsAsyncNotifierProvider(arg));
      }
      
      // Also call updateState if user is currently viewing this order
      if (activeId == orderId) {
        if (currentUser.roleNames.first.isVendor) {
          final provider = vendorRegularOrderDetailsAsyncNotifierProvider(arg);
          if (ref.exists(provider)) {
            ref.read(provider.notifier).updateState();
          }
        } else {
          final provider = customerRegularOrderDetailsAsyncNotifierProvider(arg);
          if (ref.exists(provider)) {
            ref.read(provider.notifier).updateState();
          }
        }
      }
    }

    /// It's a PostOrder
    else {
      final orderOwnerId = data['userId'];

      /// Post belongs to current user therefore user is a customer
      if (currentUser.id == orderOwnerId) {
        /// Do the logic for post here
      }

      /// Post doesn't belongs to current user therefore user is an helper.
      else {
        /// Do the logic for post here
      }
    }
  }
}
