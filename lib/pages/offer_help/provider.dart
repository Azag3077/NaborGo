import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
// asset constants unused after dialog icon removal
import '../../data/enums.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/feed.dart';
import '../../main.dart';
import '../../routers/app_routes.dart';
import '../../utils/snack_bar.dart';
import '../account/provider.dart';
import '../help_feed/community/provider.dart';
import '../order_details/providers.dart';

final offerHelpPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.price = '',
    this.description = '',
  });

  final String price;
  final String description;

  num get priceInNum => num.tryParse(price.replaceAll(',', '')) ?? 0;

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
    Offer? offer,
  ) async {
    final pNotifier = ref.read(profileNotifierProvider.notifier);
    if (pNotifier.isGuestUser(context, 'make an offer')) return;

    if (!formKey.currentState!.validate()) return;

    num? price;
    String? description;

    // if (state.priceInNum != offer?.price) {
    price = state.priceInNum;
    // }
    // if (state.description != offer?.response) {
    description = state.description.trim();
    // }

    showSpinnerDialog(context);
    final result = await FeedController.offerFeed(
      id: postId,
      price: price,
      response: description,
      offerId: offer?.id,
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

    if (offer == null) {
      const status = RegularOrderStatus.$Pending;
      notifier.updateStatus(postId, status);
    }

    ref.invalidate(postAddressAndFilesFutureProvider(postId));
    
    // Close the offer help bottom sheet
    pop(context);

    if (offer == null) {
      showSnackBar(
        'Offer sent successfully',
        SnackBarType.success,
      );
    } else {
      showSnackBar(
        'Your post offer was updated successfully.',
        SnackBarType.success,
      );
    }
  }

  Future<void> _handleSuccess(int postId, bool pageIsActive) async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    showSnackBar(
      'Offer sent successfully',
      SnackBarType.success,
    );

    pop(context);
  }
}
