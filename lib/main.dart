import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constants/color_constants.dart';
import 'constants/text_style_constants.dart';
import 'routers/app_routes.dart';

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
            navigationBarTheme: NavigationBarThemeData(
              indicatorColor: Colors.blue,
              labelTextStyle:
                  MaterialStateProperty.resolveWith<TextStyle?>((states) {
                if (states.contains(MaterialState.selected)) {
                  return Work4MeTextStyle.caption1Regular
                      .copyWith(color: epicBlue);
                }
                return const TextStyle();
              }),
            ),
            textTheme: TextTheme(
              // bodySmall: TextStyle(
              //   height: 1.4,
              //   wordSpacing: 1.0,
              //   letterSpacing: .3,
              //   fontSize: 13.0,
              //   color: Colors.blueGrey.shade700,
              // ),
              bodyMedium: TextStyle(
                color: body2Regular,
                fontSize: 16.sp,
              ),
              // titleLarge: const TextStyle(
              //   fontWeight: FontWeight.w500,
              //   fontSize: 22.0,
              //   color: Colors.blueGrey,
              // ),
              // titleMedium: const TextStyle(
              //   fontSize: 17.0,
              //   height: 1.3,
              //   fontWeight: FontWeight.w500,
              //   color: Color(0xFF2E3E5C),
              // ),
              // headlineLarge: TextStyle(
              //   fontWeight: FontWeight.bold,
              //   fontSize: 32.0,
              //   color: Colors.blueGrey.shade800,
              // ),
            ),
          ),
          routes: appRoutes,
        );
      },
    );
  }
}
