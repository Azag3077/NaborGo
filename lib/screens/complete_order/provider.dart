import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../core/extensions/num.dart';
import '../../data/network/api_services/orders.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';

class CompleteOrderNotifier extends StateNotifier<String> {
  CompleteOrderNotifier(this.ref) : super('N ---') {
    _initState();
  }

  final StateNotifierProviderRef ref;

  final serviceFeeController = TextEditingController();
  final materialController = TextEditingController();

  @override
  void dispose() {
    serviceFeeController.dispose();
    materialController.dispose();
    super.dispose();
  }

  void _initState() {
    serviceFeeController.addListener(_controllerListener);
    materialController.addListener(_controllerListener);
  }

  void _controllerListener() {
    final value1 = serviceFeeController.text.trim();
    final value2 = materialController.text.trim();

    if (value1.isEmpty && value2.isEmpty) {
      state = 'N ---';
      return;
    }

    final num1 = num.tryParse(value1.replaceAll(',', '')) ?? 0;
    final num2 = num.tryParse(value2.replaceAll(',', '')) ?? 0;

    state = (num1 + num2).toPrice(dp: 2);
  }

  Future<void> onConfirmPrice(BuildContext context) async {
    showSpinnerDialog(context, canPop: false);

    final orderId = ModalRoute.of(context)!.settings.arguments as String;
    final response = await OrdersController.acceptOrder(orderId);

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    if (response.hasData) {
      showToast('Order successfully accepted');

      /// Remove the accepted order from the list instead of refreshing.
      // ref
      //     .read(vendorOrdersFutureNotifierProvider)
      //     .removeOrderAndUpdateState(orderId);
    }
  }
}

final completeOrderNotifierProvider =
    StateNotifierProvider.autoDispose<CompleteOrderNotifier, String>(
        (ref) => CompleteOrderNotifier(ref));
