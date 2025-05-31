import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/buttons.dart';
import '../../../../components/error_widget.dart';
import '../../../../components/place_holders.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/chat/components/profile_image.dart';
import '../../../../screens/orders_screen/customer/provider.dart';
import '../../components/card.dart';
import '../../components/details_layout.dart';
import '../../components/popup_menu_item.dart';
import 'provider.dart';

class CustomerPostOrderDetailsFromRegularPage extends ConsumerWidget {
  const CustomerPostOrderDetailsFromRegularPage(this.pageArgs, {super.key});

  final (int, OrderTab?) pageArgs;

  static const routeName = 'customer-post-order-details-from-regular';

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

  Widget _buildLoadingWidget(FeedResponseStatus status) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: _height,
        child: Column(
          children: <Widget>[
            50.0.verticalSpace,
            SizedBox.square(
              dimension: 24.0.h,
              child: CircularProgressIndicator(
                strokeWidth: 2.5.w,
                backgroundColor: epicBlueSecondary,
              ),
            ),
            8.0.verticalSpace,
            if (status.isPending)
              const Text(
                'Searching for available offers...',
                // style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (postId, a) = pageArgs;
    final data = ref.watch(customerOrdersPageProvider(a)).value!;
    final details = data.data.singleWhere((e) => e.postId == postId);
    final status = FeedResponseStatus.parse(details.status.label);

    final args = (postId, status);
    final asyncValue = ref.watch(customerPostOrderDetailsPageProvider(args));
    final notifier =
        ref.read(customerPostOrderDetailsPageProvider(args).notifier);
    final loadingState = ref.watch(loadingStateProvider);

    final address = asyncValue.valueOrNull?.customerAddress;
    final offers = asyncValue.valueOrNull?.offers;
    final minimal = asyncValue.valueOrNull?.minimal;
    final hasReviewed = asyncValue.valueOrNull?.hasReviewed ?? false;
    final error = asyncValue.error;
    final stackTrace = asyncValue.stackTrace;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Post Request'),
        actions: <Widget>[
          if (status.isPending || status.isAvailable)
            PopupMenuButton(
              position: PopupMenuPosition.under,
              offset: const Offset(0.0, 8.0),
              itemBuilder: (BuildContext context) {
                return <CustomPopupMenuItem>[
                  CustomPopupMenuItem(
                    text: 'Share post',
                    iconData: Icons.share_outlined,
                    onTap: () => notifier.onShare(context, pageArgs),
                  ),
                  if (status.isPending)
                    CustomPopupMenuItem(
                      text: 'Edit post',
                      iconData: Icons.drive_file_rename_outline,
                      onTap: () => notifier.onEdit(context, pageArgs),
                    ),
                  if (status.isPending)
                    CustomPopupMenuItem(
                      text: 'Delete post',
                      iconData: CupertinoIcons.delete,
                      iconColor: Theme.of(context).colorScheme.error,
                      textColor: Theme.of(context).colorScheme.error,
                      onTap: () => notifier.onDelete(context, postId),
                    ),
                ];
              },
            ),
          12.0.horizontalSpace,
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        child: RefreshIndicator(
          onRefresh: () =>
              ref.refresh(customerPostOrderDetailsPageProvider(args).future),
          child: CustomScrollView(
            slivers: <Widget>[
              /// Poster Profile, Post Description, DateTime and Address
              SliverList(
                delegate: SliverChildListDelegate(
                  <Widget>[
                    /// The Poster Card
                    12.0.verticalSpace,
                    Container(
                      padding: EdgeInsets.all(12.0.sp),
                      decoration: BoxDecoration(
                        color: tileColor,
                        borderRadius: BorderRadius.circular(16.0.r),
                      ),
                      child: Row(
                        spacing: 8.0.w,
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(40.0),
                            child: ImageLoader(
                              ImageAssetNames.appLogo,
                              width: 56.0.w,
                              height: 56.0.w,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'You posted: '
                                  '${details.createdOn.timeAgo1()}',
                                  style: TextStyle(
                                    fontSize: 12.0.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF848484),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin:
                                EdgeInsets.only(bottom: 4.0.h, right: 4.0.w),
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.0.w,
                              vertical: 2.0.h,
                            ),
                            decoration: BoxDecoration(
                              color: status.bgColor,
                              borderRadius: BorderRadius.circular(5.0.r),
                            ),
                            child: Text(
                              status.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: status.fgColor,
                                fontSize: 12.0.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    8.0.verticalSpace,

                    /// 📋 Request Details
                    PostDetailLayout(
                      username: 'customerName',
                      title: details.serviceAction,
                      content: minimal?.content,
                      address: address,
                      createdOn: details.createdOn,
                      fileUris: minimal?.fileUris ?? [],
                      isLoading: asyncValue.isLoading,
                      isCustomer: true,
                      status: status,
                      onEdit: (status.isPending || status.isAvailable)
                          ? () => notifier.onEdit(context, pageArgs)
                          : null,
                    ),
                  ],
                ),
              ),

              /// 'Interested helper' label
              if (status.isPending)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8.0.h),
                    child: _buildTitleText(
                      'Interested helpers ('
                      '${offers?.length ?? '?'})',
                    ),
                  ),
                ),

              /// Error View
              if (error != null && stackTrace != null)
                if (asyncValue.isLoading)
                  _buildLoadingWidget(status)
                else
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: _height,
                      child: FutureErrorWidget(
                        error: error,
                        stackTrace: stackTrace,
                        actionCallback: () => ref.refresh(
                            customerPostOrderDetailsPageProvider(args)),
                      ),
                    ),
                  )

              /// Loading view
              else if (asyncValue.isLoading && !asyncValue.hasValue)
                _buildLoadingWidget(status)

              ///
              else if (asyncValue.hasValue && status.isPending)
                if (offers!.isEmpty)
                  if (asyncValue.isLoading)
                    _buildLoadingWidget(status)
                  else
                    SliverToBoxAdapter(
                      child: Container(
                        height: _height,
                        padding: EdgeInsets.symmetric(horizontal: 32.0.w),
                        child: Column(
                          spacing: 8.0.h,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Image.asset(ImageAssetNames.emptyFeed),
                            Text(
                              'No one has shown interest in offering help '
                              'for your request, pls check back later.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            8.0.verticalSpace,
                            FilledButton(
                              onPressed: () => ref.refresh(
                                  customerPostOrderDetailsPageProvider(args)),
                              style: FilledButton.styleFrom(
                                backgroundColor: epicBlue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4.0.r),
                                ),
                              ),
                              child: Row(
                                spacing: 8.0.w,
                                mainAxisSize: MainAxisSize.min,
                                children: const <Widget>[
                                  Icon(Icons.refresh),
                                  Text('Refresh'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      childCount: offers.length,
                      (BuildContext context, int index) {
                        final customer = offers.elementAt(index);
                        final ignoreIsLoading =
                            loadingState.contains('Ignore${customer.id}');
                        final acceptIsLoading =
                            loadingState.contains('Accept${customer.id}');

                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.0.h),
                          child: RequestCard(
                            username: customer.name,
                            userImage: customer.photoFileUri,
                            createdAt: customer.createdOn,
                            address: customer.address,
                            distance: customer.distanceAwayInMetres,
                            price: customer.price,
                            description: customer.response,
                            ignoreIsLoading: ignoreIsLoading,
                            acceptIsLoading: acceptIsLoading,
                            onIgnore: () =>
                                notifier.onIgnore(context, customer.id),
                            onAccept: () =>
                                notifier.onAccept(context, customer.id),
                          ),
                        );
                      },
                    ),
                  )
              else if (asyncValue.hasValue && minimal != null)
                SliverToBoxAdapter(
                  child: Column(
                    children: <Widget>[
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
                            details.price!.toPrice(),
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
                      12.0.verticalSpace,
                      Row(
                        children: <Widget>[
                          ProfileImage(
                            imageUrl: details.vendorPhotoFileUri,
                            dimension: 56.0.w,
                          ),
                          8.0.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  details.vendorName,
                                  style: TextStyle(
                                    fontSize: 18.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF0E0E0E),
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      'Date Accepted',
                                      style: TextStyle(
                                        fontSize: 12.0.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF848484),
                                      ),
                                    ),
                                    Text(
                                      ': ${minimal.acceptedDate.timeAgo1()}',
                                      style: TextStyle(
                                        fontSize: 12.0.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF848484),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Row(
                                children: List.generate(5, (index) {
                                  final rating =
                                      minimal.vendorAverageRating ?? 0;
                                  return Icon(
                                    Icons.star,
                                    size: 16.0.sp,
                                    color: rating >= index + 1
                                        ? Colors.amber.shade700
                                        : starHintColor,
                                  );
                                }),
                              ),
                              Row(
                                children: <Widget>[
                                  IconButton(
                                    onPressed: () => notifier.onChatUser(context, details.id, details.vendorName),
                                    style: IconButton.styleFrom(
                                      foregroundColor: epicBlue,
                                      backgroundColor:
                                      Colors.grey.shade400.withAlpha(50),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.0.r),
                                      ),
                                      minimumSize: Size.zero,
                                      iconSize: 18.0.sp,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(Icons.chat_bubble),
                                  ),
                                  8.0.horizontalSpace,
                                  IconButton(
                                    onPressed: () => notifier.onCallUser(context),
                                    style: IconButton.styleFrom(
                                      foregroundColor: epicBlue,
                                      backgroundColor:
                                      Colors.grey.shade400.withAlpha(50),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.0.r),
                                      ),
                                      minimumSize: Size.zero,
                                      iconSize: 18.0.sp,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(CupertinoIcons.phone_fill),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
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
                                  '${details.vendorName} is currently helping you',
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
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            /// ☑️ Make payment Button
            if (status.isAwaitingPayment)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 16.0.h,
                  horizontal: 16.0.w,
                ),
                child: Column(
                  spacing: 12.0.h,
                  children: <Widget>[
                    CustomAnimatedSwitcher(
                      value: details.price != null,
                      child: details.price == null
                          ? const SizedBox.shrink()
                          : Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 16.0.h,
                                horizontal: 16.0.w,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12.0.r),
                              ),
                              child: Text(
                                'You are about to pay ${details.price!.toPrice()} '
                                'to complete this request. '
                                'Please confirm payment to proceed',
                                style: TextStyle(
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                    ),
                    CustomFilledButton(
                      isLoading: details.price == null,
                      text: details.price == null
                          ? 'Pay'
                          : 'Pay ${details.price!.toPrice()} Now',
                      onPressed: () => notifier.onMakePayment(context),
                    ),
                  ],
                ),
              )
            else if (status.isCompleted && !hasReviewed)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 16.0.h,
                  horizontal: 16.0.w,
                ),
                child: CustomFilledButton(
                  text: 'Review order',
                  onPressed: () => notifier.onReviewOrder(context, details.id),
                ),
              ),
          ],
        )
            .animate()
            .fadeIn(duration: 500.ms, curve: Curves.easeOut)
            .slideY(
              begin: 0.3,
              end: 0.0,
              duration: 500.ms,
              curve: Curves.easeOut,
            )
            .then()
            .slideY(
              begin: 0.0,
              end: -0.02,
              duration: 200.ms,
              curve: Curves.easeOut,
            )
            .slideY(
              begin: -0.02,
              end: 0.0,
              duration: 150.ms,
              curve: Curves.easeIn,
            ),
      ),
    );
  }

  double get _height => 250.0.h;
}
