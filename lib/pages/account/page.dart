import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/custom_switch.dart';
import '../../components/list_tile.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../data/enums.dart';
import '../../core/services/app_version.dart';
import '../../routers/router.dart';
import '../../utils/providers.dart';
import '../account_deletion/page.dart';
import '../unauthenticated/page.dart';
import 'components/account_title_text.dart';
import 'components/profile_image.dart';
import 'provider.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  static const routeName = 'account';

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize biometric state once when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProfile = ref.read(userProfileProvider);
      if (userProfile != null && !userProfile.isGuest) {
        ref.read(profileNotifierProvider.notifier).initializeBiometricState();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider)!;
    final state = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);
    final appInfo = ref.watch(appInfoFutureProvider).valueOrNull;

    final isSignedIn = !userProfile.isGuest;
    final hasVendorRole = userProfile.roleNames.any((role) => role.isVendor);
    final hasCustomerRole =
      userProfile.roleNames.any((role) => role.isCurrentUserCustomer);
    final activeRole = ref.watch(activeUserRoleProvider) ??
      (userProfile.roleNames.isNotEmpty
        ? userProfile.roleNames.first
        : Role.customer);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Account'),
      ),
      body: ListView(
        padding: EdgeInsets.only(
          left: 16.0.sp,
          right: 16.0.sp,
          top: 16.0.sp,
          bottom: MediaQuery.of(context).padding.bottom + 16.0.sp,
        ),
        children: <Widget>[
          if (isSignedIn) ...[
            Center(
              child: UserProfileImage(
                dimension: 110.0.w,
                imageUrl: userProfile.photoFileUri,
                isLoading: state.updatingImage,
                onUpdate: (value) =>
                    notifier.onUpdateProfileImage(context, value),
                onRemove: () => notifier.onRemoveProfileImage(context),
              ),
            ),
            SizedBox(height: 16.0.h),
            //////////////////////////////////////////////////////////
            /// PROFILE PAGE
            /////////////////////////////////////////////////////////
            const AccountTitleText('Security'),
            CustomListTile(
              onTap: () => notifier.toggleBioSignInSwitch(context),
              leadingIconData: Icons.fingerprint_outlined,
              titleText: Work4MeText.biometric,
              trailing: CustomSwitch(
                value: state.bioSignIn,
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
          const AccountTitleText('Support'),
          CustomListTile(
            onTap: () => notifier.onContactSupport(context),
            leadingIconData: Icons.headset_mic,
            titleText: 'Contact support',
          ),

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
            CustomListTile(
              onTap: () => notifier.onBlockedUsers(context),
              leadingIconData: Icons.block,
              titleText: 'Blocked Neighbors',
            ),
            CustomListTile(
              onTap: () {
                pushNamed(context, AccountDeletionPage.routeName);
              },
              leadingIconData: Icons.delete_forever,
              titleText: 'Delete Account',
              textColor: Colors.red,
            ),
            if (hasCustomerRole && !hasVendorRole)
              CustomListTile(
                onTap: () => notifier.onBecomeVendor(context),
                leadingIconData: Icons.storefront,
                titleText: Work4MeText.becomeVendor,
              ),
            if (userProfile.roleNames.length > 1)
              CustomListTile(
                onTap: () => notifier.onSwitchAccount(context),
                leadingIconData: Icons.logout,
                titleText: activeRole.isCurrentUserCustomer
                    ? Work4MeText.switchToVendor
                    : Work4MeText.switchToCustomer,
              ),
            CustomListTile(
              onTap: () => notifier.onLogout(context),
              leadingIconData: Icons.logout,
              titleText: 'Logout',
              textColor: pryRed,
            ),
            if (appInfo != null) ...[
              SizedBox(height: 20.0.h),
              Center(
                child: Text(
                  'Version ${appInfo.version}',
                  style: TextStyle(
                    fontSize: 11.0.spMin,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
            SizedBox(height: 24.0.h),
          ],
        ],
      ),
    );
  }
}

final appInfoFutureProvider =
    FutureProvider<AppInfo>((_) async => await AppInfo.get());
