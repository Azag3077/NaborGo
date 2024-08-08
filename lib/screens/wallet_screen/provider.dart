import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State({
    this.selectedTimePeriod,
    this.startDate,
    this.endDate,
    this.startDateErrorText = '',
    this.endDateErrorText = '',
  });

  final String? selectedTimePeriod;
  final DateTime? endDate;
  final DateTime? startDate;
  final String startDateErrorText;
  final String endDateErrorText;

  _State copyWith({
    String? selectedTimePeriod,
    DateTime? endDate,
    DateTime? startDate,
    String? startDateErrorText,
    String? endDateErrorText,
  }) {
    return _State(
      selectedTimePeriod: selectedTimePeriod ?? this.selectedTimePeriod,
      endDate: endDate ?? this.endDate,
      startDate: startDate ?? this.startDate,
      startDateErrorText: startDateErrorText ?? this.startDateErrorText,
      endDateErrorText: endDateErrorText ?? this.endDateErrorText,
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

  Future<void> openDatePickerDialog(
    BuildContext context,
    bool isStartDate,
  ) async {
    final dateTime = await showDatePicker(
      context: context,
      firstDate: DateTime.utc(1990),
      lastDate: DateTime.now(),
      currentDate: isStartDate ? state.endDate : state.startDate,
      initialDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (dateTime != null) {
      String errorText = '';
      if (isStartDate) {
        state = state.copyWith(startDate: dateTime);

        if (state.endDate != null) {
          if (dateTime.difference(state.endDate!).inDays > 0) {
            errorText = 'Start date cannot ahead of end date.';
          } else if (dateTime.difference(state.endDate!).inDays == 0) {
            errorText = 'Start date cannot be the same as end date.';
          }
        }
        state = state.copyWith(startDateErrorText: errorText);
      } else {
        state = state.copyWith(endDate: dateTime);

        if (state.startDate != null) {
          if (dateTime.difference(state.startDate!).inDays < 0) {
            errorText = 'End date cannot be before start date.';
          } else if (dateTime.difference(state.startDate!).inDays == 0) {
            errorText = 'End date cannot be the same as start date';
          }
        }
      }

      if (errorText.isNotEmpty) {
        HapticFeedback.heavyImpact();
      }
      state = state.copyWith(endDateErrorText: errorText);
    }
  }
}

final walletTransactionHistoryFilterNotifierProvider =
    StateNotifierProvider<WalletTransactionHistoryFilterNotifier, _State>(
        (_) => WalletTransactionHistoryFilterNotifier());
