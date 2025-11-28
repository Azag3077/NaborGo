import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../routers/router.dart';

class IgnoreAlertModal extends StatelessWidget {
  IgnoreAlertModal({super.key});

  final _checkmarkValueNotifier = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          16.0.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Column(
            spacing: 6.0.h,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Text(
                  'Ignore This Neighbor?',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.spMin,
                  ),
                ),
              ),
              18.0.verticalSpace,
              Text(
                "If you ignore this neighbor, they won't be "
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
        16.0.verticalSpace,
      ],
    ),
    );
  }
}

class AcceptAlertModal extends StatelessWidget {
  const AcceptAlertModal({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          16.0.verticalSpace,
          // Icon with background
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: epicBlueSecondary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.people_rounded,
              size: 32.sp,
              color: epicBlue,
            ),
          ),
          
          20.0.verticalSpace,
          
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Text(
                    'Accept This Neighbor?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20.0.spMin,
                      color: const Color(0xFF0E0E0E),
                      height: 1.2,
                    ),
                  ),
                ),
                16.0.verticalSpace,
                Text(
                  "By accepting this neighbor, you're allowing them to help with your request.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    fontWeight: FontWeight.w400,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        
        24.0.verticalSpace,
        
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: LinearGradient(
                    colors: [epicBlue, const Color(0xFF0B5AB8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: epicBlue.withValues(alpha: 0.25),
                      offset: Offset(0, 3.h),
                      blurRadius: 8.r,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => pop(context, true),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Accept Neighbor',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15.spMin,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              12.0.verticalSpace,
              TextButton(
                onPressed: () => pop(context, false),
                style: TextButton.styleFrom(
                  minimumSize: Size(double.infinity, 48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Dismiss',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 15.spMin,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        16.0.verticalSpace,
      ],
    ),
    );
  }
}
