import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/num.dart';
import '../../../data/models/offer.dart';
import '../../../screens/chat/components/profile_image.dart';

class InterestedHelpersView extends StatelessWidget {
  const InterestedHelpersView({
    super.key,
    required this.isLoading,
    required this.onRefresh,
    required this.interestedUsers,
    required this.selectedOfferId,
    required this.isAcceptingOffer,
    required this.onAcceptOffer,
    required this.onIgnoreOffer,
    required this.onOfferProfile,
    this.onReportOffer,
  });

  final bool isLoading;
  final List<InterestedHelper>? interestedUsers;
  final RefreshCallback onRefresh;
  final int? selectedOfferId;
  final bool? isAcceptingOffer;
  final ValueChanged<int> onAcceptOffer;
  final ValueChanged<int> onIgnoreOffer;
  final ValueChanged<InterestedHelper> onOfferProfile;
  final ValueChanged<int>? onReportOffer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          /// Header section with modern design
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 12.w, 16.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  epicBlue.withValues(alpha: 0.08),
                  epicBlue.withValues(alpha: 0.02),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: epicBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.people_alt_rounded,
                    color: epicBlue,
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Neighbors Who Can Help',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.spMin,
                          color: Colors.black87,
                        ),
                      ),
                      if (!isLoading && interestedUsers != null)
                        Text(
                          '${interestedUsers!.length} ${interestedUsers!.length == 1 ? 'offer' : 'offers'} received',
                          style: TextStyle(
                            fontSize: 13.spMin,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isLoading)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: onRefresh,
                      style: IconButton.styleFrom(
                        padding: EdgeInsets.all(8.w),
                        minimumSize: Size.zero,
                        foregroundColor: epicBlue,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(Icons.refresh_rounded, size: 20.sp),
                    ),
                  ),
              ],
            ),
          ),
          
          /// Content section
          Container(
            constraints: BoxConstraints(minHeight: 200.h),
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [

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
                onOfferProfile: () => onOfferProfile(interestedHelper),
                onReport: onReportOffer != null ? () => onReportOffer!(id) : null,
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
    this.onReport,
  });

  final InterestedHelper interestedHelper;
  final bool isIgnoring;
  final bool isAccepting;
  final VoidCallback onIgnore;
  final VoidCallback onAccept;
  final VoidCallback onOfferProfile;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final double? rating = interestedHelper.averageRating;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          /// Header: User image + name + price badge
          GestureDetector(
            onTap: onOfferProfile,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: epicBlue.withValues(alpha: 0.2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ProfileImage(
                    imageUrl: interestedHelper.photoFileUri,
                    dimension: 52.w,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        interestedHelper.name,
                        style: TextStyle(
                          fontSize: 16.spMin,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        interestedHelper.neighborhood,
                        style: TextStyle(
                          fontSize: 12.spMin,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 6.h,
                        children: [
                          // Time and distance
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                interestedHelper.createdOn.timeAgo(),
                                style: TextStyle(
                                  fontSize: 11.spMin,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                interestedHelper.distanceAwayInMetres.formatDistance(),
                                style: TextStyle(
                                  fontSize: 11.spMin,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          // Stats badges - compact
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 11.sp,
                                  color: const Color(0xFF10B981),
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  '${interestedHelper.completedJobCount}',
                                  style: TextStyle(
                                    fontSize: 10.5.spMin,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (rating != null) ...[
                                  SizedBox(width: 8.w),
                                  Icon(
                                    Icons.star_rounded,
                                    color: const Color(0xFFFFC107),
                                    size: 11.sp,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    '$rating',
                                    style: TextStyle(
                                      fontSize: 10.5.spMin,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF10B981),
                        const Color(0xFF059669),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    interestedHelper.price.toPrice(),
                    style: TextStyle(
                      fontSize: 16.spMin,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 12.h),

          /// Description/Response
          if (interestedHelper.response != null) ...[
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    size: 18.sp,
                    color: epicBlue.withValues(alpha: 0.6),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: ReadMoreText(
                      interestedHelper.response!,
                      maxLines: 3,
                      triggerMode: ReadMoreTriggerMode.wholeText,
                      style: TextStyle(
                        fontSize: 13.5.spMin,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
          ],

          /// Action Buttons
          Row(
            spacing: 10.w,
            children: <Widget>[
              /// Report Button (optional)
              if (onReport != null)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: pryRed.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onReport,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.all(13.w),
                        child: Icon(
                          Icons.flag_outlined,
                          color: pryRed,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isAccepting ? null : onIgnore,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        alignment: Alignment.center,
                        child: isIgnoring
                            ? SizedBox(
                                height: 18.h,
                                width: 18.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5.w,
                                  color: Colors.grey.shade600,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.close_rounded,
                                    color: Colors.grey.shade700,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Pass',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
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
        ],
      ),
    );
  }
}
