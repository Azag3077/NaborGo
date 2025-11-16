import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/buttons.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class BiometricsBottomSheet extends StatelessWidget {
  const BiometricsBottomSheet({
    super.key,
    required this.onLater,
    required this.onEnable,
  });

  final VoidCallback onLater;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: PopScope(
        canPop: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(20.0.w, 24.0.h, 20.0.w, 20.0.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Drag handle
              Container(
                width: 40.0.w,
                height: 4.0.h,
                margin: EdgeInsets.only(bottom: 20.0.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.0.r),
                ),
              ),
              
              // Icon with gradient background
              Container(
                width: 80.0.w,
                height: 80.0.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      epicBlue.withValues(alpha: 0.1),
                      epicBlue.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    Work4MeSvgAssets.biometric,
                    width: 40.0.w,
                    height: 40.0.w,
                    colorFilter: ColorFilter.mode(
                      epicBlue,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: 20.0.h),
              
              // Title
              Text(
                Work4MeText.enableBiometrics,
                style: TextStyle(
                  fontSize: 20.0.spMin,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade900,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 8.0.h),
              
              // Description
              Text(
                'Sign in faster and more securely using your fingerprint or face recognition',
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 24.0.h),
              
              // Action buttons
              Row(
                children: <Widget>[
                  Expanded(
                    child: SizedBox(
                      height: 48.0.h,
                      child: OutlinedButton(
                        onPressed: onLater,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0.r),
                          ),
                        ),
                        child: Text(
                          Work4MeText.maybeLater,
                          style: TextStyle(
                            fontSize: 14.0.spMin,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.0.w),
                  Expanded(
                    child: SizedBox(
                      height: 48.0.h,
                      child: ElevatedButton(
                        onPressed: onEnable,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: epicBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0.r),
                          ),
                        ),
                        child: Text(
                          Work4MeText.enable,
                          style: TextStyle(
                            fontSize: 14.0.spMin,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
