import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/buttons.dart';
import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../pages/select_user_type/screen.dart';
import '../../../routers/app_routes.dart';

class ConfirmActionBottomSheetContent extends StatelessWidget {
  const ConfirmActionBottomSheetContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlurryBackground(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 32.0.h),
        child: Column(
          spacing: 24.0.h,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(ImageAssetNames.chatQuestion),
            Text(
              'Mark Service as done?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.0.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0E0E0E),
              ),
            ),
            Text(
              'Are you sure your service was completed? Make sure to check well',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.0.sp,
                fontWeight: FontWeight.normal,
                color: Colors.black.withValues(alpha: .65),
              ),
            ),
            Row(
              spacing: 15.0.w,
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: epicBlue,
                      side: BorderSide(color: btnOutlineColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0.r),
                      ),
                    ),
                    child: const Center(child: Text(Work4MeText.cancel)),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: tileColor,
                      foregroundColor: epicBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0.r),
                      ),
                    ),
                    child: const Center(child: Text('Yes')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
