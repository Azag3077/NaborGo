import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../components/spinner.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/models/vendor_profile.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/account/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/toast.dart';
import '../../task_order_details/regular/customer/page.dart';
import '../../task_order_details/regular/customer/provider.dart';
import '../components/bottom_sheet.dart';
import 'vendor_reviews_provider.dart';

final isCompleteStateProvider = StateProvider<bool>((_) => false);
final isSilentlyReloadingStateProvider = StateProvider<bool>((_) => true);

class _AsyncProfileNotifier extends FamilyAsyncNotifier<VendorProfile, String> {
  @override
  Future<VendorProfile> build(String arg) async {
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);
    return await ServicesController.getVendorProfile(arg);
  }

  void _onCancel() => ref.invalidate(isCompleteStateProvider);

  Future<void> _onResume() async {
    ref.invalidateSelf();
    ref.invalidate(isSilentlyReloadingStateProvider);
    await ref
        .read(vendorReviewsFutureNotifierProvider(arg).notifier)
        .onRefresh();
    ref.read(isSilentlyReloadingStateProvider.notifier).state = false;
  }

  void onComplete() => ref.read(isCompleteStateProvider.notifier).state = true;

  void onViewOnMap(BuildContext context, String address) async {
    final mapUrl = Platform.isAndroid
        ? 'https://www.google.com/maps/dir/?api=1&destination='
        : 'https://maps.apple.com/?daddr=';

    final encodedAddress = Uri.encodeComponent(address);
    final mapUri = Uri.parse('$mapUrl$encodedAddress');

    try {
      await launchUrl(mapUri);
    } catch (e) {
      showToast('Could not launch map');
    }
  }

  Future<void> onRequest(BuildContext context) async {
    if (ref.read(profileNotifierProvider.notifier).isGuestUser(context)) return;

    final orderDetails = state.value!.existingOrder;

    if (orderDetails != null) {
      ref.read(orderDetailsStateProvider.notifier).state = orderDetails;
      pushNamed(context, CustomerRegularOrderDetailsPage.routeName);
      return;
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
