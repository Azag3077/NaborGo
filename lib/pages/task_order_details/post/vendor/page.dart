import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/error_widget.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/chat/components/profile_image.dart';
import '../../../../screens/image_viewer/provider.dart';

// import '../../../help_feed/tabs/community/provider.dart';
// import '../../../help_feed/tabs/community/shared_post_provider.dart';
import '../../../help_feed/tabs/my_responses/provider.dart';
import '../../components/details_layout.dart';
import '../../regular/components/profile_and_contact_row.dart';
import '../../state.dart';
import '../components/base_button.dart';
import 'provider.dart';

final _isInitializedStateProvider =
    StateProvider.family<bool, int>((_, __) => false);

class VendorPostOrderDetailsPage extends ConsumerStatefulWidget {
  const VendorPostOrderDetailsPage(this.pageArgs, {super.key});

  static const routeName = 'vendor-post-order-details';
  final PostOrderDetailsPageArgs pageArgs;

  @override
  ConsumerState<VendorPostOrderDetailsPage> createState() =>
      _VendorPostOrderDetailsPageState();
}

class _VendorPostOrderDetailsPageState
    extends ConsumerState<VendorPostOrderDetailsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = widget.pageArgs;
      ref.read(postOrderDetailsPageArgsStateProvider.notifier).state = args;
      ref.read(_isInitializedStateProvider(args.postId).notifier).state = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized =
        ref.watch(_isInitializedStateProvider(widget.pageArgs.postId));

    if (!isInitialized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(
          child: CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        ),
      );
    }
    return const _Page();
  }
}

class _Page extends ConsumerWidget {
  const _Page();

  Widget _buildTitleText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16.0.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLoadingSpinner(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: epicBlue,
        strokeCap: StrokeCap.round,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageArgs = ref.watch(postOrderDetailsPageArgsStateProvider)!;
    final id = pageArgs.postId;
    final asyncValue = ref.watch(vendorPostOrderDetailsFutureProvider(id));
    final notifier =
        ref.read(vendorPostOrderDetailsFutureProvider(id).notifier);

    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider(id));

