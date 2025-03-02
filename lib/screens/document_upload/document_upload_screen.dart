import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_bar.dart';
import '../../components/buttons.dart';
import '../../components/layout.dart';
import '../../components/text_fields.dart';
import '../../constants/text_constants.dart';
import '../../utils/validators.dart';
import 'document_upload_provider.dart';

class DocumentUploadScreen extends ConsumerWidget {
  const DocumentUploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(documentUploadNotifierProvider);
    final notifier = ref.read(documentUploadNotifierProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.validDocUpload,
        subtitle: Work4MeText.validDocUploadSub,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  ChevronButton(
                    hintText: Work4MeText.identityVerification,
                    text: state.documentType,
                    validator: Validator.validateName,
                    onPressed: () => notifier.onTapDocumentType(context),
                  ),
                  DocumentCardLayout(
                    onTap: () => notifier.onPickFile(context),
                    document: state.document?.path,
                  ),
                ],
              ),
            ),
            CustomFilledButton(
              text: Work4MeText.save,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
