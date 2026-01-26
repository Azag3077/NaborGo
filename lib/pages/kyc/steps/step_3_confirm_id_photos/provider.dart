import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/router.dart';
import '../../../../utils/snack_bar.dart';
import '../../utils/kyc_success_handler.dart';
import '../step1_doc_type/provider.dart';
import '../step_2a_take_photo_intro/provider.dart';
import '../step_4a_capture_face_id_intro/page.dart';

final kycStep3ConfirmYourPhotoPageProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  void onCapture(BuildContext context, bool isFront) => _ref
      .read(kycStep2aTakePhotoIntroPageProvider.notifier)
      .takePhoto(context, isFront);

  Future<void> onConfirm(BuildContext context) async {
    final idState = _ref.read(kycStep2aTakePhotoIntroPageProvider);
    final docType = _ref.read(kycStep1DocTypeSelectionPageProvider);

    // Check what's already uploaded to determine if this is the last step
    final freshDoc = await DocumentsService.getDocuments();
    final isLastStep = freshDoc != null && freshDoc.isPhotoFileUploaded && freshDoc.isBvnUploaded;

    showSpinnerDialog(context);
    final response = await DocumentsService.uploadDocTypeAndID(
      idType: docType!,
      frontId: idState.frontImagePath!,
      backId: idState.backImagePath!,
      resetStatusToPendingVerification: isLastStep ? true : null,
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

    if (isLastStep) {
      // Everything already uploaded, show success and go to home
      return showKycSuccessAndNavigateHome(context, _ref);
    } else {
      // Navigate to face photo step
      pushNamed(context, KycStep4aCaptureFaceIdIntroPage.routeName);
    }
  }
}
