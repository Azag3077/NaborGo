import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/custom_switch.dart';
import '../../../components/list_tile.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../profile_provider.dart';

class VendorProfileScreen extends ConsumerWidget {
  const VendorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 72.0.h,
        surfaceTintColor: Colors.transparent,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Container(
                height: 48.h,
                width: 48.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage(Work4MeAssetsPath.profile),
                  ),
                ),
              ),
              SizedBox(width: 10.0.w),
              Text(
                Work4MeText.user,
                style: Work4MeTextStyle.caption1Regular.copyWith(
                    fontSize: 16.sp,
                    color: blackText,
                    fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Icon(
                Icons.verified,
                color: epicBlue,
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Divider(color: dividerColor),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(8.0.w),
              // padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    //////////////////////////////////////////////////////////
                    /// PROFILE PAGE
                    /////////////////////////////////////////////////////////
                    CustomListTile(
                      onTap: () => notifier.onEditProfile(context),
                      leadingPngIconPath: Work4MeAssetsPath.edit,
                      titleText: Work4MeText.edit,
                    ),
                    CustomListTile(
                      onTap: notifier.toggleAvailabilityStatus,
                      leadingIconData: Icons.notifications_none_outlined,
                      titleText: Work4MeText.availabilityStatus,
                      trailing: CustomSwitch(
                        value: state.availabilityStatus,
                      ),
                      contentPadding: EdgeInsets.fromLTRB(
                        16.0.w,
                        4.0.h,
                        8.0.w,
                        4.0.h,
                      ),
                    ),
                    CustomListTile(
                      onTap: notifier.toggleBioSignInSwitch,
                      leadingIconData: Icons.fingerprint_outlined,
                      titleText: Work4MeText.biometric,
                      trailing: CustomSwitch(
                        value: state.bioSignIn,
                      ),
                      contentPadding: EdgeInsets.fromLTRB(
                        16.0.w,
                        4.0.h,
                        8.0.w,
                        4.0.h,
                      ),
                    ),
                    CustomListTile(
                      onTap: notifier.togglePushNotificationSwitch,
                      leadingIconData: Icons.notifications_none_outlined,
                      titleText: Work4MeText.pushNotification,
                      trailing: CustomSwitch(
                        value: state.pushNotification,
                      ),
                      contentPadding: EdgeInsets.fromLTRB(
                        16.0.w,
                        4.0.h,
                        8.0.w,
                        4.0.h,
                      ),
                    ),
                    CustomListTile(
                      onTap: () => notifier.onChangePassword(context),
                      leadingIconData: Icons.verified_user,
                      titleText: Work4MeText.changePassword,
                    ),
                    CustomListTile(
                      onTap: () => notifier.onContactSupport(context),
                      leadingIconData: Icons.headset_mic_outlined,
                      titleText: Work4MeText.contactSupport1,
                    ),
                    CustomListTile(
                      onTap: () => notifier.onAbout(context),
                      leadingPngIconPath: Work4MeAssetsPath.about,
                      titleText: Work4MeText.about,
                    ),
                    CustomListTile(
                      onTap: () => notifier.onLogout(context),
                      leadingIconData: Icons.logout_outlined,
                      titleText: Work4MeText.logout,
                    ),

                    SizedBox(height: 24.0.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 36.0.w),
                      child: Text(
                        Work4MeText.aboutWork4Me,
                        textAlign: TextAlign.center,
                        style: Work4MeTextStyle.caption1Regular.copyWith(
                          fontSize: 12.5.sp,
                          color: blackText,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.0.h),
                    TextButton(
                      onPressed: () => notifier.onViewLicense(context),
                      child: Text(
                        Work4MeText.viewLicense,
                        style: Work4MeTextStyle.caption1Regular.copyWith(
                          fontSize: 16.sp,
                          color: epicBlue,
                          fontWeight: FontWeight.w400,
                          decoration: TextDecoration.underline,
                          decorationColor: epicBlue,
                          decorationThickness: 2.0,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      Work4MeText.version,
                      style: Work4MeTextStyle.caption1Regular.copyWith(
                        fontSize: 16.sp,
                        color: mithrilColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 10.0.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
