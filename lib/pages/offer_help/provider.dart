import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/color_constants.dart';
// asset constants unused after dialog icon removal
import '../../data/enums.dart';
import '../../data/models/documents.dart';
import '../../data/network/api_services/documents.dart';
import '../../data/models/offer.dart';
import '../../data/network/api_services/feed.dart';
import '../../main.dart';
import '../../routers/app_routes.dart';
import '../../utils/providers.dart';
import '../../utils/snack_bar.dart';
import '../account/provider.dart';
import '../customer_identity_verification/page.dart';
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

    // Check if user needs to verify identity before submitting
    final needsVerification = await _checkIfVerificationNeeded(context);
    if (needsVerification) {
      _showVerificationDialog(context);
      return;
    }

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

  Future<bool> _checkIfVerificationNeeded(BuildContext context) async {
    final userProfile = ref.read(userProfileProvider);

    // First check the cached value from login
    if (userProfile?.isDocumentVerified == true) {
      return false;
    }

    // Then check the API to get the latest status
    try {
      final document = await DocumentsService.getDocuments();

      // Check if document exists and is approved
      if (document != null && document.status.isApproved) {
        return false;
      }
    } catch (e) {
      // If there's an error, require verification
      debugPrint('Error checking document verification: $e');
    }

    return true;
  }

  void _showVerificationDialog(BuildContext context) async {
    // Fetch document status to pass to verification page
    Document? document;
    try {
      document = await DocumentsService.getDocuments();
    } catch (e) {
      debugPrint('Error fetching document: $e');
    }

    if (!context.mounted) return;

    // Check if all documents are uploaded but status is not approved
    final allDocsUploaded = document != null &&
        document.isIdDocUploaded &&
        document.isPhotoFileUploaded &&
        document.isBvnUploaded &&
        document.isBankUpdated;

    String title;
    String content;
    String primaryButtonText;
    IconData icon;
    bool showVerifyButton;

    if (allDocsUploaded && document.status.isRejected) {
      // Documents rejected - allow retry
      title = 'Verification Rejected';
      content = 'Your identity verification was rejected. Please review your documents and try again with accurate information.';
      primaryButtonText = 'Start Again';
      icon = Icons.error_outline;
      showVerifyButton = true;
    } else if (allDocsUploaded && !document.status.isApproved) {
      // Documents submitted, pending review
      title = 'Under Review';
      content = 'Your identity verification documents are currently being reviewed. This usually takes 30 minutes or less.\n\nYou\'ll receive a notification once your documents are approved.';
      primaryButtonText = 'OK';
      icon = Icons.schedule;
      showVerifyButton = false;
    } else {
      // No documents or incomplete - start verification
      title = 'Verify Your Identity';
      content = 'To help neighbors and receive payments, we need to confirm your identity.\n\n'
          'This keeps the community safe and ensures your earnings go directly to you.\n\n'
          'Takes less than 2 minutes.';
      primaryButtonText = 'Verify Now';
      icon = Icons.verified_user;
      showVerifyButton = true;
    }

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Row(
          children: [
            Icon(icon, color: epicBlue, size: 28.sp),
            12.0.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 18.spMin),
              ),
            ),
          ],
        ),
        content: Text(
          content,
          style: TextStyle(fontSize: 14.spMin, height: 1.5),
        ),
        actions: [
          if (showVerifyButton)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Not Now'),
            ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              if (showVerifyButton) {
                pushNamed(
                  context,
                  CustomerIdentityVerificationPage.routeName,
                  arguments: document,
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: epicBlue,
            ),
            child: Text(primaryButtonText),
          ),
        ],
      ),
    );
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
