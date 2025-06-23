import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/place_holders.dart';
import '../../../../../components/text.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/text_style_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';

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
  final Widget? extra;
  final String? distance;
  final List<String> fileUris;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onThreeDot,
      child: MaterialButton(
        onPressed: onPressed,
        padding: EdgeInsets.symmetric(
          horizontal: 8.0.w,
          vertical: 2.0.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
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
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 15.0.sp,
                          color: Colors.black,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: <Widget>[
                          Text(
                            '${createdOn.toTimeAgoWithShortSuffix()} '
                            '${distance == null ? '' : '· $distance'}',
                            style: TextStyle(
                              fontSize: 12.0.sp,
                              fontWeight: FontWeight.w500,
                              // color: const Color(0xFFB4BBC6),
                              color: Colors.grey.shade600,
                            ),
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
              style: TextStyle(
                letterSpacing: 0,
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF272727),
              ),
            ),
            if (content != null)
              ReadMoreText(
                content!,
                triggerMode: ReadMoreTriggerMode.none,
                style: TextStyle(
                  letterSpacing: 0,
                  fontSize: 13.0.sp,
                  color: const Color(0xFF272727),
                  height: 1.4.h,
                  fontWeight: FontWeight.w400,
                ),
              ),

            /// The Images
            if (fileUris.isNotEmpty) ...[
              12.0.verticalSpace,
              ScatteredImageGrid(images: fileUris),
              4.0.verticalSpace
            ],

            if (extra != null) extra!,

            Divider(
              thickness: 1.1.h,
              color: const Color(0xFFE0E0E0),
              height: 10,
            ),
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
      distance: taskDetails.distanceAwayInMetres?.formatDistance(),
      extra: Row(
        children: <Widget>[
          if (taskDetails.hasSubmittedOffer)
            Chip(
              avatar: Icon(Icons.check_circle, size: 16.sp, color: Colors.blue),
              label: Text(
                'Offer sent',
                style: Work4MeTextStyle.postFooterActionStyle.copyWith(color: epicBlue),
              ),
              backgroundColor: const Color(0xFFE6F0FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            )

          else
            IconButton(
              onPressed: onOfferHelp,
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.zero,
                foregroundColor: epicBlue,
              ),
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.front_hand_outlined, size: 20.sp),
                  SizedBox(width: 4.w),
                  Text(
                    'Offer Help',
                    style: Work4MeTextStyle.postFooterActionStyle.copyWith(color: epicBlue)
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.0.w),
            
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onShare,
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: const Color(0xFF2B2B2B),
                    minimumSize: Size.zero,
                    iconSize: 20.0.sp,
                  ),
                  icon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.flip(
                        flipX: true,
                        child: const Icon(CupertinoIcons.reply, size: 20),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          'Share',
                          style: Work4MeTextStyle.postFooterActionStyle
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
        ],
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
  final FeedStatus? status;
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
      fileUris: fileUris,
      onPressed: onPressed,
      onThreeDot: onThreeDot,
      onShare: onShare,
      extra: Row(
        children: <Widget>[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Your post',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 6.0.w),
            
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 4),
              IconButton(
                onPressed: onShare,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: const Color(0xFF2B2B2B),
                  minimumSize: Size.zero,
                  iconSize: 20.0.sp,
                ),
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.flip(
                      flipX: true,
                      child: const Icon(CupertinoIcons.reply, size: 20),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        'Share',
                        style: Work4MeTextStyle.postFooterActionStyle
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
        ],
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
        ClipRRect(
          borderRadius: borderRadius,
          child: ImageLoader(
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            images.elementAt(index),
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
                    fontSize: 18.0.sp,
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
