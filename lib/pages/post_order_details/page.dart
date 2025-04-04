import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../screens/chat/components/profile_image.dart';
import 'provider.dart';

class PostOrderDetailPage extends ConsumerWidget {
  const PostOrderDetailPage({super.key});

  static const routeName = 'post-order-details';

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

  Widget _buildFilledButton({
    required VoidCallback onPressed,
    required String text,
    required Color fgColor,
    required Color bgColor,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: Center(
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0.r),
            ),
          ),
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(postOrderDetailPageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order'),
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(12.0.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.grey.shade100,
                    blurRadius: 3.0,
                    spreadRadius: 1.0,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                spacing: 8.0,
                children: <Widget>[
                  Container(
                    padding: EdgeInsets.all(14.0.sp),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dividerColor,
                    ),
                    child: const Icon(CupertinoIcons.question_circle),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Help Offer',
                          style: TextStyle(
                            fontSize: 18.0.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0E0E0E),
                          ),
                        ),
                        Text(
                          'Monday, 6th January - 11:50pm',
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
                      color: tileIconBgColor,
                      borderRadius: BorderRadius.circular(23.0),
                    ),
                    child: Text(
                      'Active',
                      style: TextStyle(
                        color: epicBlue,
                        fontWeight: FontWeight.w400,
                        fontSize: 12.0.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Text(
              'Description',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.0.sp,
                color: const Color(0xFF222222),
              ),
            ),
            8.verticalSpace,
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 8.0.w,
                vertical: 4.0.h,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0.r),
                border: Border.all(color: textFieldBorderColor),
              ),
              child: Row(
                spacing: 8.0.w,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(top: 4.0.h),
                    child: Image.asset(ImageAssetNames.share),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Who has a ladder',
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'I need it to fix my roof tomorrow.',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ProfileImage(
                    imageUrl: Work4MeAssetsPath.johnDoe,
                    dimension: 40.0.w,
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            const Divider(height: 0),
            16.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _buildColumn(
                  label: 'Date',
                  text: 'Mon - 6 Jan, 2025',
                ),
                _buildColumn(
                  label: 'Time',
                  text: '11:50pm',
                ),
              ],
            ),
            _buildColumn(
              label: 'My Location',
              text: r'Adepate Abebi Close, Mokola, Ibadan.',
            ),
            _buildColumn(
              label: 'Total Cost',
              text: '₦20,000',
            ),
            10.verticalSpace,
            const Divider(height: 0),
            16.verticalSpace,
            Text(
              'Helper',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.0.sp,
                color: const Color(0xFF222222),
              ),
            ),
            16.verticalSpace,
            Row(
              spacing: 8.0,
              children: <Widget>[
                const ProfileImage(
                  imageUrl: Work4MeAssetsPath.johnDoe,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Joseph Aina',
                        style: TextStyle(
                          color: const Color(0xFF0E0E0E),
                          fontWeight: FontWeight.w500,
                          fontSize: 15.0.sp,
                        ),
                      ),
                      Text(
                        'Customer',
                        style: TextStyle(
                          color: const Color(0xFF848484),
                          fontWeight: FontWeight.w400,
                          fontSize: 12.0.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const Text('<1 mile'),
                    Row(
                      spacing: 2.0,
                      children: List.generate(5, (_) {
                        return Icon(
                          Icons.star,
                          size: 12,
                          color: starColor,
                        );
                      }),
                    ),
                  ],
                )
              ],
            ),
            32.verticalSpace,
            _buildFilledButton(
              text: 'Mark as done',
              onPressed: () => notifier.onMarkAsDone(context),
              bgColor: epicBlue,
              fgColor: Colors.white,
            ),
            _buildFilledButton(
              text: 'Cancel request',
              onPressed: () {},
              bgColor: secRed,
              fgColor: pryRed,
            ),
          ],
        ),
      ),
    );
  }
}
