import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/feed.dart';
import '../../main.dart';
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
    this.price = '',
    this.description = '',
  });

  final String price;
  final String description;

  bool get canPop => description.trim().isEmpty && price.isEmpty;

  bool get canPost => price.trim().isNotEmpty;

  _State copyWith({
    String? price,
    String? description,
  }) {
    return _State(
      price: price ?? this.price,
      description: description ?? this.description,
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
      price: state.price.replaceAll(',', ''),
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

    final notifier = ref.read(communityTabProvider.notifier);

    if (!edit) {
      const status = RegularOrderStatus.$Pending;
      notifier.updateStatus(postId, status);
    }

    ref.invalidate(postAddressAndFilesFutureProvider(postId));
    pop(context);
    _handleSuccess(postId, pageIsActive);
  }

  Future<void> _handleSuccess(int postId, bool pageIsActive) async {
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
        title: 'Offer Sent',
        actionButtonText: 'View your offer',
        showBackButton: true,
      ),
    );

    if (!context.mounted || result is! int) return;

    if (result == 0) {
      if (pageIsActive) return;

      return pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          postId: postId,
          isRegularOrder: false,
          isOwnedByCurrentUser: false,
          routedFrom: PostOrderDetailsRoutedFrom.community,
        ),
      ).ignore();
    }

    if (result == 1) return popUntil(context, AppRoutes.navigation.routeName);
  }
}
