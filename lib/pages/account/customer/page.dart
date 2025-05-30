import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/custom_switch.dart';
import '../../../components/list_tile.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../../../core/extensions/string.dart';
import '../../../utils/providers.dart';
import '../components/profile_image.dart';
import '../provider.dart';

class CustomerAccountScreen extends ConsumerWidget {
  const CustomerAccountScreen({super.key});

  static const routeName = 'customer-account';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final state = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Account'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0.sp),
        child: Column(
          spacing: 8.0.h,
          children: <Widget>[
            UserProfileImage(
              imageUrl: userProfile.photoFileUri,
              onTap: () => notifier.onEditProfile(context),
              onEdit: () => notifier.onEditProfile(context),
            ),
            SizedBox(height: 24.0.h),
            //////////////////////////////////////////////////////////
            /// PROFILE PAGE
            /////////////////////////////////////////////////////////
            CustomListTile(
              onTap: () => notifier.togglePushNotificationSwitch(context),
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
              onTap: () => notifier.toggleBioSignInSwitch(context),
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
              onTap: () => notifier.onChangePassword(context),
              leadingIconData: Icons.verified_user,
              titleText: Work4MeText.changePassword.title,
            ),
            CustomListTile(
              onTap: () => notifier.onContactSupport(context),
              leadingIconData: Icons.headset_mic_outlined,
              titleText: Work4MeText.contactSupport1.title,
            ),
            CustomListTile(
              onTap: () => notifier.onAbout(context),
              leadingPngIconPath: Work4MeAssetsPath.about,
              titleText: Work4MeText.about,
            ),
            // CustomListTile(
            //   onTap: () => notifier.onLogout(context),
            //   leadingIconData: Icons.logout_outlined,
            //   titleText: Work4MeText.logout,
            // ),
            CustomListTile(
              onTap: () => notifier.onLogout(context),
              leadingIconData: Icons.logout_outlined,
              titleText: Work4MeText.switchToVendor,
            ),

            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}
