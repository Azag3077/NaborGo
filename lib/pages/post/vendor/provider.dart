import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/spinner.dart';
import '../../../constants/color_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/orders.dart';
import '../../../data/network/api_services/dispute.dart';
import '../../../data/models/documents.dart';
import '../../../data/network/api_services/documents.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/orders/customer/provider.dart';
import '../../../pages/orders/vendor/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/navigation_bar_screen/provider.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../dispute/page.dart';
import '../../help_feed/community/provider.dart';
import '../../help_feed/my_responses/provider.dart';
import '../../helper_profile_preview/page.dart';
import '../../issue_report/page.dart';
import '../../order_details/providers.dart';
import '../../account/provider.dart';
import '../../customer_identity_verification/page.dart';
import '../../order_details/regular/customer/provider.dart';

final vendorPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, _State, int>(_Notifier.new);

class _State {
  const _State({
    this.isLoadingSilently = false,
    this.imageGridIsExpanded = true,
  });

  final bool isLoadingSilently;
  final bool imageGridIsExpanded;

  _State copyWith({
    bool? isLoadingSilently,
    bool? imageGridIsExpanded,
  }) {
    return _State(
      isLoadingSilently: isLoadingSilently ?? this.isLoadingSilently,
      imageGridIsExpanded: imageGridIsExpanded ?? this.imageGridIsExpanded,
    );
  }
}

class _Notifier extends PostOrderDetailsBaseFamilyNotifier<_State, int> {
  @override
  _State build(int arg) {
    ref.onResume(_onResume);
    return const _State();
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      state = state.copyWith(isLoadingSilently: true);
      ref.invalidate(communityTabProvider);
      ref.invalidate(myResponseTabProvider);
      ref.invalidate(postAddressAndFilesFutureProvider(arg));
      ref.invalidate(vendorPostDetailsByIdFutureProvider(arg));
      ref.invalidate(customerPostDetailsFutureProvider(arg));
      ref.invalidate(vendorPostDetailsFutureProvider(arg));
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  void toggleImageGridExpansion() =>
      state = state.copyWith(imageGridIsExpanded: !state.imageGridIsExpanded);

  void onPostOffer(BuildContext context) {
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'offer help')) return;

    ref
        .read(navigationScreenProvider.notifier)
        .showOfferBottomSheet(context, arg, true);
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

