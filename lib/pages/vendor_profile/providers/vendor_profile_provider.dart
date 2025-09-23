import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../components/spinner.dart';
import '../../../data/models/orders.dart';
import '../../../data/models/vendor_profile.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/account/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/snack_bar.dart';
import '../../orders/customer/provider.dart';
import '../../post_and_regular_order_details/page.dart';
import '../components/bottom_sheet.dart';
import 'vendor_reviews_provider.dart';

final isCompleteStateProvider = StateProvider<bool>((_) => false);
final isSilentlyReloadingStateProvider = StateProvider<bool>((_) => true);

class _AsyncProfileNotifier extends FamilyAsyncNotifier<VendorProfile, String> {
  Position? _position;

  @override
  Future<VendorProfile> build(String arg) async {
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);
    return await ServicesController.getVendorProfile(arg);
  }

  Future<Position> _getUserCurrentPosition() async =>
      _position = await Geolocator.getCurrentPosition();

  void _onCancel() => ref.invalidate(isCompleteStateProvider);

  Future<void> _onResume() async {
    ref.invalidateSelf();
    ref.invalidate(isSilentlyReloadingStateProvider);

    if (state.hasValue && state.value!.existingOrder == null) {
      _getUserCurrentPosition();
    }

    await ref
        .read(vendorReviewsFutureNotifierProvider(arg).notifier)
        .onRefresh();
    ref.read(isSilentlyReloadingStateProvider.notifier).state = false;
  }

  void onComplete() => ref.read(isCompleteStateProvider.notifier).state = true;

  void onViewOnMap(String address) => openAddressOnMap(address);

  Future<void> onRequest(BuildContext context) async {
    _getUserCurrentPosition();
    final notifier = ref.read(profileNotifierProvider.notifier);
    if (notifier.isGuestUser(context, 'order this service')) return;

    final existingOrder = state.value!.existingOrder;

    if (existingOrder != null) {
      final wasCanceled = await pushNamed(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          postId: existingOrder.id,
          order: existingOrder,
          isRegularOrder: true,
          isOwnedByCurrentUser: true,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
      );

      if (context.mounted && wasCanceled == true) return pop(context);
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
    String? comment,
    List<String> filePaths,
  ) async {
    showSpinnerDialog(context, canPop: false);
    _position ??= await _getUserCurrentPosition();

    final response = await OrdersController.create(
      id: arg,
      comment: comment,
      scheduledDate: scheduledDate,
      filePaths: filePaths,
      latitude: _position!.latitude,
      longitude: _position!.longitude,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    if (response.hasData) return _handleSuccess(context, response.data!);
  }

  Future<void> _handleSuccess(
    BuildContext context,
    (String, RegularOrder) data,
  ) async {
    updateOrderDetails(data.$2);
    pop(context);
    await Future.delayed(const Duration(milliseconds: 300));

    if (!context.mounted) return;

    final orderRef = data.$1.split('-').first;
    final result = await showModalBottomSheet<int?>(
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 600),
      ),
      builder: (_) => SuccessfulBottomSheet(
        title: 'Order Confirmed',
        subtitle: 'Order ID: $orderRef',
        actionButtonText: 'View order',
        showBackButton: true,
      ),
    );

    ref.invalidate(customerOrdersPageProvider);

    if (!context.mounted || result is! int) return;

    if (result == 0) {
      return pushNamedAndRemoveUntil(
        context,
        OrderDetailsPageBuilder.routeName,
        arguments: OrderDetailsPageBuilderArgs(
          postId: data.$2.id,
          order: data.$2,
          isRegularOrder: true,
          isOwnedByCurrentUser: true,
          routedFrom: PostOrderDetailsRoutedFrom.notification,
        ),
        until: AppRoutes.navigation.routeName,
      );
    }

    if (result == 1) return popUntil(context, AppRoutes.navigation.routeName);
  }

  void updateOrderDetails([RegularOrder? existingOrder]) {
    if (!state.hasValue) return;

    final value = state.value!.copyWith(
      existingOrder: existingOrder,
      clearOrderDetails: existingOrder == null,
    );
    state = AsyncData(value);
  }
}

final vendorProfileFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncProfileNotifier, VendorProfile, String>(
        _AsyncProfileNotifier.new);
