import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../core/extensions/num.dart';
import '../../data/network/api_services/wallets.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';
import 'components/dialog.dart';

final senMoneyPageProvider = NotifierProvider<_Notifier, num>(_Notifier.new);

class _Notifier extends Notifier<num> {
  @override
  num build() => 0;

  void setAmount(num value) => state = value;

  void onTextFieldChanged(num value) => state = value;

  String? validateAmount(num value, num availBalance) {
    if (value < 1000) {
      return 'Please enter a value greater than 1000';
    }

    if (value > availBalance) {
      return 'Please enter a value lesser than '
          'the available balance ($availBalance)';
    }

    return null;
  }

  void onChipPressed(TextEditingController controller, num value) {
    controller.text = value.toPrice(dp: 2);
    setAmount(value);
  }

  Future<void> onSetAmount(
    BuildContext context,
    GlobalKey<FormState> fieldKey,
  ) async {
    if (!fieldKey.currentState!.validate()) {
      return HapticFeedback.vibrate().ignore();
    }

    final didSend = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => WithdrawalConfirmationSheet(amount: state, fee: 0),
    );

    if (context.mounted && didSend == true) _sendAmount(context);
  }

  Future<void> _sendAmount(BuildContext context) async {
    showDialog(context: context, builder: (_) => const Azag());

    final response = await WalletsService.withdraw(state);
    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);


  }
}

class Azag extends StatelessWidget {
  const Azag({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      child: AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(Work4MeAssetsPath.bank),
            Text(
              'Processing...',
              style: TextStyle(
                fontSize: 24.0.spMin,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0E0E0E),
              ),
            ),
            Text(
              'Just hold on a second, we are processing your payment.',
              style: TextStyle(
                fontSize: 16.0.spMin,
                color: const Color(0xFF504D52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
