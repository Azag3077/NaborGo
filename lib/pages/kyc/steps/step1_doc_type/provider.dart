import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/documents.dart';
import '../../../../routers/router.dart';
import '../step_2a_take_photo_intro/page.dart';

final kycStep1DocTypeSelectionPageProvider =
    AutoDisposeNotifierProvider<_Notifier, DocumentType?>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<DocumentType?> {
  @override
  DocumentType? build() => null;

  void onSelectedDocType(DocumentType choice) => state = choice;

  void onContinue(BuildContext context) =>
      pushNamed(context, KycStep2aTakePhotoIntroPage.routeName);
}
