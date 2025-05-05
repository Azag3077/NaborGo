import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/feed.dart';
import '../../../data/models/offer.dart';
import '../../../data/network/api_services/customer_offer.dart';
import '../../../routers/app_routes.dart';
import '../../help_feed/tabs/my_responses/provider.dart';
import '../../offer_help/page.dart';

final viewerTaskOrderDetailPageFutureProvider =
    FutureProvider.autoDispose.family<PostExtraDetails, int>((ref, id) async {
  final taskDetails = ref.read(myResponseTabProvider).valueOrNull;
  final details = taskDetails?.data.where((d) => d.id == id).firstOrNull;

  bool isAccepted = false;

  if (details != null) {
    isAccepted = details.status.isCompleted || details.status.isAccepted;
    if (isAccepted) id = details.postId;
  }

  return await CustomerOfferController.getPostExtraDetails(id, isAccepted);
});

final viewerTaskOrderDetailPageProvider = Provider((_) => _Provider());

class _Provider {
  void onPostOffer(BuildContext context, PostDetails details) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: details);
}