    await _showDialog(
      context,
      title: title,
      content: content,
      primaryButtonText: primaryButtonText,
      icon: icon,
      showVerifyButton: showVerifyButton,
      document: document,
    );
  }

  Future<void> _showDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String primaryButtonText,
    required IconData icon,
    required bool showVerifyButton,
    Document? document,
  }) async {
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

  void onViewDisputeThread(BuildContext context, String orderId) =>
      pushNamed(context, DisputePage.routeName, arguments: (orderId, true));

  Future<void> onReportIssue(BuildContext context, String orderId) async {
    final didReport = await pushNamed(context, IssueReportPage.routeName,
        arguments: OrderDetailsRequest(id: orderId, isPost: true));

    if (didReport != true) return;

    /// Update the state of the orderDetails tied to this page.
    final userId = ref.read(userProfileProvider)!.id;
    final dispute = Dispute(
      createdById: userId,
      status: DisputeStatus.$Pending,
    );

    final mainPageProvider = customerPostDetailsFutureProvider(arg);
    final prevValue = ref.read(mainPageProvider).value!;
    final value = prevValue.copyWith(dispute: dispute);
    ref.read(mainPageProvider.notifier).updateState(value);

    if (ref.exists(customerOrdersPageProvider)) {
      final notifier = ref.read(customerOrdersPageProvider.notifier);
      notifier.updateDispute(orderId, dispute);
    }
  }

  Future<void> onMarkAsComplete(
    BuildContext context,
    String? orderId,
  ) async {
    if (orderId == null) return;

    showSpinnerDialog(context);
    final result = await OrdersController.completeOrder(arg.toString(), true);
    if (!context.mounted) return;
    pop(context);
    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    /// The request was success. Now update the state (status and statusDateChanged).
    /// TODO:: Implement [statusDateChanged]
    const status = RegularOrderStatus.$AwaitingPayment;
    final notifier1 = ref.read(communityTabProvider.notifier);
    final notifier2 = ref.read(myResponseTabProvider.notifier);
    final cOrderListProvider = customerOrdersPageProvider;
    final vOrderListProvider = vendorOrdersPageProvider;
    notifier1.updateStatus(arg, status);
    notifier2.updateStatus(arg, status);
    ref.read(cOrderListProvider.notifier).updateStatus(orderId, status);
    ref.read(vOrderListProvider.notifier).updateStatus(orderId, status);
    ref.invalidate(cOrderListProvider);
    ref.invalidate(vOrderListProvider);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    if (ref.exists(customerOrdersPageProvider)) {
      final notifier = ref.read(customerOrdersPageProvider.notifier);
      notifier.updateStatus(orderId, status);
    }
    if (ref.exists(vendorOrdersPageProvider)) {
      final notifier = ref.read(vendorOrdersPageProvider.notifier);
      notifier.updateStatus(orderId, status);
    }

    final mainPageProvider = customerPostDetailsFutureProvider(arg);
    final prevValue = ref.read(mainPageProvider).value!;
    final value = prevValue.copyWith(status: status);
    ref.read(mainPageProvider.notifier).updateState(value);
    ref.invalidate(mainPageProvider);
    ref.invalidate(vendorPostDetailsFutureProvider(arg));
    ref.invalidate(vendorPostDetailsByIdFutureProvider(arg));
  }

  void onMoreOption(BuildContext context, Offer? offer, int postId) {
    final details = (offer ?? getPostDetailsFromCommunity);
    final notifier = ref.read(communityTabProvider.notifier);
    notifier.onMoreOption(context, details, false, true, postId: postId);
  }
  
  void onEditOffer(BuildContext context, Offer offer, int postId) {
    ref.read(navigationScreenProvider.notifier).showOfferBottomSheet(
      context, 
      postId, 
      true, 
      offer: offer,
    );
  }

  Future<void> onTapPosterProfile(BuildContext context, String posterUserId, String posterName) async {
    showSpinnerDialog(context, canPop: false);

    try {
      final userProfile = await ServicesController.getUserProfile(posterUserId);
      
      if (!context.mounted) return;
      pop(context);

      final helper = InterestedHelper(
        id: 0,
        name: posterName,
        photoFileUri: userProfile['photoFileUri'] ?? '',
        distanceAwayInMetres: 0,
        neighborhood: userProfile['address'] ?? '',
        response: null,
        price: 0.0,
        averageRating: userProfile['averageRating'] != null 
            ? (userProfile['averageRating'] as num).toDouble() 
            : 0.0,
        reviewCount: null,
        completedJobCount: userProfile['completedJobCount'] ?? 0,
        userId: posterUserId,
        createdOn: DateTime.now(),
      );
      
      final result = await pushNamed(context, HelperProfilePreviewPage.routeName, arguments: helper);
      
      // If user was blocked, refresh the feed
      if (result == true && context.mounted) {
        ref.invalidate(customerPostDetailsFutureProvider(arg));
      }
    } catch (e) {
      if (!context.mounted) return;
      pop(context);
      showSnackBar('Failed to load profile', SnackBarType.error);
    }
  }

  Future<void> onTapCustomerProfile(BuildContext context) async {
    final details = ref.read(customerPostDetailsFutureProvider(arg)).valueOrNull;
    if (details == null || details.customerUserId == null) {
      showSnackBar('Customer profile not available', SnackBarType.info);
      return;
    }

    showSpinnerDialog(context, canPop: false);

    try {
      final userProfile = await ServicesController.getUserProfile(details.customerUserId!);
      
      if (!context.mounted) return;
      pop(context);

      final helper = InterestedHelper(
        id: 0,
        name: details.customerName,
        photoFileUri: details.customerPhotoFileUri ?? '',
        distanceAwayInMetres: 0,
        neighborhood: details.customerAddress ?? '',
        response: null,
        price: 0.0,
        averageRating: userProfile['averageRating'] != null 
            ? (userProfile['averageRating'] as num).toDouble() 
            : details.customerAverageRating,
        reviewCount: null,
        completedJobCount: userProfile['completedJobCount'] ?? 0,
        userId: details.customerUserId!,
        createdOn: details.createdOn,
      );
      
      final result = await pushNamed(context, HelperProfilePreviewPage.routeName, arguments: helper);
      
      // If user was blocked, refresh the feed
      if (result == true && context.mounted) {
        ref.invalidate(customerPostDetailsFutureProvider(arg));
      }
    } catch (e) {
      if (!context.mounted) return;
      pop(context);
      showSnackBar('Failed to load customer profile', SnackBarType.error);
    }
  }
}
