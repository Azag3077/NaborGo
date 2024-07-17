import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class TimePeriodModalSheet extends StatefulWidget {
  final TextEditingController controller;
  const TimePeriodModalSheet({
    super.key,
    required this.controller,
  });

  @override
  State<TimePeriodModalSheet> createState() => _TimePeriodModalSheetState();
}

class _TimePeriodModalSheetState extends State<TimePeriodModalSheet> {
  String selectedTimePeriod = '';
  final List<String> timePeriod = [
    Work4MeText.custom,
    Work4MeText.thisWeek,
    Work4MeText.thisMonth,
    Work4MeText.lastThreeMonths,
    Work4MeText.thisYear,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 255.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: whiteText,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...List.generate(timePeriod.length, (index) {
              String time = timePeriod[index];
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(time, style: Work4MeTextStyle.caption1Regular.copyWith(color: blackText, fontSize: 16.sp, fontWeight: FontWeight.w400,),),
                  Radio<String>(
                    value: time,
                    activeColor: deepGreenColor,
                    groupValue: selectedTimePeriod,
                    onChanged: (String? value) {
                      setState(() {
                        selectedTimePeriod = value!;
                        widget.controller.text = value;
                      });
                    },
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
