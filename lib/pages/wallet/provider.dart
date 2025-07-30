import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/spinner.dart';
import '../../data/models/wallet.dart';
import '../../data/network/api_services/wallets.dart';
import '../../routers/router.dart';
import '../../utils/toast.dart';
import '../send_to_bank/page.dart';

final walletPageProvider =
    AsyncNotifierProvider<_Notifier, Wallet>(_Notifier.new);

class _Notifier extends AsyncNotifier<Wallet> {
  @override
  Future<Wallet> build() async => await WalletsService.getWallets();

  Future<void> onTransfer(BuildContext context, bool toWallet) async {
    pushNamed(context, SenMoneyPage.routeName);
    return;
    showSpinnerDialog(context);
    final response = await WalletsService.transfer('orderId', toWallet);
    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);
  }

  void onTnx(BuildContext context, TransactionItem txn) {}
}
