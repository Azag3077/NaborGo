import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/models/vendor_service.dart';
import '../../data/network/api_services/feed.dart';
import '../../pages/vendor_profile/page.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';
import '../help_feed/tabs/community/provider.dart';
import '../help_feed/tabs/my_post/provider.dart';
import 'components/bottom_sheet.dart';

final postRequestPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.isUrgent = false,
    this.filePaths = const {},
  });

  final bool isEmpty;
  final bool hasChanged;
  final bool isUrgent;
  final Set<String> filePaths;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    bool? isUrgent,
    Set<String>? filePaths,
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
  late final Set<String> _initialImages;
  bool _isPicking = false;
  Position? _position;
  final _maxMediaLength = 6;

  @override
  _State build() {
    _getUserCurrentPosition();
    return const _State();
  }

  Future<Position> _getUserCurrentPosition() async =>
      _position = await Geolocator.getCurrentPosition();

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
    _checkImages();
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
    _checkImages();
  }

  bool _canPickMoreMedia() {
    if (state.filePaths.length < _maxMediaLength) return true;

    showToast('Can not upload more than $_maxMediaLength media');
    return false;
  }

  void removeImage(String image) {
    state.filePaths.remove(image);
    state = state.copyWith(filePaths: {...state.filePaths});
    _checkImages();
  }

  void _checkImages() {
    final con1 = state.filePaths.containsAll(_initialImages);
    final con2 = _initialImages.containsAll(state.filePaths);
    final hasChanged = !(con1 && con2);
    final isEmpty = _initialImages.isEmpty || !hasChanged ? null : false;

    state = state.copyWith(
      hasChanged: state.hasChanged || hasChanged,
      isEmpty: isEmpty,
    );
  }

  void addImages(List<String>? images) {
    _initialImages = images?.toSet() ?? {};
    state = state.copyWith(filePaths: images?.toSet());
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

    _position ??= await _getUserCurrentPosition();

    final suggestedVendorsResponse = await FeedController.getSuggestedVendors(
      title: title,
      content: description,
      latitude: _position!.latitude,
      longitude: _position!.longitude,
    );

    if (!context.mounted) return;

    if (suggestedVendorsResponse.hasError) {
      pop(context);
      return showToast(suggestedVendorsResponse.error!.message);
    }

    final vendors = suggestedVendorsResponse.data!.vendors;
    if (vendors.isNotEmpty) {
      pop(context);
      final result = await _showSuggestedVendorsBottomSheet(context, vendors);

      if (result == null || !context.mounted) return;

      if (result is VendorService) {
        pushNamed(context, VendorProfilePage.routeName, arguments: result);
        return;
      }

      showSpinnerDialog(context);
    }

    final result = await FeedController.postFeed(
      id: postId,
      title: title,
      content: description,
      isUrgent: state.isUrgent,
      filePaths: state.filePaths.toList(),
      latitude: _position?.latitude,
      longitude: _position?.longitude,
    );

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    pop(context);

    final value = postId == null ? 'added' : 'updated';
    showToast('Your post was $value successfully');
    ref.read(communityTabProvider.notifier).onRefresh();
    ref.read(myPostTabProvider.notifier).onRefresh();
  }

  Future _showSuggestedVendorsBottomSheet(
    BuildContext context,
    List<VendorService> vendors,
  ) async {
    return await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 500),
      ),
      builder: (_) => SuggestedVendorsBottomSheetContent(vendors),
    );
  }
}
