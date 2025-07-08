import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/datetime.dart';
import 'provider.dart';

class WalletTransactionHistoryFilterScreen extends ConsumerWidget {
  const WalletTransactionHistoryFilterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(walletTransactionHistoryFilterNotifierProvider);
    final notifier =
        ref.read(walletTransactionHistoryFilterNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.transactionHistory)),
      body: Padding(
        padding: EdgeInsets.all(20.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  //////////////////////////////////////////////////////////
                  /// SEARCH FIELD
                  /////////////////////////////////////////////////////////
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: CustomTextField(
                          hintText: Work4MeText.search,
                          prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      IconButton(
                        onPressed: () {},
                        style: IconButton.styleFrom(
                          backgroundColor: epicBlue,
                          foregroundColor: whiteText,
                          minimumSize: Size(46.w, 40.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0.r),
                          ),
                        ),
                        icon: const Icon(Icons.filter_list_outlined),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.0.h),
                  Text(
                    Work4MeText.timePeriod,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: mithrilColor,
                      fontSize: 16.spMin,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Divider(color: mithrilColor),
                  SizedBox(height: 20.h),
                  Text(
                    Work4MeText.selectTimePeriod,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: blackText,
                      fontSize: 16.spMin,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  CustomTextFormField(
                    controller: notifier.selectTimeController,
                    radius: 12.0.r,
                    labelText: Work4MeText.selectTime,
                    hideLabelText: true,
                    // itemData: FormFieldItemData(
                    //   title: Work4MeText.selectTimePeriod,
                    //   items: <String>[
                    //     Work4MeText.custom,
                    //     Work4MeText.thisWeek,
                    //     Work4MeText.thisMonth,
                    //     Work4MeText.lastThreeMonths,
                    //     Work4MeText.thisYear,
                    //   ],
                    // ),
                    onChanged: notifier.updatedSelectedTimePeriod,
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      child: state.selectedTimePeriod == Work4MeText.custom
                          ? Column(
                              children: <Widget>[
                                CustomButton(
                                  labelText: Work4MeText.startDate,
                                  prefixIconData: Icons.calendar_month,
                                  hintText: Work4MeText.chooseStartDate,
                                  text: state.startDate?.toStr(),
                                  errorText: state.startDateErrorText,
                                  onPressed: () => notifier
                                      .openDatePickerDialog(context, true),
                                ),
                                SizedBox(height: 16.0.h),
                                CustomButton(
                                  labelText: Work4MeText.endDate,
                                  prefixIconData: Icons.calendar_month,
                                  hintText: Work4MeText.chooseEndDate,
                                  text: state.endDate?.toStr(),
                                  errorText: state.endDateErrorText,
                                  onPressed: () => notifier
                                      .openDatePickerDialog(context, false),
                                ),
                                SizedBox(height: 16.0.h),
                              ],
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            //////////////////////////////////////////////////////////
            /// FILTER BUTTON
            /////////////////////////////////////////////////////////
            CustomFilledButton(
              text: Work4MeText.filter,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
