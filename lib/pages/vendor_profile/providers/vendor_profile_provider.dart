import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/spinner.dart';
import '../../../constants/text_constants.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/models/vendor_profile.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/account/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/media_display/models/media.dart';
import '../../../screens/media_display/page.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/toast.dart';
import '../../task_order_details/regular/customer/page.dart';
import '../../task_order_details/regular/customer/provider.dart';
import '../components/bottom_sheet.dart';

final isCompleteStateProvider = StateProvider<bool>((_) => false);

class _AsyncProfileNotifier extends FamilyAsyncNotifier<VendorProfile, String> {
  @override
  Future<VendorProfile> build(String arg) async {
    ref.onCancel(_onCancel);
    return await ServicesController.getVendorProfile(arg);
  }

  void _onCancel() => ref.invalidate(isCompleteStateProvider);

  void onComplete() => ref.read(isCompleteStateProvider.notifier).state = true;

  void onTapImage(BuildContext context, String imageUrl) {
    pushNamed(
      context,
      AppRoutes.mediaDisplay.routeName,
      arguments: MediaDisplayPageArgs(
        heroTag: imageUrl,
        medias: <Media>[
          Media(title: 'Profile Image', path: imageUrl),
        ],
      ),
    );
  }

  void onChat(BuildContext context, String userId) =>
      pushNamed(context, AppRoutes.chat.routeName, arguments: userId);

  void onContact(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: Work4MeText.callVendor,
          pryButtonText: Work4MeText.inAppCall,
          secButtonText: Work4MeText.dialNumber,
          onPryButton: () {},
          onSecButton: () {
            pop(context);
            dialContact('123456789');
          },
        );
      },
    );
  }

  Future<void> onRequest(
    BuildContext context,
    OrderDetails? orderDetails,
  ) async {
    if (ref.read(profileNotifierProvider.notifier).isGuestUser(context)) return;

    if (orderDetails != null) {
      ref.read(orderDetailsStateProvider.notifier).state = orderDetails;
      return pushNamed(
        context,
        CustomerRegularOrderDetailsPage.routeName,
      ).ignore();
    }

    await showModalBottomSheet(
      context: context,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 800),
        reverseDuration: const Duration(milliseconds: 400),
      ),
      isScrollControlled: true,
      builder: (_) => BookADateBottomSheet(
        onConfirmOrder: (selectedDate, text, filePaths) =>
            _handleRequest(context, selectedDate, text, filePaths),
      ),
    );
  }

  Future<void> _handleRequest(
    BuildContext context,
    DateTime? scheduledDate,
    String comment,
    List<String> filePaths,
  ) async {
    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.create(
      id: arg,
      comment: comment,
      scheduledDate: scheduledDate,
      filePaths: filePaths,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    if (response.hasData) return _handleSuccess(context, response.data!);
  }

  Future<void> _handleSuccess(
    BuildContext context,
    OrderDetails orderDetails,
  ) async {
    pop(context);
    await Future.delayed(const Duration(milliseconds: 300));

    if (!context.mounted) return;

    final result = await showModalBottomSheet<int?>(
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 600),
      ),
      builder: (_) =>
          SuccessfulBottomSheet(orderDetails.reference.split('-').last),
    );

    if (!context.mounted || result is! int) return;

    if (result == 0) {
      ref.read(orderDetailsStateProvider.notifier).state = orderDetails;
      return pushNamedAndRemoveUntil(
        context,
        CustomerRegularOrderDetailsPage.routeName,
        until: AppRoutes.navigation.routeName,
      );
    }

    if (result == 1) return popUntil(context, AppRoutes.navigation.routeName);
  }
}

final vendorProfileFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncProfileNotifier, VendorProfile, String>(
        _AsyncProfileNotifier.new);
