import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../routers/router.dart';
import '../../../../utils/snack_bar.dart';
import '../../utils/kyc_success_handler.dart';
import '../step_4a_capture_face_id_intro/provider.dart';
import '../../../../data/network/api_services/documents.dart';

final kycStep5ConfirmFaceIdPageProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  void onCapture(BuildContext context) => _ref
      .read(kycStep5CaptureFaceIdIntroPageProvider.notifier)
      .reTakePhoto(context);

  Future<void> onConfirm(BuildContext context) async {
    final state = _ref.read(kycStep5CaptureFaceIdIntroPageProvider);

    showSpinnerDialog(context);
    final response = await DocumentsService.documentsPhoto(
      state.imagePath!,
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

    return showKycSuccessAndNavigateHome(context, _ref);
  }
}
