import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../components/dialog.dart';
import '../../components/spinner.dart';
import '../../constants/asset_path.dart';
import '../../data/network/api_services/dispute.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/router.dart';
import '../../utils/snack_bar.dart';
import '../order_details/regular/customer/provider.dart';

final issueReportPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.isEmpty = true,
    this.hasChanged = false,
    this.type,
    this.description = '',
    this.filePaths = const {},
  });

  final bool isEmpty;
  final bool hasChanged;
  final DisputeType? type;
  final String description;
  final Set<String> filePaths;

  bool get canPop => type == null && description.isEmpty && filePaths.isEmpty;

  _State copyWith({
    bool? isEmpty,
    bool? hasChanged,
    DisputeType? type,
    String? description,
    Set<String>? filePaths,
  }) {
    return _State(
      isEmpty: isEmpty ?? this.isEmpty,
      hasChanged: hasChanged ?? this.hasChanged,
      type: type ?? this.type,
      description: description ?? this.description,
      filePaths: filePaths ?? this.filePaths,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  bool _isPicking = false;
  final _maxMediaLength = 6;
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

  void updateIsEmpty(bool value) => state = state.copyWith(isEmpty: value);

  void updateHasChanged(bool value) =>
      state = state.copyWith(hasChanged: value);

  void updateType(DisputeType type) => state = state.copyWith(type: type);

  Future<void> openFilePicker() async {
    if (_isPicking || !_canPickMoreMedia()) return;

    _isPicking = true;
    final result = await ImagePicker().pickMultiImage();
    _isPicking = false;

    final lst = [...state.filePaths, ...result.map((e) => e.path)];

    if (lst.length > _maxMediaLength) {
      showSnackBar('Can not upload more than $_maxMediaLength media');
    }

    final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));
    state = state.copyWith(filePaths: filePaths.toSet());
  }

  Future<void> takePicture() async {
    if (_isPicking || !_canPickMoreMedia()) return;

    _isPicking = true;
    final result = await ImagePicker().pickImage(source: ImageSource.camera);
    _isPicking = false;

    if (result == null) return;

    final lst = [...state.filePaths, result.path];
    final filePaths = lst.sublist(0, min(_maxMediaLength, lst.length));
    state = state.copyWith(filePaths: filePaths.toSet());
  }

  bool _canPickMoreMedia() {
    if (state.filePaths.length < _maxMediaLength) return true;

    showSnackBar('Can not upload more than $_maxMediaLength media');
    return false;
  }

  void removeImage(String image) {
    state.filePaths.remove(image);
    state = state.copyWith(filePaths: {...state.filePaths});
  }

  void addImages(List<String>? images) {
    state = state.copyWith(filePaths: images?.toSet());
  }

  Future<void> onSubmit(
    BuildContext context,
    GlobalKey<FormState> formKey,
  ) async {
    if (!formKey.currentState!.validate()) return;
    if (state.type == null) return showSnackBar('Please select an issue type');

    if (state.description.isEmpty && state.filePaths.isEmpty) {
      return showSnackBar(
        'Please provide either a description or photo(s) of your issue.',
      );
    }

    showSpinnerDialog(context);

    // Oh praise thy name, of thy Lord our God. Oh praise his name.

    final args =
        ModalRoute.of(context)!.settings.arguments as OrderDetailsRequest;
    _position ??= await _getUserCurrentPosition();
    final response = await OrdersController.reportIssue(
      orderId: args.id,
      isPost: args.isPost,
      type: state.type!.label,
      description: state.description,
      filePaths: state.filePaths.toList(),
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

    pop(context, true);
  }

  void updateDescription(String value) =>
      state = state.copyWith(description: value.trim());
}
