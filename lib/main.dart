import 'package:device_preview_plus/device_preview_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'data/network/dio_client.dart';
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

  runApp(
    ProviderScope(
      child: DevicePreview(
        // enabled: !kReleaseMode,
        enabled: false,
        builder: (context) => const Work4Me(),
      ),
    ),
  );
}

class Work4Me extends ConsumerWidget {
  const Work4Me({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: DevicePreview.locale(context),
          builder: DevicePreview.appBuilder,
          theme: ThemeData(
            primaryColor: epicBlue,
            useMaterial3: true,
            fontFamily: 'Inter',
            colorScheme: ColorScheme.fromSeed(seedColor: epicBlue),
            scaffoldBackgroundColor: const Color(0xFFFAFAFA),
            dividerTheme: DividerThemeData(color: dividerColor),
            appBarTheme: AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.white,
              titleTextStyle: Work4MeTextStyle.caption1Regular.copyWith(
                color: black1,
                fontSize: 24.0.sp,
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
                fontSize: 16.sp,
              ),
            ),
            tabBarTheme: TabBarTheme(
              labelColor: epicBlue,
              indicatorColor: epicBlue,
              unselectedLabelColor: unselectedLabelColor,
              labelStyle:
                  Work4MeTextStyle.caption2Medium.copyWith(fontSize: 14.sp),
            ),
            bottomSheetTheme: const BottomSheetThemeData(
              backgroundColor: Colors.white,
            ),
          ),
          routes: appRoutes,
          navigatorKey: navigatorKey,
        );
      },
    );
  }
}
