import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/network/api_services/user.dart';
import '../../routers/router.dart';
import '../../utils/snack_bar.dart';

final contactSupportPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.subject = '',
    this.message = '',
    this.contact = '',
  });

  final bool isEmpty;
  final bool hasChanged;
  final String subject;
  final String message;
  final String contact;

  bool get canPop => subject.isEmpty && message.isEmpty && contact.isEmpty;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    String? subject,
    String? message,
    String? contact,
  }) {
    return _State(
      isEmpty: isEmpty ?? this.isEmpty,
      hasChanged: hasChanged ?? this.hasChanged,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      contact: contact ?? this.contact,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Position? _position;

  @override
  _State build() {
    _getUserCurrentPosition();
    return const _State();
  }

  Future<Position> _getUserCurrentPosition() async =>
      _position = await Geolocator.getCurrentPosition();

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
          icon: ImageAssetNames.trashCan,
          title: 'Discard',
          subtitle:
              'Are you sure you want to discard your report? Changes made will be lost.',
          isError: true,
          pryBtnText: 'Yes, discard',
        );
      },
    );

    if (context.mounted && canPop == true) pop(context);
  }

  void updateSubject(String value) =>
      state = state.copyWith(subject: value.trim());

  void updateContact(String value) =>
      state = state.copyWith(contact: value.trim());

  void updateMessage(String value) =>
      state = state.copyWith(message: value.trim());

  Future<void> onSubmit(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;

    showSpinnerDialog(context);

    _position ??= await _getUserCurrentPosition();
    final response = await UserApiService.contactSupport(
      subject: state.subject,
      message: state.message,
      contact: state.contact,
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

    pop(context);
    showSnackBar(
      'Message sent successfully',
      SnackBarType.success,
    );
  }
}
