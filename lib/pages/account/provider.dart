import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/providers.dart';
import '../../components/in_app_web_view.dart';
import '../../constants/text_constants.dart';
import '../../core/services/fcm_helper.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/api_services/user.dart';
import '../../data/network/constants.dart';
import '../../pages/orders/customer/provider.dart';
import '../../routers/app_routes.dart';
import '../../screens/blocked_users_screen.dart';
import '../../utils/snack_bar.dart';
import '../contact_support/page.dart';
import '../current_vendor_profile/provider.dart';
import '../edit_profile/page.dart';
import '../help_feed/community/provider.dart';
import '../help_feed/my_post/provider.dart';
import '../help_feed/my_responses/provider.dart';
import '../login/page.dart';
import '../orders/vendor/provider.dart';
import '../password_manager/page.dart';
import '../profile/page.dart';
import '../registration/page.dart';
import '../wallet/provider.dart';
import 'components/dialog.dart';

class _State {
  _State({
    this.availabilityStatus = false,
    this.bioSignIn = false,
    this.pushNotification = true,
    this.updatingImage = false,
  });

  final bool availabilityStatus;
  final bool bioSignIn;
  final bool pushNotification;
  final bool updatingImage;

  _State copyWith({
    bool? availabilityStatus,
    bool? bioSignIn,
    bool? pushNotification,
    bool? updatingImage,
  }) {
    return _State(
      bioSignIn: bioSignIn ?? this.bioSignIn,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      pushNotification: pushNotification ?? this.pushNotification,
      updatingImage: updatingImage ?? this.updatingImage,
    );
  }
}

class _ProfileNotifier extends Notifier<_State> {
  bool _isPicking = false;
  final _auth = AuthApiService();

  @override
  _State build() {
    return _State();
  }

  Future<void> initializeBiometricState() async {
    // First check local storage
    final localEnabled = await _auth.biometricEnabled;
    debugPrint('[Biometric] Local storage: $localEnabled');
    
    // Then fetch from backend to ensure sync
    final response = await UserApiService.getBiometricSetting();
    
    if (response.hasData) {
      final backendEnabled = response.data!;
      debugPrint('[Biometric] Backend setting: $backendEnabled');
      
      // Sync local storage with backend
      if (backendEnabled != localEnabled) {
        debugPrint('[Biometric] Mismatch detected - Local: $localEnabled, Backend: $backendEnabled');
        if (backendEnabled) {
          // Backend says enabled but local says no - this shouldn't happen
          // Keep local state since we need credentials
          debugPrint('[Biometric] Backend enabled but no local credentials');
        } else {
          // Backend says disabled, clear local storage
          debugPrint('[Biometric] Clearing local storage to match backend');
          await _auth.disableBiometric();
        }
      }
      
      final finalState = backendEnabled && localEnabled;
      debugPrint('[Biometric] Final toggle state: $finalState');
      state = state.copyWith(bioSignIn: finalState);
    } else {
      // If backend call fails, use local state
      debugPrint('[Biometric] Backend call failed: ${response.error?.message}. Using local state: $localEnabled');
      state = state.copyWith(bioSignIn: localEnabled);
    }
  }

  void toggleAvailabilityStatus(BuildContext context) {
    if (isGuestUser(context, 'update your profile')) return;
    state = state.copyWith(availabilityStatus: !state.availabilityStatus);
  }

  Future<void> toggleBioSignInSwitch(BuildContext context) async {
    if (isGuestUser(context, 'update your profile')) return;
    
    final newValue = !state.bioSignIn;
    
    // If enabling biometric, we need credentials - they'll be set up on next login
    if (newValue) {
      showSnackBar(
        'Please enable biometric authentication during your next login',
        SnackBarType.info,
      );
      return;
    }
    
    // If disabling, update backend and local storage
    final response = await UserApiService.updateBiometricSetting(newValue);
    
    if (response.hasError) {
      showSnackBar(
        'Failed to update biometric setting',
        SnackBarType.error,
      );
      return;
    }
    
    // Clear biometric credentials from local storage
    await _auth.disableBiometric();
    state = state.copyWith(bioSignIn: newValue);
    
    showSnackBar(
      'Biometric authentication disabled',
      SnackBarType.success,
    );
  }

  void togglePushNotificationSwitch(BuildContext context) {
    if (isGuestUser(context, 'update your profile')) return;
    state = state.copyWith(pushNotification: !state.pushNotification);

    if (state.pushNotification) FCMHelper.requestPermission();
  }

  void onEditProfile(BuildContext context) {
    if (isGuestUser(context, 'update your profile')) return;

    pushNamed(
      context,
      ProfileScreen.routeName,
      arguments: Work4MeText.editProfile,
    );
  }

  void onRemoveProfileImage(BuildContext context) {}

  Future<void> onUpdateProfileImage(BuildContext context, int index) async {
    if (_isPicking) return;
    _isPicking = true;

    final source = ImageSource.values.elementAt(index);
    final result = await ImagePicker().pickImage(source: source);
    _isPicking = false;

    if (result == null) return;

    state = state.copyWith(updatingImage: true);
    final response = await UserApiService.updateProfileImage(result.path);
    state = state.copyWith(updatingImage: false);

    if (!context.mounted) return;

    if (response.hasError) {
      return showSnackBar(
        'Error updating profile picture',
        SnackBarType.error,
      );
    }

    ref.read(userProfileProvider.notifier).update((userProfile) {
      return userProfile!.copyWith(photoFileUri: response.data);
    });
  }

