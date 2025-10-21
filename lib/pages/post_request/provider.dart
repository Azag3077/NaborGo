import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/network/api_services/feed.dart';
import '../../data/network/api_services/user.dart';
import '../../main.dart';
import '../../pages/vendor_profile/page.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../account/components/dialog.dart';
import '../help_feed/community/provider.dart';
import '../help_feed/my_post/provider.dart';
import '../post_and_regular_order_details/page.dart';
import '../vendor_profile/components/bottom_sheet.dart';
import 'components/bottom_sheet.dart';

final postRequestPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.isUrgent = false,
    this.isImproving = false,
    this.title = '',
    this.description = '',
    this.filePaths = const {},
  });

  final bool isEmpty;
  final bool hasChanged;
  final bool isUrgent;
  final bool isImproving;
  final String title;
  final String description;
  final Set<String> filePaths;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    bool? isUrgent,
    bool? isImproving,
    String? title,
    String? description,
    Set<String>? filePaths,
  }) {
    return _State(
      isEmpty: isEmpty ?? this.isEmpty,
      hasChanged: hasChanged ?? this.hasChanged,
      isUrgent: isUrgent ?? this.isUrgent,
      isImproving: isImproving ?? this.isImproving,
      title: title ?? this.title,
      description: description ?? this.description,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Set<String> _initialImages = {};
  bool _isPicking = false;
  Position? _position;
  final _maxMediaLength = 6;

  @override
  _State build() {
    _getUserCurrentPosition();
    return const _State();
  }

  void updateTitle(String value) => state = state.copyWith(title: value);

  void updateDescription(String value) =>
      state = state.copyWith(description: value);

  Future<Position> _getUserCurrentPosition() async =>
      _position = await Geolocator.getCurrentPosition();

  Future<void> onPopInvokedWithResult(
    BuildContext context,
    bool didPop,
    bool? result,
  ) async {
    if (didPop) return;

    final canPop = await showDialog<bool>(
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
      showSnackBar('Can not upload more than $_maxMediaLength media');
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

    showSnackBar('Can not upload more than $_maxMediaLength media');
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

  Future<void> onImproveWithAI(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final text = controller.text.trim();
    if (text.isEmpty) return showSnackBar('Please provide a description');

    state = state.copyWith(isImproving: true);
    final result =
        await UserApiService.improveWithAI(text: text, type: 'Generic');
    state = state.copyWith(isImproving: false);

    if (!context.mounted || result.hasError) return;

    controller.text = result.data!;

    showSnackBar('Description improved successfully', SnackBarType.success);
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

    if (!isLoadingDialogVisible) return;

    final suggestedVendorsResponse = await FeedController.getSuggestedVendors(
      title: title,
      content: description,
      latitude: _position!.latitude,
      longitude: _position!.longitude,
    );

    if (!context.mounted) return;
    if (!isLoadingDialogVisible) return;

    if (suggestedVendorsResponse.hasError) {
      pop(context);
      return showSnackBar(
        suggestedVendorsResponse.error!.message,
        SnackBarType.error,
      );
    }

    final suggestedVendors = suggestedVendorsResponse.data;
    // Cleaner
    if (suggestedVendors != null && suggestedVendors.vendors.isNotEmpty) {
      pop(context); // Removes the spinner
      return showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        sheetAnimationStyle: AnimationStyle(duration: Durations.long1),
        builder: (_) => SuggestedVendorsBottomSheetContent(
          suggestedVendors: suggestedVendors,
          onSkip: () => _postRequest(
            context: context,
            description: description,
            showSpinner: true,
            postId: postId,
            title: title,
          ),
          onVendor: (vendor) => pushNamed(context, VendorProfilePage.routeName,
              arguments: vendor),
        ),
      );
    }

    if (!context.mounted) return;

    _postRequest(
      context: context,
      description: description,
      showSpinner: false,
      postId: postId,
      title: title,
    );
  }

  Future<void> _postRequest({
    required BuildContext context,
    required bool showSpinner,
    int? postId,
    required String title,
    required String description,
  }) async {
    if (ref.read(userProfileProvider)!.isGuest) {
      pop(context);
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => const GuestSignInDialog('make a post'),
      );
      return;
    }

    if (showSpinner) showSpinnerDialog(context);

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
    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    if (ref.exists(communityTabProvider)) {
      ref.read(communityTabProvider.notifier).onRefresh();
    }

    if (ref.exists(myPostTabProvider)) {
      ref.read(myPostTabProvider.notifier).onRefresh();
    }

    pop(context);
    if (postId == null) {
      if (showSpinner) pop(context);
      return _handleSuccess(result.data!);
    }

    showSnackBar(
      'Your post was updated successfully',
      SnackBarType.success,
    );
    if (ref.exists(communityTabProvider)) {
      final notifier = ref.read(communityTabProvider.notifier);
      notifier.updateEditedValue(
        postId: postId,
        title: title,
        description: description,
        fileUris: state.filePaths.toList(),
      );
    }
  }

  Future<void> _handleSuccess((int, String) data) async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    final result = await showModalBottomSheet<int?>(
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 600),
      ),
      builder: (_) => const SuccessfulBottomSheet(
        title: 'Post Confirmed',
        actionButtonText: 'View post',
        showBackButton: true,
      ),
    );

    if (!context.mounted || result is! int) return;

    if (result == 0) {
      return pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          postId: data.$1,
          isRegularOrder: false,
          isOwnedByCurrentUser: true,
          routedFrom: PostOrderDetailsRoutedFrom.community,
        ),
      ).ignore();
    }

    if (result == 1) return popUntil(context, AppRoutes.navigation.routeName);
  }
}
