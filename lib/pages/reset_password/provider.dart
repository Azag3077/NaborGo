import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../pages/login/page.dart';
import '../../routers/app_routes.dart';
import '../verify_otp/page.dart';
import '../verify_otp/provider.dart';

final resetPasswordPageNotifierProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isLoading = false,
    this.email = '',
  });

  final bool isLoading;
  final String email;

  _State copyWith({bool? isLoading, String? email}) {
    return _State(
      isLoading: isLoading ?? this.isLoading,
      email: email ?? this.email,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  @override
  _State build() => const _State();

  void updateState({bool? isLoading, String? email}) {
    state = state.copyWith(
      isLoading: isLoading ?? state.isLoading,
      email: email ?? state.email,
    );
  }

  Future<void> onContinue(BuildContext context) async {
    updateState(isLoading: true);

    // TODO:: Replace with API call for password reset
    await Future.delayed(const Duration(seconds: 2));

    updateState(isLoading: false);
    if (!context.mounted) return;

    // TODO:: The condition should trigger if the response from the request above succeeded
    if (true) {
      final notifier = ref.read(verifyOtpPageProvider.notifier);
      await notifier.onSendVerification(state.email, true, false);

      if (!context.mounted) return;

      return pushNamed(
        context,
        VerifyOtpPage.routeName,
        arguments: VerifyOtpPageArgs(
          provider: state.email,
          forNewUser: false ,
          onComplete: () => onComplete(context),
        ),
      ).ignore();
    }
  }

  void onComplete(BuildContext context) {
    showSuccessDialog(
      context: context,
      image: ImageAssetNames.mail,
      child: Text.rich(
        TextSpan(
          text: 'Password reset instructions sent to ',
          style: const TextStyle(color: Color(0xFF27252E)),
          children: <InlineSpan>[
            TextSpan(
              text: state.email,
              style: const TextStyle(fontWeight: FontWeight.bold),
            )
          ],
        ),
      ),
      buttonText: 'Back to Login',
      buttonCallback: () => popUntil(context, LoginScreen.routeName),
    );
  }
}
