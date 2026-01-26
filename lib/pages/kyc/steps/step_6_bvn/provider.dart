import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/router.dart';
import '../../../../utils/snack_bar.dart';
import '../../utils/kyc_success_handler.dart';

final kycStep6BvnPageProvider =
    AutoDisposeNotifierProvider<_Notifier, String>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<String> {
  final _formKey = GlobalKey<FormState>();

  GlobalKey<FormState> get formKey => _formKey;

  @override
  String build() => '';

  void onChanged(String value) => state = value;

  Future<void> onConfirm(BuildContext context) async {
    if (!formKey.currentState!.validate()) return HapticFeedback.vibrate();

    showSpinnerDialog(context);
    final response = await DocumentsService.documentsBvn(
      state,
      resetStatusToPendingVerification: true,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        'There was a problem uploading your document. '
        'Please try again in some minutes.',
        SnackBarType.error,
      );
    }

    return showKycSuccessAndNavigateHome(context, ref);
  }
}
