import 'dart:convert';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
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

bool _isInitialized = false;
late AndroidNotificationChannel _channel;
late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

@pragma('vm:entry-point')
Future<void> _backgroundMessagingHandler(RemoteMessage message) async {
  log('Message received in background: ${message.toMap()}');
  // log(const JsonEncoder.withIndent('  ').convert(message.toMap()));

  await _setupNotifications();
  FCMHelper._showLocalNotification(message);
  FCMHelper._maybeIncrementUnattendedCount(message.data);
}

Future<void> _setupNotifications() async {
  if (_isInitialized) return;

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyACfztZ3WUKaNotmupnhX3YZU5CPZlu-wM',
      appId: '1:560488732660:android:27c406f01ad2bd19f5cba1',
      messagingSenderId: '560488732660',
      projectId: 'work4me-56f81',
      storageBucket: 'work4me-56f81.firebasestorage.app',
    ),
  );
  _channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  await _flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(_channel);

  /// Update the iOS foreground notification presentation options to allow
  /// heads up notifications.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  _isInitialized = true;
}

class FCMHelper {
  static const _secureStorage = FlutterSecureStorage();
  static const _unseenOrdersKey = 'unseen_orders';
  static const _unseenOrderChatKey = 'unread_chat_counts';

  static Future<void> setupListeners() async {
    /// LISTEN FOR NOTIFICATION IN BACKGROUND AND TERMINATED STATE.
    FirebaseMessaging.onBackgroundMessage(_backgroundMessagingHandler);

    /// GET THE DEVICE TOKEN NEEDED FOR SENDING NOTIFICATION
    FirebaseMessaging.instance.getToken().then(_sendTokenToServer);

    /// LISTEN FOR DEVICE TOKEN REFRESH.
    FirebaseMessaging.instance.onTokenRefresh.listen(_sendTokenToServer);
  }

  static Future<void> requestPermission() async {
    /// REQUEST PERMISSION TO SEND NOTIFICATION TO DEVICE.
    final settings = await FirebaseMessaging.instance.requestPermission();
    log('[NOTIFICATION PERMISSION AUTHORIZATION STATUS]: ${settings.authorizationStatus}');
  }

  static Future<void> _sendTokenToServer(String? token) async {
    if (token == null) return;

    final result = await UserApiService.updateDeviceToken(token);
    if (result.hasData) return;

    await Future.delayed(const Duration(seconds: 5));
    _sendTokenToServer(token);
  }

  static void foregroundMessagingHandler(WidgetRef ref, RemoteMessage message) {
    log('Message received in foreground: ${message.toMap()}');

    _maybeIncrementUnattendedCount(message.data);

    if (message.notification == null) return;

    /// Check if the current screen is not where we are about to navigate too.
    final notShowSnackBar = message.data['screen'] == AppConstants.orderChat &&
        currentRouteName == ChatScreen.routeName;

    if (notShowSnackBar) return;

    _showInAppNotification(ref, message);
  }

  static void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification == null || android == null) return;

    _flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: _channel.importance,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
      ),
    );
  }

  static void _showInAppNotification(WidgetRef ref, RemoteMessage message) {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final navigator = Navigator.of(context);

    late final OverlayEntry overlayEntry;
    final overlayState = navigator.overlay;
    final notification = message.notification!;

    if (overlayState == null) return;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).viewPadding.top + 10,
        left: 18,
        right: 18,
        child: NotificationBanner(
          title: notification.title ?? 'Notification',
          body: notification.body ?? '',
          onTap: () {
            handleNotificationTap(ref, message);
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

  static Future<void> handleNotificationTap(
    WidgetRef ref,
    RemoteMessage message,
  ) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;

    final data = message.data;
    final screen = data['screen'] as String?;
    final handler = (screen != null) ? screenHandlers[screen] : null;
    if (handler != null) {
      handler(ctx, data);
      final notificationId = data['notificationId'] as String?;
      if (notificationId != null) {
        markNotificationAsReadAndUpdateState(ref, notificationId);
      }
    } else {
      log('⚠️ No FCM handler registered for screen="$screen"');
    }
  }

  static Future<void> markNotificationAsReadAndUpdateState(
    WidgetRef ref,
    String notificationId,
  ) async {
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
    Map<String, dynamic> data,
  ) async {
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

    if (userId == null) return;

    final rawOrders = await _secureStorage.read(key: _unseenOrdersKey + userId);
    final unseenOrders = rawOrders == null
        ? <String>[]
        : rawOrders.split(',').where((id) => id.trim().isNotEmpty).toList();

    if (!unseenOrders.contains(orderId)) {
      unseenOrders.add(orderId);
      final joined = unseenOrders.join(',');
      await _secureStorage.write(key: _unseenOrdersKey + userId, value: joined);
    }

    if (screen == AppConstants.orderChat) {
      final rawChats =
          await _secureStorage.read(key: _unseenOrderChatKey + userId);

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
