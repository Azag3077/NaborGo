import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'data/network/dio_client.dart';
import 'providers/push_notification_provider.dart';
import 'routers/app_routes.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DioClient().initializeClient();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyACfztZ3WUKaNotmupnhX3YZU5CPZlu-wM',
      appId: '1:560488732660:android:27c406f01ad2bd19f5cba1',
      messagingSenderId: '560488732660',
      projectId: 'work4me-56f81',
      storageBucket: 'work4me-56f81.firebasestorage.app',
    ),
  );
  // requestPermissions();
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const ProviderScope(child: MyApp()));
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  //print('Handling a background message: ${message.messageId}');
}

void requestPermissions() {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
    provisional: false,
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    //   //print('Received a message while the app is in foreground: ${message.notification?.title}');
    // });
    //
    // updateDeviceToken(ref);

    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: epicBlue,
            useMaterial3: true,
            scaffoldBackgroundColor: whiteText,
            appBarTheme: AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.white,
              titleTextStyle: Work4MeTextStyle.caption1Regular.copyWith(
                color: blackText,
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              indicatorColor: Colors.blue,
              labelTextStyle:
                  WidgetStateProperty.resolveWith<TextStyle?>((states) {
                if (states.contains(WidgetState.selected)) {
                  return Work4MeTextStyle.caption1Regular
                      .copyWith(color: epicBlue);
                }
                return const TextStyle();
              }),
            ),
            textTheme: TextTheme(
              bodyMedium: TextStyle(
                color: body2Regular,
                fontSize: 16.sp,
              ),
            ),
          ),
          routes: appRoutes,
          navigatorKey: navigatorKey,
        );
      },
    );
  }

  Future<void> updateDeviceToken(WidgetRef ref) async {
    String? token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await ref.read(deviceTokenProvider.notifier).updateToken(token);
    }

    // FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    //   print('Got new token: $newToken');
    //   ref.read(deviceTokenProvider.notifier).updateToken(newToken);
    // });
  }
}
