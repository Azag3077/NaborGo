import 'dart:async';
// 'dart:io' not required for Firebase auto-config; kept only if you need platform checks elsewhere

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'core/navigation/route_observer.dart';
import 'core/services/fcm_helper.dart';
import 'data/network/dio_client.dart';
import 'providers/source_provider.dart';
import 'routers/app_routes.dart';
import 'core/services/auth_redirect.dart';
import 'pages/login/page.dart';
import 'utils/providers.dart';
import 'screens/home_screen/customer/provider.dart';
import 'utils/deep_link.dart';

class KeyboardService with WidgetsBindingObserver {
  KeyboardService._privateConstructor() {
    WidgetsBinding.instance.addObserver(this);
  }

  static final KeyboardService instance = KeyboardService._privateConstructor();

  static double keyboardHeight = 320.0;
  static double keyboardAnimHeight = 0.0;

  Timer? _keyboardDebounce;

  @override
  void didChangeMetrics() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    final pixelRatio = views.firstOrNull?.devicePixelRatio ?? 1.0;
    final bottomInset = views.firstOrNull?.viewInsets.bottom ?? 0.0;

    keyboardAnimHeight = bottomInset / pixelRatio;

    _keyboardDebounce?.cancel();
    _keyboardDebounce = Timer(const Duration(milliseconds: 200), () {
      if (bottomInset > 0) keyboardHeight = bottomInset / pixelRatio;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconnectSignalR();
    }
  }

  void _reconnectSignalR() {
    final container =
        ProviderScope.containerOf(navigatorKey.currentContext!, listen: false);
    final chatHub = container.read(chatHubProvider.notifier);
    chatHub.hub.connect();
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }
}

final navigatorKey = GlobalKey<NavigatorState>();
final routeObserver = TrackingRouteObserver();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase using platform-provided configuration
  // (google-services.json on Android, GoogleService-Info.plist on iOS).
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } on FirebaseException catch (e) {
    // If another path already initialized the default app, ignore duplicate.
    if (e.code != 'duplicate-app') rethrow;
  }
  await DioClient().initializeClient();
  await FCMHelper.setupListeners();

  runApp(const ProviderScope(child: NaborGo()));
}

class NaborGo extends ConsumerStatefulWidget {
  const NaborGo({super.key});

  @override
  ConsumerState<NaborGo> createState() => _NaborGoState();
}

class _NaborGoState extends ConsumerState<NaborGo> {
  @override
  void initState() {
    super.initState();

    /// LISTEN FOR WHEN THE NOTIFICATION IS TAPPED FROM BACKGROUND STATE
    FirebaseMessaging.onMessageOpenedApp
        .listen((message) => FCMHelper.handleNotificationTap(ref, message));

    /// LISTEN FOR NOTIFICATION IN FOREGROUND.
    FirebaseMessaging.onMessage.listen(
        (message) => FCMHelper.foregroundMessagingHandler(ref, message));

    // Register a handler that lets non-UI code (eg the network layer)
    // trigger a navigation to the login screen when authentication
    // problems (401) are detected.
    AuthRedirect.setHandler(() {
      try {
        // Clear in-memory user state if available
        final container = ProviderScope.containerOf(navigatorKey.currentContext!, listen: false);
        try {
          container.read(userProfileProvider.notifier).state = null;
        } catch (_) {}

        // Try to disconnect any active chat hub to avoid stale connections
        try {
          final chatHubNotifier = container.read(chatHubProvider.notifier);
          chatHubNotifier.hub.disconnect();
        } catch (_) {}

        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          LoginScreen.routeName,
          (route) => false,
        );
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keep SignalR connection alive by watching the provider
    ref.watch(chatHubProvider);
    
    ref.listen<AsyncValue<Uri?>>(
        appLinkStreamProvider, (_, next) => next.whenData(handleDeepLink));

    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          title: 'NaborGo',
          debugShowCheckedModeBanner: false,
          restorationScopeId: 'app',
          theme: ThemeData(
            primaryColor: epicBlue,
            useMaterial3: true,
            fontFamily: 'Inter',
            // fontFamily: GoogleFonts.aBeeZee().fontFamily,
            // fontFamily: GoogleFonts.().fontFamily,
            colorScheme: ColorScheme.fromSeed(
              seedColor: epicBlue,
              primary: epicBlue,
            ),
            scaffoldBackgroundColor: const Color(0xFFFAFAFA),
            appBarTheme: AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.white,
              titleTextStyle: Work4MeTextStyle.caption1Regular.copyWith(
                color: black1,
                fontSize: 24.0.spMin,
                fontWeight: FontWeight.bold,
              ),
            ),
            fontFamilyFallback: const ['Roboto', 'sans-serif'],
            navigationBarTheme: NavigationBarThemeData(
              indicatorColor: Colors.red,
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
                fontSize: 16.spMin,
              ),
            ),
            tabBarTheme: TabBarThemeData(
              labelColor: epicBlue,
              indicatorColor: epicBlue,
              unselectedLabelColor: unselectedLabelColor,
              labelStyle:
                  Work4MeTextStyle.caption2Medium.copyWith(fontSize: 14.spMin),
            ),
            bottomSheetTheme: const BottomSheetThemeData(
              backgroundColor: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              insetPadding: EdgeInsets.symmetric(horizontal: 32.0.w),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0.r),
              ),
            ),
          ),
          routes: appRoutes,
          navigatorKey: navigatorKey,
          navigatorObservers: [routeObserver],
        );
      },
    );
  }
}
