import 'package:flutter/material.dart';

import '../../../core/extensions/datetime.dart';
import '../components/title_label_texts.dart';

class TaskDateAndTimeLayout extends StatelessWidget {
  const TaskDateAndTimeLayout(this.datetime, {super.key});

  final DateTime datetime;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            TitleLabelTexts(
              label: 'Date',
              title: datetime.fmtOnlyMonthDayYear,
            ),
            TitleLabelTexts(
              label: 'Time',
              title: datetime.fmtOnlyTime,
            ),
          ],
        ),
        const Divider(),
      ],
    );
  }
}
