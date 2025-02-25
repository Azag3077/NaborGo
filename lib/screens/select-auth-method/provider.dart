import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../routers/app_routes.dart';
import '../registration/screen.dart';

final selectAuthMethodScreenProvider = Provider((_) => _Provider());

class _Provider {
  void handleSocialSignIn(BuildContext context, SignInProvider provider) async {
    final authService = FirebaseAuthService();
    String? token;

    switch (provider) {
      case SignInProvider.google:
        token = await authService.signInWithGoogle();
        break;
      case SignInProvider.facebook:
        token = await authService.signInWithFacebook();
        break;
      case SignInProvider.apple:
        token = await authService.signInWithApple();
        break;
    }

    // Statement seems to have no effect... py
    token;

    /* if (token != null) {
      final response = await http.post(
    } */
  }

  void onContinueWithEmail(BuildContext context, Role role) {
    pushNamed(
      context,
      RegistrationScreen.routeName,
      arguments: RegPageArgs(
        role: role,
        regWithEmail: true,
      ),
    );
  }
}
