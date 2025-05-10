import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../data/models/feed.dart';
import '../../../data/models/offer.dart';
import '../../../data/network/api_services/customer_offer.dart';
import '../../../data/network/api_services/feed.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../routers/app_routes.dart';
import '../../help_feed/tabs/my_responses/provider.dart';
import '../../offer_help/page.dart';

final viewerPostDetailsStatus =
    StateProvider.autoDispose<FeedResponseStatus?>((_) => null);

final viewerTaskOrderDetailPageFutureProvider = FutureProvider.autoDispose
    .family<PostExtraDetails, PostDetails>((ref, postDetails) async {
  final taskDetails = ref.read(myResponseTabProvider).valueOrNull;
  final details =
      taskDetails?.data.where((d) => d.id == postDetails.id).firstOrNull;

  bool isAccepted = false;
  int id = postDetails.id;
  if (details != null) {
    isAccepted = details.status.isCompleted || details.status.isAccepted;
    id = details.postId;
  } else {
    // This handles push notification data. Usually, user might try to view the details from a push notification.
    // In this case,this data will not be available in the taskDetails.
    isAccepted =
        postDetails.status.isCompleted || postDetails.status.isAccepted;
  }

  return await CustomerOfferController.getPostExtraDetails(id, isAccepted);
});

final viewerTaskOrderDetailPageProvider = Provider((_) => _Provider());

class _Provider {
  void onPostOffer(BuildContext context, PostDetails details) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: details);

  Future<void> markAsComplete(BuildContext context, int postId) async {
    showSpinnerDialog(context);

    final result = await OrdersController.completePostOrder(postId);

    if (!context.mounted) return;

    pop(context);
  }
}
