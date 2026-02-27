import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/network/dio_client.dart';
import '../../../pages/notification/provider.dart';
import '../../../pages/order_details/providers.dart';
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
      final postId = _extractPostId(data);
      if (postId == null) return;

      final orderId = data['id'] as String?;
      _invalidatePostDetails(postId, orderId: orderId);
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
    final postId = _extractPostId(data);

    if (orderId == null && postId == null) {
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
          if (postId == null) {
            if (orderId == null) return;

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
            _invalidatePostDetails(postId, orderId: orderId);
          }
        } catch (e) {
          print('_onOrderStatusChanged error: $e');
        }
      });
    });
  }

  int? _extractPostId(Map<String, dynamic> data) {
    final rawPostId = data['postId'] ?? data['id'];
    if (rawPostId is int) return rawPostId;
    if (rawPostId is String) return int.tryParse(rawPostId);
    return null;
  }

  void _invalidatePostDetails(int postId, {String? orderId}) {
    ref.invalidate(postAddressAndFilesFutureProvider(postId));
    ref.invalidate(postOffersFutureProvider(postId));
    ref.invalidate(customerPostDetailsFutureProvider(postId));
    ref.invalidate(vendorPostDetailsFutureProvider(postId));
    ref.invalidate(vendorPostDetailsByIdFutureProvider(postId));

    if (orderId != null && orderId.isNotEmpty) {
      ref.invalidate(customerPostOrderDetailsFutureProvider(orderId));
    }
  }
}
