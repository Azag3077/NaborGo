import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../../../data/network/api_services/customer_offer.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/toast.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../../offer_help/page.dart';

final vendorPostDetailsPageFutureProvider = FutureProvider.autoDispose
    .family<PostExtraDetailsOld, (int, RegularOrderStatus)>((ref, args) async {
  final id = args.$1;
  final status = args.$2;

  late final bool useAddressEndpoint;

  switch (status) {
    case RegularOrderStatus.$Available:
    case RegularOrderStatus.$Pending:
    case RegularOrderStatus.$Lost:
      useAddressEndpoint = true;
    case RegularOrderStatus.$Accepted:
    case RegularOrderStatus.$Active: // Will never be reached.
    case RegularOrderStatus.$AwaitingPayment:
    case RegularOrderStatus.$Completed:
      useAddressEndpoint = false;

    default:
      print('UNIMPLEMENTED 9');
      throw Exception();
  }

  return await CustomerOfferController.getPostExtraDetailsOld(
      id, useAddressEndpoint);
});

final vendorPostDetailsPageProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  void onPostOffer(BuildContext context, PostDetails details) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: details);

  Future<void> markAsComplete(BuildContext context, int postId) async {
    showSpinnerDialog(context);

    final result = await OrdersController.completePostOrder(postId);

    if (!context.mounted) return;

    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    const status = RegularOrderStatus.$AwaitingPayment;
    final notifier = _ref.read(myResponseTabProvider.notifier);
    notifier.updateStatus(postId, status);
  }
}
