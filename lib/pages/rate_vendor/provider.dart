import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/network/api_services/services.dart';
import '../../routers/router.dart';
import '../../utils/snack_bar.dart';

final rateVendorPageProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<int> {
  String _text = '';

  @override
  int build() => 0;

  void updateState(int value) => state = value;

  void onReviewChanged(String text) => _text = text;

  Future<void> onDone(
      BuildContext context, GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;

    final arg = ModalRoute.of(context)!.settings.arguments;
    final (id, isRegularOrder) = arg as (String, bool);

    showSpinnerDialog(context);
    final result = await ServicesController.reviewVendor(
      id: id,
      comment: _text,
      rating: state,
      isRegularOrder: isRegularOrder,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    pop(context, true);
  }
}
