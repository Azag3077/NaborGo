import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../main.dart';
import '../../routers/app_routes.dart';
import '../../utils/snack_bar.dart';
import '../password_manager/page.dart';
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

    final notifier = ref.read(verifyOtpPageProvider.notifier);
    final didSend = await notifier.onSendVerification(state.email, true, false);
    updateState(isLoading: false);

    if (!context.mounted) return;

    if (!didSend) {
      return showSnackBar(
        'Error sending verification code. Please try again',
        SnackBarType.error,
      );
    }

    return pushReplacementNamed(
      context,
      VerifyOtpPage.routeName,
      arguments: VerifyOtpPageArgs(
        provider: state.email,
        forNewUser: false,
        onComplete: (code) => onComplete(context, code),
      ),
    ).ignore();
  }

  void onComplete(BuildContext context, String code) {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    pushReplacementNamed(context, PasswordManager.routeName, arguments: {
      'email': state.email,
      'code': code,
    });
  }
}
