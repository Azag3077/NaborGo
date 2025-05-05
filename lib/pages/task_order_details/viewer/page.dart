import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/buttons.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/models/feed.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../screens/image_viewer/provider.dart';
import '../components/gallery.dart';
import 'provider.dart';

class ViewerTaskOrderDetailPage extends ConsumerWidget {
  const ViewerTaskOrderDetailPage(this.details, {super.key});
  static const routeName = 'viewer-task-order-details';
  final PostDetails details;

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
              dimension: 18.0.w,
              child: CircularProgressIndicator(
                strokeWidth: 1.6.w,
                color: epicBlue,
                backgroundColor: epicBlueSecondary,
              ),
            ),
          )
        else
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

  Widget _buildStatusHelperTextContainer(FeedResponseStatus status) {
    late final Color bgColor;
    late final Color fgColor;
    Color? borderColor;
    late final String text;

    switch (status) {
      case FeedResponseStatus.$Available:
        return const SizedBox.shrink();
      case FeedResponseStatus.$Pending:
        bgColor = Colors.grey.shade200;
        fgColor = Colors.black54;
        text = '${details.customerName} '
            'is yet to accepted your offer!';
      case FeedResponseStatus.$Accepted:
        bgColor = const Color(0xFFA9D5B2);
        fgColor = Colors.white;
        text = '${details.customerName} '
            'accepted your offer! '
            'Go ahead and fulfill the request.';
      case FeedResponseStatus.$Completed:
        return const SizedBox.shrink();
      case FeedResponseStatus.$Lost:
        bgColor = Colors.red.withValues(alpha: .05);
        fgColor = Colors.black;
        borderColor = Colors.red;
        text = 'This offer has been lost. '
            'The customer has already gone with another person';
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.0.h),
      padding: EdgeInsets.symmetric(
        horizontal: 12.0.w,
        vertical: 12.0.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0.r),
        color: bgColor,
        border: borderColor == null ? null : Border.all(color: borderColor),
      ),
      child: Row(
        spacing: 6.0.w,
        children: <Widget>[
          Icon(
            Icons.info_outline,
            color: borderColor ?? fgColor,
            size: 20.0.sp,
          ),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13.0.sp,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(viewerTaskOrderDetailPageProvider);
    final distance = details.distanceAwayInMetres?.formatDistance();
    final asyncValue =
        ref.watch(viewerTaskOrderDetailPageFutureProvider(details));

    final extraDetails = asyncValue.valueOrNull?.details;

    final status = ref.watch(viewerPostDetailsStatus) ?? details.status;

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(
                  viewerTaskOrderDetailPageFutureProvider(details).future),
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.0.w,
                  vertical: 16.0.h,
                ),
                children: <Widget>[
                  _buildTitleText('Poster Details'),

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
                          imageUrl: details.customerPhotoFileUri,
                          dimension: 56.0.w,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                details.customerName,
                                style: TextStyle(
                                  fontSize: 18.0.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF0E0E0E),
                                ),
                              ),
                              Text(
                                'Posted: '
                                '${details.createdOn.timeAgo1()}'
                                '${distance != null ? ' | $distance' : ''}',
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
                          margin: EdgeInsets.only(bottom: 4.0.h, right: 4.0.w),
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
                  16.0.verticalSpace,
                  _buildStatusHelperTextContainer(status),

                  /// 📋 Request Details
                  _buildTitleText('Description'),
                  Text(
                    details.title,
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  4.0.verticalSpace,
                  if (details.content != null)
                    Text(
                      details.content!,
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
                        text: details.createdOn.fmtOnlyMonthDayYear,
                      ),
                      _buildColumn(
                        label: 'Time',
                        text: details.createdOn.fmtOnlyTime,
                      ),
                    ],
                  ),

                  const Divider(),
                  8.0.verticalSpace,
                  // if (asyncValue.valueOrNull?.customerAddress != null) ...[
                  _buildColumn(
                    label: 'My Location',
                    text: asyncValue.valueOrNull?.customerAddress,
                  ),
                  const Divider(),
                  8.0.verticalSpace,
                  // ],

                  // 🖼 Attached Images
                  if (details.fileUris.isNotEmpty) ...[
                    _buildTitleText('Attached Images'),
                    SizedBox(height: 2.0.h),
                    ImageGallery(details.fileUris),
                    SizedBox(height: 12.0.h),
                    const Divider(),
                    SizedBox(height: 8.0.h),
                  ],

                  /// ✅ Task Status (If accepted)
                  if (extraDetails != null)
                    Column(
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
                              extraDetails.price.toPrice(),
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
                              imageUrl: extraDetails.customerPhotoFileUri,
                              dimension: 56.0.w,
                            ),
                            8.0.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    extraDetails.customerName,
                                    style: TextStyle(
                                      fontSize: 18.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF0E0E0E),
                                    ),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        ': ${extraDetails.acceptedDate.timeAgo1()}',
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
                                // Row(
                                //   children: List.generate(5, (index) {
                                //     final rating =
                                //         extraDetails.vendorAverageRating ?? 0;
                                //     return Icon(
                                //       Icons.star,
                                //       size: 16.0.sp,
                                //       color: rating >= index + 1
                                //           ? Colors.amber.shade700
                                //           : starHintColor,
                                //     );
                                //   }),
                                // ),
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
                                      icon:
                                          const Icon(CupertinoIcons.phone_fill),
                                    ),
                                    14.0.horizontalSpace,
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        32.0.verticalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.0.w,
                            vertical: 12.0.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.0.r),
                            color: epicBlue.withValues(alpha: .04),
                          ),
                          child: Text(
                            'When you have completed the offer, '
                            'click on "Mark as completed" below',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                              fontSize: 13.0.sp,
                            ),
                          ),
                        ),
                        32.0.verticalSpace,
                        CustomFilledButton(
                          text: 'Mark as completed',
                          icon: const Icon(CupertinoIcons.checkmark_circle),
                          onPressed: () {},
                        ),
                      ],
                    )
                  else if (status.is$Available)

                    /// ☑️ Offer Help Button
                    Padding(
                      padding: EdgeInsets.only(top: 64.0.h),
                      child: CustomFilledButton(
                        text: 'Offer help',
                        onPressed: () => notifier.onPostOffer(context, details),
                      ),
                    )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
