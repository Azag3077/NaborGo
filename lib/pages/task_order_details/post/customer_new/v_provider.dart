import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../../offer_help/page.dart';
import '../../providers.dart';
import 'provider.dart';

final vendorPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, bool, int>(_Notifier.new);

class _Notifier extends BaseFamilyNotifier<bool, int> {
  @override
  bool build(int arg) {
    ref.onResume(_onResume);
    return false;
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      state = true;
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = false;
    });
  }

  void onPostOffer(BuildContext context) =>
      pushNamed(context, OfferHelpPage.routeName,
          arguments: getPostDetailsFromCommunity);

  Future<void> onMarkAsComplete(BuildContext context) async {
    showSpinnerDialog(context);

    final result = await OrdersController.completePostOrder(arg);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    const status = RegularOrderStatus.$AwaitingPayment;
    final notifier = ref.read(myResponseTabProvider.notifier);
    notifier.updateStatus(arg, status);
  }
}
