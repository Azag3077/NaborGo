import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/network/api_services/notifications.dart';
import '../../data/network/api_services/user.dart';
import '../../main.dart';
import '../../pages/notification/provider.dart';
import '../../screens/chat/chat_screen.dart';
import 'fcm_screen_handlers.dart';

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

  static Future<void> _onBackgroundMessage(RemoteMessage message) async {
    log('Handling a background message: ${message.messageId}');

    if (message.notification != null) {
      log('Notification Title: ${message.notification!.title}');
      log('Notification Body: ${message.notification!.body}');
      log('Notification Data: ${message.data}');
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

  static void _showTopNotificationBanner(BuildContext context, RemoteMessage message, RemoteNotification notif) {
    late final OverlayEntry overlayEntry;
    final navigator = Navigator.of(context);
    final overlayState = navigator.overlay;

    if (overlayState == null) {
      return;
    }

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).viewPadding.top + 16,
        left: 16,
        right: 16,
        child: _NotificationBanner(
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

    Future.delayed(const Duration(seconds: 40), () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }

  static void _onMessage(RemoteMessage message) {
    log('Message received in foreground: ${message.messageId}');
    final notif = message.notification;
    if (notif == null) return;

    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    
    // TODO: Move away
    //var value = ModalRoute.of(ctx)?.settings.name;
    //final notShowSnackBar = message.data['screen'] == 'OrderChat' && ChatScreen.routeName == ModalRoute.of(ctx)?.settings.name;

    const notShowSnackBar = false;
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
      if (notificationId != null){
        markNotificationAsReadAndUpdateState(notificationId);
      }
    } else {
      log('⚠️ No FCM handler registered for screen="$screen"');
    }
  }

  static Future<void> markNotificationAsReadAndUpdateState(String notificationId) async {
    await NotificationsController.markAsRead(notificationId);

    final container = ProviderContainer();
    final notifier = container.read(notificationPageProvider(null).notifier);

    notifier.markAsReadById(notificationId);
  }
}

class _NotificationBanner extends StatelessWidget {
  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _NotificationBanner({
    required this.title,
    required this.body,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications, color: Colors.blue, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(body,
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onTap,
                child: const Text('View'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
