import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/models/user.dart';
import '../../data/services/apple_credential_storage.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../login/provider.dart';
import '../registration/page.dart';
import '../select_signup_type/page.dart';

final selectUserTypePageProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void onPageChanged(int index) => state = index;

  void onSelect(BuildContext context, bool isCurrentUserCustomer, bool signingInAsGuest) async {
    final role = isCurrentUserCustomer ? Role.customer : Role.vendor;

    if (signingInAsGuest) return _signInAsGuest(context, role);
    
    // Check if there's a pending Firebase signup from login attempt
    final pendingSignup = ref.read(pendingFirebaseSignupProvider);
    if (pendingSignup != null) {
      // Clear the pending signup state
      ref.read(pendingFirebaseSignupProvider.notifier).state = null;
      
      // Extract user info from Firebase user
      String? firstname;
      String? lastname;
      
      // For Apple Sign In, check saved credentials first
      if (pendingSignup.authProvider == AuthType.apple) {
        final savedCredential = await AppleCredentialStorage.getCredential(pendingSignup.firebaseUser.uid);
        if (savedCredential != null) {
          firstname = savedCredential['givenName'];
          lastname = savedCredential['familyName'];
        }
      }
      
      // Fallback to displayName if no saved credentials (for Google/Facebook or if Apple cache failed)
      if (firstname == null || lastname == null) {
        final displayName = pendingSignup.firebaseUser.displayName?.trim();
        if (displayName != null && displayName.isNotEmpty) {
          final names = displayName.split(' ');
          if (names.isNotEmpty) {
            firstname = names.removeAt(0);
            if (names.isNotEmpty) {
              lastname = names.join(' '); // Handle multiple last names
            }
          }
        }
      }
      
      // Only pass names if both are non-empty, otherwise let registration flow collect them
      final hasValidNames = (firstname?.isNotEmpty ?? false) && (lastname?.isNotEmpty ?? false);
      
      // Get token
      final token = await pendingSignup.firebaseUser.getIdToken();
      
      if (!context.mounted) return;
      
      // Go directly to registration page with Firebase info
      pushNamed(
        context,
        RegistrationPage.routeName,
        arguments: RegPageArgs(
          role: role,
          authType: pendingSignup.authProvider,
          email: pendingSignup.firebaseUser.email,
          phone: pendingSignup.firebaseUser.phoneNumber,
          token: token,
          // Only pass names if we have valid ones, otherwise null to show name collection screen
          firstname: hasValidNames ? firstname : null,
          lastname: hasValidNames ? lastname : null,
        ),
      );
      return;
    }

    pushNamed(context, SelectSignupType.routeName, arguments: role);
  }

  void _signInAsGuest(BuildContext context, Role role) {
    ref.read(userProfileProvider.notifier).state = UserProfile.guestUser(role);
    pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);
  }

  void onSignIn(BuildContext context) => pop(context);
}
