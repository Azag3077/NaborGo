// lib/core/services/fcm_helper.dart
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../constants/app_constants.dart';
import '../../data/network/api_services/notifications.dart';
import '../../data/network/api_services/user.dart';
import '../../data/network/constants.dart';
import '../../main.dart';
import '../../pages/notification/provider.dart';
import '../../pages/order_details/regular/customer/unread_chat_count_notifier.dart';
import '../../pages/orders/customer/provider.dart';
import '../../pages/orders/vendor/provider.dart';
import '../../pages/post_and_regular_order_details/providers.dart';
import '../../pages/post_and_regular_order_details/regular/customer/provider.dart';
import '../../pages/post_and_regular_order_details/regular/vendor/provider.dart';
import '../../screens/chat/chat_screen.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../navigation/route_observer.dart';
import 'fcm_screen_handlers.dart';

bool _isInitialized = false;

// Android-only; created during setup on Android.
late AndroidNotificationChannel _channel;

// FIX: construct the plugin immediately to avoid LateInitializationError.
final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> _customBackgroundMessagingHandler(RemoteMessage message) async {
  log('📩 BG Message: ${message.toMap()}');
  // Initialize Firebase in the background isolate using the platform-provided config
  // (picks up google-services.json / plist). Guard against duplicate-app errors.
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
  await _setupNotifications();
  FCMHelper._maybeIncrementUnattendedCount(message.data);
}

