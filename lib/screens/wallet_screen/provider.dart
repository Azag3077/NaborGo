import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/color_constants.dart';

class _State {
  _State({
    this.selectedTimePeriod,
    this.endDate,
    this.startDate,
  });

  final String? selectedTimePeriod;
  final DateTime? endDate;
  final DateTime? startDate;

  _State copyWith({
    String? selectedTimePeriod,
    DateTime? endDate,
    DateTime? startDate,
  }) {
    return _State(
      selectedTimePeriod: selectedTimePeriod ?? this.selectedTimePeriod,
      endDate: endDate ?? this.endDate,
      startDate: startDate ?? this.startDate,
    );
  }
}

class WalletTransactionHistoryFilterNotifier extends StateNotifier<_State> {
  WalletTransactionHistoryFilterNotifier() : super(_State());
  final selectTimeController = TextEditingController();

  @override
  void dispose() {
    selectTimeController.dispose();
    super.dispose();
  }

  void updatedSelectedTimePeriod(String value) =>
      state = state.copyWith(selectedTimePeriod: value);

  void openDatePickerDialog(BuildContext context) {
    showCustomDateRangePicker(
      context,
      dismissible: true,
      minimumDate: DateTime.now(),
      maximumDate: DateTime.now().add(const Duration(days: 30)),
      endDate: state.endDate,
      startDate: state.startDate,
      backgroundColor: Colors.white,
      primaryColor: epicBlue,
      onApplyClick: (endDate, startDate) =>
          state = state.copyWith(startDate: endDate, endDate: startDate),
      onCancelClick: () {},
    );
  }
}

final walletTransactionHistoryFilterNotifierProvider =
    StateNotifierProvider<WalletTransactionHistoryFilterNotifier, _State>(
        (_) => WalletTransactionHistoryFilterNotifier());
