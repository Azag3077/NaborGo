import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../routers/router.dart';
import '../login/page.dart';

final selectLoginTypeScreenProvider =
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

  void handleSignIn(BuildContext context, AuthType provider) async {
    final authService = FirebaseAuthService();
    User? user;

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
        return _onContinueWithEmail(context);
    }

    // Statement seems to have no effect... py
    user;

    /* if (user != null) {
      final response = await http.post(
    } */
  }

  void _onContinueWithEmail(BuildContext context) {
    pushNamed(
      context,
      LoginScreen.routeName,
    );
  }
}
