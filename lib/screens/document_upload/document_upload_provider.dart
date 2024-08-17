import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/list_view.dart';
import '../../utils/toast.dart';
import '../registration/provider.dart';

class _State {
  _State({
    this.documentType,
    this.document,
  });

  final String? documentType;
  final XFile? document;

  _State copyWith({
    String? documentType,
    XFile? document,
  }) {
    return _State(
      documentType: documentType ?? this.documentType,
      document: document ?? this.document,
    );
  }
}

class DocumentUploadScreenNotifier extends StateNotifier<_State> {
  DocumentUploadScreenNotifier() : super(_State());

  Future<void> onTapDocumentType(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) {
        return ListViewBottomSheet<String>(
          title: 'Choose Identity Type',
          itemsAsyncValue: documentTypeFutureProvider,
          initialValue: state.documentType,
          onSelected: (value) => state = state.copyWith(documentType: value),
        );
      },
    );
  }

  void onPickFile(BuildContext context) {
    if (state.documentType == null) {
      showToast('Please select a document type');
      return;
    }
    _openFilePicker(context);
  }

  Future<void> _openFilePicker(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      state = state.copyWith(document: image);
    }
  }
}

final documentUploadNotifierProvider =
    StateNotifierProvider<DocumentUploadScreenNotifier, _State>(
        (_) => DocumentUploadScreenNotifier());
