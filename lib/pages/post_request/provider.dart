import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/network/api_services/feed.dart';
import '../../main.dart';
import '../../pages/vendor_profile/page.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../account/components/dialog.dart';
import '../current_vendor_profile/components/dialog.dart';
import '../help_feed/community/provider.dart';
import '../help_feed/my_post/provider.dart';
import 'components/bottom_sheet.dart';

final postRequestPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.isUrgent = false,
    this.showOptionalField = false,
    this.title = '',
    this.description = '',
    this.filePaths = const {},
  });

  final bool isEmpty;
  final bool hasChanged;
  final bool isUrgent;
  final bool showOptionalField;
  final String title;
  final String description;
  final Set<String> filePaths;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    bool? isUrgent,
    bool? showOptionalField,
    String? title,
    String? description,
    Set<String>? filePaths,
  }) {
    return _State(
      isEmpty: isEmpty ?? this.isEmpty,
      hasChanged: hasChanged ?? this.hasChanged,
      isUrgent: isUrgent ?? this.isUrgent,
      showOptionalField: showOptionalField ?? this.showOptionalField,
      title: title ?? this.title,
      description: description ?? this.description,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Set<String> _initialImages = {};
  bool _isPicking = false;
  final _maxMediaLength = 6;

  @override
  _State build() {
    return const _State();
  }

  void updateTitle(String value) => state = state.copyWith(title: value);

  void updateDescription(String value) =>
      state = state.copyWith(description: value);

  void toggleOptionalField() => 
      state = state.copyWith(showOptionalField: !state.showOptionalField);

  Future<Position?> _getFreshPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      debugPrint('Error getting high accuracy position: $e');
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (e) {
        debugPrint('Error getting best accuracy position: $e');
        return null;
      }
    }
  }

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

  Future<void> onPostRequest({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    int? postId,
    required String title,
    required String description,
  }) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context);

    // Get position from state provider (same as vendors page)
    var position = ref.read(positionStateProvider);
    
    // Validate coordinates are different (not the same lat/long bug)
    if (position?.latitude == position?.longitude && position != null) {
      debugPrint('Warning: Suspicious coordinates detected (lat == long), retrying...');
      // Try one more time to get valid coordinates
      await Future.delayed(const Duration(milliseconds: 500));
      final retryPosition = await _getFreshPosition();
      // Only use retry if coordinates are different
      if (retryPosition != null && retryPosition.latitude != retryPosition.longitude) {
        position = retryPosition;
      } else {
        // Still bad after retry, log but continue
        debugPrint('Error: Unable to get valid coordinates after retry. Proceeding with available data.');
      }
    }

    // If position is still null or invalid, try one last time
    if (position == null || position.latitude == position.longitude) {
      debugPrint('Warning: Position invalid or null, attempting fresh fetch...');
      position = await _getFreshPosition();
      // Log if still bad but continue anyway
      if (position == null || position.latitude == position.longitude) {
        debugPrint('Error: Still unable to get valid coordinates. Creating post with current data.');
      }
    }

    if (!isLoadingDialogVisible) return;

    final suggestedVendorsResponse = await FeedController.getSuggestedVendors(
      title: title,
      content: description,
      latitude: (position != null && position.latitude != position.longitude) ? position.latitude : null,
      longitude: (position != null && position.latitude != position.longitude) ? position.longitude : null,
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
          onSkip: () {
            pop(context); // Close suggestions modal first
            _postRequest(
              context: context,
              description: description,
              showSpinner: true,
              postId: postId,
              title: title,
            );
          },
          onVendor: (vendor) => pushNamed(context, VendorProfilePage.routeName,
              arguments: (vendor, suggestedVendors.serviceId, suggestedVendors.agentNoun)),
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

    // Get position from state provider
    final position = ref.read(positionStateProvider);

    final result = await FeedController.postFeed(
      id: postId,
      title: title,
      content: description,
      isUrgent: state.isUrgent,
      filePaths: state.filePaths.toList(),
      latitude: position?.latitude,
      longitude: position?.longitude,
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

    pop(context); // Close the post request bottom sheet
    
    if (postId == null) {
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

    print('📝 PostRequest: Order created successfully with ID: ${data.$2}');
    
    // Invalidate pending actions to show the new post order banner
    print('📝 PostRequest: Invalidating pendingActionsProvider');
    ref.invalidate(pendingActionsProvider);

    showSnackBar(
      'Post created successfully',
      SnackBarType.success,
    );

    print('📝 PostRequest: Navigating back to home screen');
    popUntil(context, AppRoutes.navigation.routeName);
    print('📝 PostRequest: Navigation complete');
  }
}
