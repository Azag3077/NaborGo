import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/custom_switch.dart';
import '../../../components/inappwebview.dart';
import '../../../components/list_tile.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../data/network/constants.dart';
import '../../../utils/providers.dart';
import '../../unauthenticated/page.dart';
import '../components/profile_image.dart';
import '../provider.dart';

class CustomerAccountScreen extends ConsumerWidget {
  const CustomerAccountScreen({super.key});

  static const routeName = 'customer-account';

  Widget _buildTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 4.0.h, bottom: 4.0.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17.0.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final state = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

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
            _buildTitle('Notification'),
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
            _buildTitle('Security'),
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
          _buildTitle('Support'),
          CustomListTile(
            onTap: () => notifier.onContactSupport(context),
            leadingIconData: Icons.headset_mic,
            titleText: 'Contact support',
          ),

          if (isSignedIn) ...[
            _buildTitle('Edit Profile'),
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
          _buildTitle('Legal & About'),
          CustomListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const InAppWebViewPage(
                  title: 'About NaborGo',
                  url: aboutUrl,
                ),
              ),
            ),
            leadingIconData: Icons.privacy_tip,
            titleText: 'About NaborGo',
          ),
          CustomListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const InAppWebViewPage(
                  title: 'Privacy Policy',
                  url: privacyPolicyUrl,
                ),
              ),
            ),
            leadingIconData: Icons.privacy_tip,
            titleText: 'Privacy Policy',
          ),
          CustomListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const InAppWebViewPage(
                    url: termsOfUseUrl, title: 'Terms of Use'),
              ),
            ),
            leadingIconData: Icons.description,
            titleText: 'Terms of Use',
          ),

          if (isSignedIn) ...[
            _buildTitle('Account Options'),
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
            SizedBox(height: 64.0.h),
          ],
        ],
      ),
    );
  }
}
