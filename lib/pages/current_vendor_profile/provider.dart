import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/vendor_service.dart';
import '../../../data/network/api_services/services.dart';
import '../../../utils/snack_bar.dart';
import '../../providers/base.dart';
import '../../routers/app_routes.dart';
import '../account/page.dart';
import 'components/dialog.dart';

final currentVendorProfilePageProvider =
    AsyncNotifierProvider<_Notifier, VendorUser>(_Notifier.new);

class _Notifier extends BaseAsyncNotifier<VendorUser> {
  @override
  FutureOr<VendorUser> buildState() async =>
      await ServicesController.getVendorUser();

  void onAccount(BuildContext context) =>
      pushNamed(context, AccountScreen.routeName);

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
    }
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
