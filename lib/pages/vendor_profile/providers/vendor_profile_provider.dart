import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../components/spinner.dart';
import '../../../constants/color_constants.dart';
import '../../../data/enums.dart';
import '../../../data/models/orders.dart';
import '../../../data/models/vendor_profile.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/account/provider.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/dail_contact.dart';
import '../../../utils/providers.dart';
import '../../../utils/snack_bar.dart';
import '../../../utils/terms_checker.dart';
import '../../orders/customer/provider.dart';
import '../../post_and_regular_order_details/page.dart';
import '../components/bottom_sheet.dart';
import 'vendor_reviews_provider.dart';

final isCompleteStateProvider = StateProvider<bool>((_) => false);
final isSilentlyReloadingStateProvider = StateProvider<bool>((_) => true);

class _AsyncProfileNotifier
    extends FamilyAsyncNotifier<VendorProfile, (String, int, String)> {
  Position? _position;

  @override
  Future<VendorProfile> build((String, int, String) arg) async {
    ref.onCancel(_onCancel);
    ref.onResume(_onResume);
    return await ServicesController.getVendorProfile(arg.$1);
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
        .read(vendorReviewsFutureNotifierProvider(arg.$1).notifier)
        .onRefresh();
    ref.read(isSilentlyReloadingStateProvider.notifier).state = false;
  }

  void onComplete() => ref.read(isCompleteStateProvider.notifier).state = true;

  void onViewOnMap(String address) => openAddressOnMap(address);

  Future<void> onRequest(BuildContext context,
      {PriceItem? selectedPriceItem}) async {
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

    // If a specific price item was selected, pre-populate it
    List<Map<String, dynamic>>? preSelectedPriceItems;
    if (selectedPriceItem != null) {
      preSelectedPriceItems = [
        {
          'vendorServicePriceItemId': selectedPriceItem.id,
          'quantity': 1,
          'amount': selectedPriceItem.amount,
        }
      ];
    }

    await showModalBottomSheet(
      context: context,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 800),
        reverseDuration: const Duration(milliseconds: 400),
      ),
      isScrollControlled: true,
      builder: (_) => BookADateBottomSheet(
        vendorPricing: state.value?.vendorPricing,
        existingOrderData: preSelectedPriceItems,
        onConfirmOrder: (selectedDate, text, filePaths, address, priceItems,
                negotiableAmount, requireMaterialCost) =>
            _handleRequest(context, selectedDate, text, filePaths, address,
                priceItems, negotiableAmount, requireMaterialCost),
      ),
    );
  }

  Future<void> _handleRequest(
    BuildContext context,
    DateTime? scheduledDate,
    String? comment,
    List<String> filePaths,
    String? address,
    List<Map<String, dynamic>>? priceItems,
    double? negotiableAmount,
    bool? requireMaterialCost,
  ) async {
    // Check for existing order first using serviceId
    showSpinnerDialog(context, canPop: false);
    final existingOrderCheck =
        await OrdersController.checkExistingOrder(arg.$2.toString());

    if (!context.mounted) return;
    pop(context);

    if (existingOrderCheck.hasError) {
      // If check fails, proceed with order creation (backward compatibility)
      debugPrint(
          'Failed to check existing order: ${existingOrderCheck.error!.message}');
    } else if (existingOrderCheck.data != null) {
      // Show dialog if there's an existing order
      final proceed =
          await _showExistingOrderDialog(context, existingOrderCheck.data!);
      if (!context.mounted || proceed != true) return;
    }

    showSpinnerDialog(context, canPop: false);

    // Get coordinates from address or use current location
    double latitude;
    double longitude;

    if (address != null && address.isNotEmpty) {
      try {
        final locations = await locationFromAddress(address);
        if (locations.isNotEmpty) {
          latitude = locations.first.latitude;
          longitude = locations.first.longitude;
        } else {
          _position ??= await _getUserCurrentPosition();
          latitude = _position!.latitude;
          longitude = _position!.longitude;
        }
      } catch (e) {
        debugPrint('Error geocoding address: $e');
        _position ??= await _getUserCurrentPosition();
        latitude = _position!.latitude;
        longitude = _position!.longitude;
      }
    } else {
      _position ??= await _getUserCurrentPosition();
      latitude = _position!.latitude;
      longitude = _position!.longitude;
    }

    // Validate coordinates are different (not the same lat/long bug)
    double? validLatitude = latitude;
    double? validLongitude = longitude;

    if (latitude == longitude) {
      debugPrint(
          'Warning: Suspicious coordinates detected (lat == long), retrying...');
      await Future.delayed(const Duration(milliseconds: 500));
      final retryPosition = await _getUserCurrentPosition();
      // Only use retry if coordinates are different
      if (retryPosition.latitude != retryPosition.longitude) {
        validLatitude = retryPosition.latitude;
        validLongitude = retryPosition.longitude;
      } else {
        // Still bad after retry, pass null to backend
        debugPrint(
            'Error: Unable to get valid coordinates after retry. Passing null to backend.');
        validLatitude = null;
        validLongitude = null;
      }
    }

    final response = await OrdersController.create(
      id: arg.$1,
      comment: comment,
      scheduledDate: scheduledDate,
      filePaths: filePaths,
      latitude: validLatitude,
      longitude: validLongitude,
      priceItems: priceItems,
      negotiableAmount: negotiableAmount,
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
    print(
        '🛒 VendorProfile: Order created successfully with ID: ${data.$2.id}, Ref: $orderRef');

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

    print(
        '🛒 VendorProfile: User action result: $result (0=view order, 1=back to home)');
    print(
        '🛒 VendorProfile: Invalidating customerOrdersPageProvider and pendingActionsProvider');
    ref.invalidate(customerOrdersPageProvider);
    ref.invalidate(pendingActionsProvider);

    if (!context.mounted || result is! int) return;

    if (result == 0) {
      print('🛒 VendorProfile: Navigating to order details');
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

    if (result == 1) {
      print('🛒 VendorProfile: Navigating back to home screen');
      return popUntil(context, AppRoutes.navigation.routeName);
    }
  }

  void updateOrderDetails([RegularOrder? existingOrder]) {
    if (!state.hasValue) return;

    final value = state.value!.copyWith(
      existingOrder: existingOrder,
      clearOrderDetails: existingOrder == null,
    );
    state = AsyncData(value);
  }

  Future<bool?> _showExistingOrderDialog(
      BuildContext context, String existingOrderId) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0.r),
        ),
        contentPadding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Icon with background
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: epicBlueSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.info_outline_rounded,
                size: 32.sp,
                color: epicBlue,
              ),
            ),

            SizedBox(height: 20.h),

            // Title
            Text(
              'Existing Order Found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20.0.spMin,
                color: const Color(0xFF0E0E0E),
              ),
            ),

            SizedBox(height: 12.h),

            // Description
            Text(
              'You already have an active order from a different ${arg.$3.toLowerCase()}. Would you like to view it or continue to create a new order?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.0.spMin,
                fontWeight: FontWeight.w500,
                color: Colors.black.withValues(alpha: 0.68),
                height: 1.4,
              ),
            ),

            SizedBox(height: 24.h),

            // View Order Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop(false);
                  pushNamed(
                    context,
                    OrderDetailsPageBuilder.routeName,
                    arguments: OrderDetailsPageBuilderArgs(
                      postId: existingOrderId,
                      isRegularOrder: true,
                      isOwnedByCurrentUser: true,
                      routedFrom: PostOrderDetailsRoutedFrom.notification,
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: epicBlue, width: 1.5.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                ),
                child: Text(
                  'View Existing Order',
                  style: TextStyle(
                    fontSize: 15.0.spMin,
                    fontWeight: FontWeight.w600,
                    color: epicBlue,
                  ),
                ),
              ),
            ),

            SizedBox(height: 12.h),

            // Create New Order Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: epicBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  elevation: 0,
                ),
                child: Text(
                  'Create New Order',
                  style: TextStyle(
                    fontSize: 15.0.spMin,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            SizedBox(height: 8.h),

            // Cancel Button
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12.h),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final vendorProfileFutureNotifierProvider = AsyncNotifierProviderFamily<
    _AsyncProfileNotifier,
    VendorProfile,
    (String, int, String)>(_AsyncProfileNotifier.new);