Future<void> _setupNotifications() async {
  if (_isInitialized) return;



  if (Platform.isAndroid) {
    _channel = const AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  } else {
    // iOS initialization (no channels)
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initSettings = InitializationSettings(
      iOS: iosInit,
    );

    await _flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  // iOS foreground presentation (safe to call on both platforms).
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  _isInitialized = true;
}

class FCMHelper {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _unseenOrdersKey = 'unseen_orders';
  static const String _unseenOrderChatKey = 'unread_chat_counts';

  static Future<void> setupListeners() async {
    // Background/terminated
    FirebaseMessaging.onBackgroundMessage(_customBackgroundMessagingHandler);

    // Token bootstrap + refresh
    _getToken();
    FirebaseMessaging.instance.onTokenRefresh.listen(_sendTokenToServer);
  }

  static void _getToken() =>
      FirebaseMessaging.instance.getToken().then(_sendTokenToServer);

  static Future<void> requestPermission() async {
    final NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission();
    log('[NOTIFICATION PERMISSION AUTHORIZATION STATUS]: ${settings.authorizationStatus}');
    _getToken();

    // iOS: also ask local notification permissions if you show your own banners
    if (Platform.isIOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  static Future<void> _sendTokenToServer(String? token) async {
    if (token == null) return;

    final result = await UserApiService.updateDeviceToken(token);
    if (result.hasData) return;

    // retry after a short delay
    await Future.delayed(const Duration(seconds: 5));
    _sendTokenToServer(token);
  }

  static void foregroundMessagingHandler(WidgetRef ref, RemoteMessage message) {

    _maybeIncrementUnattendedCount(message.data);

    if (message.notification == null) return;

    // Avoid snack if already on the target chat screen
    final bool notShowSnackBar =
        message.data['screen'] == AppConstants.orderChat &&
            currentRouteName == ChatScreen.routeName;
    if (notShowSnackBar) return;

    // Avoid in-app notification if already on the same order details page
    if (message.data['screen'] == AppConstants.orderDetails) {
      try {
        final ctx = navigatorKey.currentContext;
        if (ctx != null) {
          final container = ProviderScope.containerOf(ctx, listen: false);
          
          // Invalidate order list based on user role
          final currentUser = container.read(userProfileProvider);
          if (currentUser != null) {
            if (currentUser.roleNames.first.isVendor) {
              container.invalidate(vendorOrdersPageProvider);
            } else {
              container.invalidate(customerOrdersPageProvider);
            }
          }
          
          final activeOrderId = container.read(activeOrderDetailsIdProvider);
          
          if (activeOrderId != null) {
            // Extract the order ID from the notification data
            final dynamic parsedData = message.data['data'] is String
                ? jsonDecode(message.data['data'])
                : message.data['data'];
            final notificationOrderId = parsedData['id'];
            
            // If we're already on this order's details page, refresh instead of showing notification
            if (notificationOrderId == activeOrderId) {
              _refreshOrderDetailsPage(container, activeOrderId);
              return;
            }
          }
        }
      } catch (e) {
        log('⚠️ Error checking active order: $e');
      }
    }

    _showInAppNotification(ref, message);
  }

  static void _refreshOrderDetailsPage(ProviderContainer container, String orderId) {
    // Trigger a silent refresh of the order details page
    final notifier = container.read(orderDetailsPageStateProvider(orderId).notifier);
    notifier.updateSilentlyReloading(true);
    
    // Refresh the provider to fetch latest data
    container.invalidate(customerRegularOrderDetailsAsyncNotifierProvider(
      RegularOrderProviderArg(orderId: orderId, fetchFull: false),
    ));
    container.invalidate(vendorRegularOrderDetailsAsyncNotifierProvider(
      RegularOrderProviderArg(orderId: orderId, fetchFull: false),
    ));
  }

  static void _showInAppNotification(WidgetRef ref, RemoteMessage message) {
    final RemoteNotification notification = message.notification!;
    showCustomTopSnackBar(
      title: notification.title ?? 'Notification',
      body: notification.body ?? '',
      onTap: () => handleNotificationTap(ref, message),
    );
  }

  static Future<void> handleNotificationTap(
    WidgetRef ref,
    RemoteMessage message,
  ) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;

    final Map<String, dynamic> data = message.data;
    final String? screen = data['screen'] as String?;
    final handler = (screen != null) ? screenHandlers[screen] : null;
    if (handler != null) {
      handler(ctx, data);
      final String? notificationId = data['notificationId'] as String?;
      if (notificationId != null) {
        _markNotificationAsReadAndUpdateState(ref, notificationId);
      }
    } else {
      log('⚠️ No FCM handler registered for screen="$screen"');
    }
  }

  static Future<void> _markNotificationAsReadAndUpdateState(
    WidgetRef ref,
    String notificationId,
  ) async {
    await NotificationsController.markAsRead(notificationId);

    final ProviderContainer container = ProviderContainer();
    final notifier =
        container.read(notificationPageProvider(null).notifier);
    notifier.markAsReadById(notificationId);
  }

  static Future<void> _maybeIncrementUnattendedCount(
    Map<String, dynamic> data,
  ) async {
    final dynamic screen = data['screen'];
    if (screen != AppConstants.orderDetails &&
        screen != AppConstants.orderChat) {
      return;
    }

    final dynamic parsedData =
        data['data'] is String ? jsonDecode(data['data']) : data['data'];

    final dynamic orderId = screen == AppConstants.orderDetails
        ? parsedData['id']
        : parsedData['orderId'];
    if (orderId == null) return;

    final String? userId = await _secureStorage.read(key: userIdKey);
    if (userId == null) return;

    // unseen orders
    final String? rawOrders =
        await _secureStorage.read(key: _unseenOrdersKey + userId);
    final List<String> unseenOrders = rawOrders == null
        ? <String>[]
        : rawOrders.split(',').where((String id) => id.trim().isNotEmpty).toList();

    if (!unseenOrders.contains(orderId)) {
      unseenOrders.add(orderId);
      await _secureStorage.write(
        key: _unseenOrdersKey + userId,
        value: unseenOrders.join(','),
      );
    }

    // unseen chats per order
    if (screen == AppConstants.orderChat) {
      final String? rawChats =
          await _secureStorage.read(key: _unseenOrderChatKey + userId);

      final Map<String, int> unseenChats =
          rawChats == null || rawChats.trim().isEmpty
              ? <String, int>{}
              : (jsonDecode(rawChats) as Map<String, dynamic>)
                  .map((String k, dynamic v) => MapEntry(k, v as int));

      final int updatedCount = (unseenChats[orderId] ?? 0) + 1;
      unseenChats[orderId] = updatedCount;

      await _secureStorage.write(
        key: _unseenOrderChatKey + userId,
        value: jsonEncode(unseenChats),
      );

                  // For when notification is received when user is in the app, the context will not be null
      // If outside, the context will be null and this will not be called.
      // The storage will sync with the state on resume

      if (navigatorKey.currentContext != null) {
        final ProviderContainer container = ProviderScope.containerOf(
          navigatorKey.currentContext!,
          listen: false,
        );
        final UnreadOrderChatCountNotifier notifier =
            container.read(unreadOrderChatCountProvider.notifier);
        notifier.setCount(orderId, updatedCount);
      }
    }
    
  }
}
