import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';

class EmptyFeedPage extends StatelessWidget {
  const EmptyFeedPage({
    super.key,
    required this.onPostFeed,
    required this.isCustomer,
  });

  final VoidCallback onPostFeed;
  final bool isCustomer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        spacing: 8.0.h,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Image.asset(ImageAssetNames.emptyFeed)
              .animate()
              .fade(duration: 600.ms)
              .scale(duration: 600.ms, curve: Curves.elasticOut),
          Text(
            'No neighbor posts yet',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 17.0.spMin,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.5, duration: 500.ms),

          ///
          if (isCustomer) ...[
            Text(
              'Be the first to share with your neighbors',
              style: TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 14.0.spMin,
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.5, duration: 500.ms),
            FilledButton(
              onPressed: onPostFeed,
              style: FilledButton.styleFrom(
                backgroundColor: epicBlue,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0.r),
                ),
              ),
              child: Row(
                spacing: 8.0.w,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Image.asset(
                    ImageAssetNames.postEdit,
                    width: 20.0.w,
                  ),
                  const Text('Share with Neighbors'),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.5, duration: 500.ms),
            100.verticalSpace,
          ],
        ],
      ),
    );
  }
}
