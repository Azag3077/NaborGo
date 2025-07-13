import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'core/navigation/route_observer.dart';
import 'core/services/fcm_helper.dart';
import 'data/network/dio_client.dart';
import 'pages/order_details/page.dart';
import 'providers/source_provider.dart';
import 'routers/app_routes.dart';
import 'screens/home_screen/customer/provider.dart';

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
    final container = ProviderScope.containerOf(navigatorKey.currentContext!, listen: false);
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
  KeyboardService.instance;

  await DioClient().initializeClient();
  await FCMHelper().setupNotifications();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyACfztZ3WUKaNotmupnhX3YZU5CPZlu-wM',
      appId: '1:560488732660:android:27c406f01ad2bd19f5cba1',
      messagingSenderId: '560488732660',
      projectId: 'work4me-56f81',
      storageBucket: 'work4me-56f81.firebasestorage.app',
    ),
  );

  runApp(const ProviderScope(child: NaborGo()));
}

class NaborGo extends ConsumerWidget {
  const NaborGo({super.key});

  void _handleDeepLink(Uri uri, BuildContext context) {
    // Example: myapp:posts/123
    final segments = uri.pathSegments;
    if (segments.isNotEmpty) {
      final id = int.tryParse(segments[0]);
      if (id == null) return;

      /// FIXME: We could search for the object by the specified [id] in
      /// FIXME: any of the states it could be but there's no guarantee
      /// FIXME: we would get a result or the latest. Best approach is
      /// FIXME: to send the object instead of the id, or retain the
      /// FIXME: id and provide an endpoint for getting the object.
      navigatorKey.currentState?.pushNamed(
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          postId: id,
          isRegularOrder: false,
          isOwnedByCurrentUser: false, // TODO:: Get real value
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1) Cold-start deep link
    ref.listen<AsyncValue<Uri?>>(initialAppLinkProvider, (_, next) {
      next.whenData((uri) {
        if (uri != null) _handleDeepLink(uri, context);
      });
    });

    // 2) In-app deep link
    ref.listen<AsyncValue<Uri?>>(appLinkStreamProvider, (_, next) {
      next.whenData((uri) {
        if (uri != null) _handleDeepLink(uri, context);
      });
    });

    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          title: 'NaborGo',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: epicBlue,
            useMaterial3: true,
            fontFamily: 'Inter',
            // fontFamily: GoogleFonts.aBeeZee().fontFamily,
            // fontFamily: GoogleFonts.().fontFamily,
            colorScheme: ColorScheme.fromSeed(seedColor: epicBlue),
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
          ),
          routes: appRoutes,
          navigatorKey: navigatorKey,
          navigatorObservers: [routeObserver],
        );
      },
    );
  }
}
