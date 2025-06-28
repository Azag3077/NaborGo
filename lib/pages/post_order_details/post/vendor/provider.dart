import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/navigation_bar_screen/provider.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/my_responses/provider.dart';
import '../../providers.dart';

final vendorPostOrderDetailsStateProvider =
    NotifierProviderFamily<_Notifier, _State, int>(_Notifier.new);

class _State {
  const _State({
    this.isLoadingSilently = false,
    this.imageGridIsExpanded = true,
  });

  final bool isLoadingSilently;
  final bool imageGridIsExpanded;

  _State copyWith({
    bool? isLoadingSilently,
    bool? imageGridIsExpanded,
  }) {
    return _State(
      isLoadingSilently: isLoadingSilently ?? this.isLoadingSilently,
      imageGridIsExpanded: imageGridIsExpanded ?? this.imageGridIsExpanded,
    );
  }
}

class _Notifier extends PostOrderDetailsBaseFamilyNotifier<_State, int> {
  @override
  _State build(int arg) {
    ref.onResume(_onResume);
    return const _State();
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      state = state.copyWith(isLoadingSilently: true);
      await Future.delayed(const Duration(seconds: 1)); // FIXME::
      state = state.copyWith(isLoadingSilently: false);
    });
  }

  void toggleImageGridExpansion() =>
      state = state.copyWith(imageGridIsExpanded: !state.imageGridIsExpanded);

  void onPostOffer(BuildContext context) => ref
      .read(navigationScreenProvider.notifier)
      .showOfferBottomSheet(context, arg);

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
