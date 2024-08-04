import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';
import 'components/icon_widget.dart';
import 'components/image_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _switchValue = false;
  bool _switchValue1 = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 80.h,
        title: Padding(
          padding: EdgeInsets.only(left: 10.sp, right: 10.sp),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 48.h,
                width: 48.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(image: AssetImage(Work4MeAssetsPath.profile),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Text(Work4MeText.user, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 16.sp, color: blackText, fontWeight: FontWeight.w500),),
              const Spacer(),
              Icon(Icons.verified, color: epicBlue,),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////////
              /// PROFILE PAGE
              /////////////////////////////////////////////////////////
              ImageWidget(imagePath: Work4MeAssetsPath.edit, textPath: Work4MeText.edit, onTap: () {},),
              SizedBox(height: 15.h,),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 44.h,
                    width: 44.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: epicBlueSecondary,
                    ),
                    child: const Center(child: Icon(Icons.fingerprint_outlined),),
                  ),
                  SizedBox(width: 15.w),
                  Text(Work4MeText.biometric, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 17.sp, color: blackText, fontWeight: FontWeight.w400),),
                  const Spacer(),
                  Transform.scale(
                    scale: 0.55,
                    child: Switch(
                      value: _switchValue,
                      activeTrackColor: epicBlue,
                      activeColor: whiteText,
                      onChanged: (value) {
                        setState(() {
                          _switchValue = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.h,),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 44.h,
                    width: 44.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: epicBlueSecondary,
                    ),
                    child: Center(child: Icon(Icons.notifications_none_outlined, color: mithrilColor,),),
                  ),
                  SizedBox(width: 15.w),
                  Text(Work4MeText.pushNotification, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 17.sp, color: blackText, fontWeight: FontWeight.w400),),
                  const Spacer(),
                  Transform.scale(
                    scale: 0.55,
                    child: Switch(
                      value: _switchValue1,
                      activeTrackColor: epicBlue,
                      activeColor: whiteText,
                      onChanged: (value) {
                        setState(() {
                          _switchValue1 = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.h),
              IconWidget(icon: Icons.verified_user, textPath: Work4MeText.changePassword, onTap: () {pushNamed(context, AppRoutes.changePassword.routeName);},),
              SizedBox(height: 15.h),
              IconWidget(icon: Icons.headset_mic_outlined, textPath: Work4MeText.contactSupport1, onTap: () {},),
              SizedBox(height: 15.h),
              ImageWidget(imagePath: Work4MeAssetsPath.about, textPath: Work4MeText.about, onTap: () {},),
              SizedBox(height: 15.h,),
              IconWidget(icon: Icons.logout_outlined, textPath: Work4MeText.logout, onTap: () {pushNamed(context, AppRoutes.login.routeName);},),
              SizedBox(height: 20.h,),
              SizedBox(
                width: 290.w,
                child: Padding(
                  padding: EdgeInsets.only(left: 10.sp),
                  child: Text(Work4MeText.aboutWork4Me, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 12.5.sp, color: blackText, fontWeight: FontWeight.w400), textAlign: TextAlign.center,),
                ),),
              SizedBox(height: 10.h,),
              Center(child: Text(Work4MeText.viewLicense, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 16.sp, color: epicBlue, fontWeight: FontWeight.w400, decoration: TextDecoration.underline, decorationColor: epicBlue, decorationThickness: 2.0),),),
              SizedBox(height: 20.h,),
              Center(child: Text(Work4MeText.version, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 16.sp, color: mithrilColor, fontWeight: FontWeight.w400),),),
              SizedBox(height: 10.h,),
            ],
          ),
        ),
      ),
    );
  }
}

