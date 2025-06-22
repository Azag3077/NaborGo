import 'package:flutter/cupertino.dart' hide RefreshCallback;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/customer_orders.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/image_viewer/provider.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../../help_feed/tabs/community/provider.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../components/details_layout.dart';
import '../../components/service_and_ref_row.dart';
import '../../providers.dart';
import '../../regular/components/profile_and_contact_row.dart';
import '../../state.dart';
import '../components/base_button.dart';

class AzagPage extends ConsumerWidget {
  const AzagPage(this.pageArgs, {super.key});

  final AzagDart pageArgs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? profileImage;
    String username;
    DateTime createdOn;
    String? distance;
    FeedResponseStatus status;
    String title;
    String? content;
    String? address;
    String? reference;
    double? averageRating;
    Dispute? dispute;
    List<String>? imageUrls;
    num? price;
    DateTime? acceptedDate;
    VoidCallback? onPostOffer;
    VoidCallback? onMarkAsComplete;
    RefreshCallback onRefresh;

    // late final VendorPostOrderDetails orderDetails;
    // late final OrderDetails item;

    switch (pageArgs.routedFrom) {
      case OrderDetailsRoutedFrom.community:
        final data = ref.read(communityTabProvider).value!.data;
        final item = data.singleWhere((e) => e.id == pageArgs.postId);
        title = item.title;
        content = item.content;
        username = item.customerName;
        profileImage = item.customerPhotoFileUri;
        distance = item.distanceAwayInMetres
            .toString(); // FIXME:: Should be formatted instead
        createdOn = item.createdOn;
        imageUrls = item.fileUris;
        status = item.status;

      case OrderDetailsRoutedFrom.myOrMyPostResponse:
        final data = ref.read(myResponseTabProvider).value!.data;
        final item = data.singleWhere((e) => e.postId == pageArgs.postId);
        username = item.posterName;
        profileImage = item.posterPhotoFileUri;
        title = item.postTitle;
        content = item.postContent;
        createdOn = item.postCreatedOn;
        price = item.price;
        status = item.status;

      case OrderDetailsRoutedFrom.myOrders:
        final tab = pageArgs.orderTab;
        final data = ref.read(customerOrdersPageProvider(tab)).value!.data;
        final item = data.singleWhere((e) => e.postId == pageArgs.postId);
        username = item.otherPartyName;
        profileImage = item.otherPartyPhotoFileUri;
        price = item.price;
        title = item.serviceAction;
        createdOn = item.createdOn;
        status = FeedResponseStatus.parse(item.status.label);
        item.extraDetails;

      case OrderDetailsRoutedFrom.notification:
      case OrderDetailsRoutedFrom.id:
        return const Center(child: Text('Un Implemented'));
    }

    switch (status) {
      case FeedResponseStatus.$Available:
      case FeedResponseStatus.$Pending:
      case FeedResponseStatus.$Lost:
        // // final result = await CustomerOfferController.getPostOffers(id);
        //
        // final result =
        //     await CustomerOfferController.getPostExtraDetailsOld(id, true);
        // return orderDetails.copyWith(
        //   customerAddress: result.customerAddress,
        // );

        final provider = postAddressAndFilesFutureProvider;
        final asyncValue = ref.watch(provider(pageArgs.postId));
        address = asyncValue.valueOrNull?.customerAddress;
        imageUrls = asyncValue.valueOrNull?.fileUris;
        onRefresh = () => ref.refresh(provider(pageArgs.postId).future);

      case FeedResponseStatus.$Accepted:
      case FeedResponseStatus.$Active:
      case FeedResponseStatus.$AwaitingPayment:
      case FeedResponseStatus.$Completed:
        final provider = acceptedPostDetailsFutureProvider;
        final asyncValue = ref.watch(provider(pageArgs.postId));
        final details = asyncValue.valueOrNull;
        address = details?.customerAddress;
        imageUrls = details?.fileUris;
        username = details?.customerName ?? username;
        profileImage = details?.customerPhotoFileUri ?? profileImage;
        averageRating = details?.customerAverageRating;
        address = details?.customerAddress;
        createdOn = details?.createdOn ?? createdOn;
        acceptedDate = details?.acceptedDate;
        // completedDate = details?.completedDate;
        status = details?.status ?? status;
        reference = details?.reference;
        price = details?.price;
        // distanceAwayInMetres = details?.distanceAwayInMetres;
        dispute = details?.dispute;
        imageUrls = details?.fileUris;

        onRefresh = () => ref.refresh(provider(pageArgs.postId).future);
      // if (pageArgs.routedFrom == VendorPostOrderDetailsRouteFrom.order) {
      //   final result =
      //       await CustomerOfferController.getPostMinimalDetails(id);
      //   return orderDetails.copyWith(
      //     fileUris: result.fileUris,
      //     customerAddress: result.customerAddress,
      //     extraDetails: VendorPostOrderExtraDetails(
      //       id: result.id,
      //       customerName: item.otherPartyName,
      //       customerPhotoFileUri: item.otherPartyPhotoFileUri,
      //       customerAverageRating: result.vendorAverageRating,
      //       customerAddress: result.customerAddress,
      //       createdOn: item.createdOn,
      //       acceptedDate: result.acceptedDate,
      //       // completedDate: result.completedDate,
      //       status: item.status,
      //       price: item.price,
      //       // hasReviewed: result.hasReviewed,
      //       dispute: result.dispute,
      //       // statusDateChanged: item.statusDateChanged,
      //       reference: result.reference,
      //       fileUris: [],
      //     ),
      //   );
      // } else {
      //   final result =
      //       await CustomerOfferController.getVendorPostExtraDetails(id);
      //   return orderDetails.copyWith(
      //     customerAddress: result.customerAddress,
      //     extraDetails: result,
      //   );
      // }
    }

