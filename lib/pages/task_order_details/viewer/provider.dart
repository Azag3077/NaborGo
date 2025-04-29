import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/feed.dart';
import '../../../routers/app_routes.dart';
import '../../offer_help/page.dart';

final viewerTaskOrderDetailPageProvider = Provider((_) => _Provider());

class _Provider {
  void onPostOffer(BuildContext context, TaskDetails details) =>
      pushNamed(context, OfferHelpPage.routeName, arguments: details);
}
