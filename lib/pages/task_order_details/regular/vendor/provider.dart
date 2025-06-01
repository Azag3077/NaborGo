// import 'package:flutter/cupertino.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../../components/spinner.dart';
// import '../../../../data/models/feed.dart';
// import '../../../../data/models/offer.dart';
// import '../../../../data/network/api_services/customer_offer.dart';
// import '../../../../data/network/api_services/orders.dart';
// import '../../../../routers/app_routes.dart';
// import '../../../../utils/toast.dart';
// import '../../../help_feed/tabs/my_responses/provider.dart';
// import '../../../offer_help/page.dart';
//
// final vendorPostDetailsPageFutureProvider = FutureProvider.autoDispose
//     .family<PostExtraDetails, (int, FeedResponseStatus)>((ref, args) async {
//   final id = args.$1;
//   final status = args.$2;
//
//   late final bool useAddressEndpoint;
//
//   switch (status) {
//     case FeedResponseStatus.$Available:
//     case FeedResponseStatus.$Pending:
//     case FeedResponseStatus.$Lost:
//       useAddressEndpoint = true;
//     case FeedResponseStatus.$Accepted:
//     case FeedResponseStatus.$Active: // Will never be reached.
//     case FeedResponseStatus.$AwaitingPayment:
//     case FeedResponseStatus.$Completed:
//       useAddressEndpoint = false;
//   }
//
//   return await CustomerOfferController.getPostExtraDetails(
//       id, useAddressEndpoint);
// });
//
// final vendorPostDetailsPageProvider = Provider((ref) => _Provider(ref));
//
// class _Provider {
//   _Provider(this._ref);
//
//   final Ref _ref;
//
//   void onPostOffer(BuildContext context, PostDetails details) =>
//       pushNamed(context, OfferHelpPage.routeName, arguments: details);
//
//   Future<void> markAsComplete(BuildContext context, int postId) async {
//     showSpinnerDialog(context);
//
//     final result = await OrdersController.completePostOrder(postId);
//
//     if (!context.mounted) return;
//
//     pop(context);
//
//     if (result.hasError) return showToast(result.error!.message);
//
//     const status = FeedResponseStatus.$AwaitingPayment;
//     final notifier = _ref.read(myResponseTabProvider.notifier);
//     notifier.updateStatus(postId, status);
//   }
// }