  bool isGuestUser(BuildContext context, String action) {
    if (ref.read(userProfileProvider)!.isGuest) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => GuestSignInDialog(action),
      );
      return true;
    }

    return false;
  }

  void onChangePassword(BuildContext context) {
    if (isGuestUser(context, 'update your profile')) return;

    pushNamed(context, PasswordManager.routeName);
  }

  void onContactSupport(BuildContext context) =>
      pushNamed(context, ContactSupportPage.routeName);

  void onEditPhone(BuildContext context) {
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'update your profile')) return;

    pushNamed(context, EditProfileScreen.routeName, arguments: false);
  }

  void onEditEmail(BuildContext context) {
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'update your profile')) return;

    pushNamed(context, EditProfileScreen.routeName, arguments: true);
  }

  Future<void> onSwitchAccount(BuildContext context) async {
    final user = ref.read(userProfileProvider);
    if (user == null || user.isGuest || user.roleNames.length < 2) return;

    final currentRole = ref.read(activeUserRoleProvider) ?? user.roleNames.first;
    final targetRole = currentRole.isCurrentUserCustomer ? Role.vendor : Role.customer;

    final response = await UserApiService.setLastViewedRole(targetRole);
    if (!context.mounted) return;

    if (response.hasError) {
      showSnackBar(response.error!.message, SnackBarType.error);
      return;
    }

    ref.read(activeUserRoleProvider.notifier).state = targetRole;
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }

  Future<void> onLogout(BuildContext context) async {
    final result = await showDialog<bool?>(
      context: context,
      builder: (_) => const LogoutBottomSheetContent(),
    );

    if (!context.mounted || result != true) return;

    if (ref.exists(communityTabProvider)) {
      ref.read(communityTabProvider.notifier).invalidate();
    }
    if (ref.exists(myPostTabProvider)) {
      ref.read(myPostTabProvider.notifier).invalidate();
    }
    if (ref.exists(myResponseTabProvider)) {
      ref.read(myResponseTabProvider.notifier).invalidate();
    }
    if (ref.exists(walletPageProvider)) {
      ref.read(walletPageProvider.notifier).invalidate();
    }
    if (ref.exists(walletPageProvider)) {
      ref.read(walletPageProvider.notifier).invalidate();
    }
    if (ref.exists(currentVendorProfilePageProvider)) {
      ref.read(currentVendorProfilePageProvider.notifier).invalidate();
    }

    if (ref.exists(customerOrdersPageProvider)) {
      ref.read(customerOrdersPageProvider.notifier).invalidate();
    }

    if (ref.exists(vendorOrdersPageProvider)) {
      ref.read(vendorOrdersPageProvider.notifier).invalidate();
    }

    pushNamedAndRemoveUntil(context, LoginScreen.routeName);
    UserApiService.logout();
  }

  void onViewLicense(BuildContext context) {}

  void onAbout(BuildContext context) => pushNamed(
      context, InAppWebViewPage.routeName,
      arguments:
          const InAppWebViewPageArgs(url: aboutUrl, title: r'About NaborGo'));

  void onPrivacyPolicy(BuildContext context) =>
      pushNamed(context, InAppWebViewPage.routeName,
          arguments: const InAppWebViewPageArgs(
              url: privacyPolicyUrl, title: 'Privacy Policy'));

  void onTermsOfUse(BuildContext context) {
    final userProfile = ref.read(userProfileProvider);
    
    // Use generic terms URL if user is guest/logged out
    if (userProfile == null || userProfile.isGuest) {
      pushNamed(context, InAppWebViewPage.routeName,
          arguments: const InAppWebViewPageArgs(
              url: termsOfUseUrl, title: 'Terms of Use'));
      return;
    }
    
    // Use role-specific terms URL for logged-in users
    final isVendor = userProfile.roleNames.firstOrNull?.isVendor ?? false;
    final url = isVendor ? vendorTermsUrl : customerTermsUrl;
    
    pushNamed(context, InAppWebViewPage.routeName,
        arguments: InAppWebViewPageArgs(
            url: url, title: 'Terms of Use'));
  }

  void onBlockedUsers(BuildContext context) =>
      pushNamed(context, BlockedUsersScreen.routeName);

  Future<void> onBecomeVendor(BuildContext context) async {
    if (isGuestUser(context, 'become a vendor')) return;

    final user = ref.read(userProfileProvider);
    if (user == null || user.isGuest) return;

    final bankDetailsResponse = await UserApiService.getBankDetails();
    final bankDetails = bankDetailsResponse.data;
    final hasConnectedBank = bankDetails?.hasConnectedBank ?? false;

    pushNamed(
      context,
      RegistrationPage.routeName,
      arguments: RegPageArgs(
        role: Role.vendor,
        authType: AuthType.email,
        isBecomeVendor: true,
        shouldShowBankDetailsStep: !hasConnectedBank,
        initialBankCode: bankDetails?.bankCode,
        initialBankAccountNumber: bankDetails?.bankAccountNumber,
        profilePhoto: user.photoFileUri,
      ),
    );
  }
}

final profileNotifierProvider =
    NotifierProvider<_ProfileNotifier, _State>(_ProfileNotifier.new);
