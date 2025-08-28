import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/feed.dart';
import '../../routers/app_routes.dart';
import '../../utils/snack_bar.dart';
import '../account/provider.dart';
import '../help_feed/community/provider.dart';
import '../order_details/providers.dart';
import '../post_and_regular_order_details/page.dart';
import '../vendor_profile/components/bottom_sheet.dart';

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

    final canPop = await showDialog<bool>(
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
      showSnackBar('Can not upload more than $_maxMediaLength media');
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

    showSnackBar('Can not upload more than $_maxMediaLength media');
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
    int postId,
    bool pageIsActive,
    bool edit,
  ) async {
    final pNotifier = ref.read(profileNotifierProvider.notifier);
    if (pNotifier.isGuestUser(context, 'make an offer')) return;

    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context);
    final result = await FeedController.offerFeed(
      id: postId,
      response: state.description,
      price: state.price,
      filePaths: state.filePaths.toList(),
      edit: edit,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    const status = RegularOrderStatus.$Pending;
    final notifier = ref.read(communityTabProvider.notifier);
    notifier.updateStatus(postId, status);
    ref.invalidate(postAddressAndFilesFutureProvider(postId));
    _handleSuccess(context, postId, pageIsActive);
  }

  Future<void> _handleSuccess(
    BuildContext context,
    int postId,
    bool pageIsActive,
  ) async {
    final result = await showModalBottomSheet<int?>(
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      barrierColor: Colors.transparent,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 600),
      ),
      builder: (_) => SuccessfulBottomSheet(
        title: 'Offer Sent',
        actionButtonText: 'View your offer',
        showBackButton: pageIsActive,
      ),
    );

    if (!context.mounted || result is! int) return;

    if (result == 0) {
      if (pageIsActive) return pop(context);

      return pushReplacementNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          postId: postId,
          isRegularOrder: false,
          isOwnedByCurrentUser: false,
          routedFrom: PostOrderDetailsRoutedFrom.community,
        ),
      );
    }

    if (result == 1) return popUntil(context, AppRoutes.navigation.routeName);
  }
}
