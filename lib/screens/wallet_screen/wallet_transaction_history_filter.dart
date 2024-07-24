import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/datetime.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';
import 'provider.dart';

class CustomChevronButton extends StatelessWidget {
  const CustomChevronButton({
    super.key,
    required this.onPressed,
    this.startDate,
    this.endDate,
  });

  final VoidCallback onPressed;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed,
      padding: EdgeInsets.all(14.0.dg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
        side: BorderSide(color: textFormFieldBorderColor),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  startDate?.toStr() ?? 'Start date',
                  style: Work4MeTextStyle.body2Medium.copyWith(
                      color: startDate != null ? null : textFieldBorderColor),
                ),
                Icon(
                  Icons.compare_arrows,
                  size: 18.0.sp,
                  color: startDate != null ? null : textFieldBorderColor,
                ),
                Text(
                  endDate?.toStr() ?? 'End date',
                  style: Work4MeTextStyle.body2Medium.copyWith(
                      color: endDate != null ? null : textFieldBorderColor),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.0.w),
          Icon(
            Icons.calendar_today_outlined,
            size: 14.0.sp,
          ),
        ],
      ),
    );
  }
}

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
                          prefixIcon: SvgPicture.asset(
                            Work4MeSvgAssets.search,
                            colorFilter: ColorFilter.mode(
                              textFieldBorderColor,
                              BlendMode.srcIn,
                            ),
                          ),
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
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Divider(color: mithrilColor),
                  SizedBox(height: 20.h),
                  Text(
                    Work4MeText.selectTimePeriod,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: blackText,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  CustomTextFormField(
                    controller: notifier.selectTimeController,
                    radius: 12.0.r,
                    labelText: Work4MeText.selectTime,
                    hideLabelText: true,
                    itemData: FormFieldItemData(
                      title: Work4MeText.selectTimePeriod,
                      items: <String>[
                        Work4MeText.custom,
                        Work4MeText.thisWeek,
                        Work4MeText.thisMonth,
                        Work4MeText.lastThreeMonths,
                        Work4MeText.thisYear,
                      ],
                    ),
                    onChanged: notifier.updatedSelectedTimePeriod,
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      child: state.selectedTimePeriod == Work4MeText.custom
                          ? CustomChevronButton(
                              startDate: state.startDate,
                              endDate: state.endDate,
                              onPressed: () =>
                                  notifier.openDatePickerDialog(context),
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
