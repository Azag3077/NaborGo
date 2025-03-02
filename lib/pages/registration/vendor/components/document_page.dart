import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../components/layout.dart';
import '../../../../../components/text_fields.dart';
import '../../../../../constants/text_constants.dart';
import '../../../../../utils/validators.dart';
import '../provider_old.dart';

class DocumentPage extends ConsumerWidget {
  const DocumentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationNotifierProvider);
    final notifier = ref.read(vendorRegistrationNotifierProvider.notifier);

    return SingleChildScrollView(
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
    );
  }
}
