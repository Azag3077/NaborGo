import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/network/api_services/feed.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';
import '../help_feed/tabs/community/provider.dart';

final postRequestPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.isUrgent = false,
    this.filePaths = const [],
  });

  final bool isEmpty;
  final bool hasChanged;
  final bool isUrgent;
  final List<String> filePaths;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    bool? isUrgent,
    List<String>? filePaths,
  }) {
    return _State(
      isEmpty: isEmpty ?? this.isEmpty,
      hasChanged: hasChanged ?? this.hasChanged,
      isUrgent: isUrgent ?? this.isUrgent,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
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
      builder: (_) {
        return const ConfirmActionBottomSheetContent(
          icon: ImageAssetNames.trashCan,
          title: 'Discard',
          subtitle: 'Are you sure you want to discard your post request?',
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

  void toggleIsUrgent() => state = state.copyWith(isUrgent: !state.isUrgent);

  Future<void> openFilePicker() async {
    final result = await ImagePicker().pickMultiImage();

    state = state.copyWith(filePaths: result.map((e) => e.path).toList());
  }

  Future<void> onPostRequest({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    int? postId,
    required String title,
    required String description,
  }) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context);

    final result = await FeedController.postFeed(
      id: postId,
      title: title,
      content: description,
      isUrgent: state.isUrgent,
      filePaths: state.filePaths,
      latitude: 0,
      longitude: 0,
    );

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    pop(context);
    showToast('Your post was added successfully');
    ref.read(communityTabProvider.notifier).onRefresh();
  }
}
