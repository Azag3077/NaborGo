import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'data/network/dio_client.dart';
import 'routers/app_routes.dart';

final navigatorKey = GlobalKey<NavigatorState>();

double _calculateDistance(Position pos1, Position pos2) {
  return Geolocator.distanceBetween(
    pos1.latitude,
    pos1.longitude,
    pos2.latitude,
    pos2.longitude,
  );
}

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

  Position? pos2;

  Geolocator.getPositionStream(
    locationSettings: const LocationSettings(distanceFilter: 100),
  ).listen((position) {
    final result = {
      'latitude': position.latitude,
      'longitude': position.longitude,
    };

    double? distance;
    if (pos2 != null) {
      distance = _calculateDistance(position, pos2!);
    }
    pos2 = position;
    debugPrint('Azag got new $result');
    debugPrint('Yielding by azag. [$distance]');
  });

  runApp(const ProviderScope(child: Work4Me()));
}

class Work4Me extends ConsumerWidget {
  const Work4Me({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
