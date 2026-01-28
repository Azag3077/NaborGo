import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/network/dio_client.dart';
import '../../../pages/notification/provider.dart';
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
  Timer? _invalidationDebounceTimer;
  bool _isInitialized = false;

  ChatHubNotifier(this.ref, String hubUrl)
      : _chatHub = ChatHub(hubUrl),
        super(null) {
    // Initialize asynchronously to avoid blocking provider creation
    _initializeAsync();
  }

  ChatHub get hub => _chatHub;

  void _initializeAsync() {
    // Run initialization in microtask to prevent blocking
    Future.microtask(() async {
      try {
        await _connectAndRegister();
        _startHealthCheck();
        _setupTokenRefreshListener();
        _isInitialized = true;
      } catch (e) {
        print('ChatHubNotifier: Initialization error: $e');
        // Retry initialization after delay
        Future.delayed(const Duration(seconds: 5), () {
          if (!_isInitialized) {
            _initializeAsync();
          }
        });
      }
    });
  }

  void _startHealthCheck() {
    // Check connection health every 30 seconds
    _healthCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isInitialized) {
        _chatHub.ensureConnected();
      }
    });
  }

  void _setupTokenRefreshListener() {
    // Listen for token refresh events and reconnect SignalR
    DioClient.onTokenRefreshed = () {
      print('HomeScreen: Token refreshed, reconnecting SignalR...');
      if (_isInitialized) {
        _chatHub.reconnectWithNewToken();
      }
    };
  }

  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    _invalidationDebounceTimer?.cancel();
    DioClient.onTokenRefreshed = null;
    super.dispose();
  }

  Future<void> _connectAndRegister() async {
    // Registering these handlers first — They will persist after reconnect
    _chatHub.onUnattendedOrderCountIncremented((orderId) {
      // Invalidate order details unread count when order notification received
      ref.invalidate(orderDetailsUnreadCountProvider);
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

    // Add timeout to prevent indefinite blocking
    await _chatHub.connect().timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('ChatHub: Connection timeout, will retry...');
        throw TimeoutException('ChatHub connection timeout');
      },
    );
  }

  void _onOrderStatusChanged(Map<String, dynamic> data) {
    final orderId = data['id'] as String?;
    if (orderId == null) {
      return;
    }

    // Debounce invalidations to avoid overwhelming the main thread
    // Cancel any pending invalidations
    _invalidationDebounceTimer?.cancel();
    
    // Schedule invalidations to run after a short delay
    // This allows multiple rapid updates to be batched together
    _invalidationDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      // Run invalidations in a microtask to avoid blocking
      Future.microtask(() {
        try {
          final currentUser = ref.read(userProfileProvider);

          if (currentUser == null) {
            return;
          }

          // Always invalidate pending actions
          ref.invalidate(pendingActionsProvider);

          // Invalidate notification providers
          ref.invalidate(hasUnreadNotificationsProvider);
          ref.invalidate(notificationPageProvider(null));
          ref.invalidate(orderDetailsUnreadCountProvider);

          // Invalidate the appropriate orders page based on user role
          if (currentUser.roleNames.first.isVendor) {
            ref.invalidate(vendorOrdersPageProvider);
          } else {
            ref.invalidate(customerOrdersPageProvider);
          }

          /// It's a RegularOrder
          if (data['postId'] == null) {
            // Simply invalidate the provider - if user is viewing, page will rebuild with fresh data
            // The arg needs fetchFull=true to force fresh data from API
            final arg = RegularOrderProviderArg(orderId: orderId, fetchFull: true);

            if (currentUser.roleNames.first.isVendor) {
              ref.invalidate(vendorRegularOrderDetailsAsyncNotifierProvider(arg));
            } else {
              ref.invalidate(customerRegularOrderDetailsAsyncNotifierProvider(arg));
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
        } catch (e) {
          print('_onOrderStatusChanged error: $e');
        }
      });
    });
  }
}
