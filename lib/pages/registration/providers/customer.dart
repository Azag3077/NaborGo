import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../constants/asset_path.dart';
import '../../../core/extensions/string.dart';
import '../../../data/enums.dart';
import '../../../data/models/user.dart';
import '../../../data/network/api_services/auth.dart';
import '../../../routers/router.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import 'base.dart';

final customerRegistrationProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  late final notifier = _ref.read(registrationPageProvider.notifier);

  Future<void> registerCustomer(
    BuildContext context,
    AuthType authType,
    String? token,
  ) async {
    notifier.updateIsLoading(true);
    showSpinnerDialog(context, canPop: false);
    FocusManager.instance.primaryFocus?.unfocus();
    final state = _ref.read(registrationPageProvider);

    final response = await AuthApiService.customerRegistration(
      firstName: state.firstname!.toSentenceCase,
      lastName: state.lastname!.toSentenceCase,
      email: state.email!,
      phoneNumber: state.phone!,
      password: state.password1,
      emailCode: state.emailCode,
      phoneCode: state.phoneCode,
      provider: authType.name,
      token: token,
    );
    notifier.updateIsLoading(false);

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      // Reset state to allow user to retry or go back
      notifier.resetAfterRegistrationError();
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    if (response.hasData) {
      return _handleSuccess(context, response.data!);
    }
  }

  void _handleSuccess(BuildContext context, UserProfile data) {
    _ref.read(userProfileProvider.notifier).state = data;
    showSuccessDialog(
      context: context,
      image: ImageAssetNames.circleCheckmark,
      title: 'Your account was successfully created!',
      subtitle: 'Only one click to explore '
          'getting yor needed service provider.',
      buttonText: 'Continue',
      buttonCallback: () => pushNamedAndRemoveUntil(
        context,
        AppRoutes.navigation.routeName,
      ),
    );
  }
}