    // MainDetailsPage(
    //   profileImage: '',
    //   username: 'Azag Dart',
    //   createdOn: DateTime.now(),
    //   distance: '1.2',
    //   status: FeedResponseStatus.$Accepted,
    //   title: 'title',
    //   content: 'content',
    //   address: 'address',
    //   averageRating: 2.3,
    //   dispute: null,
    //   imageUrls: const [],
    //   price: 23,
    //   acceptedDate: DateTime.now(),
    //   onRefresh: () async {},
    //   onPostOffer: () {},
    //   onMarkAsComplete: () {},
    //   reference: 'azag',
    // );
    return MainDetailsPage(
      profileImage: profileImage,
      username: username,
      createdOn: createdOn,
      distance: distance,
      status: status,
      title: title,
      content: content,
      // address: address,
      // averageRating: averageRating,
      // dispute: dispute,
      imageUrls: imageUrls,
      price: price,
      // acceptedDate: acceptedDate,
      onRefresh: onRefresh,
      onPostOffer: () {},
      // onPostOffer,
      onMarkAsComplete: () {},
      // onMarkAsComplete,
      reference: reference?.split('-').first,
    );
  }
}

class MainDetailsPage extends ConsumerWidget {
  const MainDetailsPage({
    super.key,
    required this.profileImage,
    required this.username,
    required this.createdOn,
    required this.distance,
    required this.status,
    required this.title,
    required this.content,
    this.address,
    this.reference,
    this.averageRating,
    this.dispute,
    required this.imageUrls,
    required this.price,
    this.acceptedDate,
    required this.onRefresh,
    required this.onPostOffer,
    required this.onMarkAsComplete,
  });

  final String? profileImage;
  final String username;
  final DateTime createdOn;
  final String? distance; // Not in response
  final FeedResponseStatus status;
  final String title;
  final String? content; // Not in order
  final String? address; // Not in community, response and order
  final String? reference; // Not in community, response and order
  final double? averageRating; // Not in community, response and order
  final Dispute? dispute; // Not in community, response and order
  final List<String>? imageUrls; // Not in response and order
  final num? price; // Not in community, response and order
  final DateTime? acceptedDate; // Not in community and response and order
  final VoidCallback? onPostOffer; // Not in community and response and order
  final VoidCallback?
      onMarkAsComplete; // Not in community and response and order
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Column(
        children: <Widget>[
          CustomAnimatedSwitcher(
            value: false,
            child: LinearProgressIndicator(
              color: epicBlue,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              minHeight: 2.0.h,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 48.0.h),
                children: <Widget>[
                  /// Poster Profile, Post Description, DateTime and Address
                  if (!status.isAvailable && !status.isPending)
                    ServiceAndRefRow(
                      service: 'Post request',
                      reference: reference,
                    ),

                  Divider(height: 14.0.h),

                  /// 📋 Profile & Contact Row
                  ProfileAndContactRow(
                    userType: 'Helping Neighbor',
                    imageUrl: profileImage,
                    username: username,
                    averageRating: averageRating,
                    // showStatus: !orderDetailsAsyncValue.isLoading,
                    showStatus: true,
                    // status: status,
                    status: RegularOrderStatus.parse(status.label),
                    // statusDateChanged:
                    //     extraDetails.statusDateChanged!,
                    statusDateChanged: createdOn,
                    showContactIcons: dispute == null,
                    onChatUser: () =>
                        // notifier.onChatUser(context),
                        {},
                    onCallUser: () =>
                        // notifier.onCallUser(context),
                        {},
                  ),
                  8.0.verticalSpace,
                  Divider(height: 18.0.h),

                  /// 📋 Request Details
                  PostDetailLayout(
                    username: 'customerName',
                    title: title,
                    content: content,
                    address: address,
                    createdOn: createdOn,
                    fileUris: imageUrls ?? [],
                    // isLoading: asyncValue.isLoading,
                    isLoading: false,
                    isCustomer: false,
                    status: status,
                    // onEdit: (orderDetails.status.isPending ||
                    //         orderDetails.status.isAvailable)
                    //     ? () => notifier.onEdit(context)
                    //     : null,
                  ),

                  ///
                  if (!status.isPending) ...[
                    8.0.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Total cost',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16.0.sp,
                            color: const Color(0xFF222222),
                          ),
                        ),
                        Text(
                          price!.toPrice(),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16.0.sp,
                            color: const Color(0xFF222222),
                          ),
                        ),
                      ],
                    ),
                    8.0.verticalSpace,
                    const Divider(),
                    32.0.verticalSpace,
                    if (status.isActive)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.0.w,
                          vertical: 8.0.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0.r),
                          color: tileColor,
                        ),
                        child: Row(
                          spacing: 4.0.w,
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              CupertinoIcons.check_mark_circled_solid,
                              color: epicBlue,
                              size: 18.0,
                            ),
                            Flexible(
                              child: Text(
                                '$username is currently helping you',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                  fontSize: 13.0.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  48.0.verticalSpace,
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ActionButton(
        isCustomer: false,
        status: status,
        onPostOffer: onPostOffer,
        onMarkAsComplete: onMarkAsComplete,
      ),
    );
  }
}
