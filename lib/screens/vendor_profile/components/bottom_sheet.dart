import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../components/bottom_sheet_layout.dart';
import '../../../components/buttons.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/datetime.dart';

final _selectedDateStateProvider =
    StateProvider.autoDispose<DateTime?>((_) => null);
final _showCalendarStateProvider =
    StateProvider.autoDispose<bool>((_) => false);

class BookADateBottomSheet extends ConsumerWidget {
  const BookADateBottomSheet({
    super.key,
    required this.controller,
    required this.onConfirmBooking,
  });

  final TextEditingController controller;
  final VoidCallback onConfirmBooking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(_selectedDateStateProvider);
    final showCalendarState = ref.watch(_showCalendarStateProvider);

    return BottomSheetLayout(
      constraints: const BoxConstraints(),
      title: Work4MeText.bookADate,
      content: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(Work4MeText.date, style: Work4MeTextStyle.body2SemiBold),
            SizedBox(height: 4.0.h),
            MaterialButton(
              onPressed: () => ref
                  .read(_showCalendarStateProvider.notifier)
                  .state = !showCalendarState,
              padding: EdgeInsets.symmetric(
                horizontal: 16.0.w,
                vertical: 12.0.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0.r),
                side: BorderSide(
                  width: 1.6.w,
                  color: textFormFieldBorderColor,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_month,
                    color: textFieldBorderColor,
                  ),
                  SizedBox(width: 8.0.w),
                  Expanded(
                    child: Text(
                      selectedDate?.toStr() ?? Work4MeText.chooseDate,
                      style: Work4MeTextStyle.body2Regular.copyWith(
                          color: selectedDate != null
                              ? null
                              : textFieldBorderColor),
                    ),
                  ),
                ],
              ),
            ),
            CustomButton(
              labelText: Work4MeText.date,
              prefixIconData: Icons.calendar_month,
              hintText: Work4MeText.chooseDate,
              text: selectedDate?.toStr(),
              onPressed: () => ref
                  .read(_showCalendarStateProvider.notifier)
                  .state = !showCalendarState,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              reverseDuration: Duration.zero,
              child: Container(
                child: showCalendarState
                    ? Container(
                        margin: EdgeInsets.only(top: 8.0.h),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0.r),
                          border: Border.all(
                            width: 1.6.w,
                            color: textFormFieldBorderColor,
                          ),
                        ),
                        child: CalendarDatePicker(
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 30)),
                          onDateChanged: (selectedDate) async {
                            ref
                                .read(_selectedDateStateProvider.notifier)
                                .state = selectedDate;
                            await Future.delayed(
                                const Duration(milliseconds: 300));
                            ref
                                .read(_showCalendarStateProvider.notifier)
                                .state = false;
                          },
                        ),
                      )
                    : null,
              ),
            ),
            SizedBox(height: 16.0.h),
            CustomTextField(
              controller: controller,
              hintText: Work4MeText.additionalComments,
              radius: 12.0.r,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.sp,
                vertical: 14.0.sp,
              ),
            ),
            SizedBox(height: 20.0.h),
            CustomFilledButton(
              text: Work4MeText.confirmBooking,
              isDisabled: selectedDate == null,
              onPressed: onConfirmBooking,
            )
          ],
        ),
      ),
    );
  }
}

class SuccessfulBottomSheet extends ConsumerWidget {
  const SuccessfulBottomSheet({
    super.key,
    required this.onBackToHome,
  });

  final VoidCallback onBackToHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BottomSheetLayout(
      pryButtonText: Work4MeText.backToHome,
      onPryButton: onBackToHome,
      fillPryButton: true,
      showCancelButton: false,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0.h),
            child: SvgPicture.asset(Work4MeSvgAssets.successCheckmark),
          ),
          Center(
            child: Text(
              Work4MeText.bookingSuccessful,
              style: Work4MeTextStyle.h6SemiBold,
            ),
          ),
        ],
      ),
    );
  }
}
