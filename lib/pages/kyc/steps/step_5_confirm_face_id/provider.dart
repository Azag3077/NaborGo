import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/router.dart';
import '../../../../utils/snack_bar.dart';
import '../../utils/kyc_success_handler.dart';
import '../step_4a_capture_face_id_intro/provider.dart';
import '../step_6_bvn/page.dart';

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
    final response = await DocumentsService.documentsPhoto(state.imagePath!);

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        'There was a problem uploading your document. '
        'Please try again in some minutes.',
        SnackBarType.error,
      );
    }

    // Fetch fresh document data to check if BVN is already uploaded
    final freshDoc = await DocumentsService.getDocuments();
    
    if (!context.mounted) return;

    // Only navigate to BVN page if BVN is not yet uploaded
    if (freshDoc == null || !freshDoc.isBvnUploaded) {
      pushNamed(context, KycStep6BvnPage.routeName);
    } else {
      // BVN already uploaded, show success and go to home
      return showKycSuccessAndNavigateHome(context);
    }
  }
}
