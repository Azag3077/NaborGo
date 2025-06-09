import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';

final contactSupportPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.subject = '',
    this.message = '',
    this.filePaths = const {},
  });

  final bool isEmpty;
  final bool hasChanged;
  final String subject;
  final String message;
  final Set<String> filePaths;

  bool get canPop => subject.isEmpty && message.isEmpty && filePaths.isEmpty;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    String? subject,
    String? message,
    Set<String>? filePaths,
  }) {
    return _State(
      isEmpty: isEmpty ?? this.isEmpty,
      hasChanged: hasChanged ?? this.hasChanged,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  bool _isPicking = false;
  final _maxMediaLength = 6;

  @override
  _State build() => const _State();

  Future<void> onPopInvokedWithResult(
    BuildContext context,
    bool didPop,
    bool? result,
  ) async {
    if (didPop) return;

    final canPop = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (_) {
        return const ConfirmActionBottomSheetContent(
          icon: ImageAssetNames.trashCan,
          title: 'Discard',
          subtitle:
              'Are you sure you want to discard your report? Changes made will be lost.',
          isError: true,
          pryBtnText: 'Yes, discard',
        );
      },
    );

    if (context.mounted && canPop == true) pop(context);
  }

  void updateIsEmpty(bool value) => state = state.copyWith(isEmpty: value);

  void updateHasChanged(bool value) =>
      state = state.copyWith(hasChanged: value);

  Future<void> openFilePicker() async {
    if (_isPicking || !_canPickMoreMedia()) return;

    _isPicking = true;
    final result = await ImagePicker().pickMultiImage();
    _isPicking = false;

    final lst = [...state.filePaths, ...result.map((e) => e.path)];

    if (lst.length > _maxMediaLength) {
      showToast('Can not upload more than $_maxMediaLength media');
    }

    final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));
    state = state.copyWith(filePaths: filePaths.toSet());
  }

  Future<void> takePicture() async {
    if (_isPicking || !_canPickMoreMedia()) return;

    _isPicking = true;
    final result = await ImagePicker().pickImage(source: ImageSource.camera);
    _isPicking = false;

    if (result == null) return;

    final lst = [...state.filePaths, result.path];
    final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));
    state = state.copyWith(filePaths: filePaths.toSet());
  }

  bool _canPickMoreMedia() {
    if (state.filePaths.length < _maxMediaLength) return true;

    showToast('Can not upload more than $_maxMediaLength media');
    return false;
  }

  void removeImage(String image) {
    state.filePaths.remove(image);
    state = state.copyWith(filePaths: {...state.filePaths});
  }

  void addImages(List<String>? images) {
    state = state.copyWith(filePaths: images?.toSet());
  }

  Future<void> onSubmit(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    // if (state.message.isEmpty && state.filePaths.isEmpty) {
    //   return showToast(
    //       'Please provide either a message or photo(s) of your issue.');
    // }

    showSpinnerDialog(context);

    final response = await UserApiService.contactSupport(
      subject: state.subject,
      message: state.message,
      filePaths: state.filePaths.toList(),
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    pop(context, true);
  }

  void updateSubject(String value) =>
      state = state.copyWith(subject: value.trim());

  void updateMessage(String value) =>
      state = state.copyWith(message: value.trim());
}
