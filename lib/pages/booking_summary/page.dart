import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';

class BookingSummaryPage extends ConsumerWidget {
  const BookingSummaryPage({super.key});

  static const routeName = 'booking-summary';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final stateAsyncValue = ref.watch(bookingSummaryPage(null));
    // final notifier = ref.read(bookingSummaryPage(null).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking summary'),
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: tileColor,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Row(
                spacing: 8.0,
                children: <Widget>[
                  Image.asset(ImageAssetNames.appLogo),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Request',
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
            Text(
              'Who has a ladder?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.0.sp,
                color: const Color(0xFF272727),
              ),
            ),
            4.verticalSpace,
            const Text('I need it to fix my roof tomorrow.'),
            16.verticalSpace,
            const Divider(),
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
              text: 'Adepate Abebi Close, Mokola, Ibadan.',
            ),
            _buildColumn(
              label: 'Total Cost',
              text: '₦20,000',
            ),
            10.verticalSpace,
            const Divider(),
            16.verticalSpace,
            Text(
              'Vendor',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.0.sp,
                color: const Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
}
