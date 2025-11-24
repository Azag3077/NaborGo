import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/network/dio_client.dart';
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
    _setupTokenRefreshListener();
  }

  ChatHub get hub => _chatHub;

  void _startHealthCheck() {
    // Check connection health every 30 seconds
    _healthCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _chatHub.ensureConnected();
    });
  }

  void _setupTokenRefreshListener() {
    // Listen for token refresh events and reconnect SignalR
    DioClient.onTokenRefreshed = () {
      print('HomeScreen: Token refreshed, reconnecting SignalR...');
      _chatHub.reconnectWithNewToken();
    };
  }

  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    DioClient.onTokenRefreshed = null;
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
    print('HomeScreen: _onOrderStatusChanged called with data: $data');
    ref.invalidate(pendingActionsProvider);

    // Invalidate order lists to refresh them
    ref.invalidate(customerOrdersPageProvider);
    ref.invalidate(vendorOrdersPageProvider);

    // Invalidate vendor dashboard statistics
    ref.invalidate(vendorStatisticsFutureProvider);

    final orderId = data['id'] as String?;
    print('HomeScreen: orderId extracted: $orderId');
    if (orderId == null) return;
    
    try {
      final activeId = ref.read(activeOrderDetailsIdProvider);
      print('HomeScreen: Active order ID read: $activeId');
      
      final currentUser = ref.read(userProfileProvider);
      print('HomeScreen: Current user read: ${currentUser?.fullName}');
      
      if (currentUser == null) {
        print('HomeScreen: ERROR - currentUser is null, cannot process update');
        return;
      }

      /// It's a RegularOrder
      if (data['postId'] == null) {
        final arg = RegularOrderProviderArg(orderId: orderId);
        
        try {
          // If user is viewing the order, update state directly (don't invalidate - keeps listeners alive)
          if (activeId == orderId) {
            print('HomeScreen: User viewing order, calling updateState directly...');
            if (currentUser.roleNames.first.isVendor) {
              ref.read(vendorRegularOrderDetailsAsyncNotifierProvider(arg).notifier).updateState();
            } else {
              ref.read(customerRegularOrderDetailsAsyncNotifierProvider(arg).notifier).updateState();
            }
          } else {
            // User not viewing, just invalidate for next time they open it
            print('HomeScreen: User NOT viewing, invalidating provider...');
            if (currentUser.roleNames.first.isVendor) {
              ref.invalidate(vendorRegularOrderDetailsAsyncNotifierProvider(arg));
            } else {
              ref.invalidate(customerRegularOrderDetailsAsyncNotifierProvider(arg));
            }
          }
        } catch (innerError, innerStack) {
          print('HomeScreen: ERROR in provider update: $innerError');
          print('HomeScreen: Inner StackTrace: $innerStack');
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
    } catch (e, stackTrace) {
      print('HomeScreen: ERROR in _onOrderStatusChanged: $e');
      print('HomeScreen: StackTrace: $stackTrace');
    }
  }
}
