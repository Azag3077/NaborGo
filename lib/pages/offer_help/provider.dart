import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/enums.dart';
import '../../data/models/feed.dart';
import '../../data/network/api_services/feed.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';
import '../account/provider.dart';
import '../help_feed/tabs/community/provider.dart';

final offerHelpPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.filePaths = const {},
    this.price = '',
    this.description = '',
  });

  final Set<String> filePaths;
  final String price;
  final String description;

  bool get canPop =>
      description.trim().isEmpty && price.isEmpty && filePaths.isEmpty;

  bool get canPost => price.trim().isNotEmpty;

  _State copyWith({
    Set<String>? filePaths,
    String? price,
    String? description,
  }) {
    return _State(
      filePaths: filePaths ?? this.filePaths,
      price: price ?? this.price,
      description: description ?? this.description,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  bool _isPicking = false;
  final _maxMediaLength = 5;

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
          subtitle: 'Are you sure you want to discard your offer request?',
          isError: true,
          pryBtnText: 'Yes, discard',
        );
      },
    );

    if (context.mounted && canPop == true) pop(context);
  }

  void updatePrice(String value) => state = state.copyWith(price: value);

  void updateDescription(String value) =>
      state = state.copyWith(description: value);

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

  Future<void> onPostRequest(
    BuildContext context,
    GlobalKey<FormState> formKey,
    PostDetails feed,
  ) async {
    final pNotifier = ref.read(profileNotifierProvider.notifier);
    if (pNotifier.isGuestUser(context, 'make an offer')) return;

    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context);
    final result = await FeedController.offerFeed(
      id: feed.id,
      response: state.description,
      price: state.price,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    pop(context);
    showToast('Your offer was sent successfully');

    const status = RegularOrderStatus.$Pending;
    final notifier = ref.read(communityTabProvider.notifier);
    notifier.updateStatus(feed.id, status);
  }
}
