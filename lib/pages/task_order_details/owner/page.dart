import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/error_widget.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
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

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0.h),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 20.0.sp,
            color: Colors.blueGrey,
          ),
          SizedBox(width: 10.0.w),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14.0.sp,
              color: Colors.blueGrey.shade700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumn({
    required String label,
    required String text,
  }) {
    return Column(
      spacing: 4.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16.0.sp,
            color: const Color(0xFF222222),
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14.0.sp,
          ),
        ),
        2.verticalSpace,
      ],
    );
  }

  Widget _buildLoadingWidget() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 400,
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
    final asyncValue = ref.watch(ownerTaskOrderDetailPageProvider(detailsId));
    final notifier =
        ref.read(ownerTaskOrderDetailPageProvider(detailsId).notifier);

    late final String title;
    late final String? content;
    late final DateTime createdOn;
    late final List<String> fileUris;
    late final UserFeed feed;

    if (isUserPost) {
      final taskDetails = ref.watch(communityTabProvider).value!;
      final details = taskDetails.data.singleWhere((d) => d.id == detailsId);
      title = details.title;
      content = details.content;
      createdOn = details.createdOn;
      fileUris = details.fileUris;
      feed = details.toUserFeed();
    } else {
      final taskDetails = ref.watch(myPostTabProvider).value!;
      feed = taskDetails.data.singleWhere((d) => d.id == detailsId);
      title = feed.title;
      content = feed.content;
      createdOn = feed.createdOn;
      fileUris = feed.fileUris;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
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
                CustomPopupMenuItem(
                  text: 'Edit post',
                  iconData: Icons.drive_file_rename_outline,
                  onTap: () => notifier.onEdit(context, feed),
                ),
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
                                  'Help Request',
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 4.0,
                            ),
                            decoration: BoxDecoration(
                              // color: tileIconBgColor,
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(23.0),
                            ),
                            child: Text(
                              'Inactive',
                              style: TextStyle(
                                // color: epicBlue,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w400,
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
                        IconButton(
                          onPressed: () => notifier.onEdit(context, feed),
                          style: IconButton.styleFrom(
                            backgroundColor: tileColor,
                            foregroundColor: epicBlue,
                            minimumSize: Size.zero,
                            iconSize: 16.0.sp,
                          ),
                          icon: const Icon(Icons.edit_outlined),
                        ),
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

                    Divider(color: Colors.grey.shade300),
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
                    if (asyncValue.valueOrNull?.customerAddress != null)
                      _buildColumn(
                        label: 'My Location',
                        text: asyncValue.value!.customerAddress!,
                      ),

                    const Divider(),
                    8.0.verticalSpace,

                    /// 🖼 Attached Images
                    if (fileUris.isNotEmpty) ...[
                      _buildTitleText('Attached Images'),
                      SizedBox(height: 2.0.h),
                      ImageGallery(fileUris),
                      12.0.verticalSpace,
                      const Divider(),
                      16.0.verticalSpace,
                    ],

                    /// ✅ Task Status (If accepted)
                    // if (isAccepted && acceptedDate != null && status != null) ...[
                    //   _buildTitleText('Task Status'),
                    //   SizedBox(height: 2.0.h),
                    //   _buildInfoTile(Icons.date_range, 'Accepted On', acceptedDate!),
                    //   _buildInfoTile(Icons.info_outline, 'Status', status!),
                    //   24.0.verticalSpace,
                    //   const Divider(),
                    // ],
                  ],
                ),
              ),
              if (true) ...[
                SliverToBoxAdapter(
                  child: _buildTitleText(
                    'Interested helpers ('
                    '${asyncValue.valueOrNull?.offers.length ?? '?'})',
                  ),
                ),
                asyncValue.when(
                  skipLoadingOnReload: false,
                  error: (error, stackTrace) {
                    return SliverToBoxAdapter(
                      child: SizedBox(
                        height: 400.0.h,
                        child: FutureErrorWidget(
                          error: error,
                          stackTrace: stackTrace,
                        ),
                      ),
                    );
                  },
                  loading: _buildLoadingWidget,
                  data: (data) {
                    if (asyncValue.isLoading) return _buildLoadingWidget();

                    if (data.offers.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          height: 400,
                          padding: EdgeInsets.symmetric(
                            horizontal: 32.0.w,
                            vertical: 48.0.h,
                          ),
                          child: Column(
                            spacing: 8.0.h,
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
                                // onPressed: notifier.retry,
                                onPressed: () => ref.refresh(
                                    ownerTaskOrderDetailPageProvider(
                                        detailsId)),
                                // onPressed: () => ref.refresh(
                                //     ownerTaskOrderDetailPageProvider(details.id)
                                //         .future),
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
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        childCount: data.offers.length,
                        (BuildContext context, int index) {
                          final customer = data.offers.elementAt(index);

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
                    );
                  },
                ),
              ],
              SliverToBoxAdapter(child: 64.0.verticalSpace),
            ],
          ),
        ),
      ),
    );
  }
}
