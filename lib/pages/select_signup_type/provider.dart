import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../pages/registration/page.dart';
import '../../routers/app_routes.dart';
import '../../utils/toast.dart';

final selectSignupTypeProvider =
    NotifierProvider<_Notifier, bool>(_Notifier.new);

class _Notifier extends Notifier<bool> {
  @override
  bool build() => false;

  void handleSignIn(
    BuildContext context,
    AuthType provider,
    Role role,
  ) async {
    final authService = FirebaseAuthService();
    User? user;
    state = true;

    try {
      switch (provider) {
        case AuthType.apple:
          user = await authService.signInWithApple();
          break;
        case AuthType.facebook:
          user = await authService.signInWithFacebook();
          break;
        case AuthType.google:
          await authService.signOut();
          user = await authService.signInWithGoogle();
          break;
        case AuthType.email:
      }
    } catch (e) {
      log(e.toString());
    }

    state = false;
    if (!provider.isEmail && user == null) {
      return showToast('Unable to sign up with ${provider.name}');
    }

    if (!context.mounted) return;

    pushNamed(
      context,
      RegistrationScreen.routeName,
      arguments: RegPageArgs(
        role: role,
        authType: provider,
        email: user?.email,
        phoneNumber: user?.phoneNumber,
      ),
    );
  }
}
