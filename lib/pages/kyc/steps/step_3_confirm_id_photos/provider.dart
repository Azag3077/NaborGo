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

    showSpinnerDialog(context);
    final response = await DocumentsService.uploadDocTypeAndID(
      idType: docType!,
      frontId: idState.frontImagePath!,
      backId: idState.backImagePath!,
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

    // Fetch fresh document data to check what's already uploaded
    final freshDoc = await DocumentsService.getDocuments();
    
    if (!context.mounted) return;

    // Check if photo and BVN are already uploaded
    if (freshDoc != null && freshDoc.isPhotoFileUploaded && freshDoc.isBvnUploaded) {
      // Everything already uploaded, show success and go to home
      return showKycSuccessAndNavigateHome(context);
    } else {
      // Navigate to face photo step
      pushNamed(context, KycStep4aCaptureFaceIdIntroPage.routeName);
    }
  }
}
