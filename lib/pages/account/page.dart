import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/custom_switch.dart';
import '../../components/list_tile.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../core/services/app_version.dart';
import '../../utils/providers.dart';
import '../unauthenticated/page.dart';
import 'components/account_title_text.dart';
import 'components/profile_image.dart';
import 'provider.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  static const routeName = 'account';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final state = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);
    final appInfo = ref.watch(appInfoFutureProvider).valueOrNull;

    final isSignedIn = !userProfile.isGuest;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Account'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.0.sp),
        children: <Widget>[
          if (isSignedIn) ...[
            Center(
              child: UserProfileImage(
                dimension: 124.0.w,
                imageUrl: userProfile.photoFileUri,
                isLoading: state.updatingImage,
                onUpdate: (value) =>
                    notifier.onUpdateProfileImage(context, value),
                onRemove: () => notifier.onRemoveProfileImage(context),
              ),
            ),
            SizedBox(height: 24.0.h),
            //////////////////////////////////////////////////////////
            /// PROFILE PAGE
            /////////////////////////////////////////////////////////
            const AccountTitleText('Notification'),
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
            const AccountTitleText('Security'),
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
              titleText: 'Change password',
            ),
          ] else
            UnAuthenticatedPage(
              'manage your account.',
              padding: EdgeInsets.symmetric(
                horizontal: 24.0.w,
                vertical: 16.0.h,
              ),
            ),

          ///
          const AccountTitleText('Support'),
          CustomListTile(
            onTap: () => notifier.onContactSupport(context),
            leadingIconData: Icons.headset_mic,
            titleText: 'Contact support',
          ),

          if (isSignedIn) ...[
            const AccountTitleText('Edit Profile'),
            CustomListTile(
              onTap: () => notifier.onEditPhone(context),
              leadingIconData: CupertinoIcons.phone_fill,
              titleText: 'Change phone number',
            ),
            CustomListTile(
              onTap: () => notifier.onEditEmail(context),
              leadingIconData: CupertinoIcons.mail_solid,
              titleText: 'Change email address',
            ),
          ],

          ///
          const AccountTitleText('Legal & About'),
          CustomListTile(
            onTap: () => notifier.onAbout(context),
            leadingIconData: Icons.privacy_tip,
            titleText: r'About NaborGo',
          ),
          CustomListTile(
            onTap: () => notifier.onPrivacyPolicy(context),
            leadingIconData: Icons.privacy_tip,
            titleText: 'Privacy Policy',
          ),
          CustomListTile(
            onTap: () => notifier.onTermsOfUse(context),
            leadingIconData: Icons.description,
            titleText: 'Terms of Use',
          ),

          if (isSignedIn) ...[
            const AccountTitleText('Account Options'),
            if (userProfile.roleNames.length > 1)
              CustomListTile(
                onTap: () => notifier.onLogout(context),
                leadingIconData: Icons.logout,
                titleText: Work4MeText.switchToVendor,
              ),
            CustomListTile(
              onTap: () => notifier.onLogout(context),
              leadingIconData: Icons.logout,
              titleText: 'Logout',
              textColor: pryRed,
            ),
            if (appInfo != null) ...[
              SizedBox(height: 24.0.h),
              Row(
                spacing: 4.0.w,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'Version:',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.0.spMin,
                    ),
                  ),
                  Text(
                    appInfo.version,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15.0.spMin,
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: 64.0.h),
          ],
        ],
      ),
    );
  }
}

final appInfoFutureProvider =
    FutureProvider<AppInfo>((_) async => await AppInfo.get());
