import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'routers/app_routes.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() => runApp(const ProviderScope(child: MyApp()));

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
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
}
