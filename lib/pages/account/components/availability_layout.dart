import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/custom_switch.dart';
import '../../../components/list_tile.dart';
import '../../../constants/color_constants.dart';
import '../../../data/models/vendor_service.dart';
import '../../../data/network/api_services/services.dart';
import '../../../utils/toast.dart';
import 'account_title_text.dart';

class VendorAvailabilityLayout extends ConsumerWidget {
  const VendorAvailabilityLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vendorAvailabilityProvider);
    final notifier = ref.read(vendorAvailabilityProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 8.0.w,
          children: <Widget>[
            const AccountTitleText('Availability'),
            if (async.isLoading && !async.hasValue)
              Center(
                child: SizedBox.square(
                  dimension: 14.0.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6.w,
                    strokeCap: StrokeCap.round,
                    backgroundColor: epicBlueSecondary,
                  ),
                ),
              ),
          ],
        ),
        if (async.hasError && !async.isLoading)
          Container(
            margin: EdgeInsets.only(bottom: 12.0.h),
            padding: EdgeInsets.symmetric(
              horizontal: 48.0.w,
              vertical: 16.0.h,
            ),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: .02),
              borderRadius: BorderRadius.circular(8.0.r),
              // border: Border.all(color: Colors.grey.shade300),
              border: Border.all(color: Colors.red.shade100, width: 1.2.w),
            ),
            child: Center(
              child: Column(
                spacing: 4.0.h,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  Text(
                    'An error occurred here.\nPlease try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.0.spMin,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  AppButton.plain(
                    text: 'Retry',
                    onPressed: () => ref.refresh(vendorAvailabilityProvider),
                  ),
                ],
              ),
            ),
          )
        else if (async.hasValue)
          ...async.value!.map((service) {
            return CustomListTile(
              onTap: () => notifier.toggleAvailability(service.id),
              showLeading: false,
              titleText: service.name,
              trailing: CustomSwitch(value: service.isActive),
              contentPadding: EdgeInsets.fromLTRB(16.0.w, 4.0.h, 8.0.w, 4.0.h),
            );
          }),
      ],
    );
  }
}

final vendorAvailabilityProvider =
AsyncNotifierProvider<_Notifier, List<VendorUserService>>(_Notifier.new);

class _Notifier extends AsyncNotifier<List<VendorUserService>> {
  @override
  FutureOr<List<VendorUserService>> build() async =>
      await ServicesController.getVendorUserServices();

  Future<void> toggleAvailability(String id) async {
    final isActive = _toggleAvailability(id);
    final response = await ServicesController.updateAvailability(id, isActive);

    if (response.hasError) {
      _toggleAvailability(id);
      showToast('Unable to update availability for this service');
    }
  }

  bool _toggleAvailability(String id) {
    final data = state.value!;
    final service = data.singleWhere((e) => e.id == id);
    final index = data.indexOf(service);
    final isActive = !service.isActive;
    data[index] = service.copyWith(isActive: isActive);
    state = AsyncData(data);
    return isActive;
  }
}