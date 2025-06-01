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
import '../../../../core/extensions/string.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/chat/components/profile_image.dart';
import '../../components/card.dart';
import '../../components/details_layout.dart';
import '../../components/popup_menu_item.dart';
import 'provider.dart';

class CustomerPostOrderDetailsPageArgs {
  const CustomerPostOrderDetailsPageArgs({
    required this.id,
    required this.title,
    this.content,
    required this.createdOn,
    required this.fileUris,
    required this.status,
  });

  final int id;
  final String title;
  final String? content;
  final DateTime createdOn;
  final List<String> fileUris;
  final FeedResponseStatus status;
}

class CustomerPostOrderDetailsPage extends ConsumerWidget {
  const CustomerPostOrderDetailsPage(this.pageArgs, {super.key});

  final CustomerPostOrderDetailsPageArgs pageArgs;

  static const routeName = 'customer-post-order-details';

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
    final args = (pageArgs.id, pageArgs.status);
    final asyncValue = ref.watch(customerPostOrderDetailsPageProvider(args));
    final notifier =
        ref.read(customerPostOrderDetailsPageProvider(args).notifier);
    final loadingState = ref.watch(loadingStateProvider);

    final address = asyncValue.valueOrNull?.customerAddress;
    final offers = asyncValue.valueOrNull?.offers;
    final vendor = asyncValue.valueOrNull?.vendor;
    final minimal = asyncValue.valueOrNull?.minimal;
    final error = asyncValue.error;
    final stackTrace = asyncValue.stackTrace;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Post Request'),
        actions: <Widget>[
          if (pageArgs.status.isPending || pageArgs.status.isAvailable)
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
                  if (pageArgs.status.isPending)
                    CustomPopupMenuItem(
                      text: 'Edit post',
                      iconData: Icons.drive_file_rename_outline,
                      onTap: () => notifier.onEdit(context, pageArgs),
                    ),
                  if (pageArgs.status.isPending)
                    CustomPopupMenuItem(
                      text: 'Delete post',
                      iconData: CupertinoIcons.delete,
                      iconColor: Theme.of(context).colorScheme.error,
                      textColor: Theme.of(context).colorScheme.error,
                      onTap: () => notifier.onDelete(context, pageArgs.id),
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
                                  '${pageArgs.createdOn.timeAgo1()}',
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
                              color: pageArgs.status.bgColor,
                              borderRadius: BorderRadius.circular(5.0.r),
                            ),
                            child: Text(
                              pageArgs.status.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: pageArgs.status.fgColor,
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
                      title: pageArgs.title,
                      content: pageArgs.content ?? minimal?.content,
                      address: address,
                      createdOn: pageArgs.createdOn,
                      fileUris: minimal?.fileUris ?? pageArgs.fileUris,
                      isLoading: asyncValue.isLoading,
                      isCustomer: true,
                      status: pageArgs.status,
                      onEdit: (pageArgs.status.isPending ||
                              pageArgs.status.isAvailable)
                          ? () => notifier.onEdit(context, pageArgs)
                          : null,
                    ),
                  ],
                ),
              ),

              /// 'Interested helper' label
              if (pageArgs.status.isPending)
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
                  _buildLoadingWidget(pageArgs.status)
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
                _buildLoadingWidget(pageArgs.status)

              ///
              else if (asyncValue.hasValue && pageArgs.status.isPending)
                if (offers!.isEmpty)
                  if (asyncValue.isLoading)
                    _buildLoadingWidget(pageArgs.status)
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
              else if (asyncValue.hasValue && vendor != null)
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
                            vendor.price.toPrice(),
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
                            imageUrl: vendor.vendorPhotoFileUri,
                            dimension: 56.0.w,
                          ),
                          8.0.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        vendor.vendorName,
                                        style: TextStyle(
                                          fontSize: 18.0.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF0E0E0E),
                                        ),
                                      ),
                                    ),
                                    if (vendor.vendorAverageRating != null) Padding(
                                      padding: EdgeInsets.only(top: 5.0.h),
                                      child: Row(
                                        children: <Widget>[
                                          4.0.horizontalSpace,
                                          Icon(
                                            Icons.star,
                                            size: 16.0.sp,
                                            color: Colors.amber.shade700,
                                          ),
                                          Text(
                                            vendor.vendorAverageRating.toString(),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 11.0.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    CustomAnimatedSwitcher(
                                      axis: Axis.horizontal,
                                      // value: !orderDetailsAsyncValue.isLoading,
                                      value: true,
                                      borderRadius: BorderRadius.circular(5.0.r),
                                      placeholder: Center(
                                        child: SizedBox.square(
                                          dimension: 10.0.w,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.6.w,
                                            color: epicBlue,
                                            backgroundColor: epicBlueSecondary,
                                          ),
                                        ),
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 2.0.h,
                                          horizontal: 8.0.w,
                                        ),
                                        color: Colors.teal,
                                        child: Text(
                                          pageArgs.status.label.camelCaseToWords,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.normal,
                                            fontSize: 11.0.sp,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Text(
                                    //   'Date Accepted',
                                    //   style: TextStyle(
                                    //     fontSize: 12.0.sp,
                                    //     fontWeight: FontWeight.w400,
                                    //     color: const Color(0xFF848484),
                                    //   ),
                                    // ),
                                    Text(
                                      ': ${vendor.acceptedDate.timeAgo1()}',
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
                          Row(
                            children: <Widget>[
                              IconButton(
                                onPressed: () => notifier.onChatUser(context),
                                style: IconButton.styleFrom(
                                  foregroundColor: epicBlue,
                                  backgroundColor:
                                      Colors.grey.shade400.withAlpha(50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.0.r),
                                  ),
                                  minimumSize: Size.zero,
                                  iconSize: 18.0.sp,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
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
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: const Icon(CupertinoIcons.phone_fill),
                              ),
                            ],
                          ),
                        ],
                      ),
                      32.0.verticalSpace,
                      if (pageArgs.status.isActive)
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
                                  '${vendor.vendorName} is currently helping you',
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
            if (pageArgs.status.isAwaitingPayment)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 16.0.h,
                  horizontal: 16.0.w,
                ),
                child: Column(
                  spacing: 12.0.h,
                  children: <Widget>[
                    CustomAnimatedSwitcher(
                      value: vendor?.price != null,
                      child: vendor?.price == null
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
                                'You are about to pay ${vendor!.price.toPrice()} '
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
                      isLoading: vendor?.price == null,
                      text: vendor?.price == null
                          ? 'Pay'
                          : 'Pay ${vendor!.price.toPrice()} Now',
                      onPressed: () => notifier.onMakePayment(context),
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
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  double get _height => 250.0.h;
}
