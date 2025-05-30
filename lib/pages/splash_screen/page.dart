import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import 'provider.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(splashScreenProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          Work4MeAssetsPath.launcherIcon,
          height: 188.h,
        ),
      ),
    );
  }
}
