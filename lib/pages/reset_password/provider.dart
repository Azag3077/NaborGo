import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../pages/login/page.dart';
import '../../routers/app_routes.dart';

final loginNotifierProvider =
    AutoDisposeNotifierProvider<_Notifier, bool>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<bool> {
  String _email = '';

  @override
  bool build() => false;

  void updateEmail(String value) => _email = value;

  Future<void> onContinue(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    state = true;

    await Future.delayed(const Duration(seconds: 2));
    state = false;
    if (!context.mounted) return;

    showSuccessDialog(
      context: context,
      image: ImageAssetNames.mail,
      child: Text.rich(
        TextSpan(
          text: 'Password reset instructions sent to ',
          style: const TextStyle(color: Color(0xFF27252E)),
          children: <InlineSpan>[
            TextSpan(
              text: _email,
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
