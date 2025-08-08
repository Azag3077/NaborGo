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
    final rating = interestedHelper.averageRating;
    final review = interestedHelper.reviewCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        /// Header: User image + name + duration
        GestureDetector(
          onTap: onOfferProfile,
          child: Row(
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
                          interestedHelper.createdOn.timeAgo1(),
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
                          interestedHelper.distanceAwayInMetres
                              .formatDistance(),
                          style: Work4MeTextStyle.distanceTimeAgo,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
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

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(left: 2.0.w),
                  child: Text(
                    'Jobs completed: '
                    '${interestedHelper.completedJobCount}',
                    style: Work4MeTextStyle.postContent,
                  ),
                ),
                if (rating != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.star,
                        color: const Color(0xFFFED360),
                        size: 20.0.sp,
                      ),
                      Text(
                        '$rating (${review!.abbr} '
                        'review${review > 1 ? 's' : ''})',
                        style: const TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  interestedHelper.neighborhood,
                  style: Work4MeTextStyle.distanceTimeAgo
                      .copyWith(fontSize: 14.0.spMin),
                ), // Fixme;;
                Text(
                  interestedHelper.price.toPrice(),
                  style: Work4MeTextStyle.postTitle,
                )
              ],
            ),
          ],
        ),

        8.0.verticalSpace,

        /// Accept Button
        Row(
          spacing: 14.0.w,
          children: <Widget>[
            Expanded(
              child: AppButton.outlinedPrimary(
                onPressed: isAccepting ? null : onIgnore,
                isLoading: isIgnoring,
                text: 'Ignore',
              ),
            ),
            Expanded(
              child: AppButton.filled(
                onPressed: isIgnoring ? null : onAccept,
                isLoading: isAccepting,
                text: 'Accept',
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
