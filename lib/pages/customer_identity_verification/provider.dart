import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/documents.dart';
import '../../routers/app_routes.dart';
import 'steps/step1_bank_details/page.dart';
import 'steps/step3_face_photo/page.dart';

final customerVerificationProvider = Provider((_) => _Provider());

class _Provider {
  void onContinue(BuildContext context, Document? document) {
    late final String routeName;

    // Check what step to start from based on what's already uploaded
    // Note: We check bank account separately since it's not in Document model
    if (document == null || !document.isIdDocUploaded) {
      // Start from bank details (which will check if bank is set)
      routeName = CustomerVerificationStep1BankDetailsPage.routeName;
    } else if (!document.isPhotoFileUploaded) {
      routeName = CustomerVerificationStep3FacePhotoPage.routeName;
    } else {
      routeName = CustomerVerificationStep3FacePhotoPage.routeName;
    }

    pushNamed(context, routeName);
  }
}
