import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/image.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/chat/components/profile_image.dart';

class _TaskDetailsBaseCard extends StatelessWidget {
  const _TaskDetailsBaseCard({
    this.onPressed,
    this.onThreeDot,
    this.onShare,
    required this.title,
    this.imageUrl,
    required this.username,
    required this.content,
    required this.createdOn,
    this.status,
    required this.fileUris,
    this.extra,
    this.distance,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onThreeDot;
  final VoidCallback? onShare;
  final String title;
  final String? imageUrl;
  final String username;
  final String? content;
  final DateTime createdOn;
  final RegularOrderStatus? status;
  final Widget? extra;
  final String? distance;
  final List<String> fileUris;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 6.0.h),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0.r),
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: MaterialButton(
        onLongPress: onThreeDot,
        onPressed: onPressed,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.symmetric(horizontal: 8.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            8.0.verticalSpace,
            Row(
              children: <Widget>[
                ProfileImage(
                  dimension: 40.0.w,
                  imageUrl: imageUrl,
                ),
                8.0.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        username,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Work4MeTextStyle.userName,
                      ),
                      Row(
                        children: <Widget>[
                          Text(
                            '${createdOn.toTimeAgoWithShortSuffix()} '
                            '${distance == null ? '' : '· $distance'}',
                            style: Work4MeTextStyle.distanceTimeAgo,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            4.0.verticalSpace,
            Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: (content == null || content!.isEmpty)
                  ? Work4MeTextStyle.postContent
                  : Work4MeTextStyle.postTitle,
            ),
            if (content != null && content!.isNotEmpty)
              ReadMoreText(
                content!,
                triggerMode: ReadMoreTriggerMode.none,
                style: Work4MeTextStyle.postContent,
              ),

            /// The Images
            if (fileUris.isNotEmpty) ...[
              12.0.verticalSpace,
              ScatteredImageGrid(images: fileUris),
              4.0.verticalSpace
            ],

            if (extra != null)
              Row(
                children: <Widget>[
                  extra!,
                  8.0.horizontalSpace,
                  if (status == null || status?.isPending == true) ...[
                    IconButton(
                      onPressed: onShare,
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: const Color(0xFF2B2B2B),
                        minimumSize: Size.zero,
                        iconSize: 20.0.sp,
                      ),
                      icon: Row(
                        spacing: 6.0.w,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Transform.flip(
                            flipX: true,
                            child: Icon(CupertinoIcons.reply, size: 20.0.sp),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 1.0.h),
                            child: Text(
                              'Share',
                              style: Work4MeTextStyle.postFooterAction,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onThreeDot,
                      icon: const Icon(Icons.more_horiz),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: const Color(0xFF2B2B2B),
                        padding: EdgeInsets.all(6.0.sp),
                        minimumSize: Size.zero,
                        iconSize: 20.0,
                      ),
                    ),
                  ]
                ],
              ),

            8.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class ViewerTaskDetailsCard extends StatelessWidget {
  const ViewerTaskDetailsCard({
    super.key,
    required this.onPressed,
    required this.onThreeDot,
    required this.onShare,
    required this.onOfferHelp,
    required this.taskDetails,
  });

  final VoidCallback onPressed;
  final VoidCallback onThreeDot;
  final VoidCallback onShare;
  final VoidCallback onOfferHelp;
  final PostDetails taskDetails;

  @override
  Widget build(BuildContext context) {
    return _TaskDetailsBaseCard(
      onPressed: onPressed,
      onThreeDot: onThreeDot,
      title: taskDetails.title,
      imageUrl: taskDetails.customerPhotoFileUri,
      username: taskDetails.customerName,
      content: taskDetails.content,
      createdOn: taskDetails.createdOn,
      fileUris: taskDetails.fileUris,
      onShare: onShare,
      distance: taskDetails.distanceAwayInMetres?.formatDistance(),
      extra: taskDetails.hasSubmittedOffer
          ? Row(
              spacing: 4.0.w,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  size: 16.0.sp,
                  color: Colors.blue,
                  Icons.check_circle,
                ),
                Text(
                  'Offer sent',
                  style: Work4MeTextStyle.postFooterAction
                      .copyWith(color: epicBlue),
                ),
              ],
            )
          : IconButton(
              onPressed: onOfferHelp,
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.zero,
                foregroundColor: epicBlue,
              ),
              icon: Row(
                spacing: 4.0.w,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.volunteer_activism_outlined,
                    size: 18.0.sp,
                  ),
                  Text(
                    'Help Neighbor',
                    style: Work4MeTextStyle.postFooterAction
                        .copyWith(color: epicBlue, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
    );
  }
}

class OwnerTaskDetailsCard extends StatelessWidget {
  const OwnerTaskDetailsCard({
    super.key,
    required this.username,
    this.imageUrl,
    required this.title,
    required this.content,
    required this.createdOn,
    required this.fileUris,
    this.status,
    this.offersCount,
    required this.onPressed,
    required this.onThreeDot,
    required this.onShare,
  });

  final String username;
  final String? imageUrl;
  final String title;
  final String? content;
  final RegularOrderStatus? status;
  final DateTime createdOn;
  final int? offersCount;
  final List<String> fileUris;
  final VoidCallback onPressed;
  final VoidCallback onThreeDot;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return _TaskDetailsBaseCard(
      title: title,
      username: username,
      imageUrl: imageUrl,
      content: content,
      createdOn: createdOn,
      status: status,
      fileUris: fileUris,
      onPressed: onPressed,
      onThreeDot: onThreeDot,
      onShare: onShare,
      extra: status == null
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Your post',
                style: TextStyle(
                  fontSize: 12.spMin,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          : status!.isPending
              ? Padding(
                  padding: EdgeInsets.only(top: 4.0.h),
                  child: offersCount == 0
                      ? Text(
                          'No neighbors offered yet',
                          style: Work4MeTextStyle.postFooterAction
                              .copyWith(letterSpacing: 0),
                        )
                      : Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: epicBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: epicBlue.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 22.w,
                                height: 22.w,
                                decoration: BoxDecoration(
                                  color: epicBlue,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$offersCount',
                                  style: TextStyle(
                                    fontSize: 11.spMin,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              8.horizontalSpace,
                              Text(
                                offersCount! > 1 ? 'Offers received' : 'Offer received',
                                style: TextStyle(
                                  fontSize: 13.spMin,
                                  color: epicBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              4.horizontalSpace,
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 12.sp,
                                color: epicBlue,
                              ),
                            ],
                          ),
                        ),
                )
              : Padding(
                  padding: EdgeInsets.only(top: 4.0.h),
                  child: Row(
                    children: [
                      Icon(
                        size: 16.0.sp,
                        color: status == RegularOrderStatus.$Completed
                            ? Colors.grey
                            : Colors.green,
                        Icons.check_circle,
                      ),
                      6.horizontalSpace,
                      Text(
                        status == RegularOrderStatus.$Completed
                            ? 'Completed'
                            : 'Neighbor selected',
                        style: Work4MeTextStyle.postFooterAction.copyWith(
                          letterSpacing: 0,
                          color: status == RegularOrderStatus.$Completed
                              ? Colors.grey.shade600
                              : Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class ScatteredImageGrid extends StatelessWidget {
  const ScatteredImageGrid({
    super.key,
    required this.images,
    this.spacing,
  });

  final List<String> images;
  final double? spacing;

  double get _spacing => spacing ?? 3.0.w;

  Widget _buildImage({
    required int index,
    BorderRadiusGeometry borderRadius = BorderRadius.zero,
  }) {
    final mediaLen = images.length;
    final extra = mediaLen - 4;

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Hero(
          tag: images.elementAt(index),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: ImageLoader1(
              images.elementAt(index),
              dimension: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (extra > 0 && index == 3)
          SizedBox.square(
            dimension: 40.0.w,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black26,
              ),
              child: Center(
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: 18.0.spMin,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    shadows: const <Shadow>[
                      BoxShadow(
                        color: Colors.black,
                        spreadRadius: 3,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageRow({
    required int index1,
    required int index2,
    BorderRadiusGeometry borderRadius1 = BorderRadius.zero,
    BorderRadiusGeometry borderRadius2 = BorderRadius.zero,
  }) {
    return Row(
      spacing: _spacing,
      children: <Widget>[
        Expanded(
          child: _buildImage(
            index: index1,
            borderRadius: borderRadius1,
          ),
        ),
        Expanded(
          child: _buildImage(
            index: index2,
            borderRadius: borderRadius2,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 200.0.h,
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.0.r),
      ),
      child: images.length == 1
          ? _buildImage(index: 0)
          : images.length == 2
              ? _buildImageRow(index1: 0, index2: 1)
              : images.length == 3
                  ? Row(
                      spacing: _spacing,
                      children: <Widget>[
                        Expanded(child: _buildImage(index: 0)),
                        Expanded(
                          child: Column(
                            spacing: _spacing,
                            children: <Widget>[
                              Expanded(child: _buildImage(index: 1)),
                              Expanded(child: _buildImage(index: 2)),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      spacing: _spacing,
                      children: <Widget>[
                        Expanded(
                          child: _buildImageRow(
                            index1: 0,
                            index2: 1,
                            borderRadius1: BorderRadius.only(
                              bottomRight: Radius.circular(8.0.r),
                            ),
                            borderRadius2: BorderRadius.only(
                              bottomLeft: Radius.circular(8.0.r),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _buildImageRow(
                            index1: 2,
                            index2: 3,
                            borderRadius1: BorderRadius.only(
                              topRight: Radius.circular(8.0.r),
                            ),
                            borderRadius2: BorderRadius.only(
                              topLeft: Radius.circular(8.0.r),
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}
