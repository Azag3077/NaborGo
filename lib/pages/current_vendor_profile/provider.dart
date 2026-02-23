import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../core/extensions/string.dart';
import '../../../data/models/vendor_service.dart';
import '../../../data/network/api_services/services.dart';
import '../../screens/home_screen/vendor/provider.dart';
import '../../../utils/snack_bar.dart';
import '../../providers/base.dart';
import '../../routers/app_routes.dart';
import '../../screens/home_screen/customer/provider.dart'
    show homeServicesFutureProvider;
import '../account/page.dart';
import '../vendor_service_pricing/page.dart';
import 'components/dialog.dart';

final currentVendorProfilePageProvider =
    AsyncNotifierProvider<_Notifier, VendorUser>(_Notifier.new);

class _Notifier extends BaseAsyncNotifier<VendorUser> {
  @override
  FutureOr<VendorUser> buildState() async =>
      await ServicesController.getVendorUser();

  void onAccount(BuildContext context) =>
      pushNamed(context, AccountScreen.routeName);

  Future<void> editServicePricing(
    BuildContext context,
    VendorUserService service,
  ) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VendorServicePricingPage(
          vendorServiceId: service.id,
          serviceName: service.name,
        ),
      ),
    );

    // Refresh the profile if pricing was updated
    if (result == true) {
      ref.invalidateSelf();
    }
  }

  void editServiceDescription(
    BuildContext context,
    VendorUserService service,
  ) {
    showDialog(
      context: context,
      builder: (_) => EditServiceDescriptionDialog(
        description: service.description,
        onSave: (description) =>
            _editServiceDescription(service.id, description),
      ),
    );
  }

  Future<void> editServiceMedia(
    BuildContext context,
    VendorUserService service,
  ) async {
    showSpinnerDialog(context, canPop: false);

    try {
      final details =
          await ServicesController.getVendorServiceFullDetails(service.id);

      if (!context.mounted) return;
      pop(context);

      showDialog(
        context: context,
        builder: (_) => EditServiceMediaDialog(
          serviceName: service.name,
          initialFiles: details.fileUris.toSet(),
          onSave: (files) => _editServiceMedia(service.id, files),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      pop(context);
      showSnackBar(
        'Unable to load service media right now',
        SnackBarType.error,
      );
    }
  }

  Future<bool> _editServiceDescription(String id, String description) async {
    final response =
        await ServicesController.updateDescription(id, description);

    if (response.hasError) return false;
    showSnackBar(
      'Service description updated successfully',
      SnackBarType.success,
    );

    final data = state.value!.vendorServices;
    final service = data.singleWhere((e) => e.id == id);
    final index = data.indexOf(service);
    data[index] = service.copyWith(description: description);
    state = AsyncData(state.value!.copyWith(vendorServices: data));

    // Ensure vendor home (and other dependents) reflect the updated service
    // by refreshing vendor-related state.
    try {
      ref.read(vendorHomePageProvider).refreshState(false);
      // Also invalidate the customer home services so customer home reflects
      // the latest services list (Find a service & Home should be in sync).
      ref.invalidate(homeServicesFutureProvider);
    } catch (_) {}

    return true;
  }

  Future<bool> _editServiceMedia(String id, Set<String> files) async {
    final currentFileUris = files.where((path) => path.isUrl).toList();
    final newFiles = files.where((path) => path.isNotUrl).toList();

    final response = await ServicesController.updateMedia(
      id,
      currentFileUris: currentFileUris,
      newFiles: newFiles,
    );

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return false;
    }

    showSnackBar(
      'Service media updated successfully',
      SnackBarType.success,
    );

    try {
      ref.read(vendorHomePageProvider).refreshState(false);
      ref.invalidate(homeServicesFutureProvider);
    } catch (_) {}

    return true;
  }

  Future<void> toggleAvailability(String id) async {
    final isActive = _toggleAvailability(id);
    final response = await ServicesController.updateAvailability(id, isActive);

    if (response.hasError) {
      _toggleAvailability(id);
      showSnackBar(
        'Unable to update availability for this service',
        SnackBarType.error,
      );
      return;
    }

    // After successful availability update, refresh vendor home so the
    // displayed services/metrics are up-to-date.
    try {
      ref.read(vendorHomePageProvider).refreshState(false);
      // Ensure customer home services are refreshed too.
      ref.invalidate(homeServicesFutureProvider);
    } catch (_) {}
  }

  bool _toggleAvailability(String id) {
    final data = state.value!.vendorServices;
    final service = data.singleWhere((e) => e.id == id);
    final index = data.indexOf(service);
    final isActive = !service.isActive;
    data[index] = service.copyWith(isActive: isActive);
    state = AsyncData(state.value!.copyWith(vendorServices: data));
    return isActive;
  }
}
