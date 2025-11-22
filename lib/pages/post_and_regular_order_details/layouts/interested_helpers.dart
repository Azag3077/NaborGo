import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/price.dart';
import '../../../components/text.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/int.dart';
import '../../../core/extensions/num.dart';
import '../../../data/models/offer.dart';
import '../../../screens/chat/components/profile_image.dart';

class InterestedHelpersLayout extends StatelessWidget {
  const InterestedHelpersLayout({
    super.key,
    required this.isLoading,
    required this.onRefresh,
    required this.interestedUsers,
    required this.selectedOfferId,
    required this.isAcceptingOffer,
    required this.onAcceptOffer,
    required this.onIgnoreOffer,
    required this.onOfferProfile,
  });

  final bool isLoading;
  final List<InterestedHelper>? interestedUsers;
  final RefreshCallback onRefresh;
  final int? selectedOfferId;
  final bool? isAcceptingOffer;
  final ValueChanged<int> onAcceptOffer;
  final ValueChanged<int> onIgnoreOffer;
  final ValueChanged<InterestedHelper> onOfferProfile;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 250.0.h),
      child: Column(
        spacing: 8.0.h,
        children: <Widget>[
          /// The "Interested Helper" label and refresh button.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text.rich(
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16.0.spMin,
                ),
                TextSpan(
                  text: 'Interested Helpers (',
                  children: <InlineSpan>[
                    if (isLoading)
                      WidgetSpan(
                        child: Container(
                          width: 14.0.w,
                          height: 14.0.w,
                          padding: EdgeInsets.symmetric(horizontal: 1.0.w),
                          child: CircularProgressIndicator(
                            color: epicBlue,
                            strokeWidth: 2.0.w,
                            strokeCap: StrokeCap.round,
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                          ),
                        ),
                      )
                    else
                      TextSpan(text: '${interestedUsers?.length ?? '?'}'),
                    const TextSpan(text: ')'),
                  ],
                ),
              ),
              IconButton(
                onPressed: isLoading ? null : onRefresh,
                style: IconButton.styleFrom(
                  padding: EdgeInsets.all(6.0.w),
                  minimumSize: Size.zero,
                  foregroundColor: epicBlue,
                  backgroundColor: epicBlueSecondary,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          /// There's at least one interested helper...
          if (interestedUsers != null && interestedUsers!.isNotEmpty)
            ...interestedUsers!.map((interestedHelper) {
              final id = interestedHelper.id;
              final isLoading = selectedOfferId == id;
              final isIgnoring = isLoading && isAcceptingOffer == false;
              final isAccepting = isLoading && isAcceptingOffer == true;

              return _InterestedHelperCard(
                key: ValueKey(id),
                interestedHelper: interestedHelper,
                isIgnoring: isIgnoring,
                isAccepting: isAccepting,
                onIgnore: () => onIgnoreOffer(id),
                onAccept: () => onAcceptOffer(id),
                onOfferProfile: () {},
              );
            })

          /// Is in loading state...
          else if (isLoading)
            Column(
              children: <Widget>[
                40.0.verticalSpace,
                SizedBox.square(
                  dimension: 24.0.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.8.w,
                    color: epicBlue,
                    strokeCap: StrokeCap.round,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                  ),
                )
                    .animate()
                    .fade(duration: 400.0.ms)
                    .scale(duration: 400.0.ms, curve: Curves.elasticOut),
                12.0.verticalSpace,
                Text(
                  'Searching for interested'
                  '\nhelping neighbor...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: 0.4, duration: 300.ms),
              ],
            )

          /// Result is error...
          else if (interestedUsers == null)
            Column(
              spacing: 12.0.h,
              children: <Widget>[
                Icon(
                  Icons.error,
                  size: 32.0.sp,
                  color: Colors.red.shade300,
                )
                    .animate()
                    .fade(duration: 400.0.ms)
                    .scale(duration: 400.0.ms, curve: Curves.elasticOut),
                Text(
                  'An error occurred. Please try again',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: 0.4, duration: 300.ms),
                ElevatedButton(
                  onPressed: onRefresh,
                  style: ElevatedButton.styleFrom(
                    iconColor: epicBlue,
                    foregroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0.r),
                    ),
                  ),
                  child: Row(
                    spacing: 8.0.w,
                    mainAxisSize: MainAxisSize.min,
                    children: const <Widget>[
                      Icon(Icons.refresh),
                      Text('Retry'),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: 0.4, duration: 300.ms),
              ],
            )

          /// Result is empty...
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0.w),
              child: Column(
                spacing: 8.0.h,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Image.asset(ImageAssetNames.emptyFeed)
                      .animate()
                      .fade(duration: 400.0.ms)
                      .scale(duration: 400.0.ms, curve: Curves.elasticOut),
                  Text(
                    'No one has shown interest in offering help '
                    'for your request, pls check back later.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                      .animate()
                      .fadeIn(duration: 200.ms)
                      .slideY(begin: 0.4, duration: 300.ms),
                  8.0.verticalSpace,
                  FilledButton(
                    onPressed: onRefresh,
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
                  )
                      .animate()
                      .fadeIn(duration: 200.ms)
                      .slideY(begin: 0.4, duration: 300.ms),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InterestedHelperCard extends StatelessWidget {
  const _InterestedHelperCard({
    super.key,
    required this.interestedHelper,
    required this.isIgnoring,
    required this.isAccepting,
    required this.onIgnore,
    required this.onAccept,
    required this.onOfferProfile,
  });

  final InterestedHelper interestedHelper;
  final bool isIgnoring;
  final bool isAccepting;
  final VoidCallback onIgnore;
  final VoidCallback onAccept;
  final VoidCallback onOfferProfile;

  @override
  Widget build(BuildContext context) {
    final rating = interestedHelper.averageRating;
    final review = interestedHelper.reviewCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        /// Header: User image + name + duration
        Row(
          spacing: 8.0.w,
          children: <Widget>[
            ProfileImage(imageUrl: interestedHelper.photoFileUri),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    interestedHelper.name,
                    style: Work4MeTextStyle.userName,
                  ),
                  Row(
                    spacing: 3.0.w,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        interestedHelper.createdOn.timeAgo(),
                        style: Work4MeTextStyle.distanceTimeAgo,
                      ),
                      SizedBox.square(
                        dimension: 3.0.w,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: const CircleBorder(),
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      Text(
                        interestedHelper.distanceAwayInMetres.formatDistance(),
                        style: Work4MeTextStyle.distanceTimeAgo,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        12.0.verticalSpace,

        /// Description
        if (interestedHelper.response != null) ...[
          ReadMoreText(
            interestedHelper.response!,
            maxLines: 2,
            triggerMode: ReadMoreTriggerMode.wholeText,
            style: Work4MeTextStyle.postTitle,
          ),
          12.0.verticalSpace,
        ],

        // Stats and info row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Left side: Stats
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.h,
                children: <Widget>[
                  // Jobs completed
                  Row(
                    children: [
                      Icon(
                        Icons.work_outline_rounded,
                        size: 16.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${interestedHelper.completedJobCount} jobs done',
                        style: TextStyle(
                          fontSize: 13.spMin,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  
                  // Rating
                  if (rating != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.star_rounded,
                          color: const Color(0xFFFED360),
                          size: 16.0.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '$rating',
                          style: TextStyle(
                            fontSize: 13.spMin,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          ' (${review!.abbr} review${review > 1 ? 's' : ''})',
                          style: TextStyle(
                            fontSize: 13.spMin,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    
                  // Location
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(width: 4.w),
                      Flexible(
                        child: Text(
                          interestedHelper.neighborhood,
                          style: TextStyle(
                            fontSize: 13.spMin,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            SizedBox(width: 12.w),
            
            // Right side: Price pill
            PricePillInline(text: interestedHelper.price.toPrice()),
          ],
        ),

        12.0.verticalSpace,

        /// Action Buttons
        Row(
          spacing: 12.0.w,
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isAccepting ? null : onIgnore,
                icon: isIgnoring
                    ? SizedBox(
                        height: 16.h,
                        width: 16.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.w,
                          color: epicBlue,
                        ),
                      )
                    : Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                      ),
                label: Text(isIgnoring ? 'Ignoring...' : 'Ignore'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey.shade700,
                  side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: LinearGradient(
                    colors: [epicBlue, const Color(0xFF0B5AB8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: epicBlue.withValues(alpha: 0.25),
                      offset: Offset(0, 3.h),
                      blurRadius: 8.r,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isIgnoring ? null : onAccept,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      alignment: Alignment.center,
                      child: isAccepting
                          ? SizedBox(
                              height: 18.h,
                              width: 18.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5.w,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Accept',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.spMin,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 8.0.h),
        Divider(height: 1.0.h),
      ],
    );
  }
}
