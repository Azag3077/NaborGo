import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../data/enums.dart';
import '../../data/models/customer_orders.dart';
import '../../data/models/feed.dart';
import '../../data/network/api_services/user.dart';
import '../../main.dart';
import '../../pages/task_order_details/post/customer/page.dart';
import '../../pages/task_order_details/regular/customer/page.dart';
import '../../routers/router.dart';

class FCMHelper {
  static final _firebaseMessaging = FirebaseMessaging.instance;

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

    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);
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
      // TODO: Temporarily commented
      // await Future.delayed(const Duration(seconds: 5));
      // _sendTokenToServer(token);
    }
  }

  static Future<void> _onBackgroundMessage(RemoteMessage message) async {
    log('Handling a background message: ${message.messageId}');

    if (message.notification != null) {
      log('Notification Title: ${message.notification!.title}');
      log('Notification Body: ${message.notification!.body}');
    }

    // Example: Trigger a local notification
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      channelDescription: 'channel_description',
      importance: Importance.high,
      priority: Priority.high,
    );

    const platformDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      message.notification?.title,
      message.notification?.body,
      platformDetails,
    );
  }

  static void _onMessage(RemoteMessage message) {
    log('Message received in foreground: ${message.messageId}');
  }

  static void _onMessageOpenedApp(RemoteMessage message) {
    log('Notification clicked: ${message.messageId}');
  }

  static Future<void> _handleNotificationTap(RemoteMessage message) async {
    log('[FCM] Notification tapped: ${message.messageId}');

    final data = message.data;
    final screen = data['screen'];

    if (screen == 'AcceptedPost') {
      final details = PostDetails.mapForAcceptedPostScreen(data);
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;

      pushNamed(
        context,
        CustomerPostOrderDetailsPage.routeName,
        arguments: CustomerPostOrderDetailsPageArgs(
          id: details.id,
          title: details.title,
          content: details.content,
          createdOn: details.createdOn,
          fileUris: details.fileUris,
          status: details.status,
        ),
      );
    }
    else if (screen == 'ProposedPrice'){
      final details = CustomerFullOrderDetails.fromJsonString(data);
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;

      pushNamed(
        context,
        CustomerRegularOrderDetailsPage.routeName,
        arguments: (null, RegularOrderStatus.$Accepted, details)
      );
    }

    else if (screen == 'CancelledOrder'){
      final details = CustomerFullOrderDetails.fromJsonString(data);
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;

      pushNamed(
        context,
        CustomerRegularOrderDetailsPage.routeName,
        arguments: (null, RegularOrderStatus.$Cancelled, details)
      );
    }
    // Add more screen handling as needed
  }
}