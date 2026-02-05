import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../components/signing_dialog.dart';
import '../../data/network/api_services/auth.dart';
import '../../data/network/api_services/firebase.dart';
import '../../utils/snack_bar.dart';
// Shared signing dialog handles colors and sizing; keep provider lean.
import '../../pages/registration/page.dart';
import '../../routers/app_routes.dart';

final selectSignupTypeProvider =
    NotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.appleIsLoading = false,
    this.facebookIsLoading = false,
    this.googleIsLoading = false,
  });

  final bool appleIsLoading;
  final bool facebookIsLoading;
  final bool googleIsLoading;

  _State copyWith({
    bool? appleIsLoading,
    bool? facebookIsLoading,
    bool? googleIsLoading,
  }) {
    return _State(
      appleIsLoading: appleIsLoading ?? this.appleIsLoading,
      facebookIsLoading: facebookIsLoading ?? this.facebookIsLoading,
      googleIsLoading: googleIsLoading ?? this.googleIsLoading,
    );
  }
}

class _Notifier extends Notifier<_State> {
  @override
  _State build() => const _State();

  // Signing dialog moved to shared component `showSigningDialog`.

  void handleSignIn(
    BuildContext context,
    AuthType provider,
    Role role,
  ) async {

    final authService = FirebaseAuthService();
    User? user;
    String? appleGivenName;
    String? appleFamilyName;
    String? appleEmail;
    bool _dialogShown = false;
    try {
      switch (provider) {
        case AuthType.apple:
          state = state.copyWith(appleIsLoading: true);
          showSigningDialog(context, provider, action: 'Signing up');
          _dialogShown = true;
          final appleResult = await authService.signInWithApple();
          user = appleResult.user;
          appleGivenName = appleResult.givenName;
          appleFamilyName = appleResult.familyName;
          appleEmail = appleResult.email;
          state = state.copyWith(appleIsLoading: false);
          break;

        case AuthType.facebook:
          state = state.copyWith(facebookIsLoading: true);
          showSigningDialog(context, provider, action: 'Signing up');
          _dialogShown = true;
          user = await authService.signInWithFacebook();
          state = state.copyWith(facebookIsLoading: false);
          break;

        case AuthType.google:
          state = state.copyWith(googleIsLoading: true);
          showSigningDialog(context, provider, action: 'Signing up');
          _dialogShown = true;
          await authService.signOut();
          user = await authService.signInWithGoogle();
          state = state.copyWith(googleIsLoading: false);
          break;

        case AuthType.email:
          break;
      }
    } catch (e) {
      log('❌ Sign In Error: $e');
      if (context.mounted) {
        showSnackBar(
          'Unable to sign up with ${provider.name} at the moment. Please try again or use email/password.',
          SnackBarType.error,
        );
      }
    } finally {
      try {
        if (_dialogShown && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      } catch (_) {}

      // ensure flags cleared
      state = state.copyWith(
        appleIsLoading: false,
        facebookIsLoading: false,
        googleIsLoading: false,
      );
    }

    // If user cancelled (null), treat as no-op and return silently
    if (!provider.isEmail && user == null) {
      return;
    }

    final token = await user?.getIdToken();
    if (!context.mounted) return;


    // Check if user already exists in backend
    if (user != null && !provider.isEmail) {
      final existsResponse = await AuthApiService.checkUserExists(
        uid: user.uid,
        signInProvider: provider.name,
      );

      if (existsResponse.hasError) {
        log('❌ Error checking user existence: ${existsResponse.error?.message}');
        // Error checking user existence, show error
        showSnackBar(
          'Unable to verify account status. Please try again.',
          SnackBarType.error,
        );
        return;
      }

      if (existsResponse.data == true) {
        // User already exists, show message and navigate back to create account page
        showSnackBar(
          'An account with this ${provider.name} already exists. Please log in instead.',
          SnackBarType.info,
        );
        if (context.mounted) {
          // Pop twice to go back to create account page (skip select user type screen)
          Navigator.of(context).pop(); // Pop select signup type
          Navigator.of(context).pop(); // Pop select user type
        }
        return;
      }

    }

    String? firstname;
    String? lastname;

    // For Apple Sign In, use the credential info directly (available on first sign-in)
    if (provider == AuthType.apple &&
        (appleGivenName != null || appleFamilyName != null)) {
      firstname = appleGivenName;
      lastname = appleFamilyName;
    } else if (provider == AuthType.apple) {
      // Fallback to Firebase displayName for other providers or subsequent Apple sign-ins
      final names = user?.displayName?.split(' ');
      if (names != null && names.isNotEmpty) {
        firstname = names.removeAt(0);
        if (names.isNotEmpty) {
          lastname = names.first;
        }
      } 
    } else {
      // Fallback to Firebase displayName for other providers or subsequent Apple sign-ins
      final names = user?.displayName?.split(' ');
      if (names != null && names.isNotEmpty) {
        firstname = names.removeAt(0);
        if (names.isNotEmpty) {
          lastname = names.first;
        }
      }
    }

    final finalEmail = provider == AuthType.apple && appleEmail != null
        ? appleEmail
        : user?.email;

    pushNamed(
      context,
      RegistrationPage.routeName,
      arguments: RegPageArgs(
        role: role,
        authType: provider,
        email: finalEmail,
        phone: user?.phoneNumber,
        token: token,
        firstname: firstname,
        lastname: lastname,
        profilePhoto: user?.photoURL,
      ),
    );
  }
}
