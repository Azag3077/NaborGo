import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../core/extensions/string.dart';
import '../../data/models/user.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../verify_otp/page.dart';

class CustomerEditProfileNotifier extends StateNotifier<bool> {
  CustomerEditProfileNotifier(this._ref) : super(true);
  final Ref _ref;
  String _text = '';
  String _password = '';

  void toggleOldPasswordTextVisibility() => state = !state;

  void updateText(String value) => _text = value;

  void updatePassword(String value) => _password = value;

  Future<void> onSave(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context, canPop: false);

    final response = await UserApiService.changeEmailOrPhoneNumber(
      text: _text,
      password: _password,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    final user = await pushNamed(
      context,
      VerifyOtpPage.routeName,
      arguments: VerifyOtpPageArgs(
        provider: _text,
        password: _password,
        forNewUser: false
      ),
    );

    if (!context.mounted) return;

    // Only show success and update if OTP was verified
    if (user is! UserProfile) return;

    final name = _text.isEmail ? 'Email' : 'Phone number';
    showSnackBar(
      '$name change successfully',
      SnackBarType.success,
    );

    _ref.read(userProfileProvider.notifier).state = user;
    pop(context);
  }
}

final editProfileNotifierProvider =
    StateNotifierProvider.autoDispose<CustomerEditProfileNotifier, bool>(
        (ref) => CustomerEditProfileNotifier(ref));
