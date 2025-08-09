import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../core/extensions/int.dart';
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
                onOfferProfile: () => onOfferProfile(interestedHelper),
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
    final double? rating = interestedHelper.averageRating;
    final int? review = interestedHelper.reviewCount;

    return Card(
      margin: EdgeInsets.only(bottom: 12.0.h),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER: avatar + name + price badge
            GestureDetector(
              onTap: onOfferProfile,
              behavior: HitTestBehavior.opaque,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44.0,
                    height: 44.0,
                    child: ProfileImage(imageUrl: interestedHelper.photoFileUri),
                  ),
                  10.0.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                interestedHelper.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Work4MeTextStyle.userName,
                              ),
                            ),
                            8.0.horizontalSpace,
                            _PriceBadge(
                              text: interestedHelper.price.toPrice(),
                              style: PriceBadgeStyle.gradient,
                            ),
                          ],
                        ),
                        6.0.verticalSpace,

                        // META: all details in one wrap
                        Wrap(
                          spacing: 12.0.w,
                          runSpacing: 4.0.h,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (rating != null && review != null)
                              _MetaItem(
                                icon: Icons.star_rounded,
                                text:
                                    '$rating (${review.abbr})',
                              ),
                            _MetaItem(
                              icon: Icons.task_alt_rounded,
                              text: 'Times helped: ${interestedHelper.completedJobCount}',
                            ),
                            _MetaItem(
                              icon: Icons.place_rounded,
                              text: interestedHelper.neighborhood,
                            ),
                            _MetaItem(
                              icon: Icons.social_distance_rounded,
                              text: interestedHelper.distanceAwayInMetres.formatDistance(),
                            ),
                            _MetaItem(
                              icon: Icons.access_time_rounded,
                              text: interestedHelper.createdOn.timeAgo1(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (interestedHelper.response != null) ...[
              10.0.verticalSpace,
              ReadMoreText(
                interestedHelper.response!,
                maxLines: 2,
                triggerMode: ReadMoreTriggerMode.wholeText,
                style: Work4MeTextStyle.postTitle,
              ),
            ],

            12.0.verticalSpace,

            // ACTIONS
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton.outlinedPrimary(
                  onPressed: isAccepting ? null : onIgnore,
                  isLoading: isIgnoring,
                  text: 'Ignore',
                ),
                10.0.horizontalSpace,
                AppButton.filled(
                  onPressed: isIgnoring ? null : onAccept,
                  isLoading: isAccepting,
                  text: 'Accept',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final Color color = Colors.grey.shade600;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.0.sp, color: color),
        4.0.horizontalSpace,
        Text(
          text,
          style: Work4MeTextStyle.distanceTimeAgo.copyWith(
            fontSize: 12.0.spMin,
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// Price badge styles
enum PriceBadgeStyle { gradient, solid, outline }

class _PriceBadge extends StatelessWidget {
  const _PriceBadge({
    required this.text,
    this.style = PriceBadgeStyle.gradient,
    this.showDealDot = false,
  });

  final String text;
  final PriceBadgeStyle style;
  final bool showDealDot;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color primary = const Color(0xFF2563EB);
    final Color accent = const Color(0xFF16A34A);
    final Color outline = theme.colorScheme.outline;

    BoxDecoration decoration;

    switch (style) {
      case PriceBadgeStyle.gradient:
        decoration = BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primary.withValues(alpha:  isDark ? 0.95 : 1.0),
              accent.withValues(alpha: isDark ? 0.90 : 0.95),
            ],
          ),
          borderRadius: BorderRadius.circular(8.0.r),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: .18),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        );
        break;
      case PriceBadgeStyle.solid:
        decoration = BoxDecoration(
          color: primary.withValues(alpha: isDark ? 0.9 : 0.95),
          borderRadius: BorderRadius.circular(8.0.r),
        );
        break;
      case PriceBadgeStyle.outline:
        decoration = BoxDecoration(
          color: isDark ? Colors.white10 : Colors.white,
          borderRadius: BorderRadius.circular(8.0.r),
          border: Border.all(color: primary.withValues(alpha: 0.4)),
        );
        break;
    }

    TextStyle textStyle = Work4MeTextStyle.postTitle.copyWith(
      fontSize: 12.5.spMin,
      fontWeight: FontWeight.w700,
      color: style == PriceBadgeStyle.outline ? primary : Colors.white,
      height: 1.15,
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 4.0.h),
      decoration: decoration,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDealDot) ...[
            Container(
              width: 6.0.w,
              height: 6.0.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .9),
                shape: BoxShape.circle,
              ),
            ),
            6.0.horizontalSpace,
          ],
          Text(text, style: textStyle),
        ],
      ),
    );
  }
}
