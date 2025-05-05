import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/place_holders.dart';
import '../../../../../components/text.dart';
import '../../../../../constants/asset_path.dart';
import '../../../../../constants/color_constants.dart';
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
                  child: Row(
                    spacing: 6.0.w,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          username,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17.0.sp,
                            color: Colors.black,
                            letterSpacing: 0,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 4.0.h),
                        child: Text(
                          createdOn.toTimeAgoWithShortSuffix(),
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.normal,
                            color: const Color(0xFFB4BBC6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                8.0.horizontalSpace,
                IconButton(
                  onPressed: onThreeDot,
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: const Color(0xFF2B2B2B),
                    padding: EdgeInsets.all(6.0.sp),
                    minimumSize: Size.zero,
                    iconSize: 20.0,
                  ),
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
            4.0.verticalSpace,
            Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                letterSpacing: 0,
                fontSize: 15.0.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF272727),
              ),
            ),
            if (content != null)
              ReadMoreText(
                content!,
                triggerMode: ReadMoreTriggerMode.none,
                style: TextStyle(
                  letterSpacing: 0,
                  fontSize: 15.0.sp,
                  color: const Color(0xFF272727),
                  fontWeight: FontWeight.normal,
                ),
              ),

            /// The Images
            if (fileUris.isNotEmpty) ...[
              12.0.verticalSpace,
              ScatteredImageGrid(images: fileUris),
            ],

            if (extra != null) extra!,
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
      username: taskDetails.customerName,
      content: taskDetails.content,
      createdOn: taskDetails.createdOn,
      fileUris: taskDetails.fileUris,
      extra: Row(
        children: <Widget>[
          if (taskDetails.hasSubmittedOffer)
            Chip(
              label: const Text('Offer sent'),
              labelStyle: TextStyle(fontSize: 12.0.sp),
              avatar: Icon(Icons.check_circle_outline, size: 18.0.sp),
            )
          else
            FilledButton(
              onPressed: onOfferHelp,
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                foregroundColor: Colors.white,
                backgroundColor: epicBlue,
                side: BorderSide(color: epicBlue),
                padding: EdgeInsets.symmetric(
                  vertical: 6.0.h,
                  horizontal: 12.0.w,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.0.r),
                ),
              ),
              child: const Text('Offer help'),
            ),
          SizedBox(width: 4.0.w),
          IconButton(
            onPressed: onShare,
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: const Color(0xFF2B2B2B),
              minimumSize: Size.zero,
              iconSize: 20.0.sp,
            ),
            icon: const Icon(Icons.share_outlined),
          ),
          if (taskDetails.distanceAwayInMetres != null) ...[
            Image.asset(
              ImageAssetNames.location,
              color: const Color(0xFF8D8A90),
              width: 16.0.w,
              height: 16.0.w,
            ),
            8.0.horizontalSpace,
            Text(
              taskDetails.distanceAwayInMetres!.formatDistance(),
              style: TextStyle(
                fontSize: 16.0.sp,
                color: const Color(0xFF8D8A90),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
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

  Color get statusBackgroundColor {
    switch (status!) {
      case FeedStatus.$Pending:
        return const Color(0xFFFFF2B2);
      case FeedStatus.$Active:
        return const Color(0xFF34A852);
      case FeedStatus.$Closed:
        return const Color(0xFF706D74);
    }
  }

  Color get statusForegroundColor {
    switch (status!) {
      case FeedStatus.$Pending:
        return const Color(0xFF222222);
      case FeedStatus.$Active:
        return Colors.white;
      case FeedStatus.$Closed:
        return Colors.white;
    }
  }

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
      extra: 12.0.verticalSpace,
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
