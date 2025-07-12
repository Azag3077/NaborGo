import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/documents.dart';
import '../../routers/app_routes.dart';
import 'steps/step1_doc_type/page.dart';
import 'steps/step_4a_capture_face_id_intro/page.dart';
import 'steps/step_6_bvn/page.dart';

final kycGetStartedPageProvider = Provider((_) => _Provider());

class _Provider {
  void onContinue(BuildContext context, Document? document) {
    late final String routeName;

    if (document == null || !document.isIdDocUploaded) {
      routeName = KycStep1DocTypeSelectionPage.routeName;
    } else if (!document.isPhotoFileUploaded) {
      routeName = KycStep4aCaptureFaceIdIntroPage.routeName;
    } else {
      routeName = KycStep6BvnPage.routeName;
    }

    pushNamed(context, routeName);
  }
}
