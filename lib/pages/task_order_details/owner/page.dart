import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../components/buttons.dart';
import '../../../components/error_widget.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/models/feed.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../utils/providers.dart';
import '../../help_feed/tabs/community/provider.dart';
import '../../help_feed/tabs/my_post/provider.dart';
import '../components/card.dart';
import '../components/gallery.dart';
import '../components/popup_menu_item.dart';
import 'provider.dart';

class OwnerTaskOrderDetailPage extends ConsumerWidget {
  const OwnerTaskOrderDetailPage(
    this.detailsId,
    this.isUserPost, {
    super.key,
  });

  final int detailsId;
  final bool isUserPost;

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

  Widget _buildColumn({
    required String label,
    String? text,
  }) {
    return Column(
      spacing: 4.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 8.0.w,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16.0.sp,
                color: const Color(0xFF222222),
              ),
            ),
            if (text == null)
              Center(
                child: SizedBox.square(
                  dimension: 10.0.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6.w,
                    color: epicBlue,
                    backgroundColor: epicBlueSecondary,
                  ),
                ),
              ),
          ],
        ),
        CustomAnimatedSwitcher(
          value: text != null,
          child: Text(
            text ?? '',
            style: TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14.0.sp,
            ),
          ),
        ),
        2.verticalSpace,
      ],
    );
  }

  Widget _buildLoadingWidget(UserFeed feed) {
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
            if (feed.status.isPending)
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
    final userprofile = ref.watch(userProfileProvider);
    final loadingState = ref.watch(loadingStateProvider);

    late final String title;
    late final String? content;
    late final DateTime createdOn;
    late final List<String> fileUris;
    late final UserFeed feed;

    final taskDetails = ref.watch(communityTabProvider).value!;
    final details = taskDetails.data.where((d) => d.id == detailsId);
    if (!isUserPost && details.isNotEmpty) {
      title = details.first.title;
      content = details.first.content;
      createdOn = details.first.createdOn;
      fileUris = details.first.fileUris;
      feed = details.first.toUserFeed();
    } else {
      final taskDetails = ref.watch(myPostTabProvider).value!;
      feed = taskDetails.data.singleWhere((d) => d.id == detailsId);
      title = feed.title;
      content = feed.content;
      createdOn = feed.createdOn;
      fileUris = feed.fileUris;
    }

    final asyncValue = ref.watch(ownerTaskOrderDetailPageProvider(detailsId));
    final notifier =
        ref.read(ownerTaskOrderDetailPageProvider(detailsId).notifier);

    final address = asyncValue.valueOrNull?.customerAddress;
    final offers = asyncValue.valueOrNull?.offers;
    final vendor = asyncValue.valueOrNull?.vendor;
    final error = asyncValue.error;
    final stackTrace = asyncValue.stackTrace;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Request'),
        actions: <Widget>[
          PopupMenuButton(
            position: PopupMenuPosition.under,
            offset: const Offset(0.0, 8.0),
            itemBuilder: (BuildContext context) {
              return <CustomPopupMenuItem>[
                CustomPopupMenuItem(
                  text: 'Share post',
                  iconData: Icons.share_outlined,
                  onTap: () => notifier.onShare(context, feed),
                ),
                if (feed.status.isPending)
                  CustomPopupMenuItem(
                    text: 'Edit post',
                    iconData: Icons.drive_file_rename_outline,
                    onTap: () => notifier.onEdit(context, feed),
                  ),
                if (feed.status.isPending)
                  CustomPopupMenuItem(
                    text: 'Delete post',
                    iconData: CupertinoIcons.delete,
                    iconColor: Theme.of(context).colorScheme.error,
                    textColor: Theme.of(context).colorScheme.error,
                    onTap: () => notifier.onDelete(context, detailsId),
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
              ref.refresh(ownerTaskOrderDetailPageProvider(detailsId).future),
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
                          ProfileImage(
                            imageUrl: userprofile!.photoFileUri,
                            dimension: 56.0.w,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  userprofile.fullname,
                                  style: TextStyle(
                                    fontSize: 18.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF0E0E0E),
                                  ),
                                ),
                                Text(
                                  'Posted: '
                                  '${createdOn.timeAgo1()}',
                                  // '${distance != null ? ' | $distance' : ''}',
                                  style: TextStyle(
                                    fontSize: 12.0.sp,
                                    fontWeight: FontWeight.w400,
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
                              color: feed.status.bgColor,
                              borderRadius: BorderRadius.circular(5.0.r),
                            ),
                            child: Text(
                              feed.status.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: feed.status.fgColor,
                                fontSize: 12.0.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    8.0.verticalSpace,

                    /// 📋 Request Details
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        _buildTitleText('Description'),
                        if (feed.status.isPending)
                          IconButton(
                            onPressed: () => notifier.onEdit(context, feed),
                            style: IconButton.styleFrom(
                              backgroundColor: tileColor,
                              foregroundColor: epicBlue,
                              minimumSize: Size.zero,
                              iconSize: 16.0.sp,
                            ),
                            icon: const Icon(Icons.edit_outlined),
                          )
                        else
                          35.0.verticalSpace,
                      ],
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.0.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    4.0.verticalSpace,
                    if (content != null)
                      Text(
                        content,
                        style: TextStyle(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.normal,
                        ),
                      ),

                    8.0.verticalSpace,

                    const Divider(),
                    8.0.verticalSpace,

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _buildColumn(
                          label: 'Date',
                          text: createdOn.fmtOnlyMonthDayYear,
                        ),
                        _buildColumn(
                          label: 'Time',
                          text: createdOn.fmtOnlyTime,
                        ),
                      ],
                    ),

                    const Divider(),
                    if (address != null || asyncValue.isLoading) ...[
                      _buildColumn(
                        label: 'My Location',
                        text: address,
                      ),
                      const Divider(),
                    ],

                    /// 🖼 Attached Images
                    if (fileUris.isNotEmpty) ...[
                      8.0.verticalSpace,
                      _buildTitleText('Attached Images'),
                      SizedBox(height: 2.0.h),
                      ImageGallery(fileUris),
                      12.0.verticalSpace,
                      const Divider(),
                    ],
                  ],
                ),
              ),

              /// 'Interested helper' label
              if (feed.status.isPending)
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
                  _buildLoadingWidget(feed)
                else
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: _height,
                      child: FutureErrorWidget(
                        error: error,
                        stackTrace: stackTrace,
                        actionCallback: () => ref.refresh(
                            ownerTaskOrderDetailPageProvider(detailsId)),
                      ),
                    ),
                  )

              /// Loading view
              else if (asyncValue.isLoading && !asyncValue.hasValue)
                _buildLoadingWidget(feed)

              ///
              else if (asyncValue.hasValue && feed.status.isPending)
                if (offers!.isEmpty)
                  if (asyncValue.isLoading)
                    _buildLoadingWidget(feed)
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
                                  ownerTaskOrderDetailPageProvider(detailsId)),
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
                                Text(
                                  vendor.vendorName,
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Row(
                                children: List.generate(5, (index) {
                                  final rating =
                                      vendor.vendorAverageRating ?? 0;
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
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  IconButton(
                                    onPressed: () => {},
                                    // notifier.onChat(context, service.id),
                                    padding: EdgeInsets.all(12.0.sp),
                                    style: IconButton.styleFrom(
                                      foregroundColor: epicBlue,
                                      minimumSize: Size.zero,
                                      iconSize: 18.0.sp,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(Icons.chat_bubble),
                                  ),
                                  IconButton(
                                    onPressed: () {},
                                    style: IconButton.styleFrom(
                                      foregroundColor: epicBlue,
                                      minimumSize: Size.zero,
                                      iconSize: 18.0.sp,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(CupertinoIcons.phone_fill),
                                  ),
                                  14.0.horizontalSpace,
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      32.0.verticalSpace,

                      if (feed.status.isActive)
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
                      // 32.0.verticalSpace,
                      // CustomFilledButton(
                      //   text: 'Where is my helper?',
                      //   icon: const Icon(Icons.location_on),
                      //   onPressed: () {},
                      // ),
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
            if (feed.status.isAwaitingPayment)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 16.0.h,
                  horizontal: 16.0.w,
                ),
                child: CustomFilledButton(
                  text: 'Make payment',
                  onPressed: () => notifier.onMakePayment(context, feed.id),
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
