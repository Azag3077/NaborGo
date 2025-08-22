import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../pages/registration/page.dart';
import '../../routers/app_routes.dart';
import '../../utils/snack_bar.dart';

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

  void handleSignIn(
    BuildContext context,
    AuthType provider,
    Role role,
  ) async {
    final authService = FirebaseAuthService();
    User? user;

    try {
      switch (provider) {
        case AuthType.apple:
          state = state.copyWith(appleIsLoading: true);
          user = await authService.signInWithApple();
          state = state.copyWith(appleIsLoading: false);

        case AuthType.facebook:
          state = state.copyWith(facebookIsLoading: true);
          user = await authService.signInWithFacebook();
          state = state.copyWith(facebookIsLoading: false);

        case AuthType.google:
          state = state.copyWith(googleIsLoading: true);
          await authService.signOut();
          user = await authService.signInWithGoogle();
          state = state.copyWith(googleIsLoading: false);

        case AuthType.email:
      }
    } catch (e) {
      log(e.toString());
    }

    if (!provider.isEmail && user == null) {
      return showSnackBar('Unable to sign up with ${provider.name}');
    }

    final token = await user?.getIdToken();
    if (!context.mounted) return;

    String? firstname;
    String? lastname;
    final names = user?.displayName?.split(' ');

    if (names != null && names.isNotEmpty) {
      firstname = names.removeAt(0);
      if (names.isNotEmpty) {
        lastname = names.first;
      }
    }

    pushNamed(
      context,
      RegistrationPage.routeName,
      arguments: RegPageArgs(
        role: role,
        authType: provider,
        email: user?.email,
        phone: user?.phoneNumber,
        token: token,
        firstname: firstname,
        lastname: lastname,
        profilePhoto: user?.photoURL,
      ),
    );
  }
}