    return Material(
      child: asyncValue.when(
        loading: () => _buildLoadingSpinner(context),
        error: (error, stackTrace) {
          if (asyncValue.isLoading) {
            return _buildLoadingSpinner(context);
          }

          return Padding(
            padding: EdgeInsets.only(top: 120.0.h),
            child: FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.invalidate(vendorPostOrderDetailsFutureProvider),
            ),
          );
        },
        data: (orderDetails) {
          final extraDetails = orderDetails.extraDetails;

          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: Column(
              children: <Widget>[
                CustomAnimatedSwitcher(
                  value: isSilentlyReloading,
                  child: LinearProgressIndicator(
                    color: epicBlue,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    minHeight: 2.0.h,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    child: RefreshIndicator(
                      onRefresh: () => ref.refresh(
                          vendorPostOrderDetailsFutureProvider(id).future),
                      child: CustomScrollView(
                        slivers: <Widget>[
                          /// Poster Profile, Post Description, DateTime and Address
                          SliverList(
                            delegate: SliverChildListDelegate(
                              <Widget>[
                                if (!orderDetails.status.isAvailable &&
                                    !orderDetails.status.isPending)
                                  Row(
                                    spacing: 6.0.w,
                                    children: <Widget>[
                                      Text(
                                        'Service:',
                                        style: TextStyle(
                                          color: Colors.blueGrey.shade600,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.0.sp,
                                        ),
                                      ),
                                      Text(
                                        'Post request',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.0.sp,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'Order ID:',
                                        style: TextStyle(
                                          color: Colors.blueGrey.shade600,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.0.sp,
                                        ),
                                      ),
                                      Text(
                                        extraDetails!.reference
                                            .split('-')
                                            .first,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.0.sp,
                                        ),
                                      ),
                                    ],
                                  ),

                                Divider(height: 14.0.h),

                                /// 📋 Profile & Contact Row
                                if (extraDetails != null)
                                  ProfileAndContactRow(
                                    userType: 'Helping Neighbor',
                                    imageUrl: extraDetails.vendorPhotoFileUri,
                                    username: extraDetails.vendorName,
                                    averageRating:
                                        extraDetails.vendorAverageRating,
                                    // showStatus: !orderDetailsAsyncValue.isLoading,
                                    showStatus: true,
                                    status: extraDetails.status,
                                    statusDateChanged:
                                        extraDetails.statusDateChanged!,
                                    showContactIcons:
                                        extraDetails.dispute == null,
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
                                  title: orderDetails.title,
                                  content: orderDetails.content,
                                  // address: address,
                                  address: 'address',
                                  createdOn: orderDetails.createdOn,
                                  fileUris: orderDetails.fileUris,
                                  isLoading: asyncValue.isLoading,
                                  isCustomer: true,
                                  status: orderDetails.status,
                                  // onEdit: (orderDetails.status.isPending ||
                                  //         orderDetails.status.isAvailable)
                                  //     ? () => notifier.onEdit(context)
                                  //     : null,
                                ),
                              ],
                            ),
                          ),

                          ///
                          if (asyncValue.hasValue &&
                              orderDetails.status.isPending)
                            Text('s')
                          else if (asyncValue.hasValue && extraDetails != null)
                            SliverToBoxAdapter(
                              child: Column(
                                children: <Widget>[
                                  8.0.verticalSpace,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                        extraDetails.price!.toPrice(),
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
                                  if (orderDetails.status.isActive)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.0.w,
                                        vertical: 8.0.h,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(12.0.r),
                                        color: tileColor,
                                      ),
                                      child: Row(
                                        spacing: 4.0.w,
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          Icon(
                                            CupertinoIcons
                                                .check_mark_circled_solid,
                                            color: epicBlue,
                                            size: 18.0,
                                          ),
                                          Flexible(
                                            child: Text(
                                              '${extraDetails.vendorName} is currently helping you',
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
                              ),
                            ),
                          SliverToBoxAdapter(child: 48.0.verticalSpace),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: ActionButton(
              isCustomer: true,
              orderDetails: orderDetails,
              // onMakePayment: () => notifier.onMakePayment(context),
              // onReviewOrder: () => notifier.onReviewOrder(
              //     context, orderDetails.extraDetails!.id),
            ),
          );
        },
      ),
    );

    return Scaffold();
    // final details = ModalRoute.of(context)!.settings.arguments as dynamic;
    // late final (int, FeedResponseStatus) args;
    //
    // late final String? customerPhotoFileUri;
    // late final String customerName;
    // String? distance;
    // late final String title;
    // late final String? content;
    // late final DateTime createdOn;
    // late final List<String>? fileUris;
    // late final FeedResponseStatus status;
    //
    // PostDetails? postDetails;
    //
    // /// Offer has not been sent for this post
    // /// therefore the post was clicked from the "Community tab"
    //
    // if (details is PostDetails) {
    //   /// Extracting the needed details for this page
    //   /// from the [communityTabProvider].
    //   final allPostDetails = ref.watch(communityTabProvider).valueOrNull?.data;
    //   postDetails =
    //       allPostDetails?.where((d) => d.id == details.id).firstOrNull ??
    //           details;
    //
    //   customerPhotoFileUri = postDetails.customerPhotoFileUri;
    //   customerName = postDetails.customerName;
    //   distance = postDetails.distanceAwayInMetres?.formatDistance();
    //   title = postDetails.title;
    //   content = postDetails.content;
    //   createdOn = postDetails.createdOn;
    //   fileUris = postDetails.fileUris;
    //   status = postDetails.status;
    //   args = (postDetails.id, status);
    // } else if (details is int) {
    //   final postAsync = ref.watch(postByIdProvider(details));
    //
    //   if (postAsync.isLoading) {
    //     return const Scaffold(body: Center(child: CircularProgressIndicator()));
    //   }
    //   if (postAsync.hasError) {
    //     return Scaffold(
    //       body: FutureErrorWidget(
    //         error: postAsync.error!,
    //         stackTrace: postAsync.stackTrace!,
    //         actionCallback: () => ref.refresh(postByIdProvider(details).future),
    //       ),
    //     );
    //   }
    //   final post = postAsync.value!;
    //   customerPhotoFileUri = post.customerPhotoFileUri;
    //   customerName = post.customerName;
    //   distance = post.distanceAwayInMetres?.formatDistance();
    //   title = post.title;
    //   content = post.content;
    //   createdOn = post.createdOn;
    //   fileUris = post.fileUris;
    //   status = post.status;
    //   args = (post.id, status);
    // }
    //
    // /// Offer has not been sent for this post
    // /// therefore the post was clicked from the "Community tab"
    // else {
    //   /// Extracting the needed details for this page
    //   /// from the [communityTabProvider].
    //   details as FeedResponse;
    //   final allPostDetails = ref.watch(myResponseTabProvider).valueOrNull?.data;
    //   final postDetails =
    //       allPostDetails?.where((d) => d.id == details.id).firstOrNull ??
    //           details;
    //
    //   customerPhotoFileUri = postDetails.photoFileUri;
    //   // distance = postDetails.distanceAwayInMetres?.formatDistance();
    //   customerName = postDetails.posterName;
    //   title = postDetails.postTitle;
    //   content = postDetails.postContent;
    //   createdOn = postDetails.postCreatedOn;
    //   // createdOn = DateTime.parse('2025-04-22T12:35:36.8761158Z').toUtc();
    //   // print(createdOn);
    //   status = postDetails.status;
    //   args = (postDetails.postId, status);
    // }

    // final notifier = ref.read(vendorPostDetailsPageProvider);
    // final asyncValue = ref.watch(vendorPostDetailsPageFutureProvider(args));
    //
    // final extraDetails = asyncValue.valueOrNull?.details;
    // final address = asyncValue.valueOrNull?.customerAddress;
    //
    // if (details is FeedResponse) fileUris = asyncValue.valueOrNull?.fileUris;
    //
    // return Scaffold(
    //   appBar: AppBar(title: const Text('Task Details')),
    //   body: RefreshIndicator(
    //     onRefresh: () =>
    //         ref.refresh(vendorPostDetailsPageFutureProvider(args).future),
    //     child: ListView(
    //       padding: EdgeInsets.symmetric(
    //         horizontal: 16.0.w,
    //         vertical: 16.0.h,
    //       ),
    //       children: <Widget>[
    //         _buildTitleText('Poster Details'),
    //
    //         Container(
    //           padding: EdgeInsets.all(12.0.sp),
    //           decoration: BoxDecoration(
    //             color: tileColor,
    //             borderRadius: BorderRadius.circular(16.0.r),
    //           ),
    //           child: Row(
    //             spacing: 8.0.w,
    //             children: <Widget>[
    //               ProfileImage(
    //                 imageUrl: customerPhotoFileUri,
    //                 dimension: 56.0.w,
    //               ),
    //               Expanded(
    //                 child: Column(
    //                   crossAxisAlignment: CrossAxisAlignment.start,
    //                   children: <Widget>[
    //                     Text(
    //                       customerName,
    //                       style: TextStyle(
    //                         fontSize: 18.0.sp,
    //                         fontWeight: FontWeight.w500,
    //                         color: const Color(0xFF0E0E0E),
    //                       ),
    //                     ),
    //                     Text(
    //                       'Posted: '
    //                       '${createdOn.timeAgo1()}'
    //                       '${distance != null ? ' | $distance' : ''}',
    //                       style: TextStyle(
    //                         fontSize: 12.0.sp,
    //                         fontWeight: FontWeight.w400,
    //                         color: const Color(0xFF848484),
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //               Container(
    //                 margin: EdgeInsets.only(bottom: 4.0.h, right: 4.0.w),
    //                 padding: EdgeInsets.symmetric(
    //                   horizontal: 8.0.w,
    //                   vertical: 2.0.h,
    //                 ),
    //                 decoration: BoxDecoration(
    //                   color: status.bgColor,
    //                   borderRadius: BorderRadius.circular(5.0.r),
    //                 ),
    //                 child: Text(
    //                   status.label,
    //                   style: TextStyle(
    //                     fontWeight: FontWeight.w500,
    //                     color: status.fgColor,
    //                     fontSize: 12.0.sp,
    //                   ),
    //                 ),
    //               ),
    //             ],
    //           ),
    //         ),
    //         16.0.verticalSpace,
    //
    //         /// 📋 Request Details
    //         PostDetailLayout(
    //           username: customerName,
    //           title: title,
    //           content: content,
    //           address: address,
    //           createdOn: createdOn,
    //           fileUris: fileUris ?? [],
    //           isLoading: asyncValue.isLoading,
    //           isCustomer: false,
    //           status: status,
    //         ),
    //
    //         /// ✅ Status (If accepted)
    //         CustomAnimatedSwitcher(
    //           value: extraDetails != null,
    //           child: extraDetails == null
    //               ? const SizedBox.shrink()
    //               : Column(
    //                   children: <Widget>[
    //                     8.0.verticalSpace,
    //                     Row(
    //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                       children: <Widget>[
    //                         Text(
    //                           'Total cost',
    //                           style: TextStyle(
    //                             fontWeight: FontWeight.w500,
    //                             fontSize: 16.0.sp,
    //                             color: const Color(0xFF222222),
    //                           ),
    //                         ),
    //                         Text(
    //                           extraDetails.price.toPrice(),
    //                           style: TextStyle(
    //                             fontWeight: FontWeight.w500,
    //                             fontSize: 16.0.sp,
    //                             color: const Color(0xFF222222),
    //                           ),
    //                         ),
    //                       ],
    //                     ),
    //                     8.0.verticalSpace,
    //                     const Divider(),
    //                     12.0.verticalSpace,
    //                     Row(
    //                       children: <Widget>[
    //                         ProfileImage(
    //                           imageUrl: extraDetails.customerPhotoFileUri,
    //                           dimension: 56.0.w,
    //                         ),
    //                         8.0.horizontalSpace,
    //                         Expanded(
    //                           child: Column(
    //                             crossAxisAlignment: CrossAxisAlignment.start,
    //                             children: <Widget>[
    //                               Text(
    //                                 extraDetails.customerName,
    //                                 style: TextStyle(
    //                                   fontSize: 18.0.sp,
    //                                   fontWeight: FontWeight.w500,
    //                                   color: const Color(0xFF0E0E0E),
    //                                 ),
    //                               ),
    //                               Row(
    //                                 crossAxisAlignment:
    //                                     CrossAxisAlignment.start,
    //                                 mainAxisSize: MainAxisSize.min,
    //                                 children: <Widget>[
    //                                   Text(
    //                                     'Date Accepted',
    //                                     style: TextStyle(
    //                                       fontSize: 12.0.sp,
    //                                       fontWeight: FontWeight.w400,
    //                                       color: const Color(0xFF848484),
    //                                     ),
    //                                   ),
    //                                   Text(
    //                                     ': ${extraDetails.acceptedDate.timeAgo1()}',
    //                                     style: TextStyle(
    //                                       fontSize: 12.0.sp,
    //                                       fontWeight: FontWeight.w400,
    //                                       color: const Color(0xFF848484),
    //                                     ),
    //                                   ),
    //                                 ],
    //                               ),
    //                             ],
    //                           ),
    //                         ),
    //                         Column(
    //                           crossAxisAlignment: CrossAxisAlignment.end,
    //                           children: <Widget>[
    //                             // Row(
    //                             //   children: List.generate(5, (index) {
    //                             //     final rating =
    //                             //         extraDetails.vendorAverageRating ?? 0;
    //                             //     return Icon(
    //                             //       Icons.star,
    //                             //       size: 16.0.sp,
    //                             //       color: rating >= index + 1
    //                             //           ? Colors.amber.shade700
    //                             //           : starHintColor,
    //                             //     );
    //                             //   }),
    //                             // ),
    //                             Row(
    //                               mainAxisAlignment: MainAxisAlignment.end,
    //                               children: <Widget>[
    //                                 IconButton(
    //                                   onPressed: () => {},
    //                                   // notifier.onChat(context, service.id),
    //                                   padding: EdgeInsets.all(12.0.sp),
    //                                   style: IconButton.styleFrom(
    //                                     foregroundColor: epicBlue,
    //                                     minimumSize: Size.zero,
    //                                     iconSize: 18.0.sp,
    //                                     tapTargetSize:
    //                                         MaterialTapTargetSize.shrinkWrap,
    //                                   ),
    //                                   icon: const Icon(Icons.chat_bubble),
    //                                 ),
    //                                 IconButton(
    //                                   onPressed: () {},
    //                                   style: IconButton.styleFrom(
    //                                     foregroundColor: epicBlue,
    //                                     minimumSize: Size.zero,
    //                                     iconSize: 18.0.sp,
    //                                     tapTargetSize:
    //                                         MaterialTapTargetSize.shrinkWrap,
    //                                   ),
    //                                   icon:
    //                                       const Icon(CupertinoIcons.phone_fill),
    //                                 ),
    //                                 14.0.horizontalSpace,
    //                               ],
    //                             ),
    //                           ],
    //                         ),
    //                       ],
    //                     ),
    //                     32.0.verticalSpace,
    //                     if (status.isAccepted)
    //                       Container(
    //                         padding: EdgeInsets.symmetric(
    //                           horizontal: 12.0.w,
    //                           vertical: 12.0.h,
    //                         ),
    //                         decoration: BoxDecoration(
    //                           borderRadius: BorderRadius.circular(12.0.r),
    //                           color: epicBlue.withValues(alpha: .04),
    //                         ),
    //                         child: Text(
    //                           'When you have completed the offer, '
    //                           'click on "Mark as completed" below',
    //                           textAlign: TextAlign.center,
    //                           style: TextStyle(
    //                             fontWeight: FontWeight.w600,
    //                             color: Colors.grey.shade700,
    //                             fontSize: 13.0.sp,
    //                           ),
    //                         ),
    //                       ),
    //                   ],
    //                 ),
    //         ),
    //       ],
    //     ),
    //   ),
    //   bottomNavigationBar: ActionButton(
    //     orderDetails: null,
    //     isCustomer: false,
    //     onMarkAsComplete: () => notifier.onMarkAsComplete(context, args.$1),
    //     onPostOffer: () => notifier.onPostOffer(context, postDetails!),
    //   ),
    // );
  }
}
