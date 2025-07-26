import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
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
import '../../screens/chat/chat_screen.dart';
import '../navigation/route_observer.dart';
import 'fcm_screen_handlers.dart';
import 'notification_banner.dart';

class FCMHelper {
  static final _firebaseMessaging = FirebaseMessaging.instance;
  static const _secureStorage = FlutterSecureStorage();
  static const String _unseenOrdersKey = 'unseen_orders';
  static const String _unseenOrderChatKey = 'unread_chat_counts';

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static const channel = AndroidNotificationChannel(
    'default_channel1', // must match the one in AndroidManifest.xml
    'Default Notifications',
    description: 'This channel is used for default notifications.',
    importance: Importance.high,
  );

  static Future<void> initialize() async {
    /// REQUEST PERMISSION TO SEND NOTIFICATION TO DEVICE.
    await _requestPermission();

    /// GET THE DEVICE TOKEN NEEDED FOR SENDING NOTIFICATION
    /// THEN SEND TO THE SERVER.
    await _getAndSendToken();

    /// LISTEN FOR DEVICE TOKEN REFRESH.
    _firebaseMessaging.onTokenRefresh.listen(_sendTokenToServer);

    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);

    FirebaseMessaging.onMessage.listen(_onMessage);
  }

  static Future<void> _requestPermission() async {
    final settings = await _firebaseMessaging.requestPermission();
    log('[NOTIFICATION PERMISSION AUTHORIZATION STATUS]: ${settings.authorizationStatus}');
  }

  static Future<void> _getAndSendToken() async {
    final token = await _firebaseMessaging.getToken();
    if (token == null) return;
    await _sendTokenToServer(token);
  }

  static Future<void> _sendTokenToServer(String token) async {
    final result = await UserApiService.updateDeviceToken(token);

    if (result.hasError) {
      await Future.delayed(const Duration(seconds: 5));
      _sendTokenToServer(token);
    }
  }

  Future<void> setupNotifications() async {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> _onBackgroundMessage(RemoteMessage message) async {
    /* final bool shouldSend = await _isCurrentUserNotification(message);
    if (!shouldSend) return; */

    log('Handling a background message: ${message.messageId}');

    _maybeIncrementUnattendedCount(message.data);
    // Example: Trigger a local notification
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const androidDetails = AndroidNotificationDetails(
        'default_channel1', 'channel_name',
        channelDescription: 'channel_description',
        importance: Importance.max,
        priority: Priority.high,
        // largeIcon: const DrawableResourceAndroidBitmap('ic_notification'),
        // icon: 'ic_notification',
        icon: '@mipmap/launcher_icon');

    const platformDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      message.notification?.title,
      message.notification?.body,
      platformDetails,
    );
  }

  static void _showTopNotificationBanner(
      BuildContext context, RemoteMessage message, RemoteNotification notif) {
    late final OverlayEntry overlayEntry;
    final navigator = Navigator.of(context);
    final overlayState = navigator.overlay;

    if (overlayState == null) {
      return;
    }

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).viewPadding.top + 10,
        left: 18,
        right: 18,
        child: NotificationBanner(
          title: notif.title ?? 'Notification',
          body: notif.body ?? '',
          onTap: () {
            _handleNotificationTap(message);
            overlayEntry.remove();
          },
          onClose: () => overlayEntry.remove(),
        ),
      ),
    );

    overlayState.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 16), () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }

// <<<<<<< HEAD
  static void _onMessage(RemoteMessage message) {
    log('Message received in foreground: ${message.toMap()}');
// =======
//   static Future<void> _onMessage(RemoteMessage message) async {
//     log('Message received in foreground: ${message.messageId}');
//     /* final bool shouldSend = await _isCurrentUserNotification(message);
//     if (!shouldSend) return; */
//
// >>>>>>> origin/redesign
    final notif = message.notification;
    if (notif == null) return;

    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;

    _maybeIncrementUnattendedCount(message.data);

    final notShowSnackBar = message.data['screen'] == AppConstants.orderChat &&
        currentRouteName == ChatScreen.routeName;

    if (!notShowSnackBar) {
      _showTopNotificationBanner(ctx, message, notif);
    }
  }

  static Future<void> _handleNotificationTap(RemoteMessage message) async {
    log('[FCM] tapped: ${message.messageId}');

    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    
    await _handleNotificationData(ctx, message);
  }

  static _handleNotificationData(BuildContext ctx, RemoteMessage message) {
    final data = message.data;
    final screen = data['screen'] as String?;
    final handler = (screen != null) ? screenHandlers[screen] : null;
    if (handler != null) {
      handler(ctx, data);
      final notificationId = data['notificationId'] as String?;
      if (notificationId != null) {
        markNotificationAsReadAndUpdateState(notificationId);
      }
    } else {
      log('⚠️ No FCM handler registered for screen="$screen"');
    }
  }

  static Future<void> markNotificationAsReadAndUpdateState(
      String notificationId) async {
    await NotificationsController.markAsRead(notificationId);

    final container = ProviderContainer();
    final notifier = container.read(notificationPageProvider(null).notifier);

    notifier.markAsReadById(notificationId);
  }

  static Future<bool> _isCurrentUserNotification(RemoteMessage message) async {
    final userId = await _secureStorage.read(key: userIdKey);

    // A device might have been registered to multiple users.
    // In this case, relying on device token is not enough.
    // When userId in the storage is not the same as userId in the
    // notification payload, we silently kill the notification.
    // We only show if userId is not specificied in the notification payload
    // meaning it's a public notification.
    return message.data['userId'].isEmpty || message.data['userId'] == userId;
  }

  static Future<void> _maybeIncrementUnattendedCount(
      Map<String, dynamic> data) async {
    final screen = data['screen'];
    if (screen != AppConstants.orderDetails &&
        screen != AppConstants.orderChat) {
      return;
    }

    // Extract orderId based on screen type
    final orderId =
        screen == AppConstants.orderDetails ? data['Id'] : data['OrderId'];
    if (orderId == null) return;

    // Always increment order-level count
    final userId = await _secureStorage.read(key: userIdKey);
    final rawOrders = await _secureStorage.read(key: _unseenOrdersKey + userId!);
    final unseenOrders = rawOrders == null
        ? <String>[]
        : rawOrders.split(',').where((id) => id.trim().isNotEmpty).toList();

    if (!unseenOrders.contains(orderId)) {
      unseenOrders.add(orderId);
      final joined = unseenOrders.join(',');
      await _secureStorage.write(key: _unseenOrdersKey + userId, value: joined);
    }

    if (screen == AppConstants.orderChat) {
      final rawChats = await _secureStorage.read(key: _unseenOrderChatKey + userId);

      final Map<String, int> unseenChats =
          rawChats == null || rawChats.trim().isEmpty
              ? <String, int>{}
              : (jsonDecode(rawChats) as Map<String, dynamic>)
                  .map((key, value) => MapEntry(key, value as int));

      final updatedCount = (unseenChats[orderId] ?? 0) + 1;
      unseenChats[orderId] = updatedCount;

      await _secureStorage.write(
          key: _unseenOrderChatKey + userId, value: jsonEncode(unseenChats));

      // For when notification is received when user is in the app, the context will not be null
      // If outside, the context will be null and this will not be called.
      // The storage will sync with the state on resume
      if (navigatorKey.currentContext != null) {
        final container = ProviderScope.containerOf(
            navigatorKey.currentContext!,
            listen: false);
        final notifier = container.read(unreadOrderChatCountProvider.notifier);
        notifier.setCount(orderId, updatedCount);
      }
    }
  }
}