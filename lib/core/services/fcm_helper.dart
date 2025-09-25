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
import '../../screens/chat/chat_screen.dart';
import '../../utils/snack_bar.dart';
import '../navigation/route_observer.dart';
import 'fcm_screen_handlers.dart';

bool _isInitialized = false;
late AndroidNotificationChannel _channel;
late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

@pragma('vm:entry-point')
Future<void> _customBackgroundMessagingHandler(RemoteMessage message) async {
  log('Message received in background: ${message.toMap()}');

  await _setupNotifications();
  FCMHelper._maybeIncrementUnattendedCount(message.data);
}

Future<void> _setupNotifications() async {
  if (_isInitialized) return;

  if (Platform.isAndroid) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyACfztZ3WUKaNotmupnhX3YZU5CPZlu-wM',
        appId: '1:560488732660:android:27c406f01ad2bd19f5cba1',
        messagingSenderId: '560488732660',
        projectId: 'work4me-56f81',
        storageBucket: 'work4me-56f81.firebasestorage.app',
      ),
    );
  } else {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyACfztZ3WUKaNotmupnhX3YZU5CPZlu-wM',
        appId: '1:560488732660:ios:f85d6cee20fdc775f5cba1',                 // e.g. 1:560488732660:ios:abcdef1234567890
        messagingSenderId: '560488732660',          // same project sender ID
        projectId: 'work4me-56f81',
        storageBucket: 'work4me-56f81.firebasestorage.app',
        iosBundleId: 'com.inperfy.naborgo',
        // Optional if provided by Firebase:
        // iosClientId: '<YOUR_IOS_CLIENT_ID>',
        // trackingId, databaseURL, measurementId are not required for FCM
      ),
    );
  }

  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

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

  /// iOS: allow alert/badge/sound when app is in foreground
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
    /// LISTEN FOR NOTIFICATION IN BACKGROUND AND TERMINATED STATE.
    FirebaseMessaging.onBackgroundMessage(_customBackgroundMessagingHandler);

    /// GET THE DEVICE TOKEN NEEDED FOR SENDING NOTIFICATION
    _getToken();

    /// LISTEN FOR DEVICE TOKEN REFRESH.
    FirebaseMessaging.instance.onTokenRefresh.listen(_sendTokenToServer);
  }

  static void _getToken() =>
      FirebaseMessaging.instance.getToken().then(_sendTokenToServer);

  static Future<void> requestPermission() async {
    /// REQUEST PERMISSION TO SEND NOTIFICATION TO DEVICE.
    final NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission();
    log('[NOTIFICATION PERMISSION AUTHORIZATION STATUS]: ${settings.authorizationStatus}');
    _getToken();

    // iOS: also request local notifications permissions for foreground banners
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

    await Future.delayed(const Duration(seconds: 5));
    _sendTokenToServer(token);
  }

  static void foregroundMessagingHandler(WidgetRef ref, RemoteMessage message) {
    log('Message received in foreground: ${message.toMap()}');

    _maybeIncrementUnattendedCount(message.data);

    if (message.notification == null) return;

    /// Check if the current screen is not where we are about to navigate too.
    final bool notShowSnackBar =
        message.data['screen'] == AppConstants.orderChat &&
            currentRouteName == ChatScreen.routeName;

    if (notShowSnackBar) return;

    _showInAppNotification(ref, message);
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

    final String? rawOrders =
        await _secureStorage.read(key: _unseenOrdersKey + userId);
    final List<String> unseenOrders = rawOrders == null
        ? <String>[]
        : rawOrders.split(',').where((String id) => id.trim().isNotEmpty).toList();

    if (!unseenOrders.contains(orderId)) {
      unseenOrders.add(orderId);
      final String joined = unseenOrders.join(',');
      await _secureStorage.write(key: _unseenOrdersKey + userId, value: joined);
    }

    if (screen == AppConstants.orderChat) {
      final String? rawChats =
          await _secureStorage.read(key: _unseenOrderChatKey + userId);

      final Map<String, int> unseenChats =
          rawChats == null || rawChats.trim().isEmpty
              ? <String, int>{}
              : (jsonDecode(rawChats) as Map<String, dynamic>)
                  .map((String key, dynamic value) =>
                      MapEntry<String, int>(key, value as int));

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

}
