import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../routers/router.dart';

class IgnoreAlertModal extends StatelessWidget {
  IgnoreAlertModal({super.key});

  final _checkmarkValueNotifier = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Column(
            spacing: 6.0.h,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Text(
                  'Ignore this user?',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.spMin,
                  ),
                ),
              ),
              18.0.verticalSpace,
              Text(
                'If you ignore this user, they won’t be '
                'able to offer help on this request anymore.',
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text.rich(
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  fontWeight: FontWeight.w500,
                ),
                const TextSpan(
                  children: <InlineSpan>[
                    TextSpan(
                      text: 'Note: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'They can still offer help on your future requests.',
                    ),
                  ],
                ),
              ),
              2.0.verticalSpace,
              Text(
                'Are you sure you want to continue?',
                style: TextStyle(
                  fontSize: 14.0.spMin,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0.w),
          child: ValueListenableBuilder<bool>(
            valueListenable: _checkmarkValueNotifier,
            builder: (_, value, __) {
              return MaterialButton(
                onPressed: () => _checkmarkValueNotifier.value = !value,
                padding: EdgeInsets.fromLTRB(.0.w, 2.0.h, 8.0.w, 2.0.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IgnorePointer(
                      child: Checkbox(
                        value: value,
                        onChanged: (_) {},
                        activeColor: epicBlue,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0.r),
                        ),
                        side: BorderSide(
                          width: 1.2.w,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                    Text(
                      'Do not show this again?',
                      style: TextStyle(
                        fontSize: 13.0.spMin,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        16.0.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Row(
            spacing: 16.0.w,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      pop(context, (true, _checkmarkValueNotifier.value)),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0.r),
                    ),
                  ),
                  child: const Text('Ignore'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      pop(context, (false, _checkmarkValueNotifier.value)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0.r),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
        24.0.verticalSpace,
      ],
    );
  }
}

class AcceptAlertModal extends StatelessWidget {
  const AcceptAlertModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Text(
              'Accept this user?',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 20.0.spMin,
              ),
            ),
          ),
          18.0.verticalSpace,
          Text(
            'By accepting this user, you\'re '
            'allowing them to offer help on this request.',
            style: TextStyle(
              fontSize: 14.0.spMin,
              fontWeight: FontWeight.w500,
            ),
          ),
          12.0.verticalSpace,
          Text(
            'Are you sure you want to continue?',
            style: TextStyle(
              fontSize: 14.0.spMin,
              fontWeight: FontWeight.w500,
            ),
          ),
          16.0.verticalSpace,
          Row(
            spacing: 16.0.w,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: ElevatedButton(
                  onPressed: () => pop(context, false),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0.r),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0.r),
                    ),
                  ),
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
          24.0.verticalSpace,
        ],
      ),
    );
  }
}
